///|
#derive(FromJson, ToJson, Eq, Debug)
struct BoardScene {
  title : String
  original : String
  narration : String
  seconds : Int32
  reference : String
  image : String
  recording : String
}

///|
#derive(FromJson, ToJson, Eq, Debug)
struct Board {
  scenes : Array[BoardScene]
  voice : String
}

///|
struct Story {
  board : Board
  message : String
  busy : Bool
  result : String
  lengths : Array[Int32]
}

///|
fn Story::new() -> Story {
  {
    board: { scenes: [], voice: "none", },
    message: "",
    busy: false,
    result: "",
    lengths: [],
  }
}

///|
enum StoryAction {
  ImportArticle
  ArticleLoaded(Result[Board, Error])
  EditScene(Int32, String, String)
  AttachScene(Int32, Bool)
  SceneLoaded(Int32, Bool, Result[String, Error])
  ReorderScene(Int32, Int32)
  SetVoice(String)
  SaveBoard
  BuildStory
  StoryBuilt(Result[Json, Error])
  PlayStory
}

///|
fn parse_board(raw : String) -> Board raise {
  let scenes = []
  fn add(title : String, text : String, reference : String) {
    if !text.is_blank() {
      scenes.push(BoardScene::{
        title,
        original: text,
        narration: text,
        seconds: 5,
        reference,
        image: "",
        recording: "",
      })
    }
  }
  if raw.trim().has_prefix("{") {
    let json = @json.parse(raw)
    if json is { "scenes": Array(_), .. } {
      let loaded : Board = @json.from_json(json)
      guard loaded.scenes.length() > 0 && loaded.scenes.length() <= 64 else {
        fail("Use 1–64 scenes.")
      }
      return loaded
    }
    guard json is { "sections": Array(sections), .. } else {
      fail("Expected article sections.")
    }
    let refs = match json {
      { "sources": Array(values), .. } =>
        values.map(v => v.stringify()).join("\n")
      _ => ""
    }
    for i, section in sections {
      guard section
        is { "heading": String(title), "paragraphs": Array(paragraphs), .. } else {
        fail("Each section needs a heading and paragraphs.")
      }
      let lines : Array[String] = @json.from_json(Json(paragraphs))
      add(title, lines.join("\n"), "Section \{i+1}\n" + refs)
    }
  } else {
    for i, paragraph in raw.replace_all(old="\r", new="").split("\n\n") {
      let text = paragraph.trim().to_owned()
      let title = if text.length() > 55 { "Scene \{i+1}" } else { text }
      add(title, text, "Paragraph \{i+1}")
    }
  }
  guard scenes.length() > 0 && scenes.length() <= 64 else {
    fail("Use 1–64 paragraphs or sections.")
  }
  { scenes, voice: "none", }
}

///|
fn Story::assembly(self : Story) -> Assembly {
  let mut draft = CutRoom::new().draft
  let cues = []
  let mut start = 0
  for i, scene in self.board.scenes {
    let end = start + self.lengths[i]
    draft = draft.append(start, end, note=scene.title)
    if !scene.narration.is_blank() {
      cues.push(LineCue::{
        id: i + 1,
        start,
        end,
        text: scene.narration,
        translation: "",
      })
    }
    start = end
  }
  { ..draft, cues, }
}

///|
fn Board::edit(self : Board, action : StoryAction) -> Board {
  let scenes = self.scenes.copy()
  match action {
    EditScene(i, field, value) if scenes.get(i) is Some(s) =>
      scenes[i] = match field {
        "title" => { ..s, title: value, }
        "seconds" =>
          {
            ..s,
            seconds: (@string.parse_int(value) catch { _ => s.seconds }).clamp(
              min=1,
              max=300,
            ),
          }
        "image" => { ..s, image: value, }
        "recording" => { ..s, recording: value, }
        _ => { ..s, narration: value, }
      }
    SceneLoaded(i, audio, Ok(data)) if scenes.get(i) is Some(s) =>
      scenes[i] = if audio {
        { ..s, recording: data, }
      } else {
        { ..s, image: data, }
      }
    ReorderScene(i, j) if scenes.get(i) is Some(s) && scenes.get(j) is Some(_) => {
      ignore(scenes.remove(i))
      scenes.insert(j, s)
    }
    SetVoice(voice) => return { ..self, voice, }
    ArticleLoaded(Ok(board)) => return board
    _ => return self
  }
  { ..self, scenes, }
}

///|
fn update_story(
  dispatch : @rabbita.Emit[Msg],
  action : StoryAction,
  model : Model,
) -> (@rabbita.Cmd, Model) {
  let story = model.story
  let board = story.board
  let send = dispatch.map(a => Compose(a))
  let error = fn(message) {
    (@rabbita.none, { ..model, story: { ..story, busy: false, message, }, })
  }
  let pending = { ..model, story: { ..story, busy: true, message: "", }, }
  match action {
    ArticleLoaded(Err(e)) | SceneLoaded(_, _, Err(e)) | StoryBuilt(Err(e)) =>
      error(e.to_string())
    ImportArticle => {
      guard selected_video_blobs("story-source").get(0) is Some(file) else {
        return (@rabbita.none, model)
      }
      (
        @rabbita.attempt(r => send(ArticleLoaded(r)), async fn() {
          guard file.get_size() <= 15728640 else {
            fail("Choose an article or board under 15 MiB.")
          }
          parse_board(file.text())
        }),
        pending,
      )
    }
    SaveBoard => {
      save_text("storyboard.json", Json(board).stringify())
      (@rabbita.none, model)
    }
    AttachScene(i, audio) => {
      guard selected_video_blobs(scene_input_id(i, audio)).get(0) is Some(blob) else {
        return (@rabbita.none, model)
      }
      (
        @rabbita.attempt(r => send(SceneLoaded(i, audio, r)), async fn() {
          guard blob.get_size() <= 8388608 else {
            fail("Choose a file under 8 MiB.")
          }
          let data = scene_attachment(blob, audio).wait()
          guard data != "" else {
            fail("Cannot read this file. Try JPEG, PNG or WAV.")
          }
          data
        }),
        pending,
      )
    }
    BuildStory => {
      let rows = board.scenes.map(s => {
        let jpeg = if s.image == "" { title_image(s.title) } else { s.image }
        Json::object({
          "jpeg": Json(jpeg),
          "narration": Json(s.narration),
          "minimum": Json(s.seconds * 1000),
          "recording": Json(s.recording),
        })
      })
      let body : Json = { "voice": board.voice, "scenes": Json(rows) }
      if @utf8.encode(body.stringify()).length() > 16777216 {
        return error("Reduce images or recording length to fit 16 MiB.")
      }
      (
        @http.post("/api/player/story")
        .with_json(body)
        .expect_json(r => send(StoryBuilt(r))),
        pending,
      )
    }
    StoryBuilt(Ok({ "url": String(url), "lengths": Array(values), .. })) => {
      let lengths : Array[Int32] = @json.from_json(Json(values)) catch {
        _ => []
      }
      guard lengths.length() == board.scenes.length() else {
        return error("Scene timings are missing. Retry.")
      }
      (
        @rabbita.none,
        { ..model, story: { ..story, busy: false, result: url, lengths, }, },
      )
    }
    StoryBuilt(Ok({ "error": String(msg), .. })) => error(msg)
    StoryBuilt(Ok(_)) => error("Unexpected story result.")
    PlayStory =>
      open_source(dispatch, model, story.result, "Narrated storyboard", None)
    _ =>
      (
        @rabbita.none,
        { ..model, story: { ..Story::new(), board: board.edit(action), }, },
      )
  }
}
