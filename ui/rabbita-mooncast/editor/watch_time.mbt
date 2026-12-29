///|
struct TimeMap {
  pins : Array[Int32]
  wave : String
  still : (String, Int32)?
  start : Int32?
  end : Int32?
}

///|
fn TimeMap::new() -> TimeMap {
  { pins: [], wave: "", start: None, end: None, still: None, }
}

///|
fn load_pins(key : String) -> TimeMap {
  let pins : Array[Int32] = @json.from_json(
    @json.parse(room_read("pins:" + key)),
  ) catch {
    _ => []
  }
  { ..TimeMap::new(), pins, }
}

///|
fn save_pin(m : Model, t : Int32, add : Bool) -> (@rabbita.Cmd, Model) {
  guard m.room.key != "" else { return (@rabbita.none, m) }
  let pins = m.watch.nav.pins.filter(p => p != t)
  if add {
    pins.push(t)
    pins.sort()
  }
  if !room_store("pins:" + m.room.key, Json(pins).stringify()) {
    return processing_error(m, "No local space to save bookmarks.")
  }
  watch_set(m, { ..m.watch, nav: { ..m.watch.nav, pins, }, })
}

///|
fn set_repeat(m : Model) -> (@rabbita.Cmd, Model) {
  let nav = m.watch.nav
  let t = media_ms(false)
  let next = match (nav.start, nav.end) {
    (Some(a), None) if t > a + 99 => {
      watch_seek(a)
      @bridge.call(video_el(), "play", []) |> ignore
      { ..nav, end: Some(t), }
    }
    (_, Some(_)) => { ..nav, start: None, end: None, }
    _ => { ..nav, start: Some(t), }
  }
  watch_set(m, { ..m.watch, nav: next, })
}

///|
fn watch_frame(width : Int32) -> String {
  let video = video_el()
  let w = @bridge.number(@bridge.get(video, "videoWidth")).to_int()
  let h = @bridge.number(@bridge.get(video, "videoHeight")).to_int()
  if w <= 0 || h <= 0 {
    return ""
  }
  let canvas = @bridge.call(@bridge.global("document"), "createElement", [
    @bridge.value("canvas"),
  ])
  let x = if width > 0 { width.min(w) } else { w }
  let y = h * x / w
  @bridge.put(canvas, "width", @bridge.value(x)) |> ignore
  @bridge.put(canvas, "height", @bridge.value(y)) |> ignore
  let ctx = @bridge.call(canvas, "getContext", [@bridge.value("2d")])
  @bridge.call(ctx, "drawImage", [
    video,
    @bridge.value(0),
    @bridge.value(0),
    @bridge.value(x),
    @bridge.value(y),
  ])
  |> ignore
  @bridge.text(
    @bridge.call(canvas, "toDataURL", [
      @bridge.value(if width > 0 { "image/jpeg" } else { "image/png" }),
      @bridge.value(0.7),
    ]),
  )
}

///|
fn save_frame(name : String, data : String) -> Unit {
  if data == "" {
    return
  }
  let a = @bridge.call(@bridge.global("document"), "createElement", [
    @bridge.value("a"),
  ])
  @bridge.put(a, "href", @bridge.value(data)) |> ignore
  @bridge.put(
    a,
    "download",
    @bridge.value(name + "-" + media_ms(false).to_string() + ".png"),
  )
  |> ignore
  @bridge.call(a, "click", []) |> ignore
}

///|
fn source_fps(info : Json) -> Double? {
  guard info is { "streams": Array(streams), .. } else { return None }
  for s in streams {
    if s is { "codec_type": "video", "avg_frame_rate": String(rate), .. } &&
      rate.split("/").collect() is [n, d] {
      let a = @string.parse_double(n) catch { _ => 0.0 }
      let b = @string.parse_double(d) catch { _ => 0.0 }
      if a > 0 && b > 0 {
        return Some(a / b)
      }
    }
  }
  None
}

///|
fn frame_target(info : Json, t : Int32, next : Bool) -> Int32 {
  let fps = source_fps(info).unwrap_or(30.0)
  let n = (t.to_double() * fps / 1000 + 0.001).to_int()
  let frame = if next { n + 1 } else { (n - 1).max(0) }
  (frame.to_double() * 1000 / fps + 0.999).to_int()
}

///|
fn time_style(el : @bridge.V, prop : String, value : String) -> Unit {
  @bridge.put(@bridge.get(el, "style"), prop, @bridge.value(value)) |> ignore
}

///|
fn watch_tick() -> Unit {
  let t = media_ms(false)
  let tape = watch_el("watch-tape")
  if @bridge.truth(tape) &&
    !@bridge.truth(@bridge.call(tape, "matches", [@bridge.value(":active")])) {
    let start = @bridge.number(
      @bridge.get(@bridge.get(tape, "dataset"), "offset"),
    )
    @bridge.put(tape, "value", @bridge.value(start + t.to_double())) |> ignore
  }
  let bar = watch_el("watch-position")
  if @bridge.truth(bar) {
    let data = @bridge.get(bar, "dataset")
    let end = @bridge.number(@bridge.get(data, "end")).to_int()
    if end > 0 && t >= end {
      watch_seek(@bridge.number(@bridge.get(data, "start")).to_int())
    }
    time_style(
      bar,
      "width",
      (t.to_double() * 100 / media_ms(true).max(1).to_double()).to_string() +
      "%",
    )
  }
}

