///|
#derive(FromJson)
struct Shot {
  start : Int32
  end : Int32
  description : String
  ocr : String
  focus : Int32
}

///|
#derive(FromJson)
struct FilmIndex {
  lines : Array[Phrase]
  shots : Array[Shot]
  audio : Int32
  visual : Int32
  target : String
  engine : String
}

///|
struct Research {
  queue : Array[(String, String)]
  token : Int32
  status : String
  target : String
  engine : String
  channel : String
}

///|
fn Research::new() -> Research {
  {
    queue: [],
    token: 0,
    status: "",
    target: "zh",
    engine: "qwen",
    channel: "All",
  }
}

///|
enum ResearchAction {
  Target(String)
  Channel(String)
  Run(String, String)
  Indexed(Int32, Result[Json, Error])
  Stop
}

///|
fn set_research(m : Model, r : Research) -> Model {
  { ..m, watch: { ..m.watch, research: r, }, }
}

///|
fn research_update(
  send : @rabbita.Emit[Msg],
  m : Model,
  e : ResearchAction,
) -> (@rabbita.Cmd, Model) {
  let r = m.watch.research
  let set = fn(value) { (@rabbita.none, set_research(m, value)) }
  let next = match e {
    Target(target) => return set({ ..r, target, })
    Channel(channel) => return set({ ..r, channel, })
    Stop =>
      return browse_update(
        send,
        set_research(
          {
            ..m,
            watch: {
              ..m.watch,
              workflow: { ..m.watch.workflow, pending: false, },
            },
          },
          {
            ..r,
            token: r.token + 1,
            queue: [],
            status: "Stopped. Indexed ranges are kept.",
          },
        ),
        Fetch("list"),
      )
    Run(mode, id) => {
      let queue = []
      for i in m.watch.library.items {
        if id != "" && id != i.film.id {
          continue
        }
        if mode != "visual" {
          queue.push((i.film.id, "speech"))
        }
        if mode != "speech" {
          queue.push((i.film.id, "visual"))
        }
      }
      {
        ..r,
        queue,
        token: r.token + 1,
        status: "Indexing…",
        engine: m.player_captions.engine,
      }
    }
    Indexed(token, result) => {
      if token != r.token {
        return set(r)
      }
      guard result is Ok({ "done": done, "end": Number(n, ..), .. }) else {
        let status = if result is Ok({ "error": String(message), .. }) {
          message
        } else {
          "Could not index this range."
        }
        return watch_set(m, {
          ..m.watch,
          workflow: { ..m.watch.workflow, pending: false, },
          research: { ..r, queue: [], status, },
        })
      }
      let queue = r.queue.copy()
      if done == Json(true) && !queue.is_empty() {
        ignore(queue.remove(0))
      }
      { ..r, queue, status: "Indexed through " + film_time(n.to_int()), }
    }
  }
  guard next.queue.get(0) is Some((id, mode)) else {
    return browse_update(
      send,
      set_research(m, { ..next, status: "", }),
      Fetch("list"),
    )
  }
  let body : Json = {
    "id": id,
    "mode": mode,
    "target": next.target,
    "engine": next.engine,
  }
  (
    @http.post("/api/player/index")
    .with_json(body)
    .expect_json(result => send(Watch(Researching(Indexed(next.token, result))))),
    set_research(m, next),
  )
}

///|
fn index_controls(send : @rabbita.Emit[Msg], m : Model) -> @rabbita.Html {
  let r = m.watch.research
  let go = send.map(e => Watch(Researching(e)))
  @html.div([
    if r.queue.is_empty() {
      @html.details([
        @html.summary("Index videos"),
        @html.label(class="player-setting", [
          @html.span("Translate to"),
          @html.select(
            on_change=go.map(v => Target(v)),
            ["off", "zh", "en", "ja", "ko", "fr", "de", "es", "ru", "ar"].map(v => {
              @html.option(value=v, selected=v == r.target, v)
            }),
          ),
        ]),
        @html.div(class="cut-tools", [
          @html.button(on_click=go(Run("speech", "")), "Speech"),
          @html.button(on_click=go(Run("visual", "")), "Scenes & OCR"),
          @html.button(on_click=go(Run("both", "")), "Index all"),
        ]),
        @html.p(m.watch.library.backend),
      ])
    } else {
      @html.button(on_click=go(Stop), "Stop indexing")
    },
    if r.status != "" {
      @html.p(r.status)
    } else {
      @html.nothing
    },
  ])
}

