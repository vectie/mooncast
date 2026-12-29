///|
struct Reading {
  mode : String
  size : String
  color : String
  shade : String
  position : String
  delay : Int32
}

///|
fn Reading::new() -> Reading {
  {
    mode: "Both",
    size: "22",
    color: "White",
    shade: "Dark",
    position: "Bottom",
    delay: 0,
  }
}

///|
fn reading_style(r : Reading) -> String {
  let color = match r.color {
    "Gold" => "#ffda82"
    "Mint" => "#94f5d6"
    _ => "#fff"
  }
  let shade = match r.shade {
    "None" => "transparent"
    "Solid" => "black"
    _ => "rgba(0,0,0,.76)"
  }
  let size = if ["16", "18", "22", "28", "36"].contains(r.size) {
    r.size
  } else {
    "22"
  }
  let style = "font-size:" +
    size +
    "px;color:" +
    color +
    ";background-color:" +
    shade +
    ";text-shadow:0 1px 3px #000"
  "#standalone-video::cue{" +
  style +
  "} .player-video-frame .player-caption-text{" +
  style +
  "}" +
  (if r.position == "Top" {
    ".player-video-frame .player-caption-output{top:16px;bottom:auto}"
  } else {
    ""
  })
}

///|
fn display_lines(cues : Array[LineCue], r : Reading) -> Unit {
  let lines = cues
    .filter(c => r.mode != "Off" && c.end + r.delay > 0)
    .map(c => {
      let translated = r.mode == "Translation" && !c.translation.is_blank()
      {
        ..c,
        start: (c.start + r.delay).max(0),
        end: c.end + r.delay,
        text: if translated {
          c.translation
        } else {
          c.text
        },
        translation: if r.mode == "Both" {
          c.translation
        } else {
          ""
        },
      }
    })
  show_track(Json(lines).stringify(), r.position == "Top")
}

///|
fn subtitle_pair(media : String, name : String) -> Bool {
  let fields = media.to_lower().split(".").to_array()
  ignore(fields.pop())
  let base = fields.join(".")
  name.to_lower() == base + ".srt" || name.to_lower() == base + ".vtt"
}

///|
fn sidecar_command(
  send : @rabbita.Emit[Msg],
  m : Model,
  key : String,
  draft : Assembly,
) -> @rabbita.Cmd {
  guard draft.cues.is_empty() &&
    m.watch.queue.get(queue_index(m)) is Some(item) &&
    item.sidecar is Some(blob) else {
    return @rabbita.none
  }
  let duration = media_ms(true)
  @rabbita.attempt(r => send(Watch(Sidecar(key, r))), async fn() {
    guard blob.get_size() <= 8388608 else {
      fail("Choose timed text under 8 MiB.")
    }
    parse_lines(blob.text(), duration)
  })
}

///|
fn live_interval(key : String) -> (Int32, Int32)? {
  guard key.split(":").collect() is [_, a, b] else { return None }
  let start = ((@string.parse_double(a) catch { _ => return None }) * 1000).to_int()
  let end = ((@string.parse_double(b) catch { _ => return None }) * 1000).to_int()
  guard end > start && start >= 0 else { return None }
  Some((start, end))
}

///|
fn translated_window(
  cues : Array[LineCue],
  key : String,
  translation : String,
) -> Array[LineCue] {
  // Never recreate a cleared draft or replace a newer overlapping line.
  guard !translation.is_blank() && live_interval(key) is Some((start, end)) else {
    return cues
  }
  let i = cues.search_by(c => c.start == start && c.end == end)
  guard i is Some(index) else { return cues }
  let next = cues.copy()
  next[index] = { ..cues[index], translation, }
  next
}

///|
fn live_window(
  cues : Array[LineCue],
  key : String,
  text : String,
  tr : String,
) -> Array[LineCue] {
  guard live_interval(key) is Some((start, end)) && !text.is_blank() else {
    return cues
  }
  let next = cues.filter(c => c.end <= start || c.start >= end)
  next.push({ id: 0, start, end, text, translation: tr, })
  next.sort_by((x, y) => x.start.compare(y.start))
  next
}

///|
fn merge_live(
  existing : Array[LineCue],
  live : Array[LineCue],
) -> Array[LineCue] {
  let result = existing.copy()
  let mut id = existing.fold(init=0, fn(n, c) { n.max(c.id) })
  for line in live {
    if !existing.any(c => c.start < line.end && c.end > line.start) {
      id += 1
      result.push({ ..line, id, })
    }
  }
  result.sort_by((a, b) => a.start.compare(b.start))
  result
}

