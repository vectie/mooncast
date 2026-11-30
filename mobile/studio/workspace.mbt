///|
priv enum Msg {
  ShowWorkspace(Bool)
}

///|
fn view(connected : Bool) -> @loppia.View[Msg] {
  let background = 0xFF080A0EU
  if connected {
    @loppia.View::hosted(background~)
  } else {
    @loppia.View::canvas([], background~)
  }
}

///|
let sessions : Map[UInt64, @native.AppSession[Msg]] = Map([])

///|
#export_name("loppia_app_open")
pub fn open(target : @native.FrameTarget) -> UInt64 {
  let program = @loppia.Program::new(
    init=fn() { (false, @loppia.Cmd::none()) },
    update=fn(_, msg) {
      let ShowWorkspace(connected) = msg
      (connected, @loppia.Cmd::none())
    },
    view~,
  )
  let session = @native.mount(program, target)
  sessions[session.id()] = session
  session.id()
}

///|
#export_name("mooncast_workspace_visible")
pub fn set_visible(id : UInt64, visible : Bool) -> Unit {
  if sessions.get(id) is Some(session) {
    session.send(ShowWorkspace(visible))
  }
}

///|
#export_name("mooncast_workspace_close")
pub fn close(id : UInt64) -> Unit {
  sessions.remove(id)
}
