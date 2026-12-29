///|
#derive(ToJson, FromJson)
struct Brief {
  goal : String
  seconds : String
  scope : String
}

///|
struct Director {
  brief : Brief
  candidates : Array[Moment]
  picks : Array[(Moment, String)]
  status : String
  busy : Bool
  token : Int32
}

///|
fn Director::load() -> Director {
  let brief : Brief = @json.from_json(@json.parse(room_read("brief"))) catch {
    _ => { goal: "", seconds: "300", scope: "Moments", }
  }
  { brief, candidates: [], picks: [], status: "", busy: false, token: 0, }
}

///|
enum DirectAction {
  Change(String, String)
  Suggest(Bool)
  Proposed(Int32, Result[Json, Error])
  Exclude(Int32)
  Apply(Bool)
  Import
  Imported(Result[Array[Moment], Error])
}

///|
fn Brief::budget(b : Brief) -> Int32 {
  let t = @string.parse_int(b.seconds) catch { _ => 0 }
  t.max(0).min(86400) * 1000
}

///|
fn director_candidates(m : Model, scope : String) -> Array[Moment] {
  if scope == "Library" {
    return evidence(m, "All", m.watch.library.query).map(e => e.excerpt())
  }
  if scope == "Moments" {
    return m.watch.shelf.items
  }
  let items = []
  for source in watch_history() {
    if scope == "Current transcript" && source.key != m.room.key {
      continue
    }
    let (draft, _) = decode_draft(room_read(source.key)) catch { _ => continue }
    let duration = m.watch.queue
      .iter()
      .find_first(item => item.key == source.key && item.duration > 0)
      .map(q => q.duration)
      .unwrap_or(draft.cues.last().map(c => c.end).unwrap_or(0))
    for c in draft.cues {
      if c.end - c.start >= 100 {
        items.push(Moment::{
          key: source.key,
          name: source.name,
          start: c.start,
          end: c.end,
          duration,
          lines: [c],
          still: "",
          note: "",
        })
      }
    }
  }
  items
}

///|
fn candidate_terms(goal : String) -> Array[String] {
  let words = goal
    .to_lower()
    .replace_all(old=",", new=" ")
    .replace_all(old="，", new=" ")
    .split(" ")
    .map(s => s.trim().to_owned())
    .filter(s => {
      s.length() >= 2 &&
      ![
        "the", "and", "of", "in", "is", "to", "with", "for", "an", "about", "make",
        "video", "on", "from",
      ].contains(s)
    })
    .collect()
  words
}

///|
fn ranked_candidates(
  items : Array[Moment],
  goal : String,
) -> Array[(Moment, String)] {
  let words = candidate_terms(goal)
  let ranked = items.mapi((i, p) => {
    let matches = words.filter(term => p.matches(term))
    (p, matches, i)
  })
  ranked.sort_by((a, b) => {
    if a.1.length() == b.1.length() {
      a.2.compare(b.2)
    } else {
      b.1.length().compare(a.1.length())
    }
  })
  ranked.map(item => (item.0, item.1.join(", ")))
}

///|
fn director_limit(
  ranked : Array[(Moment, String)],
  budget : Int32,
) -> Array[(Moment, String)] {
  let chosen : Array[(Moment, String)] = []
  let quotes : Map[String, Bool] = Map([])
  let mut left = budget
  for item in ranked {
    if chosen.length() == 64 {
      break
    }
    let p = item.0
    let duration = p.end - p.start
    if duration > left ||
      duration < 100 ||
      chosen.any(other => {
        other.0.key == p.key && other.0.start < p.end && other.0.end > p.start
      }) {
      continue
    }
    let words = p.words().to_lower().trim().to_owned()
    if words != "" && quotes.contains(words) {
      continue
    }
    quotes[words] = true
    left -= duration
    chosen.push(item)
  }
  chosen
}

