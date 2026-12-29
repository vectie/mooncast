///|
let film_url_prefix = "/api/player/cuts/lib-"

///|
#derive(FromJson)
struct Film {
  id : String
  path : String
  duration : Int32
  cover : String
  look : String
  copies : Int32
}

///|
#derive(FromJson)
struct FilmItem {
  index : FilmIndex
  film : Film
  position : Int32
  tags : String
}

///|
struct FilmShelf {
  folder : String
  watching : Bool
  query : String
  saved : Array[String]
  items : Array[FilmItem]
  error : String
  busy : Bool
  backend : String
  changed : Bool
}

///|
fn FilmShelf::new() -> FilmShelf {
  let saved : Array[String] = @json.from_json(
    @json.parse(room_read("film-searches")),
  ) catch {
    _ => []
  }
  {
    folder: "",
    watching: false,
    query: "",
    saved,
    items: [],
    error: "",
    busy: false,
    backend: "",
    changed: false,
  }
}

///|
enum BrowseAction {
  Fetch(String)
  Listed(Result[Json, Error])
  Pulse
  ResumeSaved
  Folder(String)
  Query(String)
  SaveSearch
  Tag(String, String)
  Open(Film, Int32)
}

///|
fn shelf_set(m : Model, library : FilmShelf) -> Model {
  { ..m, watch: { ..m.watch, library, }, }
}

///|
fn related(a : Film, b : Film) -> Bool {
  if a.id == b.id || a.look.length() != 64 || b.look.length() != 64 {
    return false
  }
  let mut diff = 0
  for i in 0..<64 {
    if a.look[i] != b.look[i] {
      diff += 1
    }
  }
  diff <= 5
}

///|
fn browse_update(
  send : @rabbita.Emit[Msg],
  m : Model,
  event : BrowseAction,
) -> (@rabbita.Cmd, Model) {
  let l = m.watch.library
  let go = send.map(a => Watch(Browse(a)))
  let set = fn(s) { (@rabbita.none, shelf_set(m, s)) }
  match event {
    Pulse => {
      if !l.busy && !l.changed && m.watch.panel == "Library" && l.watching {
        return browse_update(send, m, Fetch("list"))
      }
      if m.player_file_url.has_prefix(film_url_prefix) {
        return browse_update(send, m, Fetch("resume"))
      }
      set(l)
    }
    ResumeSaved => set(l)
    Query(query) => set({ ..l, query, })
    Folder(folder) => set({ ..l, folder, changed: true, })
    Tag(id, tags) =>
      set({
        ..l,
        changed: true,
        items: l.items.map(i => if i.film.id == id { { ..i, tags, } } else { i }),
      })
    SaveSearch => {
      let saved = if l.saved.contains(l.query) {
        l.saved.filter(q => q != l.query)
      } else {
        l.saved + [l.query]
      }
      ignore(room_store("film-searches", Json(saved).stringify()))
      set({ ..l, saved, })
    }
    Open(f, t) => {
      let url = film_url_prefix + f.id
      if m.player_file_url == url {
        watch_seek(t)
        @bridge.call(video_el(), "play", []) |> ignore
        return set(l)
      }
      let (cmd, next) = open_source(send, m, url, f.path, None)
      (
        cmd,
        {
          ..next,
          watch: { ..next.watch, pending: Some((t, true)), panel: "Library", },
        },
      )
    }
    Fetch(action) => {
      let mut body : Json = {
        "action": action,
        "folder": l.folder,
        "watch": true,
      }
      if m.player_file_url.has_prefix(film_url_prefix) {
        body = {
          "action": action,
          "folder": l.folder,
          "watch": true,
          "id": m.player_file_url[film_url_prefix.length():].to_owned(),
          "position": media_ms(false),
        }
      }
      if l.items.iter().find_first(i => i.film.id == action) is Some(item) {
        body = { "action": "tag", "id": action, "tags": item.tags }
      }
      let saving = action == "resume"
      (
        @http.post("/api/player/library")
        .with_json(body)
        .expect_json(r => go(if saving { ResumeSaved } else { Listed(r) })),
        if saving {
          m
        } else {
          shelf_set(m, { ..l, busy: true, error: "", })
        },
      )
    }
    Listed(result) => {
      let l = { ..l, busy: false, }
      if result is Ok({ "error": String(error), .. }) {
        return set({ ..l, error, })
      }
      guard result
        is Ok(
          {
            "items": data,
            "folder": String(folder),
            "watch": watch,
            "skipped": Number(n, ..),
            "backend": String(backend),
            ..
          },
        ) else {
        return set({ ..l, error: "Cannot load library.", })
      }
      let items : Array[FilmItem] = @json.from_json(data) catch {
        _ => return set({ ..l, error: "Incompatible catalog.", })
      }
      let updated = {
        ..l,
        folder,
        items,
        backend,
        watching: watch == Json(true),
        changed: false,
        error: if n > 0.0 {
          "\{n.to_int()} unreadable files."
        } else {
          ""
        },
      }
      if m.watch.workflow.pending && m.watch.research.queue.is_empty() {
        let (cmd, next) = ask_update(send, shelf_set(m, updated), Submit)
        return (
          cmd,
          {
            ..next,
            watch: {
              ..next.watch,
              workflow: { ..m.watch.workflow, pending: false, },
            },
          },
        )
      }
      set(updated)
    }
  }
}

