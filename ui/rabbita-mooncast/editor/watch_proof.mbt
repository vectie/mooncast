///|
struct Proof {
  line : LineCue?
  candidate : String
  translation : String
  speaker : String
  words : Array[LineCue]
  busy : Bool
  error : String
  memory : Map[String, String]
}

///|
fn Proof::new() -> Proof {
  let memory : Map[String, String] = @json.from_json(
    @json.parse(room_read("correction-memory")),
  ) catch {
    _ => {}
  }
  {
    line: None,
    candidate: "",
    translation: "",
    speaker: "",
    words: [],
    busy: false,
    error: "",
    memory,
  }
}

///|
enum ProofAction {
  Pick(Int32)
  Edit(String, String)
  Request(String)
  Reply(String, Int32, Result[Json, Error])
  Apply(Bool)
}

///|
fn field(
  label : String,
  value : String,
  edit : @rabbita.Emit[String],
) -> @rabbita.Html {
  @html.label(class="player-setting", [
    @html.span(label),
    @html.input(
      value~,
      on_input=edit,
      attrs=@html.Attrs::build().style("min-width", "0").style("width", "100%"),
    ),
  ])
}

///|
fn speaker_key(m : Model, t : Int32) -> String {
  m.room.key + ":speaker:\{t}"
}

///|
fn proof_update(
  send : @rabbita.Emit[Msg],
  m : Model,
  event : ProofAction,
) -> (@rabbita.Cmd, Model) {
  let p = m.watch.proof
  let set = fn(proof) { watch_set(m, { ..m.watch, proof, }) }
  let cues = watch_lines(m)
  if event is Pick(t) {
    let at = if t < 0 { media_ms(false) } else { t }
    guard option_or(cues.iter().find_first(c => c.end > at), cues.last())
      is Some(c) else {
      return (@rabbita.none, m)
    }
    watch_seek(c.start)
    let speaker = room_read(speaker_key(m, c.start))
    let candidate = p.memory.get(c.text).unwrap_or(c.text)
    return set({
      ..p,
      line: Some(c),
      speaker,
      candidate,
      translation: if candidate == c.text {
        c.translation
      } else {
        ""
      },
      words: [],
      busy: false,
      error: "",
    })
  }
  guard p.line is Some(c) else { return (@rabbita.none, m) }
  match event {
    Pick(_) => (@rabbita.none, m)
    Edit("speaker", speaker) => set({ ..p, speaker, })
    Edit("translation", translation) => set({ ..p, translation, })
    Edit(_, candidate) => set({ ..p, candidate, translation: "", })
    Apply(remember) => {
      let memory = p.memory.copy()
      if remember && c.text != p.candidate {
        memory[c.text] = p.candidate
        ignore(room_store("correction-memory", Json(memory).stringify()))
      }
      ignore(room_store(speaker_key(m, c.start), p.speaker))
      let replacement = { ..c, text: p.candidate, translation: p.translation, }
      let draft = m.room.draft
      let changed = if draft.cues.any(x => x.start == c.start) {
        draft.cues.map(x => if x.start == c.start { replacement } else { x })
      } else {
        merge_live(draft.cues, [replacement])
      }
      let room = save_room(m.room.commit_edit({ ..draft, cues: changed, }))
      let next = {
        ..m,
        room,
        watch: {
          ..m.watch,
          proof: { ..p, memory, error: "Saved to transcript.", },
        },
      }
      display_lines(watch_lines(next), m.watch.reading)
      (@rabbita.none, next)
    }
    Request(action) => {
      let context = cues
        .filter(x => {
          x.start != c.start && x.end > c.start - 7000 && x.start < c.end + 7000
        })
        .map(x => x.text)
        .join(" / ")
      let body : Json = {
        "action": action,
        "source": listen_source(m),
        "text": p.candidate,
        "context": context,
        "start": c.start,
        "end": c.end.min(c.start + 8000),
        "engine": m.player_captions.engine,
        "target": m.player_captions.target,
      }
      (
        @http.post("/api/player/phrase")
        .with_json(body)
        .expect_json(r => send(Watch(CheckLine(Reply(m.room.key, c.start, r))))),
        { ..m, watch: { ..m.watch, proof: { ..p, busy: true, error: "", }, }, },
      )
    }
    Reply(key, t, r) => {
      if key != m.room.key || c.start != t || !p.busy {
        return (@rabbita.none, m)
      }
      let p = { ..p, busy: false, }
      match r {
        Ok(
          { "text": String(candidate), "translation": String(translation), .. },
        ) =>
          if cues.any(x => {
              x.start != c.start &&
              x.text.length() > 5 &&
              candidate.contains(x.text) &&
              !p.candidate.contains(x.text)
            }) {
            set({
              ..p,
              error: "The suggestion included another line. Kept the current text.",
            })
          } else {
            set({ ..p, candidate, translation, })
          }
        Ok({ "srt": String(srt), .. }) => {
          let words = word_times(srt, c.end - c.start)
          set({
            ..p,
            words,
            error: if words.is_empty() {
              "No word times returned."
            } else {
              ""
            },
          })
        }
        Ok({ "error": String(error), .. }) => set({ ..p, error, })
        _ => set({ ..p, error: "Could not review this phrase.", })
      }
    }
  }
}

