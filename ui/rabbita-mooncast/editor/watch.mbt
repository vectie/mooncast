///|
struct Watch {
  workflow : Workflow
  ask : Inquiry
  research : Research
  library : FilmShelf
  monitor : Monitor
  proof : Proof
  ahead : Ahead
  panel : String
  back : Int32?
  info : Json
  proxy : String
  audio : String
  pending : (Int32, Bool)?
  failed : Bool
  queue : Array[QueueItem]
  preparing : Bool
  nav : TimeMap
  reading : Reading
  live : Array[LineCue]
  shelf : Shelf
  reel : Reel
  director : Director
}

///|
fn Watch::new() -> Watch {
  {
    workflow: Workflow::new(),
    ask: Inquiry::new(),
    research: Research::new(),
    library: FilmShelf::new(),
    monitor: Monitor::new(),
    proof: Proof::new(),
    ahead: Ahead::new(),
    panel: "",
    back: None,
    info: Json::null(),
    proxy: "",
    audio: "",
    pending: None,
    failed: false,
    queue: [],
    preparing: false,
    nav: TimeMap::new(),
    reading: Reading::new(),
    live: [],
    shelf: Shelf::load(),
    reel: Reel::load(),
    director: Director::load(),
  }
}

///|
fn Watch::source_changed(self : Watch) -> Watch {
  {
    ..self,
    proof: Proof::new(),
    ahead: Ahead::new(),
    panel: "",
    back: None,
    info: Json::null(),
    proxy: "",
    audio: "",
    pending: None,
    failed: false,
    nav: TimeMap::new(),
    live: [],
    reading: { ..self.reading, delay: 0, },
    shelf: { ..self.shelf, saved: "", },
    reel: { ..self.reel, compare: false, },
  }
}

///|
enum WatchAction {
  Automate(FlowAction)
  Ask(AskAction)
  Researching(ResearchAction)
  Browse(BrowseAction)
  Tune(TuneAction)
  CheckLine(ProofAction)
  Listen(AheadAction)
  Panel(String)
  Shortcut(String, Bool)
  Jump(Int32)
  Direct
  MediaEvent(String)
  Queue(QueueAction)
  DropPin(Int32)
  Collect(CollectAction)
  Sequence(ReelAction)
  Directing(DirectAction)
  Read(Reading)
  LiveEngine(String)
  Sentence(String)
  Sidecar(String, Result[Array[LineCue], Error])
}

///|
fn watch_el(id : String) -> @bridge.V {
  @bridge.method_if(@bridge.global("document"), "getElementById", [
    @bridge.value(id),
  ])
}

///|
fn video_el() -> @bridge.V {
  watch_el("standalone-video")
}

///|
fn watch_url(m : Model) -> String {
  if m.watch.proxy != "" {
    return m.watch.proxy
  }
  if m.player_file_url != "" {
    m.player_file_url
  } else {
    standalone_player_render_url(m)
  }
}

///|
fn watch_seek(ms : Int32) -> Unit {
  let v = video_el()
  if @bridge.truth(v) {
    @bridge.put(
      v,
      "currentTime",
      @bridge.value(ms.max(0).min(media_ms(true)).to_double() / 1000.0),
    )
    |> ignore
  }
}

///|
fn watch_stop_reverse(v : @bridge.V) -> Unit {
  @bridge.call(@bridge.global("window"), "clearInterval", [
    @bridge.get(v, "_reverse"),
  ])
  |> ignore
}

///|
fn watch_reverse(v : @bridge.V) -> Unit {
  @bridge.call(v, "pause", []) |> ignore
  let step = @bridge.value(fn() {
    if !@bridge.equal(v, video_el()) ||
      !@bridge.truth(@bridge.get(v, "paused")) ||
      media_ms(false) <= 0 {
      watch_stop_reverse(v)
    } else {
      watch_seek(media_ms(false) - 100)
    }
  })
  @bridge.put(
    v,
    "_reverse",
    @bridge.call(@bridge.global("window"), "setInterval", [
      step,
      @bridge.value(100),
    ]),
  )
  |> ignore
}

