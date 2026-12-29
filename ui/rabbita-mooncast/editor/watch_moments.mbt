///|
#derive(ToJson, FromJson, Eq, Debug)
struct Moment {
  key : String
  name : String
  start : Int32
  end : Int32
  duration : Int32
  lines : Array[LineCue]
  note : String
  still : String
}

///|
struct Shelf {
  items : Array[Moment]
  query : String
  seconds : Int32
  saved : String
}

///|
fn Shelf::load() -> Shelf {
  let items : Array[Moment] = @json.from_json(@json.parse(room_read("moments"))) catch {
    _ => []
  }
  { items, query: "", seconds: 20, saved: "", }
}

///|
enum CollectAction {
  Capture(String)
  Find(String)
  Length(String)
  Note(Int32, String)
  Forget(Int32)
  Revisit(Moment)
  Share(String, Bool)
}

///|
fn Moment::words(self : Moment) -> String {
  self.lines
  .map(c => {
    if c.translation == "" {
      c.text
    } else {
      c.text + "\n" + c.translation
    }
  })
  .join("\n")
}

///|
fn Moment::matches(self : Moment, query : String) -> Bool {
  query == "" ||
  (self.name + "\n" + self.note + "\n" + self.words())
  .to_lower()
  .contains(query.to_lower())
}

///|
fn Moment::range(self : Moment) -> String {
  film_time(self.start) + " – " + film_time(self.end)
}

///|
fn make_moment(m : Model, start : Int32, end : Int32, still : String) -> Moment {
  let cues = merge_live(watch_lines(m), m.watch.live)
  {
    key: if selected_audio(m) {
      "url:" + m.watch.proxy
    } else {
      m.room.key
    },
    name: m.player_file_name,
    duration: media_ms(true),
    start,
    end,
    still,
    note: "",
    lines: cues.filter(c => c.end > start && c.start < end),
  }
}

///|
fn moments_text(items : Array[Moment], timed : Bool) -> String {
  if items.is_empty() {
    return ""
  }
  let sorted = items.copy()
  sorted.sort_by((a, b) => a.start.compare(b.start))
  if timed {
    let cues = sorted.mapi((i, p) => LineCue::{
      id: i + 1,
      start: p.start,
      end: p.end,
      text: if p.words() == "" && p.note == "" {
        p.name
      } else {
        (p.words() + "\n" + p.note).trim().to_owned()
      },
      translation: "",
    })
    return subtitles(cues, false)
  }
  let lines = ["# " + sorted[0].name, "Source: " + sorted[0].key]
  for p in sorted {
    lines.push("## " + p.range())
    if p.words() != "" {
      lines.push("> " + p.words().replace_all(old="\n", new="\n> "))
    }
    if p.note != "" {
      lines.push(p.note)
    }
  }
  lines.join("\n\n") + "\n"
}

///|
fn moment_open(
  send : @rabbita.Emit[Msg],
  m : Model,
  p : Moment,
) -> (@rabbita.Cmd, Model) {
  if m.room.key == p.key {
    audition(Json([{ "start": p.start, "end": p.end }]).stringify())
    return (@rabbita.none, m)
  }
  for i, item in m.watch.queue {
    if item.key == p.key {
      let (cmd, next) = queue_update(
        send,
        m,
        SelectItem(i, Some(p.start), true),
      )
      return (cmd, { ..next, watch: { ..next.watch, panel: m.watch.panel, }, })
    }
  }
  if p.key.has_prefix("url:") {
    let (cmd, next) = open_source(send, m, p.key[4:].to_owned(), p.name, None)
    return (
      cmd,
      {
        ..next,
        watch: {
          ..next.watch,
          pending: Some((p.start, true)),
          panel: m.watch.panel,
        },
      },
    )
  }
  processing_error(m, "Reopen " + p.name + " to reconnect this moment.")
}

