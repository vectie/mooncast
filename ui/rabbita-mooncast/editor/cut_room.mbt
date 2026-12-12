///|
#derive(ToJson, FromJson, Debug, Eq)
struct Passage {
  id : Int
  start : Int
  end : Int
  note : String
  locked : Bool
}

///|
#derive(ToJson, FromJson, Debug, Eq)
struct Assembly {
  next : Int
  parts : Array[Passage]
}

///|
struct CutRoom {
  key : String
  file : @dom.Blob?
  mark : Int?
  draft : Assembly
  history : Array[Assembly]
  error : String
  expanded : Bool
}

///|
fn CutRoom::new() -> CutRoom {
  { key:"", file:None, mark:None, draft:{ next:1, parts:[] }, history:[], error:"", expanded:false }
}

///|
enum CutAction {
  OpenResult(String, String)
  Identified(String, Result[String, Error])
  Mark
  Take
  Whole
  Expand
  UndoCut
  MovePart(Int, Int)
  RepeatPart(Int)
  RemovePart(Int)
  Listen(Int)
  PreviewAll
  StopPreview
  Annotate(Int, String)
}

///|
fn padded(n : Int, width : Int) -> String {
  let s = n.to_string()
  "0".repeat((width-s.length()).max(0)) + s
}

///|
fn film_time(ms : Int) -> String {
  padded(ms/3600000,2)+":"+padded(ms/60000%60,2)+":"+padded(ms/1000%60,2)+"."+padded(ms%1000,3)
}

///|
fn Assembly::append(self : Assembly, start : Int, end : Int, note~ : String = "") -> Assembly {
  if start < 0 || end - start < 100 { return self }
  let part : Passage = {id:self.next, start, end, note, locked:false}
  {next:self.next+1,parts:[..self.parts,part]}
}

///|
fn CutRoom::commit_edit(self : CutRoom, draft : Assembly) -> CutRoom {
  let history = self.history.copy()
  if history.length() >= 40 { ignore(history.remove(0)) }
  history.push(self.draft)
  { ..self, history, draft, error:"", expanded:true }
}

///|
fn CutRoom::edit(self : CutRoom, event : CutAction) -> CutRoom {
  let parts = self.draft.parts.copy()
  match event {
    Mark => return { ..self, mark:Some(media_ms(false)),error:"" }
    Take | Whole => {
      let start = if event is Whole { 0 } else { self.mark.unwrap_or(0) }
      let end = media_ms(event is Whole)
      if end - start < 100 {
        return { ..self, error:"Play or seek at least 0.1 seconds past the start." }
      }
      return { ..self.commit_edit(self.draft.append(start,end)), mark:None }
    }
    Expand => return { ..self, expanded: !self.expanded }
    UndoCut => {
      let history = self.history.copy()
      guard history.pop() is Some(draft) else { return self }
      return { ..self, history,draft,error:"" }
    }
    MovePart(i,j) if parts.get(i) is Some(part) && parts.get(j) is Some(_) => {
      ignore(parts.remove(i))
      parts.insert(j,part)
    }
    RepeatPart(i) if parts.get(i) is Some(p) =>
      return self.commit_edit(self.draft.append(p.start,p.end,note=p.note))
    RemovePart(i) if parts.get(i) is Some(_) => ignore(parts.remove(i))
    Annotate(i,note) if parts.get(i) is Some(p) => parts[i] = { ..p,note }
    Listen(i) if parts.get(i) is Some(p) => {
      audition(Json([p]).stringify())
      return self
    }
    PreviewAll | StopPreview => {
      audition(if event is PreviewAll { Json(parts).stringify() } else { "[]" })
      return self
    }
    _ => return self
  }
  self.commit_edit({ ..self.draft,parts })
}

///|
fn save_room(room : CutRoom) -> CutRoom {
  if room.key != "" && !room_store(room.key,Json(room.draft).stringify()) {
    return { ..room,error:"Local storage full or unavailable. Keep this window open and export your work." }
  }
  room
}

///|
fn open_source(dispatch : @rabbita.Emit[Msg], model : Model,url : String,name : String,file : @dom.Blob?) -> (@rabbita.Cmd, Model) {
  standalone_player_release(model.player_file_url)
  player_audio_stop()
  standalone_player_location(true)
  let identify = @rabbita.attempt(r=>dispatch(Cut(Identified(url,r))), async fn(){
    guard file is Some(blob) else {return "url:"+url}
    let chunks : Array[String] = []
    for offset = 0; offset < blob.get_size(); offset = offset + 4194304 {
      let hash = digest_slice(blob,offset).wait()
      guard hash != "" else {fail("Cannot read media")}
      chunks.push(hash)
    }
    "file:"+@crypto.bytes_to_hex_string(@crypto.sha256(@utf8.encode(chunks.join(""))))
  })
  (identify,{ ..model,workspace_lens:PlayerLens,player_file_url:url,player_file_name:name,
    room:{ ..CutRoom::new(),file },player_captions:{ ..model.player_captions.invalidate(),enabled:false } })
}

///|
fn update_cut(dispatch : @rabbita.Emit[Msg], action : CutAction, model : Model) -> (@rabbita.Cmd, Model) {
  let room = model.room
  match action {
    OpenResult(url,name) => open_source(dispatch,model,url,name,None)
    Identified(url,result) => {
      guard url == model.player_file_url else { return (@rabbita.none,model) }
      guard result is Ok(key) else {
        return (@rabbita.none,{..model,room:{ ..room,error:"Cannot verify this file. Reopen it to edit." }})
      }
      let saved = room_read(key)
      let draft : Assembly = if saved == "" {room.draft} else {
        @json.from_json(@json.parse(saved)) catch { _ => room.draft }
      }
      bind_position(url,key,playback_rate(model))
      (@rabbita.none,{ ..model,room:{ ..room,key,draft,expanded:!draft.parts.is_empty() } })
    }
    _ => {
      let next = room.edit(action)
      let saved = if next.draft == room.draft { next } else {
        audition("[]")
        save_room(next)
      }
      (@rabbita.none,{ ..model,room:saved })
    }
  }
}
