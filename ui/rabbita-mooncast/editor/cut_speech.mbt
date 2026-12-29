///|
#derive(ToJson, FromJson, Debug, Eq)
struct SpeechPass {
  start : Int32
  cursor : Int32
  end : Int32
  engine : String
  language : String
  blanks : Array[Int32]
  suggestions : Array[LineCue]
}

///|
fn SpeechPass::begin(
  start : Int32,
  end : Int32,
  engine : String,
  language : String,
) -> SpeechPass {
  { start, cursor: start, end, engine, language, blanks: [], suggestions: [], }
}

///|
fn Assembly::heard(
  self : Assembly,
  start : Int32,
  end : Int32,
  text : String,
  translation : String,
) -> Assembly {
  guard self.speech is Some(pass) &&
    pass.cursor == start &&
    end == pass.end.min(start + 8000) else {
    return self
  }
  let advanced = { ..pass, cursor: end, }
  if text.is_blank() {
    return {
      ..self,
      speech: Some({ ..advanced, blanks: [..pass.blanks, start], }),
    }
  }
  let cue : LineCue = {
    id: self.cues.length() + 1,
    start,
    end,
    text,
    translation,
  }
  if self.cues.any(c => c.start < end && c.end > start) {
    return {
      ..self,
      speech: Some({ ..advanced, suggestions: [..pass.suggestions, cue], }),
    }
  }
  let cues = [..self.cues, cue]
  if self.cues.last() is Some(c) && c.start > start {
    cues.sort_by((a, b) => a.start.compare(b.start))
  }
  { ..self, cues, speech: Some(advanced), }
}

///|
fn speech_panel(
  send : @rabbita.Emit[CutAction],
  room : CutRoom,
  target : String,
) -> @rabbita.Html {
  let pass = room.draft.speech
  @html.details([
    @html.summary("Generate transcript"),
    @html.p(
      "Process a cached local copy in 8-second windows. Timing is approximate. Translation uses the selected Player language.",
    ),
    @html.div(class="cut-tools", [
      @html.select(
        attrs=@html.Attrs::build().aria_label("Speech model"),
        on_change=send.map(v => Engine(v)),
        [
          @html.option(
            value="whisper",
            selected=room.engine == "whisper",
            "Whisper",
          ),
          @html.option(value="qwen", selected=room.engine == "qwen", "Qwen ASR"),
          @html.option(
            value="whisper-local",
            selected=room.engine == "whisper-local",
            "Whisper + Ollama",
          ),
        ],
      ),
      @html.span("Translation: " + target),
      if room.job.action == "render" {
        @html.small("Wait for export to finish.")
      } else if room.job.action != "" {
        @html.div(class="cut-tools", [
          @html.span(room.job.progress),
          @html.button(on_click=send(CancelTask), "Pause"),
        ])
      } else if pass is Some(p) && p.cursor < p.end {
        @html.button(
          on_click=send(RunTask("speech")),
          "Resume " + p.engine + " · " + p.language,
        )
      } else {
        @html.div(class="cut-tools", [
          @html.button(
            on_click=send(StartSpeech(false)),
            "Transcribe full source",
          ),
          if room.mark is Some(_) {
            @html.button(
              on_click=send(StartSpeech(true)),
              "Transcribe from mark to here",
            )
          } else {
            @html.nothing
          },
        ])
      },
    ]),
    if pass is Some(p) {
      @html.div([
        @html.p(
          film_time(p.start) +
          " – " +
          film_time(p.cursor) +
          " of " +
          film_time(p.end) +
          " · " +
          p.blanks.length().to_string() +
          (if p.blanks.length() == 1 {
            " window without text"
          } else {
            " windows without text"
          }),
        ),
        if !p.blanks.is_empty() {
          @html.div(
            class="cut-tools",
            p.blanks
            .iter()
            .take(20)
            .map(t => {
              @html.button(
                on_click=send(
                  ListenLine({
                    id: 0,
                    start: t,
                    end: (t + 8000).min(p.end),
                    text: "",
                    translation: "",
                  }),
                ),
                "Check " + film_time(t),
              )
            })
            .to_array(),
          )
        } else {
          @html.nothing
        },
        if !p.suggestions.is_empty() {
          @html.details(
            [
              @html.summary("Compare overlapping speech · originals retained"),
              ..p.suggestions.map(c => {
                @html.p(
                  film_time(c.start) + " · " + c.text + " " + c.translation,
                )
              }),
            ],
          )
        } else {
          @html.nothing
        },
      ])
    } else {
      @html.nothing
    },
  ])
}