///|
fn director_choices(
  json : Json,
  items : Array[Moment],
) -> Array[(Moment, String)] {
  let ranked = []
  if json is { "choices": Array(choices), .. } {
    for choice in choices {
      if choice is { "id": Number(n, ..), "reason": String(reason), .. } &&
        n == n.to_int().to_double() &&
        items.get(n.to_int()) is Some(p) {
        ranked.push((p, reason))
      }
    }
  }
  ranked
}

///|
fn direct_update(
  send : @rabbita.Emit[Msg],
  m : Model,
  a : DirectAction,
) -> (@rabbita.Cmd, Model) {
  let w = m.watch
  let d = w.director
  let b = d.brief
  let result = fn(next) { watch_set(m, { ..w, director: next, }) }
  let message = fn(status) { result({ ..d, status, busy: false, }) }
  let suggest = fn(ranked, engine) {
    let picks = director_limit(ranked, b.budget())
    result({
      ..d,
      picks,
      busy: false,
      status: if picks.is_empty() {
        "No matching excerpt fits. Adjust the goal or seconds."
      } else {
        engine + " · " + film_time(reel_duration(picks.map(p => p.0)))
      },
    })
  }
  match a {
    Change(field, value) =>
      result({
        ..d,
        brief: match field {
          "scope" => { ..b, scope: value, }
          "seconds" => { ..b, seconds: value, }
          _ => { ..b, goal: value, }
        },
        token: d.token + 1,
        picks: [],
        status: "",
        busy: false,
      })
    Suggest(use_model) => {
      guard !b.goal.is_blank() && b.budget() > 0 else {
        return message("Enter a goal and a duration in seconds.")
      }
      let items = director_candidates(m, b.scope)
      guard !items.is_empty() else {
        return message("No excerpts yet. Save a moment or import a transcript.")
      }
      ignore(room_store("brief", Json(b).stringify()))
      let ranked = ranked_candidates(items, b.goal)
      if !use_model {
        let (_, next) = suggest(
          ranked.filter(p => p.1 != "").map(p => (p.0, "Matched: " + p.1)),
          "Keyword selection",
        )
        return watch_set(next, {
          ..next.watch,
          director: { ..next.watch.director, token: d.token + 1, },
        })
      }
      let candidates = ranked.iter().take(60).map(p => p.0).collect()
      let clips : Array[Json] = candidates.mapi((i, p) => {
        let text = p.words() + "\n" + p.note
        {
          "id": i,
          "source": p.name,
          "start_ms": p.start,
          "end_ms": p.end,
          "duration_ms": p.end - p.start,
          "text": String::from_iter(text.iter().take(320)),
        }
      })
      let token = d.token + 1
      let cmd = @http.post("/api/player/direct")
        .with_json(
          (
            { "goal": b.goal, "budget_ms": b.budget(), "clips": Json(clips) } :
            Json),
        )
        .expect_json(r => send(Watch(Directing(Proposed(token, r)))))
      (
        cmd,
        {
          ..m,
          watch: {
            ..w,
            director: {
              ..d,
              candidates,
              token,
              busy: true,
              picks: [],
              status: "Selecting excerpts locally…",
            },
          },
        },
      )
    }
    Proposed(t, reply) if t == d.token =>
      match reply {
        Ok({ "error": String(reason), .. }) =>
          message(reason + " Or use keyword selection.")
        Ok(json) => suggest(director_choices(json, d.candidates), "Local Qwen3")
        Err(_) => message("No local model reply. Try keyword selection.")
      }
    Exclude(i) if d.picks.get(i) is Some(_) => {
      let picks = d.picks.copy()
      ignore(picks.remove(i))
      result({
        ..d,
        picks,
        status: "Selection · " + film_time(reel_duration(picks.map(p => p.0))),
      })
    }
    Apply(replace) if !d.picks.is_empty() => {
      let parts = d.picks.map(p => p.0)
      save_sequence(m, if replace { parts } else { [..w.reel.parts, ..parts] })
    }
    Import => {
      guard selected_video_blobs("reel-import").get(0) is Some(blob) else {
        return (@rabbita.none, m)
      }
      @bridge.put(watch_el("reel-import"), "value", @bridge.value("")) |> ignore
      (
        @rabbita.attempt(r => send(Watch(Directing(Imported(r)))), async fn() {
          guard @json.parse(blob.text())
            is { "contract": "mooncast.player-sequence.v1", "parts": parts, .. } else {
            fail("Choose a Player sequence JSON.")
          }
          let clips : Array[Moment] = @json.from_json(parts)
          guard clips.length() <= 64 &&
            !clips.is_empty() &&
            clips.all(c => {
              (c.key.has_prefix("file:") || c.key.has_prefix("url:/api/")) &&
              c.start >= 0 &&
              c.end <= c.duration &&
              c.end - c.start >= 100
            }) else {
            fail("Invalid sequence ranges.")
          }
          clips
        }),
        m,
      )
    }
    Imported(Ok(parts)) => save_sequence(m, [..w.reel.parts, ..parts])
    Imported(Err(_)) =>
      processing_error(m, "Choose an exported Mooncast sequence JSON.")
    _ => (@rabbita.none, m)
  }
}