///|
fn library_view(send : @rabbita.Emit[Msg], m : Model) -> @rabbita.Html {
  let l = m.watch.library
  let go = send.map(e => Watch(Browse(e)))
  let button = fn(a, label) {
    @html.button(on_click=go(a), disabled=l.busy, label)
  }
  @html.div(class="film-shelf", [
    field("Folder", l.folder, go.map(v => Folder(v))),
    @html.div(class="cut-tools", [
      button(
        Fetch("scan"),
        if l.watching && !l.changed {
          "Rescan"
        } else {
          "Watch folder"
        },
      ),
      if l.watching {
        button(Fetch("stop"), "Stop watching")
      } else {
        @html.nothing
      },
    ]),
    if l.error != "" {
      @html.p(l.error)
    } else if l.busy {
      @html.p("Reading library…")
    } else if l.items.is_empty() && l.watching {
      @html.p("Add a video to this folder.")
    } else {
      @html.nothing
    },
    workflow_view(send, m),
    if !l.items.is_empty() {
      @html.div(
        [
          index_controls(send, m),
          ask_view(send, m),
          field("Find", l.query, go.map(v => Query(v))),
          evidence_view(send, m),
          @html.div(
            class="cut-tools",
            [
              if !l.query.is_blank() {
                button(
                  SaveSearch,
                  if l.saved.contains(l.query) {
                    "Forget search"
                  } else {
                    "Save search"
                  },
                )
              } else {
                @html.nothing
              },
              ..l.saved.map(q => button(Query(q), q)),
            ],
          ),
          ..l.items
          .filter(i => {
            (i.film.path + " " + i.tags).to_lower().contains(l.query.to_lower())
          })
          .map(i => {
            let f = i.film
            let t = if i.position + 1000 >= f.duration { 0 } else { i.position }
            @html.div([
              @html.div(class="cut-tools", [
                @html.img(
                  src="data:image/jpeg;base64," + f.cover,
                  width=88,
                  alt=f.path,
                ),
                button(
                  Open(f, t),
                  if t > 0 {
                    "Resume " + film_time(t)
                  } else {
                    "Play " + film_time(f.duration)
                  },
                ),
                if t > 0 {
                  button(Open(f, 0), "From start")
                } else {
                  @html.nothing
                },
              ]),
              @html.details(
                [
                  @html.summary(
                    f.path +
                    (if f.copies > 1 { " · \{f.copies} copies" } else { "" }),
                  ),
                  field(
                    "Series, author, topics",
                    i.tags,
                    go.map(v => Tag(f.id, v)),
                  ),
                  button(Fetch(f.id), "Save tags"),
                  @html.node(
                    "a",
                    @html.Attrs::build()
                    .href("data:image/jpeg;base64," + f.cover)
                    .download(f.path + ".jpg"),
                    "Download cover",
                  ),
                  @html.button(
                    on_click=send(Watch(Researching(Run("both", f.id)))),
                    disabled=!m.watch.research.queue.is_empty(),
                    "Index video",
                  ),
                  if i.index.audio > 0 || i.index.visual > 0 {
                    @html.p(
                      "Speech " +
                      film_time(i.index.audio) +
                      " · " +
                      i.index.engine +
                      " → " +
                      i.index.target +
                      " · Scenes " +
                      film_time(i.index.visual),
                    )
                  } else {
                    @html.nothing
                  },
                  ..l.items
                  .filter(x => related(f, x.film))
                  .map(x => button(Open(x.film, 0), "Similar · " + x.film.path)),
                ],
              ),
            ])
          }),
        ],
      )
    } else {
      @html.nothing
    },
  ])
}