///|
fn watch_window(v : @bridge.V, pip : Bool) -> Unit {
  let doc = @bridge.global("document")
  let frame = watch_el("watch-frame")
  let theater = fn() {
    @bridge.call(frame, "setAttribute", [
      @bridge.value("data-theater"),
      @bridge.value("true"),
    ])
    |> ignore
  }
  if pip {
    if @bridge.truth(@bridge.get(doc, "pictureInPictureElement")) {
      @bridge.method_if(doc, "exitPictureInPicture", []) |> ignore
    } else if @bridge.truth(@bridge.get(v, "requestPictureInPicture")) {
      let request = @bridge.call(v, "requestPictureInPicture", [])
      @bridge.method_if(request, "catch", [
        @bridge.value(fn(_reason : @bridge.V) {
          @bridge.put(
            watch_el("watch-window-message"),
            "textContent",
            @bridge.value("Picture in picture is unavailable in this window."),
          )
          |> ignore
        }),
      ])
      |> ignore
    } else {
      let mode = if @bridge.text(@bridge.get(v, "webkitPresentationMode")) ==
        "picture-in-picture" {
        "inline"
      } else {
        "picture-in-picture"
      }
      @bridge.method_if(v, "webkitSetPresentationMode", [@bridge.value(mode)])
      |> ignore
    }
  } else if @bridge.truth(@bridge.get(@bridge.get(frame, "dataset"), "theater")) {
    @bridge.call(frame, "removeAttribute", [@bridge.value("data-theater")])
    |> ignore
  } else if @bridge.truth(@bridge.get(doc, "fullscreenElement")) {
    @bridge.call(doc, "exitFullscreen", []) |> ignore
  } else if @bridge.truth(@bridge.get(doc, "webkitFullscreenElement")) {
    @bridge.call(doc, "webkitExitFullscreen", []) |> ignore
  } else if @bridge.truth(@bridge.get(frame, "requestFullscreen")) {
    let request = @bridge.call(frame, "requestFullscreen", [])
    @bridge.method_if(request, "catch", [
      @bridge.value(fn(_reason : @bridge.V) { theater() }),
    ])
    |> ignore
  } else if @bridge.truth(@bridge.get(frame, "webkitRequestFullscreen")) {
    @bridge.call(frame, "webkitRequestFullscreen", []) |> ignore
  } else {
    theater()
  }
}

///|
priv suberror WatchSubscription {
  WatchEvents(@rabbita.Emit[Msg])
}