///|
fn watch_hover(x : Double, preview : Bool) -> Int32 {
  let map = watch_el("watch-map")
  let rect = @bridge.call(map, "getBoundingClientRect", [])
  let width = @bridge.number(@bridge.get(rect, "width")).max(1)
  let left = (x - @bridge.number(@bridge.get(rect, "left"))).max(0).min(width)
  let ms = (media_ms(true).to_double() * left / width).to_int()
  if preview {
    let popup = watch_el("watch-thumbnail")
    time_style(
      popup,
      "left",
      (left - 80).max(0).min(width - 160).to_string() + "px",
    )
    let v = watch_el("watch-peek")
    if !@bridge.equal(@bridge.get(v, "src"), @bridge.get(video_el(), "src")) {
      @bridge.put(v, "src", @bridge.get(video_el(), "src")) |> ignore
    }
    @bridge.put(v, "currentTime", @bridge.value(ms.to_double() / 1000))
    |> ignore
    @bridge.put(
      watch_el("watch-hover-time"),
      "textContent",
      @bridge.value(film_time(ms)),
    )
    |> ignore
  }
  ms
}

///|
fn watch_time(send : @rabbita.Emit[Msg], m : Model) -> @rabbita.Html {
  let nav = m.watch.nav
  let length = media_ms(true).max(1)
  @html.div(
    id="watch-map",
    attrs=@html.Attrs::build()
      .aria_label("Preview and seek")
      .on_mousemove(e => {
        ignore(watch_hover(e.get_client_x(), true))
        @rabbita.none
      })
      .on_click(e => send(Watch(Jump(watch_hover(e.get_client_x(), false))))),
    [
      if nav.wave != "" {
        @html.img(src="data:image/png;base64," + nav.wave, alt="Audio waveform")
      } else {
        @html.nothing
      },
      @html.div(
        id="watch-position",
        attrs=@html.Attrs::build()
          .attribute("data-start", nav.start.unwrap_or(0).to_string())
          .attribute("data-end", nav.end.unwrap_or(0).to_string())
          .style(
            "width",
            (media_ms(false).to_double() * 100 / length.to_double()).to_string() +
            "%",
          ),
        "",
      ),
      @html.div(id="watch-thumbnail", [
        @html.video(
          id="watch-peek",
          muted=true,
          preload="none",
          attrs=@html.Attrs::build().aria_hidden("true"),
          "",
        ),
        @html.span(id="watch-hover-time", ""),
      ]),
      @html.div(
        nav.pins.map(t => {
          @html.span(
            class="watch-pin",
            attrs=@html.Attrs::build().style(
              "left",
              (100.0 * t.to_double() / length.to_double()).to_string() + "%",
            ),
            "",
          )
        }),
      ),
    ],
  )
}

///|
fn watch_navigate(send : @rabbita.Emit[Msg], m : Model) -> @rabbita.Html {
  let w = m.watch
  let key = fn(k, label) {
    @html.button(on_click=send(Watch(Shortcut(k, false))), label)
  }
  @html.div([
    @html.div(class="cut-tools", [
      key(",", "Previous frame"),
      key(".", "Next frame"),
      key("s", "Save PNG"),
      key(
        "a",
        match (w.nav.start, w.nav.end) {
          (Some(a), Some(b)) =>
            "Stop loop " + film_time(a) + " – " + film_time(b)
          (Some(a), _) => "Loop from " + film_time(a)
          _ => "Set loop start"
        },
      ),
      key("m", "Bookmark"),
    ]),
    if w.nav.still is Some((src, t)) {
      @html.div(class="cut-tools", [
        @html.img(src~, width=112, alt="Captured frame"),
        @html.node(
          "a",
          @html.Attrs::build()
          .href(src)
          .download(m.player_file_name + "-" + t.to_string() + ".png"),
          "Download PNG · " + film_time(t),
        ),
      ])
    } else {
      @html.nothing
    },
    if m.room.key != "" {
      @html.div(class="cut-tools", [
        if source_fps(w.info) is Some(fps) {
          @html.small(fps.to_string() + " fps · average")
        } else {
          @html.small("Estimated 30 fps")
        },
        if w.info is Null {
          track_task(send, m, "tracks", "Read frame rate & chapters")
        } else {
          @html.nothing
        },
        if w.nav.wave == "" {
          track_task(send, m, "wave", "Show waveform")
        } else {
          @html.nothing
        },
        @html.span(m.room.job.progress),
      ])
    } else {
      @html.nothing
    },
    if w.info is { "chapters": Array(chapters), .. } {
      @html.div(
        chapters.mapi((i, c) => {
          guard c is { "start_time": String(start), .. } else {
            return @html.nothing
          }
          let ms = ((@string.parse_double(start) catch { _ => 0.0 }) * 1000).to_int()
          let title = match c {
            { "tags": { "title": String(t), .. }, .. } => t
            _ => "Chapter " + (i + 1).to_string()
          }
          @html.button(
            on_click=send(Watch(Jump(ms))),
            film_time(ms) + " · " + title,
          )
        }),
      )
    } else {
      @html.nothing
    },
    @html.div(
      class="cut-rows",
      w.nav.pins.map(t => {
        @html.div(class="cut-tools", [
          @html.button(on_click=send(Watch(Jump(t))), film_time(t)),
          @html.button(on_click=send(Watch(DropPin(t))), "Remove bookmark"),
        ])
      }),
    ),
  ])
}
