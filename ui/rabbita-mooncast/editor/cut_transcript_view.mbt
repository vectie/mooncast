///|
fn transcript_panel(
  send : @rabbita.Emit[CutAction],
  room : CutRoom,
) -> @rabbita.Html {
  let cues = room.draft.cues
  let query = room.search.to_lower()
  let affected = if room.search.is_blank() {
    0
  } else {
    cues.iter().filter(c => c.text.contains(room.search)).count()
  }
  let matches = if query == "" {
    cues
  } else {
    cues.filter(c => {
      c.text.to_lower().contains(query) ||
      c.translation.to_lower().contains(query)
    })
  }
  let offset = room.page.min((matches.length() - 1).max(0) / 20) * 20
  @html.div([
    @html.div(class="cut-tools", [
      @html.label(class="player-open-file", [
        @html.span(
          if cues.is_empty() {
            "Import transcript"
          } else {
            "Replace transcript"
          },
        ),
        @html.input(
          id="cut-import",
          input_type=@html.File,
          accept=".srt,.vtt,.json,.tsv,.txt",
          on_change=send.map(_ => LoadLines),
        ),
      ]),
      if cues.is_empty() {
        @html.small("SRT, VTT, Whisper or region labels")
      } else {
        @html.div(class="cut-tools", [
          @html.input(
            input_type=@html.Search,
            placeholder="Search transcript",
            value=room.search,
            on_input=send.map(v => FindLine(v)),
          ),
          @html.button(on_click=send(CurrentLine), "At playhead"),
          @html.details([
            @html.summary("Download subtitles"),
            @html.div(class="cut-tools", [
              @html.button(
                on_click=send(DownloadLines(false, false)),
                "Source SRT",
              ),
              @html.button(
                on_click=send(DownloadLines(false, true)),
                "Source VTT",
              ),
              if !room.draft.parts.is_empty() {
                @html.div(class="cut-tools", [
                  @html.button(
                    on_click=send(DownloadLines(true, false)),
                    "Cut SRT",
                  ),
                  @html.button(
                    on_click=send(DownloadLines(true, true)),
                    "Cut VTT",
                  ),
                ])
              } else {
                @html.nothing
              },
            ]),
          ]),
        ])
      },
    ]),
    if !cues.is_empty() && matches.is_empty() {
      @html.p("No matches. Try a shorter phrase.")
    } else {
      @html.nothing
    },
    if affected > 0 {
      @html.details([
        @html.summary(
          "Replace exact text in " + affected.to_string() + " source cues",
        ),
        @html.div(class="cut-tools", [
          @html.input(
            value=room.replacement,
            placeholder="Replacement",
            on_input=send.map(v => ReplaceWith(v)),
          ),
          @html.button(
            on_click=send(ReplaceTerms),
            disabled=room.replacement.is_blank(),
            "Replace and clear affected translations",
          ),
        ]),
      ])
    } else {
      @html.nothing
    },
    if matches.length() > 20 {
      @html.div(class="cut-tools", [
        @html.button(
          disabled=offset == 0,
          on_click=send(PageLines(offset / 20 - 1)),
          "Previous",
        ),
        @html.span(
          (offset + 1).to_string() +
          " – " +
          (offset + 20).min(matches.length()).to_string() +
          " of " +
          matches.length().to_string(),
        ),
        @html.button(
          disabled=offset + 20 >= matches.length(),
          on_click=send(PageLines(offset / 20 + 1)),
          "Next",
        ),
      ])
    } else {
      @html.nothing
    },
    @html.div(
      class="cut-rows",
      matches[offset:(offset + 20).min(matches.length())]
      .iter()
      .map(c => {
        @html.div(class="cut-tools", [
          @html.button(on_click=send(ListenLine(c)), film_time(c.start)),
          @html.input(
            value=c.text,
            attrs=@html.Attrs::build().aria_label("Source text"),
            on_change=send.map(v => Correct(c.id, v, false)),
          ),
          @html.input(
            value=c.translation,
            placeholder="Translation",
            on_change=send.map(v => Correct(c.id, v, true)),
          ),
          @html.button(on_click=send(TakeLine(c)), "Add to cut"),
          @html.details([
            @html.summary("Timing"),
            @html.div(class="cut-tools", [
              @html.button(
                on_click=send(NudgeLine(c.id, -100)),
                "100 ms earlier",
              ),
              @html.button(on_click=send(NudgeLine(c.id, 100)), "100 ms later"),
              @html.button(on_click=send(LoopLine(c)), "Loop"),
              @html.button(on_click=send(StopPreview), "Stop"),
              if room.anchor is Some(a) {
                @html.button(
                  on_click=send(EndRange(c)),
                  "Include pauses from " + film_time(a.start),
                )
              } else {
                @html.button(on_click=send(StartRange(c)), "Start a range")
              },
            ]),
          ]),
        ])
      })
      .to_array(),
    ),
  ])
}

///|
fn occurrence_words(
  send : @rabbita.Emit[CutAction],
  draft : Assembly,
  i : Int32,
  p : Passage,
) -> @rabbita.Html {
  let cues = draft.cues
    .iter()
    .filter(c => c.start < p.end && c.end > p.start)
    .take(21)
    .to_array()
  if cues.is_empty() {
    return @html.nothing
  }
  if cues.length() > 20 {
    return @html.small("Edit long passages in the source transcript.")
  }
  @html.details(
    [
      @html.summary("Edit this use"),
      ..cues.map(c => {
        @html.label([
          @html.span(c.text),
          @html.input(
            value=p.overrides.get(c.id.to_string()).unwrap_or(""),
            placeholder="Use source text",
            on_input=send.map(v => Override(i, c.id, v)),
          ),
        ])
      }),
    ],
  )
}
