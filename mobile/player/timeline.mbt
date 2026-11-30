///|
priv struct Timeline {
  peaks : Bytes
  progress : Double
}

///|
priv enum Msg {
  Peaks(Bytes)
  Progress(Double)
}

///|
fn Timeline::update(self : Timeline, message : Msg) -> Timeline {
  match message {
    Peaks(peaks) => { ..self, peaks, }
    Progress(progress) => { ..self, progress: progress.max(0.0).min(1.0) }
  }
}

///|
fn draw(model : Timeline) -> @loppia.View[Msg] {
  let width = 360.0
  let height = 64.0
  let playhead = model.progress * (width - 2.0)
  let accent = 0xFF73E7C5U
  let quiet = 0xFF435677U
  let middle = height / 2.0
  let commands : Array[@loppia.Draw] = [
    Fill({ x: 0.0, y: middle, width, height: 1.0 }, 0xFF27314CU),
    Fill({ x: 0.0, y: middle, width: playhead, height: 1.0 }, accent),
  ]
  if model.peaks.length() > 0 {
    let step = width / model.peaks.length().to_double()
    for index, peak in model.peaks {
      let x = index.to_double() * step
      let amplitude = 2.0 + 54.0 * peak.to_int().to_double() / 255.0
      commands.push(
        Fill(
          { x, y: middle - amplitude / 2.0, width: step * 0.65, height: amplitude },
          if x <= playhead { accent } else { quiet },
        ),
      )
    }
  }
  commands.push(Fill({ x: playhead, y: 3.0, width: 2.0, height: 58.0 }, accent))
  @loppia.View::canvas(commands, background=0xFF101626U)
}

///|
let timelines : Map[UInt64, @native.AppSession[Msg]] = Map([])

///|
#export_name("loppia_app_open")
pub fn open(target : @native.FrameTarget) -> UInt64 {
  let player = @loppia.Program::new(
    init=fn() { ({ peaks: b"", progress: 0.0 }, @loppia.Cmd::none()) },
    update=fn(model, msg) { (model.update(msg), @loppia.Cmd::none()) },
    view=draw,
  )
  let timeline = @native.mount(player, target)
  let id = timeline.id()
  timelines[id] = timeline
  id
}

///|
#export_name("mooncast_timeline_close")
pub fn close(id : UInt64) -> Unit {
  timelines.remove(id)
}

///|
#export_name("mooncast_timeline_peaks")
pub fn peaks(id : UInt64, values : Bytes) -> Unit {
  if timelines.get(id) is Some(timeline) {
    timeline.send(Peaks(values))
  }
}

///|
#export_name("mooncast_timeline_seek")
pub fn seek(id : UInt64, progress : Double) -> Unit {
  if timelines.get(id) is Some(timeline) {
    timeline.send(Progress(progress))
  }
}