///|
struct Evidence {
  film : Film
  start : Int32
  end : Int32
  words : String
  kind : String
  search : String
  lines : Array[LineCue]
}

///|
fn Evidence::excerpt(self : Evidence) -> Moment {
  {
    key: "url:" + film_url_prefix + self.film.id,
    name: self.film.path,
    duration: self.film.duration,
    start: self.start,
    end: self.end,
    still: "",
    note: self.words,
    lines: self.lines,
  }
}

///|
fn evidence(m : Model, channel : String, query : String) -> Array[Evidence] {
  let hits = []
  let terms = query.to_lower().split(" ").map(t => t.to_owned()).to_array()
  for item in m.watch.library.items {
    let f = item.film
    let key = "url:" + film_url_prefix + f.id
    let draft = if m.room.key == key {
      m.room.draft.cues
    } else {
      let data = room_read(key)
      if data == "" {
        []
      } else {
        decode_draft(data).0.cues catch {
          _ => []
        }
      }
    }
    let cues = merge_live(draft, as_cues(item.index.lines))
    let common = f.path + " " + item.tags
    let matches = fn(s : String) {
      let data = s.to_lower()
      terms.all(t => data.contains(t))
    }
    if channel != "Scene" && channel != "OCR" {
      for c in cues {
        let speaker = room_read(key + ":speaker:" + c.start.to_string())
        let who = if speaker != "" {
          speaker
        } else {
          let pitch = item.index.lines
            .iter()
            .find_first(x => x.start == c.start)
            .map(x => x.pitch)
            .unwrap_or(0)
          if pitch == 0 {
            ""
          } else if pitch < 155 {
            "Lower voice?"
          } else {
            "Higher voice?"
          }
        }
        let words = (if who == "" { "" } else { who + " · " }) +
          c.text +
          " " +
          c.translation
        let visuals = item.index.shots
          .filter(s => s.start < c.end && s.end > c.start)
          .map(s => s.description + " " + s.ocr)
          .join(" ")
        let search = common + " " + words + " " + visuals
        if matches(
            match channel {
              "Speaker" => who
              "Speech" => c.text + " " + c.translation
              _ => search
            },
          ) {
          hits.push(Evidence::{
            film: f,
            start: c.start,
            end: c.end,
            words,
            kind: "Speech",
            search,
            lines: [c],
          })
        }
      }
    }
    if ["All", "Scene", "OCR"].contains(channel) {
      for s in item.index.shots {
        let words = s.description + " " + s.ocr
        let lines = cues.filter(c => c.start < s.end && c.end > s.start)
        let search = common + " " + words
        if matches(
            match channel {
              "Scene" => s.description
              "OCR" => s.ocr
              _ => search
            },
          ) &&
          (channel != "OCR" || s.ocr != "") {
          hits.push(Evidence::{
            film: f,
            start: s.start,
            end: s.end,
            words,
            kind: "Scene",
            search,
            lines,
          })
        }
      }
    }
  }
  hits
}

///|
fn evidence_row(send : @rabbita.Emit[Msg], e : Evidence) -> @rabbita.Html {
  @html.div([
    @html.p(e.words),
    @html.div(class="cut-tools", [
      @html.button(
        on_click=send(Watch(Browse(Open(e.film, e.start)))),
        film_time(e.start) + " · " + e.film.path,
      ),
      @html.button(
        on_click=send(Watch(Sequence(Insert(e.excerpt())))),
        "Add to reel",
      ),
    ]),
  ])
}

///|
fn evidence_view(send : @rabbita.Emit[Msg], m : Model) -> @rabbita.Html {
  let r = m.watch.research
  let q = m.watch.library.query
  let show = q != "" || r.channel != "All"
  let hits = if show { evidence(m, r.channel, q) } else { [] }
  @html.div(
    [
      @html.label(class="player-setting", [
        @html.span("Search in"),
        @html.select(
          on_change=send.map(v => Watch(Researching(Channel(v)))),
          ["All", "Speech", "Speaker", "Scene", "OCR"].map(v => {
            @html.option(value=v, selected=v == r.channel, v)
          }),
        ),
      ]),
      if show && hits.is_empty() {
        @html.p("No matching indexed excerpts.")
      } else {
        @html.nothing
      },
      ..hits.iter().take(40).map(e => evidence_row(send, e)).to_array(),
    ],
  )
}