///|
fn watch_events(dispatch : @rabbita.Emit[Msg]) -> @sub.Sub {
  @sub.custom_sub("player", Local, WatchEvents(dispatch), fn(_, scheduler) {
    let mut send = dispatch
    let doc = @bridge.global("document")
    let keydown = @bridge.value(fn(e : @bridge.V) {
      let target = @bridge.get(e, "target")
      let key = lower(@bridge.text(@bridge.get(e, "key")))
      let shift = @bridge.truth(@bridge.get(e, "shiftKey"))
      if key == "escape" &&
        @bridge.truth(
          @bridge.get(
            @bridge.get(watch_el("watch-frame"), "dataset"),
            "theater",
          ),
        ) {
        watch_window(video_el(), false)
        return
      }
      if !@bridge.truth(video_el()) ||
        @bridge.truth(watch_el("reel-a")) ||
        ["ctrlKey", "metaKey", "altKey", "isComposing"].any(k => {
          @bridge.truth(@bridge.get(e, k))
        }) ||
        @bridge.truth(
          @bridge.method_if(target, "closest", [
            @bridge.value("input,textarea,select,[contenteditable]"),
          ]),
        ) ||
        (
          key == " " &&
          @bridge.truth(
            @bridge.method_if(target, "closest", [
              @bridge.value("button,summary,a"),
            ]),
          )
        ) ||
        !watch_shortcut(key, shift) {
        return
      }
      @bridge.call(e, "preventDefault", []) |> ignore
      @bridge.call(e, "stopPropagation", []) |> ignore
      if !@bridge.truth(@bridge.get(e, "repeat")) ||
        ["arrowleft", "arrowright", ",", "."].contains(key) {
        scheduler.add(send(Watch(Shortcut(key, shift))))
      }
    })
    let args : FixedArray[@bridge.V] = [
      @bridge.value("keydown"),
      keydown,
      @bridge.value(true),
    ]
    let listener = @bridge.value(fn(e : @bridge.V) {
      if @bridge.equal(@bridge.get(e, "target"), watch_el("reel-a")) {
        link_review(@bridge.text(@bridge.get(e, "type")))
        return
      }
      if @bridge.equal(@bridge.get(e, "target"), video_el()) {
        let kind = @bridge.text(@bridge.get(e, "type"))
        if kind == "timeupdate" {
          watch_tick()
        } else if ["loadedmetadata", "error", "ended"].contains(kind) {
          scheduler.add(send(Watch(MediaEvent(kind))))
        }
      }
    })
    let events = [
      "loadedmetadata", "error", "ended", "timeupdate", "play", "pause", "seeking",
      "ratechange",
    ]
    for name in events {
      @bridge.call(doc, "addEventListener", [
        @bridge.value(name),
        listener,
        @bridge.value(true),
      ])
      |> ignore
    }
    @bridge.call(doc, "addEventListener", args) |> ignore
    Some({
      unload: _ => {
        for name in events {
          @bridge.call(doc, "removeEventListener", [
            @bridge.value(name),
            listener,
            @bridge.value(true),
          ])
          |> ignore
        }
        @bridge.call(doc, "removeEventListener", args) |> ignore
      },
      update_tagger: payload => {
        if payload is WatchSubscription::WatchEvents(next) {
          send = next
        }
      },
    })
  })
}

///|
fn watch_shortcut(key : String, shift : Bool) -> Bool {
  [
    " ", "arrowleft", "arrowright", "b", "j", "k", "l", "[", "]", "i", "o", "f",
    ",", ".", "s", "a", "m",
  ].contains(key) ||
  (shift && key == "backspace")
}

///|
let watch_rates : Array[String] = ["0.5", "0.75", "1", "1.25", "1.5", "2", "4"]

///|
fn watch_set(m : Model, w : Watch) -> (@rabbita.Cmd, Model) {
  (@rabbita.none, { ..m, watch: w, })
}

