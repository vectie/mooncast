///|
priv struct Project {
  id : String
  title : String
  stage : String
  revision : Int32
}

///|
#derive(Eq)
priv enum Screen {
  Overview
  Gate
  Projects
  Create
  Creative
  Delivery
  Graph
  Ledger
  Editor
  Export
  Review
}

///|
priv struct Draft {
  id : String
  title : String
  objective : String
  audience : String
  channels : String
  owner : String
  duration : String
  budget : String
  rights : Bool
}

///|
fn new_draft() -> Draft {
  {
    id: "",
    title: "",
    objective: "",
    audience: "",
    channels: "review-only",
    owner: "",
    duration: "240",
    budget: "20000",
    rights: false,
  }
}

///|
priv struct Model {
  connected : Bool
  overview_gate : String
  client_id : String
  screen : Screen
  projects : Array[Project]
  selected : String
  project : Json
  resource : Json
  resource_title : String
  review_author : String
  review_note : String
  review_time : String
  review_decision : ReviewDecision
  request_id : Int32
  pending_index : Int32?
  pending_page : Int32?
  pending_write : Int32?
  edit_operation : String
  edit_command_id : String
  edit_undo : Array[String]
  edit_redo : Array[String]
  clip : ClipDraft?
  show_empty_tracks : Bool
  export_id : String
  export_receipt : Json
  creative_draft : CreativeDraft?
  draft : Draft
  notice : String
  viewport_height : Double
  viewport_width : Double
  scroll : Double
}

///|
fn initial_model() -> Model {
  {
    connected: false,
    overview_gate: "",
    client_id: "",
    screen: Overview,
    projects: [],
    selected: "",
    project: Json::null(),
    resource: Json::null(),
    resource_title: "",
    review_author: "",
    review_note: "",
    review_time: "0",
    review_decision: new_review_decision(),
    request_id: 0,
    pending_index: None,
    pending_page: None,
    pending_write: None,
    edit_operation: "",
    edit_command_id: "",
    edit_undo: [],
    edit_redo: [],
    clip: None,
    show_empty_tracks: false,
    export_id: "",
    export_receipt: Json::null(),
    creative_draft: None,
    draft: new_draft(),
    notice: "",
    viewport_height: 0.0,
    viewport_width: 0.0,
    scroll: 0.0,
  }
}

///|
priv enum Msg {
  Connect(String)
  Back
  Refresh
  Open(Screen)
  InspectGate(String)
  Select(String)
  SelectEditor(String)
  InspectScene(String)
  OpenLedger(String)
  InspectArtifact(String)
  ReviseArtifact
  DecideArtifact(String)
  ConfirmCreativeDecision
  ChooseClip(String)
  ToggleEmptyTracks
  EditTimeline(String)
  OpenExport
  StartExport
  LoadExport
  RetryExport
  AddAnnotation
  ChooseDecision(String)
  ConfirmDecision
  SubmitDecision
  Play(String)
  Edit(String, String, String)
  Edited(String, String)
  ConfirmRights
  CreateProject
  Reply(Int32, Int32, Json)
  Resize(Double, Double)
  Scroll(Double)
}

///|
priv enum Effect {
  Request(Int32, String, String, Json)
  TextInput(String, String, String)
  Media(String)
}

///|
fn property(value : Json, key : String) -> Json {
  match value {
    Object(fields) => fields.get(key).unwrap_or(Json::null())
    _ => Json::null()
  }
}

///|
fn text_value(value : Json, key : String) -> String {
  match property(value, key) {
    String(text) => text
    _ => ""
  }
}

///|
fn items(value : Json) -> Array[Json] {
  match value {
    Array(list) => list
    _ => []
  }
}

///|
fn number(value : Json, key : String) -> Double {
  match property(value, key) {
    Number(value, ..) => value
    _ => 0.0
  }
}

///|
fn project_summaries(value : Json) -> Array[Project] {
  items(property(value, "projects")).filter_map(item => {
    let id = text_value(item, "project_id")
    if id == "" {
      None
    } else {
      Some({
        id,
        title: text_value(item, "title"),
        stage: text_value(item, "stage"),
        revision: number(item, "revision").to_int(),
      })
    }
  })
}

///|
fn path_segment(value : String) -> String {
  let hex = "0123456789ABCDEF"
  let path = StringBuilder()
  for byte in @utf8.encode(value) {
    let n = byte.to_int()
    if (n >= 65 && n <= 90) ||
      (n >= 97 && n <= 122) ||
      (n >= 48 && n <= 57) ||
      n == 45 ||
      n == 95 ||
      n == 46 ||
      n == 126 {
      path.write_char(n.unsafe_to_char())
    } else {
      path.write_char('%')
      path.write_char(hex[n / 16].to_int().unsafe_to_char())
      path.write_char(hex[n % 16].to_int().unsafe_to_char())
    }
  }
  path.to_string()
}

///|
fn project_path(project : String) -> String {
  "/api/v2/projects/" + path_segment(project)
}

///|
fn reply_error(status : Int32, value : Json) -> String {
  if status == 0 {
    return "Could not reach Mooncast. Check the connection and retry."
  }
  let message = text_value(property(value, "error"), "message")
  if message == "" {
    "Mooncast returned HTTP \{status}."
  } else {
    message
  }
}
