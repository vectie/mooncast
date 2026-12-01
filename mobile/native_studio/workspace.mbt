///|
priv struct Workspace {
  session : @native.AppSession[Msg]
  effects : Array[Effect]
}

///|
let sessions : Map[UInt64, Workspace] = Map([])

// The native hosts drain effects after a transition. They deliver responses on
// the owner UI thread, so stale replies cannot race the reducer or the renderer.

///|
#export_name("loppia_app_open")
pub fn open(target : @native.FrameTarget) -> UInt64 {
  let effects = []
  let program = @loppia.Program::new(
    init=() => (initial_model(), @loppia.Cmd::none()),
    update=(model, msg) => {
      let (next, commands) = reduce(model, msg, target~)
      (next, @loppia.Cmd::perform(_ => effects.append(commands)))
    },
    view=model => workspace_view(model, target),
  )
  let session = @native.mount(program, target, on_event=event => {
    match event {
      Scroll(_, dy) => Some(Scroll(dy))
      Viewport(width, height) => Some(Resize(width, height))
      _ => None
    }
  })
  sessions[session.id()] = { session, effects, }
  session.id()
}

///|
#export_name("mooncast_native_close")
pub fn close(id : UInt64) -> Unit {
  sessions.remove(id)
}

///|
fn effect_json(effect : Effect) -> Json {
  match effect {
    Request(id, verb, path, body) =>
      {
        "effect": "http",
        "id": id,
        "method": verb,
        "path": path,
        "body": body,
        "timeout_seconds": if verb == "POST" &&
          path.has_prefix("/api/editor/projects/") &&
          (
            path.has_suffix("/exports") ||
            (path.contains("/exports/") && path.has_suffix("/retry"))
          ) {
          180
        } else {
          24
        },
      }
    TextInput(field, label, value) =>
      { "effect": "edit", "field": field, "label": label, "value": value }
    Media(path) => { "effect": "media", "path": path }
  }
}

///|
#export_name("mooncast_native_next")
pub fn next_effect(id : UInt64) -> Bytes {
  guard sessions.get(id) is Some(workspace) &&
    workspace.effects.get(0) is Some(effect) else {
    return b""
  }
  ignore(workspace.effects.remove(0))
  @utf8.encode(effect_json(effect).stringify())
}

///|
#export_name("mooncast_native_post")
pub fn post(id : UInt64, data : Bytes) -> Unit {
  guard sessions.get(id) is Some(workspace) else { return }
  let event = @json.parse(@utf8.decode(data)) catch { _ => return }
  let msg = match text_value(event, "event") {
    "connect" => Connect(text_value(event, "client"))
    "back" => Back
    "edit" => Edited(text_value(event, "field"), text_value(event, "value"))
    "reply" =>
      Reply(
        number(event, "id").to_int(),
        number(event, "status").to_int(),
        property(event, "body"),
      )
    _ => return
  }
  workspace.session.send(msg)
}