///|
fn read_sentence(
  send : @rabbita.Emit[Msg],
  m : Model,
  command : String,
) -> (@rabbita.Cmd, Model) {
  let cues = watch_lines(m)
  let delay = m.watch.reading.delay
  let t = media_ms(false) - delay
  if command == "keep" {
    let merged = merge_live(cues, m.watch.live)
    guard merged.length() > cues.length() else {
      return processing_error(
        m, "All captured lines overlap existing captions.",
      )
    }
    let room = save_room(m.room.commit_edit({ ..m.room.draft, cues: merged, }))
    display_lines(merged, m.watch.reading)
    return (@rabbita.none, { ..m, room, watch: { ..m.watch, live: [], }, })
  }
  if command == "stop" {
    return update_cut(send, StopPreview, m)
  }
  let selected = match command {
    "previous" => cues.iter().take_while(c => c.start < t - 100).last()
    "next" => cues.iter().find_first(c => c.start > t + 20)
    _ => cues.iter().find_first(c => c.end > t)
  }
  if selected is Some(c) {
    if command == "loop" {
      return update_cut(
        send,
        LoopLine({ ..c, start: (c.start + delay).max(0), end: c.end + delay, }),
        m,
      )
    }
    audition("[]")
    return update_watch(send, Jump(c.start + delay), m)
  }
  (@rabbita.none, m)
}

///|
fn reading_controls(send : @rabbita.Emit[Msg], m : Model) -> @rabbita.Html {
  let r = m.watch.reading
  let set = fn(value) { send(Watch(Read(value))) }
  let sentence = fn(command, label) {
    @html.button(on_click=send(Watch(Sentence(command))), label)
  }
  fn choose(
    label : String,
    values : Array[String],
    value : String,
    edit : (String) -> Reading,
  ) -> @rabbita.Html {
    @html.label(class="player-setting", [
      @html.span(label),
      @html.select(
        on_change=send.map(v => Watch(Read(edit(v)))),
        values.map(v => @html.option(value=v, selected=value == v, v)),
      ),
    ])
  }
  @html.div([
    ahead_controls(send, m),
    proof_controls(send,m),
    if !m.watch.live.is_empty() {
      @html.div([
        @html.p(
          "Partial · " +
          m.watch.live.length().to_string() +
          (if m.watch.live.length() == 1 {
            " captured line."
          } else {
            " captured lines."
          }) +
          " Skipped or silent intervals stay blank. Existing lines win overlaps.",
        ),
        sentence("keep", "Keep partial draft"),
      ])
    } else {
      @html.nothing
    },
    @html.div(class="cut-tools", [
      choose("Show", ["Both", "Original", "Translation", "Off"], r.mode, v => {
        ..r,
        mode: v,
      }),
      if m.room.key != "" {
        @html.button(on_click=send(Cut(Expand)), "Edit transcript")
      } else {
        @html.nothing
      },
    ]),
    if m.room.key != "" {
      @html.label(class="player-open-file", [
        @html.span(
          if m.room.draft.cues.is_empty() {
            "Open SRT or VTT"
          } else {
            "Replace captions"
          },
        ),
        @html.input(
          id="cut-import",
          input_type=@html.File,
          accept=".srt,.vtt",
          on_change=send.map(_ => Cut(LoadLines)),
        ),
      ])
    } else {
      @html.nothing
    },
    if !m.room.draft.cues.is_empty() {
      @html.div([
        @html.div(class="cut-tools", [
          sentence("previous", "Previous sentence"),
          sentence("next", "Next sentence"),
          sentence("loop", "Repeat sentence"),
          sentence("stop", "Stop repeat"),
        ]),
        @html.div(class="cut-tools", [
          @html.span("Delay · " + r.delay.to_string() + " ms"),
          @html.button(
            on_click=set({ ..r, delay: r.delay - 100, }),
            "−100 ms",
          ),
          @html.button(on_click=set({ ..r, delay: r.delay + 100, }), "+100 ms"),
          @html.button(on_click=set({ ..r, delay: 0, }), "Reset"),
        ]),
      ])
    } else {
      @html.nothing
    },
    @html.details([
      @html.summary("Appearance"),
      @html.div(class="cut-tools", [
        choose("Size", ["16", "18", "22", "28", "36"], r.size, v => {
          ..r,
          size: v,
        }),
        choose("Color", ["White", "Gold", "Mint"], r.color, v => {
          ..r,
          color: v,
        }),
        choose("Background", ["Dark", "Solid", "None"], r.shade, v => {
          ..r,
          shade: v,
        }),
        choose("Position", ["Bottom", "Top"], r.position, v => {
          ..r,
          position: v,
        }),
      ]),
    ]),
    if m.room.key != "" {
      speech_panel(send.map(a => Cut(a)), m.room, m.player_captions.target)
    } else {
      @html.nothing
    },
  ])
}
