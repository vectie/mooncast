///|
#derive(ToJson, FromJson)
struct ReelOutput {
  url : String
  mode : String
  parts : Array[Moment]
}

///|
struct Reel {
  parts : Array[Moment]
  versions : Array[ReelOutput]
  left : Int32
  right : Int32
  compare : Bool
}

///|
fn Reel::load() -> Reel {
  let parts : Array[Moment] = @json.from_json(
    @json.parse(room_read("sequence")),
  ) catch {
    _ => []
  }
  let versions : Array[ReelOutput] = @json.from_json(
    @json.parse(room_read("outputs")),
  ) catch {
    _ => []
  }
  { parts, versions, left: 0, right: 1, compare: false, }
}

///|
enum ReelAction {
  Insert(Moment)
  Move(Int32, Int32)
  Delete(Int32)
  Trim(Int32, Bool, Int32)
  Compare
  SelectSide(Bool, String)
  Restore(Int32)
  Recipe
}

///|
fn reel_duration(parts : Array[Moment]) -> Int32 {
  parts.fold(init=0, fn(t, p) { t + p.end - p.start })
}

///|
fn reel_lines(parts : Array[Moment]) -> Array[LineCue] {
  let cues = []
  let mut offset = 0
  for p in parts {
    for c in p.lines {
      let start = c.start.max(p.start)
      let end = c.end.min(p.end)
      if end > start {
        cues.push({
          ..c,
          id: cues.length() + 1,
          start: offset + start - p.start,
          end: offset + end - p.start,
        })
      }
    }
    offset += p.end - p.start
  }
  cues
}

///|
fn reel_body(
  parts : Array[Moment],
  mode : String,
  items : Array[FilmItem],
) -> Json {
  let sources = parts.map(p => {
    if p.key.has_prefix("url:") {
      p.key[4:].to_owned()
    } else {
      p.key[5:].to_owned()
    }
  })
  let spans : Array[Json] = parts.mapi((i, p) => {
    "source": sources[i],
    "focus": if items
      .iter()
      .find_first(x => film_url_prefix + x.film.id == sources[i])
      is Some(item) &&
      item.index.shots
      .iter()
      .find_first(s => s.start <= p.start && s.end > p.start)
      is Some(shot) {
      shot.focus
    } else {
      50
    },
    "start": p.start,
    "end": p.end,
  })
  {
    "source": sources[0],
    "parts": Json(spans),
    "mode": if mode == "vertical" {
      "precise"
    } else {
      mode
    },
    "shape": if mode == "vertical" {
      "subject"
    } else {
      "wide"
    },
    "srt": subtitles(reel_lines(parts), false),
  }
}

///|
fn reel_result(m : Model, job : CutJob, url : String) -> (@rabbita.Cmd, Model) {
  let r = m.watch.reel
  let versions : Array[ReelOutput] = [
    { url, mode: job.action, parts: job.reel, },
    ..r.versions.filter(v => v.url != url),
  ]
  let saved = room_store("outputs", Json(versions).stringify())
  let next = { ..r, versions, left: 0, right: 1, compare: false, }
  watch_set(
    {
      ..m,
      room: {
        ..m.room,
        job: CutJob::idle(job.token),
        error: if saved {
          ""
        } else {
          "Versions are in memory only. Download before closing."
        },
      },
    },
    { ..m.watch, reel: next, },
  )
}

///|
fn save_sequence(m : Model, parts : Array[Moment]) -> (@rabbita.Cmd, Model) {
  let compact = parts.map(p => { ..p, still: "", })
  let saved = room_store("sequence", Json(compact).stringify())
  watch_set(
    {
      ..m,
      room: {
        ..m.room,
        expanded: false,
        error: if saved {
          ""
        } else {
          "Sequence is in memory only. Export before closing."
        },
      },
    },
    {
      ..m.watch,
      panel: "Reel",
      reel: { ..m.watch.reel, parts: compact, compare: false, },
    },
  )
}

