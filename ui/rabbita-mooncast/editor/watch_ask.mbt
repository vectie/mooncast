///|
struct Inquiry {
  task : String
  question : String
  busy : Bool
  answer : String
  citations : Array[Evidence]
}

///|
fn Inquiry::new() -> Inquiry {
  { task: "Ask", question: "", busy: false, answer: "", citations: [], }
}

///|
enum AskAction {
  Task(String)
  Question(String)
  Submit
  Answer(Array[Evidence], Result[Json, Error])
  Notes
  Assemble(Int32)
}

///|
fn inquiry_sources(m : Model, a : Inquiry) -> Array[Evidence] {
  let t = media_ms(false)
  let items = evidence(m, m.watch.research.channel, m.watch.library.query)
  let chosen = items.filter(e => {
    if m.watch.workflow.pending &&
      m.watch.workflow.source != "" &&
      m.watch.workflow.source != e.film.id {
      return false
    }
    match a.task {
      "Last 30 seconds" =>
        film_url_prefix + e.film.id == m.player_file_url &&
        e.start <= t &&
        e.end > t - 30000
      "Bookmarks" =>
        m.watch.shelf.items.any(p => {
          p.key == "url:" + film_url_prefix + e.film.id &&
          p.start < e.end &&
          p.end > e.start
        })
      _ => true
    }
  })
  let terms = a.question
    .to_lower()
    .split(" ")
    .filter(v => !v.is_empty())
    .map(v => v.to_owned())
    .to_array()
  let score = fn(e : Evidence) {
    let data = e.search.to_lower()
    terms.filter(s => data.contains(s)).length()
  }
  if !terms.is_empty() {
    chosen.sort_by((x, y) => score(y).compare(score(x)))
  }
  let result = []
  let mut size = 0
  for e in chosen {
    size += @utf8.encode(e.words + e.film.path).length() + 95
    if size > 15000 || result.length() >= 60 {
      break
    }
    result.push(e)
  }
  result
}

///|
fn ask_update(
  send : @rabbita.Emit[Msg],
  m : Model,
  event : AskAction,
) -> (@rabbita.Cmd, Model) {
  let a = m.watch.ask
  let set = fn(ask) { watch_set(m, { ..m.watch, ask, }) }
  let empty = {
    ..a,
    busy: false,
    answer: "Not enough indexed evidence.",
    citations: [],
  }
  match event {
    Task(task) =>
      set({
        ..a,
        task,
        citations: [],
        answer: if task == "Edit refinement" {
          a.answer
        } else {
          ""
        },
      })
    Question(question) =>
      if a.busy {
        set(a)
      } else {
        set({
          ..a,
          question,
          citations: [],
          answer: if a.task == "Edit refinement" {
            a.answer
          } else {
            ""
          },
        })
      }
    Submit => {
      let items = inquiry_sources(m, a)
      if items.is_empty() {
        return set(empty)
      }
      let sources : Array[Json] = items.mapi((id, e) => {
        "id": id,
        "source": e.film.path,
        "at": film_time(e.start),
        "kind": e.kind,
        "text": e.words,
      })
      let body : Json = {
        "task": if a.task == "Ask" {
          "Answer by copying only a short, exact, contiguous quote from the evidence. No extra words. If the question is unrelated return empty ids and empty answer."
        } else {
          a.task
        },
        "question": if !a.question.is_blank() {
          a.question
        } else {
          default_brief(a.task)
        },
        "previous": if a.task.has_prefix("Edit") {
          a.answer
        } else {
          ""
        },
        "sources": Json(sources),
      }
      (
        @http.post("/api/player/ask")
        .with_json(body)
        .expect_json(r => send(Watch(Ask(Answer(items, r))))),
        {
          ..m,
          watch: {
            ..m.watch,
            ask: { ..a, busy: true, answer: "", citations: [], },
          },
        },
      )
    }
    Answer(items, result) => {
      if result is Ok({ "error": String(message), .. }) {
        return set({ ..empty, answer: message, })
      }
      guard result is Ok({ "answer": String(answer), "ids": Array(ids), .. }) else {
        return set({ ..empty, answer: "Could not reach the model.", })
      }
      let citations = []
      for id in ids {
        if id is Number(n, ..) && items.get(n.to_int()) is Some(e) {
          if a.task != "Ask" || supports_quote(e.words, answer) {
            citations.push(e)
          }
        }
      }
      if a.task == "Title, description and chapters" {
        let chapters = chapter_points(items)
        if !chapters.is_empty() {
          let summary = if citations.is_empty() {
            chapters[0].words
          } else {
            answer
          }
          return set({ ..a, answer: summary, busy: false, citations: chapters, })
        }
      }
      if citations.is_empty() {
        return set(empty)
      }
      set({ ..a, citations, busy: false, answer, })
    }
    Assemble(seconds) => {
      let parts = proposal(a.citations, seconds)
      if parts.is_empty() {
        return set({ ..a, answer: "Nothing fits that duration.", })
      }
      save_sequence(m, m.watch.reel.parts + parts)
    }
    Notes => {
      let notes = a.citations.map(e => {
        "- " +
        e.film.path +
        " · " +
        film_time(e.start) +
        " — " +
        e.words +
        "\n  " +
        film_url_prefix +
        e.film.id +
        "#t=" +
        (e.start.to_double() / 1000.0).to_string()
      })
      save_text(
        "mooncast-notes.md",
        "# " +
        a.task +
        " · " +
        a.question +
        "\n\n" +
        a.answer +
        "\n\n" +
        notes.join("\n"),
      )
      set(a)
    }
  }
}

