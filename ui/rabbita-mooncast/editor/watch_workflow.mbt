///|
#derive(ToJson, FromJson)
struct Recipe {
  name : String
  kind : String
  target : String
  topic : String
}

///|
struct Workflow {
  saved : Array[Recipe]
  form : Recipe
  source : String
  pending : Bool
}

///|
fn Workflow::new() -> Workflow {
  let saved : Array[Recipe] = @json.from_json(
    @json.parse(room_read("player-recipes")),
  ) catch {
    _ => []
  }
  {
    saved,
    form: { name: "", kind: "Bilingual library", target: "zh", topic: "", },
    source: "",
    pending: false,
  }
}

///|
enum FlowAction {
  Edit(Recipe)
  Source(String)
  Save
  Run
  Forget
  Brief
}

///|
fn flow_update(
  send : @rabbita.Emit[Msg],
  m : Model,
  e : FlowAction,
) -> (@rabbita.Cmd, Model) {
  let w = m.watch.workflow
  let f = w.form
  let set = fn(workflow) { watch_set(m, { ..m.watch, workflow, }) }
  match e {
    Source(source) => set({ ..w, source, })
    Edit(form) => set({ ..w, form, })
    Save | Forget => {
      let saved = w.saved.filter(x => x.name != f.name)
      if e is Save {
        saved.push(f)
      }
      if !room_store("player-recipes", Json(saved).stringify()) {
        return processing_error(m, "Could not store this recipe.")
      }
      set({ ..w, saved, })
    }
    Run => {
      let task = match f.kind {
        "Interview notes" => "Select key exact quotes with interview notes"
        "Shortlist" => "Edit highlights"
        "Course chapters" => "Title, description and chapters"
        "Topic digest" => "Theme across videos"
        _ => ""
      }
      let next = {
        ..m,
        watch: {
          ..m.watch,
          workflow: { ..w, pending: task != "", },
          library: { ..m.watch.library, query: "", },
          research: { ..m.watch.research, target: f.target, channel: "All", },
          ask: { ..Inquiry::new(), task, question: f.topic, },
        },
      }
      research_update(
        send,
        next,
        Run(if f.kind == "Shortlist" { "both" } else { "speech" }, w.source),
      )
    }
    Brief => {
      let article = article_packet(m.watch.ask)
      save_text("mooncast-article.json", article.stringify())
      set(w)
    }
  }
}

///|
fn workflow_view(send : @rabbita.Emit[Msg], m : Model) -> @rabbita.Html {
  let w = m.watch.workflow
  let f = w.form
  let go = send.map(e => Watch(Automate(e)))
  let busy = w.pending ||
    !m.watch.research.queue.is_empty() ||
    m.watch.ask.busy ||
    m.watch.library.busy
  @html.details([
    @html.summary("Workflows"),
    if !m.watch.library.items.is_empty() {
      @html.div([
        @html.div(
          class="cut-tools",
          w.saved.map(v => @html.button(on_click=go(Edit(v)), v.name)),
        ),
        @html.label(class="player-setting", [
          @html.span("From"),
          @html.select(
            on_change=go.map(v => Source(v)),
            [
              @html.option(value="", selected=w.source == "", "Whole library"),
              ..m.watch.library.items.map(i => {
                @html.option(
                  value=i.film.id,
                  selected=i.film.id == w.source,
                  i.film.path,
                )
              }),
            ],
          ),
        ]),
        @html.label(class="player-setting", [
          @html.span("Create"),
          @html.select(
            on_change=go.map(v => Edit({ ..f, kind: v, })),
            [
              "Bilingual library", "Interview notes", "Shortlist", "Course chapters",
              "Topic digest",
            ].map(v => @html.option(value=v, selected=v == f.kind, v)),
          ),
        ]),
        @html.label(class="player-setting", [
          @html.span("Translation"),
          @html.select(
            on_change=go.map(v => Edit({ ..f, target: v, })),
            ["zh", "en", "ja", "ko", "de", "fr", "es", "ru", "ar"].map(v => {
              @html.option(value=v, selected=v == f.target, v)
            }),
          ),
        ]),
        if f.kind != "Bilingual library" {
          field(
            "Topic or brief",
            f.topic,
            go.map(v => Edit({ ..f, topic: v, })),
          )
        } else {
          @html.nothing
        },
        @html.button(
          on_click=go(Run),
          disabled=busy ||
            (
              w.source != "" &&
              !m.watch.library.items.any(i => i.film.id == w.source)
            ),
          if busy {
            "Working…"
          } else {
            "Run workflow"
          },
        ),
        field("Recipe name", f.name, go.map(v => Edit({ ..f, name: v, }))),
        @html.div(class="cut-tools", [
          @html.button(
            on_click=go(Save),
            disabled=f.name.is_blank(),
            if w.saved.any(v => v.name == f.name) {
              "Update recipe"
            } else {
              "Save recipe"
            },
          ),
          if w.saved.any(v => v.name == f.name) {
            @html.button(on_click=go(Forget), "Forget recipe")
          } else {
            @html.nothing
          },
        ]),
      ])
    } else {
      @html.nothing
    },
    story_view(send, m.story),
  ])
}

///|
fn article_packet(a : Inquiry) -> Json {
  let records : Array[Json] = a.citations.map(e => {
    "heading": e.film.path + " · " + film_time(e.start),
    "paragraphs": [e.words],
  })
  {
    "title": a.question,
    "sections": Json(records),
    "sources": Json(
      a.citations.map(e => {
        film_url_prefix +
        e.film.id +
        "#t=" +
        (e.start.to_double() / 1000.0).to_string()
      }),
    ),
  }
}