///|
fn reel_update(
  _send : @rabbita.Emit[Msg],
  m : Model,
  a : ReelAction,
) -> (@rabbita.Cmd, Model) {
  let r = m.watch.reel
  let parts = r.parts.copy()
  match a {
    Insert(p) => parts.push(p)
    Delete(i) if parts.get(i) is Some(_) => ignore(parts.remove(i))
    Move(i, j) if parts.get(i) is Some(p) && parts.get(j) is Some(_) => {
      ignore(parts.remove(i))
      parts.insert(j, p)
    }
    Trim(i, first, delta) if parts.get(i) is Some(p) =>
      parts[i] = if first {
        { ..p, start: (p.start + delta).max(0).min(p.end - 100), }
      } else {
        { ..p, end: (p.end + delta).min(p.duration).max(p.start + 100), }
      }
    SelectSide(first, value) => {
      let index = @string.parse_int(value) catch { _ => 0 }
      let next = if first {
        { ..r, left: index, }
      } else {
        { ..r, right: index, }
      }
      return watch_set(m, { ..m.watch, reel: { ..next, compare: false, }, })
    }
    Compare => {
      standalone_player_pause()
      return watch_set(m, { ..m.watch, reel: { ..r, compare: !r.compare, }, })
    }
    Restore(i) if r.versions.get(i) is Some(v) =>
      return save_sequence(m, v.parts)
    Recipe => {
      let plan : Json = {
        "contract": "mooncast.player-sequence.v1",
        "parts": Json(parts),
        "duration_ms": reel_duration(parts),
      }
      save_text("mooncast-sequence.json", plan.stringify())
      return (@rabbita.none, m)
    }
    _ => return (@rabbita.none, m)
  }
  save_sequence(m, parts)
}

///|
fn link_review(kind : String) -> Unit {
  let a = watch_el("reel-a")
  let b = watch_el("reel-b")
  if !@bridge.truth(a) || !@bridge.truth(b) {
    return
  }
  let t = @bridge.number(@bridge.get(a, "currentTime"))
  if kind == "seeking" ||
    (t - @bridge.number(@bridge.get(b, "currentTime"))).abs() > 0.1 {
    @bridge.put(b, "currentTime", @bridge.value(t)) |> ignore
  }
  if kind == "play" || kind == "ratechange" {
    @bridge.put(b, "playbackRate", @bridge.get(a, "playbackRate")) |> ignore
  }
  if kind == "play" {
    @bridge.put(b, "muted", @bridge.value(true)) |> ignore
    @bridge.call(b, "play", []) |> ignore
  } else if kind == "pause" || kind == "ended" {
    @bridge.call(b, "pause", []) |> ignore
  }
}

///|
fn reel_compare(m : Model) -> @rabbita.Html {
  let r = m.watch.reel
  guard r.compare &&
    m.watch.panel == "Reel" &&
    !m.room.expanded &&
    r.versions.get(r.left) is Some(a) &&
    r.versions.get(r.right) is Some(b) else {
    return @html.nothing
  }
  @html.div(class="reel-pair", [
    @html.video(
      id="reel-a",
      controls=true,
      src=a.url,
      attrs=@html.Attrs::build().aria_label("Version A"),
      "",
    ),
    @html.video(
      id="reel-b",
      muted=true,
      src=b.url,
      attrs=@html.Attrs::build().aria_label("Version B"),
      "",
    ),
  ])
}