///|
fn ask_view(send : @rabbita.Emit[Msg], m : Model) -> @rabbita.Html {
  let a = m.watch.ask
  let go = send.map(e => Watch(Ask(e)))
  @html.details([
    @html.summary(
      if a.busy {
        "Ask library · Reading…"
      } else if a.answer != "" {
        "Ask library · View result"
      } else {
        "Ask library"
      },
    ),
    @html.label(class="player-setting", [
      @html.span("Task"),
      @html.select(
        on_change=go.map(v => Task(v)),
        disabled=a.busy,
        [
          "Ask", "Last 30 seconds", "Summary", "Explain terms", "Compare sources",
          "Find contradictions", "Bookmarks", "Theme across videos", "Edit highlights",
          "Edit to match script", "Edit B-roll", "Title, description and chapters",
          "Edit refinement",
        ].map(t => @html.option(value=t, selected=t == a.task, t)),
      ),
    ]),
    @html.input(
      placeholder="Question or topic",
      value=a.question,
      on_input=go.map(v => Question(v)),
    ),
    @html.button(
      on_click=go(Submit),
      disabled=a.busy || (a.task == "Ask" && a.question.is_blank()),
      if a.busy {
        "Reading…"
      } else {
        "Ask"
      },
    ),
    if a.answer != "" {
      @html.p(a.answer)
    } else {
      @html.nothing
    },
    if !a.citations.is_empty() {
      @html.div(
        [
          @html.button(on_click=go(Notes), "Export cited notes"),
          if a.task == "Title, description and chapters" {
            @html.h3("Chapters")
          } else {
            @html.nothing
          },
          @html.button(
            on_click=send(Watch(Automate(Brief))),
            "Export article JSON",
          ),
          @html.div(
            class="cut-tools",
            [15, 30, 60].map(n => {
              let parts = proposal(a.citations, n)
              @html.button(
                disabled=parts.is_empty(),
                on_click=go(Assemble(n)),
                "Add ≤\{n}s · \{parts.length()} clips",
              )
            }),
          ),
          ..a.citations.map(e => evidence_row(send, e)),
        ],
      )
    } else {
      @html.nothing
    },
  ])
}

///|
fn proposal(items : Array[Evidence], seconds : Int32) -> Array[Moment] {
  let picks = items
    .map(e => e.excerpt())
    .filter(p => {
      let text = p.words().to_lower().trim().to_owned()
      !["um", "uh", "erm", "嗯", "呃", "那个", "um.", "uh."].contains(text)
    })
  director_limit(picks.map(p => (p, p.note)), seconds * 1000).map(item => item.0)
}

///|
fn supports_quote(source : String, answer : String) -> Bool {
  let quote = answer.to_lower().trim(chars=" \"“”\n。.！!").to_owned()
  !quote.is_empty() && source.to_lower().contains(quote)
}

///|
fn default_brief(task : String) -> String {
  match task {
    "Title, description and chapters" =>
      "Suggest a title and a one-sentence synopsis of this footage. Cite the supporting IDs. Chapter timings are added separately."
    "Last 30 seconds" => "Recap what was said in the supplied lines."
    "Edit highlights" =>
      "Choose the clearest and most interesting quotes, in a useful story order."
    _ => task + ". Use the excerpts below and cite their IDs."
  }
}

///|
// Keep navigable chapter markers independent from generated prose.
fn chapter_points(items : Array[Evidence]) -> Array[Evidence] {
  let sorted = items.copy()
  sorted.sort_by((x, y) => {
    if x.film.id == y.film.id {
      x.start.compare(y.start)
    } else {
      x.film.path.compare(y.film.path)
    }
  })
  let result : Array[Evidence] = []
  for e in sorted {
    if result.last() is Some(prev) &&
      prev.film.id == e.film.id &&
      e.start - prev.start < (e.film.duration / 8).max(1200).min(120000) {
      continue
    }
    result.push(e)
  }
  result
}