///|
fn update_watch(
  send : @rabbita.Emit[Msg],
  a : WatchAction,
  m : Model,
) -> (@rabbita.Cmd, Model) {
  let w = m.watch
  let v = video_el()
  match a {
    Listen(event) => return listen_update(send, m, event)
    Automate(event) => return flow_update(send, m, event)
    Ask(event) => return ask_update(send, m, event)
    Researching(event) => return research_update(send, m, event)
    Browse(event) => return browse_update(send, m, event)
    Tune(event) => return tune_update(send, m, event)
    CheckLine(event) => return proof_update(send, m, event)
    Direct => return apply_proxy(m, "", "")
    Queue(event) => return queue_update(send, m, event)
    DropPin(t) => return save_pin(m, t, false)
    Collect(event) => return collect_update(send, m, event)
    Sequence(event) => return reel_update(send, m, event)
    Directing(event) => return direct_update(send, m, event)
    Read(reading) => {
      display_lines(watch_lines(m), reading)
      return watch_set(m, { ..w, reading, })
    }
    LiveEngine(engine) => {
      let captions = { ..m.player_captions.invalidate(), engine, }
      let next = {
        ..m,
        player_captions: captions,
        room: { ..m.room, engine, },
      }
      if w.ahead.active {
        return start_ahead(send, next)
      }
      return watch_set(next, w)
    }
    Sentence(command) => return read_sentence(send, m, command)
    Sidecar(key, result) =>
      if m.room.key == key && m.room.draft.cues.is_empty() {
        let (cmd, next) = update_cut(send, LinesLoaded(key, result), m)
        return (
          cmd,
          { ..next, room: { ..next.room, expanded: m.room.expanded, }, },
        )
      }
    MediaEvent("ended") if queue_index(m) >= 0 &&
      w.nav.end is None &&
      m.room.job.action == "" &&
      !@bridge.truth(@bridge.get(v, "_cut")) =>
      return queue_update(
        send,
        m,
        SelectItem(queue_index(m) + 1, Some(0), true),
      )
    MediaEvent("error") => return watch_set(m, { ..w, failed: true, })
    MediaEvent("loadedmetadata") => {
      if m.room.key != "" {
        bind_position(watch_url(m), m.room.key, playback_rate(m))
        if !m.room.draft.cues.is_empty() {
          display_lines(m.room.draft.cues, w.reading)
        }
      }
      if w.pending is Some((t, play)) {
        if t >= 0 {
          @bridge.put(v, "_explicitStart", @bridge.value(true)) |> ignore
          watch_seek(t)
        }
        if play {
          @bridge.call(v, "play", []) |> ignore
        }
      }
      let queue = w.queue.copy()
      let index = queue_index(m)
      if index >= 0 && queue[index].duration <= 0 && media_ms(true) > 0 {
        queue[index] = { ..queue[index], duration: media_ms(true), }
      }
      return watch_set(m, { ..w, queue, pending: None, failed: false, })
    }
    MediaEvent(_) => ()
    Panel(p) => {
      let next = if w.panel == p && !m.room.expanded { "" } else { p }
      if next == "Library" {
        return browse_update(
          send,
          {
            ..m,
            room: { ..m.room, expanded: false, },
            watch: { ..w, panel: next, },
          },
          Fetch("list"),
        )
      }
      return watch_set({ ..m, room: { ..m.room, expanded: false, }, }, {
        ..w,
        panel: next,
      })
    }
    Jump(t) => {
      let back = Some(media_ms(false))
      watch_stop_reverse(v)
      watch_seek(t)
      return watch_set(m, { ..w, back, })
    }
    Shortcut(key, shift) => {
      guard @bridge.truth(v) else { return (@rabbita.none, m) }
      watch_stop_reverse(v)
      match key {
        "f" | "pip" => watch_window(v, key == "pip")
        "j" => watch_reverse(v)
        "m" => return save_pin(m, media_ms(false), true)
        "b" => return collect_update(send, m, Capture("last"))
        "s" => {
          let data = watch_frame(0)
          if data == "" {
            return processing_error(
              m, "No picture available. Wait for a video frame.",
            )
          }
          save_frame(m.player_file_name, data)
          return watch_set(m, {
            ..w,
            nav: { ..w.nav, still: Some((data, media_ms(false))), },
          })
        }
        "a" => return set_repeat(m)
        "," | "." => {
          standalone_player_pause()
          return update_watch(
            send,
            Jump(frame_target(m.watch.info, media_ms(false), key == ".")),
            m,
          )
        }
        "k" => standalone_player_pause()
        " " | "l" =>
          if key == "l" || @bridge.truth(@bridge.get(v, "paused")) {
            @bridge.call(v, "play", []) |> ignore
          } else {
            standalone_player_pause()
          }
        "i" | "o" if m.room.key != "" =>
          return update_cut(send, if key == "i" { Mark } else { Take }, m)
        "[" | "]" => {
          let index = watch_rates.search(m.playback_speed).unwrap_or(2)
          let next = if key == "[" {
            (index - 1).max(0)
          } else {
            (index + 1).min(watch_rates.length() - 1)
          }
          return update(send, SetPlaybackSpeed(watch_rates[next]), m)
        }
        "backspace" if w.back is Some(t) =>
          return update_watch(send, Jump(t), m)
        "arrowleft" | "arrowright" => {
          let step = if shift { 1000 } else { 5000 }
          return update_watch(
            send,
            Jump(
              media_ms(false) + (if key == "arrowleft" { -step } else { step }),
            ),
            m,
          )
        }
        _ => ()
      }
    }
  }
  (@rabbita.none, m)
}
