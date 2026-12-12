///|
fn cut_toolbar(dispatch : @rabbita.Emit[Msg], room : CutRoom) -> @rabbita.Html {
  let send = dispatch.map(a => Cut(a))
  @html.div(class="cut-tools", [
    if room.key == "" {
      @html.span("Checking source…")
    } else {
      @html.div(class="cut-tools", [
        @html.button(on_click=send(Mark), "Mark in"),
        if room.mark is Some(t) {
          @html.button(
            class="primary",
            on_click=send(Take),
            "Add from " + film_time(t),
          )
        } else {
          @html.button(on_click=send(Whole), "Use full length")
        },
        @html.button(
          on_click=send(Expand),
          if room.expanded {
            "Hide draft"
          } else {
            "Transcript & rough cut (" +
            room.draft.parts.length().to_string() +
            ")"
          },
        ),
        if !room.history.is_empty() {
          @html.button(on_click=send(UndoCut), "Undo")
        } else {
          @html.nothing
        },
        if room.file is Some(_) && room.draft.parts.is_empty() {
          @html.small(
            "Draft saves references here. Reopen the same file to resume.",
          )
        } else {
          @html.nothing
        },
      ])
    },
    if room.error != "" {
      @html.p(
        class="error-text",
        attrs=@html.Attrs::build().role("alert"),
        room.error,
      )
    } else {
      @html.nothing
    },
  ])
}

///|
fn cut_panel(
  dispatch : @rabbita.Emit[Msg],
  room : CutRoom,
  target : String,
) -> @rabbita.Html {
  let send = dispatch.map(a => Cut(a))
  let parts = room.draft.parts
  @html.section(class="cut-panel", [
    transcript_panel(send, room),
    speech_panel(send, room, target),
    choice_panel(send, room),
    review_panel(send, room),
    preset_panel(send, room),
    if parts.is_empty() {
      @html.p("Mark the start, then seek to the end and add the selection.")
    } else {
      @html.div(class="cut-tools", [
        @html.button(
          class="primary",
          on_click=send(PreviewAll),
          "Play rough cut",
        ),
        @html.button(on_click=send(StopPreview), "Return to source"),
        cut_export(send, room),
        @html.span(
          film_time(parts.fold(init=0, fn(t, p) { t + p.end - p.start })),
        ),
      ])
    },
    @html.div(
      class="cut-rows",
      Map::from_array(
        parts.mapi((i, p) => {
          let attrs = @html.Attrs::build()
            .draggable("true")
            .on_dragstart(_ => send(DragPart(Some(i))))
            .on_dragover(event => {
              event.prevent_default()
              @rabbita.none
            })
            .on_dragend(_ => send(DragPart(None)))
            .on_drop(event => {
              event.prevent_default()
              send(DropPart(i))
            })
          (
            p.id.to_string(),
            @html.div(class="cut-tools cut-occurrence", attrs~, [
              @html.span(
                class="cut-position",
                attrs=@html.Attrs::build().title("Drag to reorder"),
                (i + 1).to_string(),
              ),
              @html.button(
                on_click=send(Listen(i)),
                film_time(p.start) + " – " + film_time(p.end),
              ),
              @html.input(
                value=p.note,
                placeholder="Note",
                on_input=send.map(v => Annotate(i, v)),
              ),
              @html.button(
                disabled=i == 0,
                on_click=send(MovePart(i, i - 1)),
                "Earlier",
              ),
              @html.button(
                disabled=i + 1 == parts.length(),
                on_click=send(MovePart(i, i + 1)),
                "Later",
              ),
              @html.details([
                @html.summary(if p.locked { "Locked" } else { "Options" }),
                @html.div(class="cut-tools", [
                  @html.button(on_click=send(RepeatPart(i)), "Repeat"),
                  @html.button(
                    on_click=send(LockPart(i)),
                    if p.locked {
                      "Unlock"
                    } else {
                      "Lock for suggestions"
                    },
                  ),
                  @html.button(on_click=send(RemovePart(i)), "Remove"),
                ]),
              ]),
              occurrence_words(send, room.draft, i, p),
            ]),
          )
        }),
      ),
    ),
  ])
}