///|
fn director_view(dispatch : @rabbita.Emit[Msg], m : Model) -> @rabbita.Html {
  let send = dispatch.map(a => Watch(Directing(a)))
  let d = m.watch.director
  let b = d.brief
  @html.div([
    @html.details([
      @html.summary("Suggest a cut"),
      @html.input(
        placeholder="What should the viewer learn?",
        attrs=@html.Attrs::build().style("width", "100%"),
        value=b.goal,
        on_input=send.map(v => Change("goal", v)),
      ),
      @html.div(class="cut-tools", [
        @html.label(class="player-setting", [
          @html.span("From"),
          @html.select(
            on_change=send.map(v => Change("scope", v)),
            ["Moments", "Current transcript", "Recent transcripts", "Library"].map(v => {
                @html.option(value=v, selected=b.scope == v, v)
              },
            ),
          ),
        ]),
        @html.label(class="player-setting", [
          @html.span("Seconds"),
          @html.input(
            input_type=@html.Number,
            min=1,
            max=86400,
            attrs=@html.Attrs::build().style("width", "82px"),
            value=b.seconds,
            on_input=send.map(v => Change("seconds", v)),
          ),
        ]),
        @html.button(
          disabled=d.busy,
          on_click=send(Suggest(true)),
          "Ask local Qwen3",
        ),
        @html.button(on_click=send(Suggest(false)), "Match keywords"),
      ]),
      @html.small(
        "Qwen3 uses up to 60 text excerpts in local Ollama. Proposals leave your sequence unchanged.",
      ),
      if d.status != "" {
        @html.p(attrs=@html.Attrs::build().role("status"), d.status)
      } else {
        @html.nothing
      },
      if d.picks.is_empty() {
        @html.nothing
      } else {
        @html.div([
          @html.div(
            class="cut-rows",
            d.picks.mapi((i, item) => {
              let p = item.0
              @html.div([
                @html.span(p.name),
                @html.div(class="cut-tools", [
                  @html.button(
                    on_click=dispatch(Watch(Collect(Revisit(p)))),
                    p.range(),
                  ),
                  @html.button(on_click=send(Exclude(i)), "Exclude"),
                ]),
                @html.p(p.words()),
                @html.small(item.1),
              ])
            }),
          ),
          @html.div(class="cut-tools", [
            @html.button(on_click=send(Apply(false)), "Append selection"),
            if !m.watch.reel.parts.is_empty() {
              @html.button(on_click=send(Apply(true)), "Replace sequence")
            } else {
              @html.nothing
            },
          ]),
        ])
      },
    ]),
    @html.details([
      @html.summary("Import sequence"),
      @html.label(class="player-open-file", [
        @html.span("Append saved JSON"),
        @html.input(
          id="reel-import",
          input_type=@html.File,
          accept=".json",
          on_change=send.map(_ => Import),
        ),
      ]),
    ]),
  ])
}