///|
fn proof_controls(send : @rabbita.Emit[Msg], m : Model) -> @rabbita.Html {
  let p = m.watch.proof
  if watch_lines(m).is_empty() {
    return @html.nothing
  }
  let go = send.map(a => Watch(CheckLine(a)))
  let button = fn(a, label) {
    @html.button(on_click=go(a), disabled=p.busy, label)
  }
  @html.div([
    button(Pick(-1), "Review current line"),
    if p.line is Some(c) {
      let hint = m.watch.ahead.lines
        .iter()
        .find_first(l => l.start == c.start)
        .map(l => l.pitch)
        .unwrap_or(0)
      @html.div([
        @html.p(film_time(c.start) + " · " + c.text),
        field("Suggested", p.candidate, go.map(v => Edit("text", v))),
        field("Translation", p.translation, go.map(v => Edit("translation", v))),
        field(
          if hint == 0 {
            "Speaker"
          } else {
            "Speaker · \{hint} Hz"
          },
          p.speaker,
          go.map(v => Edit("speaker", v)),
        ),
        @html.div(class="cut-tools", [
          button(Pick(c.end), "Next line"),
          button(Request("correct"), "Use context"),
          button(Request("retry"), "Listen again"),
          if m.player_captions.target != "off" {
            button(Request("translate"), "Retranslate")
          } else {
            @html.nothing
          },
          button(Request("words"), "Word times"),
          button(Apply(false), "Apply"),
          if p.candidate != c.text {
            button(Apply(true), "Apply & remember")
          } else {
            @html.nothing
          },
        ]),
        @html.div(
          class="cut-tools",
          p.words.map(x => {
            @html.button(on_click=send(Watch(Jump(c.start + x.start))), x.text)
          }),
        ),
        if p.busy {
          @html.p("Listening…")
        } else if p.error != "" {
          @html.p(p.error)
        } else {
          @html.nothing
        },
      ])
    } else {
      @html.nothing
    },
  ])
}

///|
// Whisper emits empty boundary tokens. Keep valid word offsets in the
// source clock without weakening the stricter subtitle import path.
fn word_times(srt : String, duration : Int32) -> Array[LineCue] {
  let words = []
  for block in srt.replace_all(old="\r", new="").split("\n\n") {
    if !block.contains("-->") {
      continue
    }
    let lines = parse_lines(block.trim().to_owned(), duration) catch {
      _ => continue
    }
    for line in lines {
      words.push({ ..line, id: words.length() + 1, })
    }
  }
  words
}