///|
fn collect_update(
  send : @rabbita.Emit[Msg],
  m : Model,
  a : CollectAction,
) -> (@rabbita.Cmd, Model) {
  let w = m.watch
  let s = w.shelf
  let items = s.items.copy()
  let mut saved = ""
  match a {
    Capture(kind) => {
      let t = media_ms(kind == "whole")
      let start = match kind {
        "whole" => 0
        "marked" => m.room.mark.unwrap_or(0)
        _ => (t - s.seconds * 1000).max(0)
      }
      if m.room.key == "" || t - start < 100 {
        return processing_error(m, "Play at least 0.1 s beyond the start.")
      }
      let p = make_moment(m, start, t, watch_frame(144))
      items.insert(0, p)
      saved = "Saved · " + film_time(t)
    }
    Find(query) => return watch_set(m, { ..w, shelf: { ..s, query, }, })
    Length(v) =>
      return watch_set(m, {
        ..w,
        shelf: { ..s, seconds: @string.parse_int(v) catch { _ => 20 }, },
      })
    Note(i, note) if items.get(i) is Some(p) => items[i] = { ..p, note, }
    Forget(i) if items.get(i) is Some(_) => ignore(items.remove(i))
    Revisit(p) => return moment_open(send, m, p)
    Share(key, timed) => {
      let parts = items.filter(p => p.key == key && p.matches(s.query))
      if parts.get(0) is Some(first) {
        let body = moments_text(parts, timed)
        if timed &&
          (parts.length() > 512 || @utf8.encode(body).length() > 32768) {
          return processing_error(
            m, "Narrow your search for MoonFind: up to 512 excerpts and 32 KiB per SRT.",
          )
        }
        save_text(
          first.name + (if timed { ".moments.srt" } else { ".moments.md" }),
          body,
        )
      }
      return (@rabbita.none, m)
    }
    _ => return (@rabbita.none, m)
  }
  let next = { ..w, shelf: { ..s, items, saved, }, }
  if !room_store("moments", Json(items).stringify()) {
    return processing_error(
      { ..m, watch: next, },
      "Collection is in memory only. Export your notes before closing.",
    )
  }
  watch_set(m, next)
}

///|
fn watch_moments(dispatch : @rabbita.Emit[Msg], m : Model) -> @rabbita.Html {
  let send = dispatch.map(a => Watch(Collect(a)))
  let s = m.watch.shelf
  let keys : Map[String, String] = Map([])
  let rows = []
  for i, p in s.items {
    if !p.matches(s.query) {
      continue
    }
    keys[p.key] = p.name
    rows.push(
      @html.div([
        @html.div(class="cut-tools", [
          if p.still != "" {
            @html.img(src=p.still, width=96, alt="Saved frame")
          } else {
            @html.nothing
          },
          @html.span(p.name),
          @html.button(on_click=send(Revisit(p)), p.range()),
        ]),
        if p.words() != "" {
          @html.p(
            attrs=@html.Attrs::build().style("white-space", "pre-line"),
            p.words(),
          )
        } else {
          @html.nothing
        },
        @html.div(class="cut-tools", [
          @html.input(
            placeholder="Moment note",
            value=p.note,
            on_input=send.map(v => Note(i, v)),
          ),
          @html.button(
            on_click=dispatch(Watch(Sequence(Insert(p)))),
            "Add to reel",
          ),
          @html.button(on_click=send(Forget(i)), "Remove"),
        ]),
      ]),
    )
  }
  @html.div([
    @html.div(class="cut-tools", [
      @html.label(class="player-setting", [
        @html.span("Look back"),
        @html.select(
          on_change=send.map(v => Length(v)),
          [15, 20, 30].map(t => {
            @html.option(
              value=t.to_string(),
              selected=s.seconds == t,
              t.to_string() + " s",
            )
          }),
        ),
      ]),
      if m.room.key != "" {
        @html.button(on_click=send(Capture("whole")), "Keep full source")
      } else {
        @html.nothing
      },
      if m.room.mark is Some(_) {
        @html.button(on_click=send(Capture("marked")), "Keep from mark")
      } else {
        @html.nothing
      },
    ]),
    if s.items.is_empty() {
      @html.p("Press B during playback to keep a moment.")
    } else {
      @html.div([
        @html.input(
          input_type=@html.Search,
          placeholder="Search sources, captions and notes",
          value=s.query,
          on_input=send.map(v => Find(v)),
        ),
        if rows.is_empty() {
          @html.p("No matching moments.")
        } else {
          @html.div(class="cut-rows", rows)
        },
        if !rows.is_empty() {
          let outputs = []
          for key, name in keys {
            outputs.push(
              @html.div(class="cut-tools", [
                @html.span(name),
                @html.button(
                  on_click=send(Share(key, false)),
                  "MoonBook Markdown",
                ),
                @html.button(on_click=send(Share(key, true)), "MoonFind SRT"),
              ]),
            )
          }
          @html.details([
            @html.summary("Export matching moments"),
            @html.div(outputs),
          ])
        } else {
          @html.nothing
        },
      ])
    },
  ])
}
