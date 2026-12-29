///|
#derive(FromJson, ToJson)
struct Phrase {
  start : Int32
  end : Int32
  text : String
  translation : String
  pitch : Int32
}

///|
struct Ahead {
  active : Bool
  loading : Bool
  done : Array[Int32]
  lines : Array[Phrase]
  error : String
  token : Int32
}

///|
fn Ahead::new() -> Ahead {
  { active: false, loading: false, lines: [], done: [], error: "", token: 0, }
}

///|
enum AheadAction {
  Prepare
  Hide
  Keep
  Received(String, Int32, Int32, Result[Json, Error])
}

///|
fn selected_audio(m : Model) -> Bool {
  m.watch.audio.has_prefix("audio:") && m.watch.proxy != ""
}

///|
fn audio_source(m : Model, source : String) -> String {
  if selected_audio(m) {
    m.watch.proxy
  } else {
    source
  }
}

///|
fn listen_source(m : Model) -> String {
  audio_source(
    m,
    if m.room.file is Some(_) {
      m.room.key[5:].to_owned()
    } else {
      m.player_file_url
    },
  )
}

///|
fn as_cues(lines : Array[Phrase]) -> Array[LineCue] {
  lines.mapi((i, p) => LineCue::{
    id: i + 1,
    start: p.start,
    end: p.end,
    text: p.text,
    translation: p.translation,
  })
}

///|
fn watch_lines(m : Model) -> Array[LineCue] {
  if m.watch.ahead.active {
    let draft = m.room.draft.cues
    let source = m.watch.library.items
      .iter()
      .find_first(i => film_url_prefix + i.film.id == m.player_file_url)
    let base = if source is Some(entry) && as_cues(entry.index.lines) == draft {
      []
    } else {
      draft
    }
    if base.is_empty() {
      as_cues(m.watch.ahead.lines)
    } else {
      merge_live(base, as_cues(m.watch.ahead.lines))
    }
  } else {
    m.room.draft.cues
  }
}

///|
fn close_ahead(m : Model) -> Model {
  if !m.watch.ahead.active {
    return m
  }
  display_lines(m.room.draft.cues, m.watch.reading)
  let room = if m.room.job.action == "ahead" {
    { ..m.room, job: CutJob::idle(m.room.job.token), }
  } else {
    m.room
  }
  { ..m, room, watch: { ..m.watch, ahead: Ahead::new(), }, }
}

///|
fn start_ahead(send : @rabbita.Emit[Msg], m : Model) -> (@rabbita.Cmd, Model) {
  if m.room.key == "" ||
    media_ms(true) <= 0 ||
    (m.room.job.action != "" && m.room.job.action != "ahead") {
    return (@rabbita.none, m)
  }
  player_audio_stop()
  display_lines(m.room.draft.cues, m.watch.reading)
  let ahead = {
    ..Ahead::new(),
    active: true,
    loading: true,
    token: m.room.job.token + 1,
  }
  process_cut(
    send,
    {
      ..m,
      watch: { ..m.watch, ahead, },
      player_captions: { ..m.player_captions.invalidate(), enabled: false, },
    },
    RunTask("ahead"),
  )
}

///|
fn next_block(ms : Int32, duration : Int32, done : Array[Int32]) -> Int32? {
  let cursor = ms.max(0) / 12000 * 12000
  for i in 0..<4 {
    let at = cursor + i * 12000
    if at < duration && !done.contains(at) {
      return Some(at)
    }
  }
  let seen = Set::from_array(done)
  for at = 0; at < duration; at = at + 12000 {
    if !seen.contains(at) {
      return Some(at)
    }
  }
  None
}

///|
fn next_window(send : @rabbita.Emit[Msg], m : Model) -> (@rabbita.Cmd, Model) {
  let a = m.watch.ahead
  let duration = media_ms(true)
  guard next_block(media_ms(false), duration, a.done) is Some(at) else {
    return watch_set(m, { ..m.watch, ahead: { ..a, loading: false, }, })
  }
  let body : Json = {
    "source": listen_source(m),
    "start": at,
    "end": duration.min(at + 12000),
    "engine": m.player_captions.engine,
    "target": m.player_captions.target,
  }
  (
    @http.post("/api/player/ahead")
    .with_json(body)
    .expect_json(r => send(Watch(Listen(Received(m.room.key, a.token, at, r))))),
    m,
  )
}

///|
fn listen_update(
  send : @rabbita.Emit[Msg],
  m : Model,
  e : AheadAction,
) -> (@rabbita.Cmd, Model) {
  let a = m.watch.ahead
  match e {
    Hide => (@rabbita.none, close_ahead(m))
    Prepare => start_ahead(send, m)
    Keep => {
      let room = save_room(
        m.room.commit_edit({ ..m.room.draft, cues: watch_lines(m), }),
      )
      (@rabbita.none, close_ahead({ ..m, room, }))
    }
    Received(key, token, at, result) => {
      guard a.active && key == m.room.key && a.token == token else {
        return (@rabbita.none, m)
      }
      let stop = fn(error) {
        watch_set(m, { ..m.watch, ahead: { ..a, error, loading: false, }, })
      }
      guard result is Ok(value) else {
        return stop("Could not reach Mooncast.")
      }
      if value is { "error": String(error), .. } {
        return stop(error)
      }
      guard value is { "lines": data, .. } else {
        return stop("Expected timed captions.")
      }
      let batch : Array[Phrase] = @json.from_json(data) catch {
        _ => return stop("Unreadable captions.")
      }
      let lines = a.lines + batch
      lines.sort_by((x, y) => x.start.compare(y.start))
      let next = {
        ..m,
        watch: { ..m.watch, ahead: { ..a, lines, done: a.done + [at], }, },
      }
      display_lines(watch_lines(next), m.watch.reading)
      next_window(send, next)
    }
  }
}

///|
fn ahead_controls(send : @rabbita.Emit[Msg], m : Model) -> @rabbita.Html {
  let a = m.watch.ahead
  @html.div(class="cut-tools", [
    if a.active {
      @html.button(
        on_click=send(Watch(Listen(Hide))),
        if a.loading {
          "Stop pre-read"
        } else {
          "Hide pre-read"
        },
      )
    } else {
      @html.button(
        on_click=send(Watch(Listen(Prepare))),
        disabled=m.room.job.action != "",
        "Pre-read captions",
      )
    },
    if a.error != "" {
      @html.p(a.error)
    } else if a.loading {
      @html.span("\{a.done.length()} / \{(media_ms(true)+11999)/12000}")
    } else if a.active && a.lines.is_empty() {
      @html.span("No speech found.")
    } else {
      @html.nothing
    },
    if !a.lines.is_empty() {
      @html.button(on_click=send(Watch(Listen(Keep))), "Keep missing lines")
    } else {
      @html.nothing
    },
  ])
}
