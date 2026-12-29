///|
#derive(ToJson, FromJson, Debug, Eq)
struct Passage {
  id : Int32
  start : Int32
  end : Int32
  note : String
  locked : Bool
  overrides : Map[String, String]
}

///|
#derive(ToJson, FromJson, Debug, Eq)
struct Assembly {
  next : Int32
  parts : Array[Passage]
  cues : Array[LineCue]
  speech : SpeechPass?
}

///|
struct CutRoom {
  key : String
  file : @dom.Blob?
  mark : Int32?
  draft : Assembly
  history : Array[(Assembly, String)]
  error : String
  expanded : Bool
  search : String
  replacement : String
  anchor : LineCue?
  dragging : Int32?
  page : Int32
  job : CutJob
  output : String
  shape : String
  engine : String
  versions : Array[CutVersion]
  comment : String
  series_name : String
  methods : Array[SeriesMethod]
}

///|
fn CutRoom::new() -> CutRoom {
  {
    key: "",
    file: None,
    mark: None,
    draft: { next: 1, parts: [], cues: [], speech: None, },
    history: [],
    error: "",
    expanded: false,
    search: "",
    replacement: "",
    anchor: None,
    dragging: None,
    page: 0,
    job: CutJob::idle(0),
    output: "",
    shape: "source",
    engine: "whisper",
    versions: [],
    comment: "",
    series_name: "",
    methods: [],
  }
}

///|
enum CutAction {
  OpenResult(String, String)
  ReturnToSource
  Identified(String, Result[String, Error])
  Mark
  Take
  Whole
  Expand
  UndoCut
  MovePart(Int32, Int32)
  DragPart(Int32?)
  DropPart(Int32)
  RepeatPart(Int32)
  RemovePart(Int32)
  Listen(Int32)
  PreviewAll
  StopPreview
  Annotate(Int32, String)
  LoadLines
  LinesLoaded(String, Result[Array[LineCue], Error])
  FindLine(String)
  StartRange(LineCue)
  EndRange(LineCue)
  ReplaceWith(String)
  ReplaceTerms
  NudgeLine(Int32, Int32)
  CurrentLine
  LoopLine(LineCue)
  PageLines(Int32)
  ListenLine(LineCue)
  TakeLine(LineCue)
  AuditionChoice(Array[LineCue])
  UseChoice(Array[LineCue], Bool)
  LockPart(Int32)
  Correct(Int32, String, Bool)
  Override(Int32, Int32, String)
  DownloadLines(Bool, Bool)
  RunTask(String)
  Engine(String)
  StartSpeech(Bool)
  CancelTask
  Shape(String)
  SelectVersion(String)
  NoteText(String)
  AddNote
  ResolveNote(Int32)
  AcceptCut
  SaveReview
  SaveMethod
  SeriesName(String)
  TryMethod(SeriesMethod, Bool)
  DropMethod(String)
  RestoreCut
  SeekNote(CutNote, Bool)
  TaskReply(Int32, String, String, Result[Json, Error])
}

///|
fn padded(n : Int32, width : Int32) -> String {
  let s = n.to_string()
  "0".repeat((width - s.length()).max(0)) + s
}

///|
fn film_time(ms : Int32) -> String {
  padded(ms / 3600000, 2) +
  ":" +
  padded(ms / 60000 % 60, 2) +
  ":" +
  padded(ms / 1000 % 60, 2) +
  "." +
  padded(ms % 1000, 3)
}

///|
fn Assembly::append(
  self : Assembly,
  start : Int32,
  end : Int32,
  note~ : String = "",
) -> Assembly {
  if start < 0 || end - start < 100 {
    return self
  }
  let part : Passage = {
    id: self.next,
    start,
    end,
    note,
    locked: false,
    overrides: {},
  }
  { ..self, next: self.next + 1, parts: [..self.parts, part], }
}

///|
fn CutRoom::commit_edit(self : CutRoom, draft : Assembly) -> CutRoom {
  let history = self.history.copy()
  if history.length() >= 40 {
    ignore(history.remove(0))
  }
  history.push((self.draft, self.shape))
  { ..self, history, draft, error: "", expanded: true, }
}