///|
fn watch_reel(dispatch : @rabbita.Emit[Msg], m : Model) -> @rabbita.Html {
  let send = dispatch.map(a => Watch(Sequence(a)))
  let r = m.watch.reel
  let parts = r.parts
  let n = r.versions.length()
  fn select(first : Bool, index : Int32) -> @rabbita.Html {
    @html.label(class="player-setting", [
      @html.span(if first { "A" } else { "B" }),
      @html.select(
        on_change=send.map(v => SelectSide(first, v)),
        r.versions.mapi((i, v) => {
          @html.option(
            value=i.to_string(),
            selected=index == i,
            "v" +
            (n - i).to_string() +
            " · " +
            v.mode +
            " · " +
            film_time(reel_duration(v.parts)),
          )
        }),
      ),
    ])
  }
  @html.div([
    director_view(dispatch, m),
    if n > 0 && r.versions.get(r.left) is Some(v) {
      @html.div([
        @html.div(class="cut-tools", [
          select(true, r.left),
          if n > 1 {
            select(false, r.right)
          } else {
            @html.nothing
          },
          if n > 1 {
            @html.button(
              disabled=r.left == r.right,
              on_click=send(Compare),
              if r.compare {
                "End comparison"
              } else {
                "Compare A/B"
              },
            )
          } else {
            @html.nothing
          },
        ]),
        @html.div(class="cut-tools", [
          @html.button(
            on_click=dispatch(
              Cut(OpenResult(v.url, "Reel v" + (n - r.left).to_string())),
            ),
            "Watch A",
          ),
          @html.node(
            "a",
            @html.Attrs::build().href(v.url).download("reel.mp4"),
            "Download MP4",
          ),
          @html.button(on_click=send(Restore(r.left)), "Restore A"),
        ]),
      ])
    } else {
      @html.nothing
    },
    if parts.is_empty() {
      @html.p("Add moments from one or more sources to start a reel.")
    } else {
      @html.div([
        @html.div(class="cut-tools", [
          @html.span("Sequence · " + film_time(reel_duration(parts))),
          @html.button(on_click=send(Recipe), "Save sequence"),
          @html.button(
            on_click=dispatch(Watch(Panel("Moments"))),
            "Add moments",
          ),
        ]),
        @html.div(
          class="cut-rows",
          parts.mapi((i, p) => {
            @html.div([
              @html.span((i + 1).to_string() + ". " + p.name),
              @html.div(class="cut-tools", [
                @html.button(
                  on_click=dispatch(Watch(Collect(Revisit(p)))),
                  p.range(),
                ),
                @html.button(
                  disabled=i == 0,
                  on_click=send(Move(i, i - 1)),
                  "Earlier",
                ),
                @html.button(
                  disabled=i + 1 == parts.length(),
                  on_click=send(Move(i, i + 1)),
                  "Later",
                ),
                @html.button(on_click=send(Delete(i)), "Remove"),
              ]),
              @html.details([
                @html.summary("Trim & source text"),
                @html.div(class="cut-tools", [
                  @html.button(
                    on_click=send(Trim(i, true, -100)),
                    "In −0.1 s",
                  ),
                  @html.button(on_click=send(Trim(i, true, 100)), "In +0.1 s"),
                  @html.button(
                    on_click=send(Trim(i, false, -100)),
                    "Out −0.1 s",
                  ),
                  @html.button(on_click=send(Trim(i, false, 100)), "Out +0.1 s"),
                ]),
                @html.p(p.words()),
                @html.p(p.note),
              ]),
            ])
          }),
        ),
        if m.room.job.action != "" {
          @html.div(class="cut-tools", [
            @html.span(m.room.job.progress),
            @html.button(on_click=dispatch(Cut(CancelTask)), "Stop waiting"),
          ])
        } else if m.room.key == "" &&
          !parts.all(p => p.key.has_prefix("url:" + film_url_prefix)) {
          @html.p("Reopen your sources before rendering.")
        } else {
          @html.div(class="cut-tools", [
            @html.button(
              class="primary",
              on_click=dispatch(Cut(RunTask("precise"))),
              "Precise MP4",
            ),
            @html.button(
              on_click=dispatch(Cut(RunTask("vertical"))),
              "Portrait MP4",
            ),
            if parts.all(p => p.start == 0 && p.end == p.duration) {
              @html.button(on_click=dispatch(Cut(RunTask("copy"))), "Fast copy")
            } else {
              @html.nothing
            },
            @html.small(
              "Renders locally at 720p. Fast copy keeps compatible full clips at source quality.",
            ),
          ])
        },
      ])
    },
  ])
}