///|
fn CutRoom::edit(self : CutRoom, event : CutAction) -> CutRoom {
  let parts = self.draft.parts.copy()
  match event {
    Mark => return { ..self, mark: Some(media_ms(false)), error: "", }
    Engine(engine) => return { ..self, engine, }
    Shape(shape) => {
      if shape == self.shape {
        return self
      }
      return { ..self.commit_edit(self.draft), shape, }
    }
    SaveMethod | SeriesName(_) | TryMethod(_, _) | DropMethod(_) =>
      return self.series_action(event)
    SelectVersion(output) => return { ..self, output, comment: "", }
    NoteText(_)
    | AddNote
    | ResolveNote(_)
    | AcceptCut
    | SaveReview
    | RestoreCut
    | SeekNote(_, _) => return self.review(event)
    Take | Whole => {
      let start = if event is Whole { 0 } else { self.mark.unwrap_or(0) }
      let end = media_ms(event is Whole)
      if end - start < 100 {
        return {
          ..self,
          error: "Play or seek at least 0.1 seconds past the start.",
        }
      }
      return { ..self.commit_edit(self.draft.append(start, end)), mark: None, }
    }
    Expand => return { ..self, expanded: !self.expanded, }
    FindLine(search) => return { ..self, search, page: 0, }
    StartRange(c) => return { ..self, anchor: Some(c), }
    EndRange(c) => {
      guard self.anchor is Some(a) else { return self }
      return {
        ..self.commit_edit(
          self.draft.append(a.start.min(c.start), a.end.max(c.end)),
        ),
        anchor: None,
      }
    }
    ReplaceWith(replacement) => return { ..self, replacement, }
    ReplaceTerms => {
      guard !self.search.is_blank() && !self.replacement.is_blank() else {
        return self
      }
      let cues = self.draft.cues.map(c => {
        if !c.text.contains(self.search) {
          c
        } else {
          {
            ..c,
            text: c.text.replace_all(old=self.search, new=self.replacement),
            translation: "",
          }
        }
      })
      return {
        ..self.commit_edit({ ..self.draft, cues, }),
        search: "",
        replacement: "",
        page: 0,
      }
    }
    CurrentLine => {
      let t = media_ms(false)
      let index = self.draft.cues.iter().take_while(c => c.end <= t).count()
      return { ..self, page: index / 20, search: "", }
    }
    NudgeLine(id, delta) => {
      let cues = self.draft.cues.copy()
      let limit = media_ms(true)
      for i, c in cues {
        if c.id != id {
          continue
        }
        let start = c.start + delta
        if start < 0 ||
          (i > 0 && start < cues[i - 1].start) ||
          (i + 1 < cues.length() && start > cues[i + 1].start) ||
          (limit > 0 && c.end + delta > limit) {
          return {
            ..self,
            error: "Keep captions inside the source and in start order.",
          }
        }
        cues[i] = { ..c, start, end: c.end + delta, }
        break
      }
      return self.commit_edit({ ..self.draft, cues, })
    }
    LoopLine(c) => {
      audition(
        Json([{ "start": c.start, "end": c.end, "repeat": 1 }]).stringify(),
      )
      return self
    }
    PageLines(page) => return { ..self, page, }
    DownloadLines(cut, vtt) => {
      save_text(
        (if cut { "rough-cut" } else { "transcript" }) +
        (if vtt { ".vtt" } else { ".srt" }),
        subtitles(if cut { self.draft.conform() } else { self.draft.cues }, vtt),
      )
      return self
    }
    ListenLine(c) => {
      audition(
        Json([{ ..c, start: (c.start - 1200).max(0), end: c.end + 1200, }]).stringify(),
      )
      return self
    }
    TakeLine(c) => return self.commit_edit(self.draft.append(c.start, c.end))
    AuditionChoice(cues) => {
      audition(Json(cues).stringify())
      return self
    }
    UseChoice(cues, replace) =>
      return self.commit_edit(self.draft.propose(cues, replace))
    LockPart(i) if parts.get(i) is Some(p) =>
      parts[i] = { ..p, locked: !p.locked, }
    Correct(id, text, translation) => {
      let cues = self.draft.cues.map(c => {
        if id != c.id {
          c
        } else if translation {
          { ..c, translation: text, }
        } else if text.is_blank() || text == c.text {
          c
        } else {
          { ..c, text, translation: "", }
        }
      })
      return self.commit_edit({ ..self.draft, cues, })
    }
    Override(i, id, text) if parts.get(i) is Some(p) => {
      let overrides = p.overrides.copy()
      if text.is_blank() {
        overrides.remove(id.to_string())
      } else {
        overrides[id.to_string()] = text
      }
      parts[i] = { ..p, overrides, }
    }
    LinesLoaded(_, Ok(cues)) => {
      let draft = {
        ..self.draft,
        cues,
        speech: None,
        parts: parts.map(p => { ..p, overrides: {}, }),
      }
      return { ..self.commit_edit(draft), page: 0, search: "", anchor: None, }
    }
    LinesLoaded(_, Err(e)) => return { ..self, error: e.to_string(), }
    UndoCut => {
      let history = self.history.copy()
      guard history.pop() is Some((draft, shape)) else { return self }
      return { ..self, history, draft, shape, error: "", anchor: None, }
    }
    DragPart(dragging) => return { ..self, dragging, }
    DropPart(j) => {
      let cleared = { ..self, dragging: None, }
      if self.dragging is Some(i) && i != j {
        return cleared.edit(MovePart(i, j))
      }
      return cleared
    }
    MovePart(i, j) if parts.get(i) is Some(part) && parts.get(j) is Some(_) => {
      ignore(parts.remove(i))
      parts.insert(j, part)
    }
    RepeatPart(i) if parts.get(i) is Some(p) =>
      return self.commit_edit(self.draft.append(p.start, p.end, note=p.note))
    RemovePart(i) if parts.get(i) is Some(_) => ignore(parts.remove(i))
    Annotate(i, note) if parts.get(i) is Some(p) => parts[i] = { ..p, note, }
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
  self.commit_edit({ ..self.draft, parts, })
}

///|
// Keep the original assembly fields at the top level for older Players.
fn CutRoom::encode_draft(self : CutRoom) -> String {
  let data = Json(self.draft)
  if data is Object(fields) {
    fields["shape"] = Json(self.shape)
  }
  data.stringify()
}

///|
fn decode_draft(saved : String) -> (Assembly, String) raise {
  let data = @json.parse(saved)
  let shape = match data {
    { "shape": String(shape), .. } => shape
    _ => "source"
  }
  (@json.from_json(data), shape)
}

///|
fn save_room(room : CutRoom) -> CutRoom {
  if room.key != "" && !room_store(room.key, room.encode_draft()) {
    return {
      ..room,
      error: "Local storage full or unavailable. Keep this window open and export your work.",
    }
  }
  room
}

///|
fn open_source(
  dispatch : @rabbita.Emit[Msg],
  model : Model,
  url : String,
  name : String,
  file : @dom.Blob?,
) -> (@rabbita.Cmd, Model) {
  let previous_source = if model.player_file_url != "" &&
    model.player_file_url != url {
    Some(PreviousSource::{
      name: model.player_file_name,
      url: model.player_file_url,
      file: model.room.file,
      speed: model.playback_speed,
      target: model.player_captions.target,
    })
  } else {
    model.previous_source
  }
  reset_file_input()
  standalone_player_release(model.player_file_url)
  player_audio_stop()
  standalone_player_location(true)
  let identify = @rabbita.attempt(r => dispatch(Cut(Identified(url, r))), async fn() {
    guard file is Some(blob) else { return "url:" + url }
    player_file_key(blob)
  })
  (
    identify,
    {
      ..model,
      workspace_lens: PlayerLens,
      player_file_url: url,
      player_file_name: name,
      watch: model.watch.source_changed(),
      previous_source,
      room: {
        ..CutRoom::new(),
        file,
        job: CutJob::idle(model.room.job.token + 1),
      },
      player_captions: { ..model.player_captions.invalidate(), enabled: false, },
    },
  )
}

///|
fn update_cut(
  dispatch : @rabbita.Emit[Msg],
  action : CutAction,
  model : Model,
) -> (@rabbita.Cmd, Model) {
  let room = model.room
  match action {
    OpenResult(url, name) => open_source(dispatch, model, url, name, None)
    ReturnToSource => {
      guard model.previous_source is Some(p) else {
        return (@rabbita.none, model)
      }
      let url = if p.file is Some(f) { object_url(f) } else { p.url }
      let (cmd, next) = open_source(dispatch, model, url, p.name, p.file)
      (
        cmd,
        {
          ..next,
          playback_speed: p.speed,
          player_captions: { ..next.player_captions, target: p.target, },
        },
      )
    }
    StartSpeech(marked) => {
      let start = if marked { room.mark.unwrap_or(0) } else { 0 }
      let end = media_ms(!marked)
      guard end > start else {
        return processing_error(
          model, "Wait for the media duration or seek past the mark.",
        )
      }
      let speech = Some(
        SpeechPass::begin(start, end, room.engine, model.player_captions.target),
      )
      let next = room.commit_edit({ ..room.draft, speech, })
      process_cut(dispatch, { ..model, room: next, }, RunTask("speech"))
    }
    RunTask(_) | TaskReply(_, _, _, _) | CancelTask =>
      process_cut(dispatch, model, action)
    LoadLines => {
      guard selected_video_blobs("cut-import").get(0) is Some(blob) else {
        return (@rabbita.none, model)
      }
      let duration = media_ms(true)
      (
        @rabbita.attempt(r => dispatch(Cut(LinesLoaded(room.key, r))), async fn() {
          guard blob.get_size() <= 8388608 else {
            fail("Choose timed text under 8 MiB.")
          }
          parse_lines(blob.text(), duration)
        }),
        model,
      )
    }
    LinesLoaded(key, _) if room.key != key => (@rabbita.none, model)
    Identified(url, result) => {
      guard url == model.player_file_url else { return (@rabbita.none, model) }
      guard result is Ok(key) else {
        return (
          @rabbita.none,
          {
            ..model,
            room: {
              ..room,
              error: "Cannot verify this file. Reopen a readable file up to 2 GB to edit.",
            },
          },
        )
      }
      let saved = room_read(key)
      let methods : Array[SeriesMethod] = @json.from_json(
        @json.parse(room_read("series")),
      ) catch {
        _ => []
      }
      let versions : Array[CutVersion] = @json.from_json(
        @json.parse(room_read("versions:" + key)),
      ) catch {
        _ => []
      }
      let (draft, shape) = if saved != "" {
        decode_draft(saved) catch {
          _ => (room.draft, room.shape)
        }
      } else if model.story.result == url && url != "" {
        (model.story.assembly(), room.shape)
      } else {
        (room.draft, room.shape)
      }
      let draft = if draft.cues.is_empty() &&
        model.watch.library.items
        .iter()
        .find_first(i => film_url_prefix + i.film.id == url)
        is Some(entry) {
        { ..draft, cues: as_cues(entry.index.lines), }
      } else {
        draft
      }
      bind_position(url, key, playback_rate(model))
      if !draft.cues.is_empty() {
        display_lines(draft.cues, model.watch.reading)
      }
      (
        sidecar_command(dispatch, model, key, draft),
        {
          ..model,
          watch: queue_identified(
            { ..model.watch, nav: load_pins(key), },
            key,
            model,
          ),
          room: {
            ..room,
            key,
            draft,
            shape,
            versions,
            methods,
            expanded: room.expanded,
          },
        },
      )
    }
    _ => {
      let next = room.edit(action)
      let saved = if next.shape == room.shape && next.draft == room.draft {
        next
      } else {
        audition("[]")
        if next.draft.cues != room.draft.cues {
          display_lines(next.draft.cues, model.watch.reading)
        }
        save_room({ ..next, job: CutJob::idle(next.job.token), output: "", })
      }
      (@rabbita.none, { ..model, room: saved, })
    }
  }
}

///|
async fn player_file_key(blob : @dom.Blob) -> String {
  guard blob.get_size() > 0 && blob.get_size() <= 2000000000 else {
    fail("Choose a file up to 2 GB.")
  }
  let chunks : Array[String] = []
  for offset = 0; offset < blob.get_size(); offset = offset + 4194304 {
    let hash = digest_slice(blob, offset).wait()
    guard hash != "" else { fail("Cannot read media") }
    chunks.push(hash)
  }
  "file:" +
  @crypto.bytes_to_hex_string(@crypto.sha256(@utf8.encode(chunks.join(""))))
}
