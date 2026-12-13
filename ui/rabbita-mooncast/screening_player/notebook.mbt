///|
/// Manage local review notes, issue navigation, merge previews and revision history.
fn install_notebook(
  data : Ref[@bridge.V],
  video : Ref[@bridge.V],
  range_start : Ref[@bridge.V],
  range_end : Ref[@bridge.V],
  media_end : Ref[@bridge.V],
  valid_range : Ref[@bridge.V],
  stop_repeat : Ref[@bridge.V],
  clock : Ref[@bridge.V],
  seek : Ref[@bridge.V],
  note_list : @bridge.V,
) -> Unit {
  let note_status : Ref[@bridge.V] = Ref(@bridge.missing)
  let note_text : Ref[@bridge.V] = Ref(@bridge.missing)
  let note_anchor : Ref[@bridge.V] = Ref(@bridge.missing)
  let note_save : Ref[@bridge.V] = Ref(@bridge.missing)
  let note_filter : Ref[@bridge.V] = Ref(@bridge.missing)
  let note_search : Ref[@bridge.V] = Ref(@bridge.missing)
  let note_chapter : Ref[@bridge.V] = Ref(@bridge.missing)
  let note_order : Ref[@bridge.V] = Ref(@bridge.missing)
  let note_previous : Ref[@bridge.V] = Ref(@bridge.missing)
  let note_next : Ref[@bridge.V] = Ref(@bridge.missing)
  let note_navigation : Ref[@bridge.V] = Ref(@bridge.missing)
  let brief_scope : Ref[@bridge.V] = Ref(@bridge.missing)
  let brief_button : Ref[@bridge.V] = Ref(@bridge.missing)
  let brief_status : Ref[@bridge.V] = Ref(@bridge.missing)
  let selected_issue : Ref[@bridge.V] = Ref(@bridge.missing)
  let scopes : Ref[@bridge.V] = Ref(@bridge.missing)
  let timeline_compare : Ref[@bridge.V] = Ref(@bridge.missing)
  let matching_notes : Ref[@bridge.V] = Ref(@bridge.missing)
  let adjacent_issue : Ref[@bridge.V] = Ref(@bridge.missing)
  let show_navigation : Ref[@bridge.V] = Ref(@bridge.missing)
  let visit_issue : Ref[@bridge.V] = Ref(@bridge.missing)
  let reset_triage : Ref[@bridge.V] = Ref(@bridge.missing)
  let note_apply : Ref[@bridge.V] = Ref(@bridge.missing)
  let note_merge : Ref[@bridge.V] = Ref(@bridge.missing)
  let note_discard : Ref[@bridge.V] = Ref(@bridge.missing)
  let merge_preview : Ref[@bridge.V] = Ref(@bridge.missing)
  let note_import_status : Ref[@bridge.V] = Ref(@bridge.missing)
  let revision_open : Ref[@bridge.V] = Ref(@bridge.missing)
  let revision_panel : Ref[@bridge.V] = Ref(@bridge.missing)
  let revision_list : Ref[@bridge.V] = Ref(@bridge.missing)
  let revision_status : Ref[@bridge.V] = Ref(@bridge.missing)
  let revision_apply : Ref[@bridge.V] = Ref(@bridge.missing)
  let pending_revision : Ref[@bridge.V] = Ref(@bridge.missing)
  let source : Ref[@bridge.V] = Ref(@bridge.missing)
  let notes : Ref[@bridge.V] = Ref(@bridge.missing)
  let editing : Ref[@bridge.V] = Ref(@bridge.missing)
  let anchor : Ref[@bridge.V] = Ref(@bridge.missing)
  let revision : Ref[@bridge.V] = Ref(@bridge.missing)
  let last_download : Ref[@bridge.V] = Ref(@bridge.missing)
  let import_epoch : Ref[@bridge.V] = Ref(@bridge.missing)
  let pending_import : Ref[@bridge.V] = Ref(@bridge.missing)
  let undo_button : Ref[@bridge.V] = Ref(@bridge.missing)
  let redo_button : Ref[@bridge.V] = Ref(@bridge.missing)
  let history_status : Ref[@bridge.V] = Ref(@bridge.missing)
  let history : Ref[@bridge.V] = Ref(@bridge.missing)
  let history_index : Ref[@bridge.V] = Ref(@bridge.missing)
  let has_draft : Ref[@bridge.V] = Ref(@bridge.missing)
  let show_history : Ref[@bridge.V] = Ref(@bridge.missing)
  let remember_change : Ref[@bridge.V] = Ref(@bridge.missing)
  let restore_history : Ref[@bridge.V] = Ref(@bridge.missing)
  let note_clock : Ref[@bridge.V] = Ref(@bridge.missing)
  let span_label : Ref[@bridge.V] = Ref(@bridge.missing)
  let show_anchor : Ref[@bridge.V] = Ref(@bridge.missing)
  let invalidate_import : Ref[@bridge.V] = Ref(@bridge.missing)
  let reset_editor : Ref[@bridge.V] = Ref(@bridge.missing)
  let changed : Ref[@bridge.V] = Ref(@bridge.missing)
  let button : Ref[@bridge.V] = Ref(@bridge.missing)
  let render_notes : Ref[@bridge.V] = Ref(@bridge.missing)
  let brief_notes : Ref[@bridge.V] = Ref(@bridge.missing)
  let show_brief : Ref[@bridge.V] = Ref(@bridge.missing)
  let brief_escape : Ref[@bridge.V] = Ref(@bridge.missing)
  let brief_excerpt : Ref[@bridge.V] = Ref(@bridge.missing)
  let brief_intersects : Ref[@bridge.V] = Ref(@bridge.missing)
  let brief_context : Ref[@bridge.V] = Ref(@bridge.missing)
  let feedback_brief : Ref[@bridge.V] = Ref(@bridge.missing)
  let validate_notebook : Ref[@bridge.V] = Ref(@bridge.missing)
  let merge_notebooks : Ref[@bridge.V] = Ref(@bridge.missing)
  let clear_revision : Ref[@bridge.V] = Ref(@bridge.missing)
  let revision_choices : Ref[@bridge.V] = Ref(@bridge.missing)
  let show_revision_selection : Ref[@bridge.V] = Ref(@bridge.missing)
  let preview_import : Ref[@bridge.V] = Ref(@bridge.missing)
  timeline_compare.val = @bridge.value((a : @bridge.V, b : @bridge.V) => {
    return @bridge.alternative(
      @bridge.value(
        @bridge.number(@bridge.get(a, "start_ms")) -
        @bridge.number(@bridge.get(b, "start_ms")),
      ),
      () => {
        @bridge.value(
          @bridge.number(@bridge.get(a, "id")) -
          @bridge.number(@bridge.get(b, "id")),
        )
      },
    )
  })
  matching_notes.val = @bridge.value(() => {
    let query : @bridge.V = @bridge.call(
      @bridge.call(@bridge.get(note_search.val, "value"), "trim", []),
      "toLowerCase",
      [],
    )
    let scope : @bridge.V = @bridge.alternative(
      @bridge.get(
        scopes.val,
        @bridge.text(
          @bridge.invoke(@bridge.global("Number"), [
            @bridge.get(note_chapter.val, "value"),
          ]),
        ),
      ),
      () => @bridge.get(scopes.val, @bridge.text(@bridge.value(0))),
    )
    return @bridge.call(notes.val, "filter", [
      @bridge.value((note : @bridge.V) => {
        let status_matches : @bridge.V = @bridge.value(
          !@bridge.truth(
            @bridge.alternative(
              @bridge.and_then(
                @bridge.value(
                  @bridge.equal(
                    @bridge.get(note_filter.val, "value"),
                    @bridge.value("open"),
                  ),
                ),
                () => @bridge.get(note, "resolved"),
              ),
              () => {
                @bridge.and_then(
                  @bridge.value(
                    @bridge.equal(
                      @bridge.get(note_filter.val, "value"),
                      @bridge.value("resolved"),
                    ),
                  ),
                  () => {
                    @bridge.value(!@bridge.truth(@bridge.get(note, "resolved")))
                  },
                )
              },
            ),
          ),
        )
        let in_chapter : @bridge.V = if @bridge.truth(
            @bridge.value(
              @bridge.equal(@bridge.get(note, "end_ms"), @bridge.null_value),
            ),
          ) {
          @bridge.and_then(
            @bridge.value(
              @bridge.number(@bridge.get(note, "start_ms")) >=
              @bridge.number(@bridge.get(scope, "start")),
            ),
            () => {
              @bridge.alternative(
                @bridge.value(
                  @bridge.number(@bridge.get(note, "start_ms")) <
                  @bridge.number(@bridge.get(scope, "end")),
                ),
                () => {
                  @bridge.and_then(
                    @bridge.value(
                      @bridge.equal(
                        @bridge.get(scope, "end"),
                        @bridge.get(data.val, "duration_ms"),
                      ),
                    ),
                    () => {
                      @bridge.value(
                        @bridge.equal(
                          @bridge.get(note, "start_ms"),
                          @bridge.get(scope, "end"),
                        ),
                      )
                    },
                  )
                },
              )
            },
          )
        } else {
          @bridge.and_then(
            @bridge.value(
              @bridge.number(@bridge.get(note, "start_ms")) <
              @bridge.number(@bridge.get(scope, "end")),
            ),
            () => {
              @bridge.value(
                @bridge.number(@bridge.get(note, "end_ms")) >
                @bridge.number(@bridge.get(scope, "start")),
              )
            },
          )
        }
        return @bridge.and_then(
          @bridge.and_then(status_matches, () => in_chapter),
          () => {
            @bridge.call(
              @bridge.call(@bridge.get(note, "text"), "toLowerCase", []),
              "includes",
              [query],
            )
          },
        )
      }),
    ])
  })
  adjacent_issue.val = @bridge.value((direction : @bridge.V) => {
    let ordered : @bridge.V = @bridge.call(
      @bridge.invoke(matching_notes.val, []),
      "sort",
      [timeline_compare.val],
    )
    if @bridge.truth(@bridge.value(!@bridge.truth(selected_issue.val))) {
      return if @bridge.truth(
          @bridge.value(
            @bridge.number(direction) > @bridge.number(@bridge.value(0)),
          ),
        ) {
        @bridge.get(ordered, @bridge.text(@bridge.value(0)))
      } else {
        @bridge.missing
      }
    }
    return if @bridge.truth(
        @bridge.value(
          @bridge.number(direction) > @bridge.number(@bridge.value(0)),
        ),
      ) {
      @bridge.call(ordered, "find", [
        @bridge.value((note : @bridge.V) => {
          @bridge.value(
            @bridge.number(
              @bridge.invoke(timeline_compare.val, [note, selected_issue.val]),
            ) >
            @bridge.number(@bridge.value(0)),
          )
        }),
      ])
    } else {
      @bridge.call(@bridge.call(ordered, "reverse", []), "find", [
        @bridge.value((note : @bridge.V) => {
          @bridge.value(
            @bridge.number(
              @bridge.invoke(timeline_compare.val, [note, selected_issue.val]),
            ) <
            @bridge.number(@bridge.value(0)),
          )
        }),
      ])
    }
  })
  show_navigation.val = @bridge.value(() => {
    @bridge.put(
      note_previous.val,
      "disabled",
      @bridge.value(
        !@bridge.truth(
          @bridge.invoke(adjacent_issue.val, [
            @bridge.value(-@bridge.number(@bridge.value(1))),
          ]),
        ),
      ),
    )
    |> ignore
    @bridge.put(
      note_next.val,
      "disabled",
      @bridge.value(
        !@bridge.truth(@bridge.invoke(adjacent_issue.val, [@bridge.value(1)])),
      ),
    )
    |> ignore
    @bridge.put(
      note_navigation.val,
      "textContent",
      if @bridge.truth(selected_issue.val) {
        @bridge.add(
          @bridge.add(
            @bridge.add(
              @bridge.add(
                @bridge.value("Selected issue #"),
                @bridge.get(selected_issue.val, "id"),
              ),
              @bridge.value(" at "),
            ),
            @bridge.invoke(note_clock.val, [
              @bridge.get(selected_issue.val, "start_ms"),
            ]),
          ),
          @bridge.value(
            ". Previous/next follows matching issues in timeline order; no wrapping.",
          ),
        )
      } else {
        @bridge.value(
          "Choose Next matching issue to begin at the earliest match. Previous/next follows timeline order; no wrapping.",
        )
      },
    )
    |> ignore
    @bridge.missing
  })
  visit_issue.val = @bridge.value((note : @bridge.V) => {
    ({
      selected_issue.val = @bridge.object([
        ("id", @bridge.get(note, "id")),
        ("start_ms", @bridge.get(note, "start_ms")),
      ])
      selected_issue.val
    })
    |> ignore
    @bridge.invoke(stop_repeat.val, []) |> ignore
    @bridge.invoke(seek.val, [@bridge.get(note, "start_ms")]) |> ignore
    @bridge.invoke(render_notes.val, []) |> ignore
    @bridge.missing
  })
  reset_triage.val = @bridge.value(() => {
    ({
      selected_issue.val = @bridge.null_value
      selected_issue.val
    })
    |> ignore
    @bridge.invoke(render_notes.val, []) |> ignore
    @bridge.missing
  })
  has_draft.val = @bridge.value(() => {
    return @bridge.alternative(
      @bridge.alternative(
        @bridge.value(!@bridge.equal(editing.val, @bridge.null_value)),
        () => @bridge.value(!@bridge.equal(anchor.val, @bridge.null_value)),
      ),
      () => {
        @bridge.value(
          !@bridge.equal(@bridge.get(note_text.val, "value"), @bridge.value("")),
        )
      },
    )
  })
  show_history.val = @bridge.value(() => {
    let draft : @bridge.V = @bridge.invoke(has_draft.val, [])
    @bridge.put(
      undo_button.val,
      "disabled",
      @bridge.alternative(
        @bridge.value(@bridge.equal(history_index.val, @bridge.value(0))),
        () => draft,
      ),
    )
    |> ignore
    @bridge.put(
      redo_button.val,
      "disabled",
      @bridge.alternative(
        @bridge.value(
          @bridge.equal(
            history_index.val,
            @bridge.value(
              @bridge.number(@bridge.get(history.val, "length")) -
              @bridge.number(@bridge.value(1)),
            ),
          ),
        ),
        () => draft,
      ),
    )
    |> ignore
    @bridge.put(
      undo_button.val,
      "textContent",
      if @bridge.truth(history_index.val) {
        @bridge.add(
          @bridge.value("Undo: "),
          @bridge.get(
            @bridge.get(history.val, @bridge.text(history_index.val)),
            "label",
          ),
        )
      } else {
        @bridge.value("Undo notebook change")
      },
    )
    |> ignore
    @bridge.put(
      redo_button.val,
      "textContent",
      if @bridge.truth(
          @bridge.value(
            @bridge.number(history_index.val) <
            @bridge.number(
              @bridge.value(
                @bridge.number(@bridge.get(history.val, "length")) -
                @bridge.number(@bridge.value(1)),
              ),
            ),
          ),
        ) {
        @bridge.add(
          @bridge.value("Redo: "),
          @bridge.get(
            @bridge.get(
              history.val,
              @bridge.text(@bridge.add(history_index.val, @bridge.value(1))),
            ),
            "label",
          ),
        )
      } else {
        @bridge.value("Redo notebook change")
      },
    )
    |> ignore
    @bridge.put(
      history_status.val,
      "textContent",
      @bridge.add(
        @bridge.add(
          @bridge.add(
            @bridge.add(
              @bridge.add(history_index.val, @bridge.value(" undo / ")),
              @bridge.value(
                @bridge.number(
                  @bridge.value(
                    @bridge.number(@bridge.get(history.val, "length")) -
                    @bridge.number(history_index.val),
                  ),
                ) -
                @bridge.number(@bridge.value(1)),
              ),
            ),
            @bridge.value(" redo steps retained. "),
          ),
          if @bridge.truth(draft) {
            @bridge.value("Save or Cancel edit before using history. ")
          } else {
            @bridge.value("")
          },
        ),
        @bridge.value(
          "Session only; up to 20 changes and 8 MiB of serialized UTF-16 history. Downloads and editor drafts are not restored.",
        ),
      ),
    )
    |> ignore
    @bridge.missing
  })
  remember_change.val = @bridge.value((label : @bridge.V) => {
    let json : @bridge.V = @bridge.call(@bridge.global("JSON"), "stringify", [
      notes.val,
    ])
    if @bridge.truth(
        @bridge.value(
          @bridge.equal(
            json,
            @bridge.get(
              @bridge.get(history.val, @bridge.text(history_index.val)),
              "json",
            ),
          ),
        ),
      ) {
      return @bridge.missing
    }
    ({
      history.val = @bridge.call(history.val, "slice", [
        @bridge.value(0),
        @bridge.add(history_index.val, @bridge.value(1)),
      ])
      history.val
    })
    |> ignore
    @bridge.call(history.val, "push", [
      @bridge.object([("json", json), ("label", label)]),
    ])
    |> ignore
    let mut units : @bridge.V = @bridge.call(history.val, "reduce", [
      @bridge.value((total : @bridge.V, state : @bridge.V) => {
        @bridge.add(total, @bridge.get(@bridge.get(state, "json"), "length"))
      }),
      @bridge.value(0),
    ])
    while @bridge.truth(
            @bridge.alternative(
              @bridge.value(
                @bridge.number(@bridge.get(history.val, "length")) >
                @bridge.number(@bridge.value(21)),
              ),
              () => {
                @bridge.and_then(
                  @bridge.value(
                    @bridge.number(units) >
                    @bridge.number(
                      @bridge.value(
                        @bridge.number(
                          @bridge.value(
                            @bridge.number(@bridge.value(4)) *
                            @bridge.number(@bridge.value(1024)),
                          ),
                        ) *
                        @bridge.number(@bridge.value(1024)),
                      ),
                    ),
                  ),
                  () => {
                    @bridge.value(
                      @bridge.number(@bridge.get(history.val, "length")) >
                      @bridge.number(@bridge.value(1)),
                    )
                  },
                )
              },
            ),
          ) {
      ({
        units = @bridge.value(
          @bridge.number(units) -
          @bridge.number(
            @bridge.get(
              @bridge.get(@bridge.call(history.val, "shift", []), "json"),
              "length",
            ),
          ),
        )
        units
      })
      |> ignore
    }
    ({
      history_index.val = @bridge.value(
        @bridge.number(@bridge.get(history.val, "length")) -
        @bridge.number(@bridge.value(1)),
      )
      history_index.val
    })
    |> ignore
    @bridge.missing
  })
  restore_history.val = @bridge.value((direction : @bridge.V) => {
    if @bridge.truth(@bridge.invoke(has_draft.val, [])) {
      @bridge.invoke(show_history.val, []) |> ignore
      return @bridge.missing
    }
    let next : @bridge.V = @bridge.add(history_index.val, direction)
    if @bridge.truth(
        @bridge.alternative(
          @bridge.value(@bridge.number(next) < @bridge.number(@bridge.value(0))),
          () => {
            @bridge.value(
              @bridge.number(next) >=
              @bridge.number(@bridge.get(history.val, "length")),
            )
          },
        ),
      ) {
      return @bridge.missing
    }
    let label : @bridge.V = if @bridge.truth(
        @bridge.value(
          @bridge.number(direction) < @bridge.number(@bridge.value(0)),
        ),
      ) {
      @bridge.get(
        @bridge.get(history.val, @bridge.text(history_index.val)),
        "label",
      )
    } else {
      @bridge.get(@bridge.get(history.val, @bridge.text(next)), "label")
    }
    ({
      notes.val = @bridge.call(@bridge.global("JSON"), "parse", [
        @bridge.get(@bridge.get(history.val, @bridge.text(next)), "json"),
      ])
      notes.val
    })
    |> ignore
    ({
      history_index.val = next
      history_index.val
    })
    |> ignore
    if @bridge.truth(selected_issue.val) {
      let note : @bridge.V = @bridge.call(notes.val, "find", [
        @bridge.value((note : @bridge.V) => {
          @bridge.value(
            @bridge.equal(
              @bridge.get(note, "id"),
              @bridge.get(selected_issue.val, "id"),
            ),
          )
        }),
      ])
      ({
        selected_issue.val = if @bridge.truth(note) {
          @bridge.object([
            ("id", @bridge.get(note, "id")),
            ("start_ms", @bridge.get(note, "start_ms")),
          ])
        } else {
          @bridge.null_value
        }
        selected_issue.val
      })
      |> ignore
    }
    ({
      revision.val = @bridge.add(revision.val, @bridge.value(1))
      revision.val
    })
    |> ignore
    @bridge.invoke(invalidate_import.val, []) |> ignore
    @bridge.put(note_import_status.val, "textContent", @bridge.value(""))
    |> ignore
    @bridge.invoke(render_notes.val, [
      @bridge.add(
        @bridge.add(
          if @bridge.truth(
              @bridge.value(
                @bridge.number(direction) < @bridge.number(@bridge.value(0)),
              ),
            ) {
            @bridge.value("Undid ")
          } else {
            @bridge.value("Redid ")
          },
          label,
        ),
        @bridge.value(
          ". Saved notebook notes restored; existing downloaded files are unchanged. Download again to keep this state.",
        ),
      ),
    ])
    |> ignore
    @bridge.missing
  })
  note_clock.val = @bridge.value((ms : @bridge.V) => {
    return @bridge.add(
      @bridge.add(@bridge.invoke(clock.val, [ms]), @bridge.value(".")),
      @bridge.call(
        @bridge.invoke(@bridge.global("String"), [
          @bridge.value(
            @bridge.number(ms) % @bridge.number(@bridge.value(1000)),
          ),
        ]),
        "padStart",
        [@bridge.value(3), @bridge.value("0")],
      ),
    )
  })
  span_label.val = @bridge.value((note : @bridge.V) => {
    return @bridge.add(
      @bridge.invoke(note_clock.val, [@bridge.get(note, "start_ms")]),
      if @bridge.truth(
          @bridge.value(
            @bridge.equal(@bridge.get(note, "end_ms"), @bridge.null_value),
          ),
        ) {
        @bridge.value("")
      } else {
        @bridge.add(
          @bridge.value("–"),
          @bridge.invoke(note_clock.val, [@bridge.get(note, "end_ms")]),
        )
      },
    )
  })
  show_anchor.val = @bridge.value(() => {
    @bridge.put(
      note_anchor.val,
      "textContent",
      if @bridge.truth(anchor.val) {
        @bridge.add(
          @bridge.value("Note at "),
          @bridge.invoke(span_label.val, [anchor.val]),
        )
      } else {
        @bridge.value(
          "Capture a position or the marked A–B range before saving a note.",
        )
      },
    )
    |> ignore
    @bridge.put(
      note_save.val,
      "textContent",
      if @bridge.truth(
          @bridge.value(@bridge.equal(editing.val, @bridge.null_value)),
        ) {
        @bridge.value("Add note")
      } else {
        @bridge.value("Save note changes")
      },
    )
    |> ignore
    @bridge.invoke(show_revision_selection.val, []) |> ignore
    @bridge.invoke(show_history.val, []) |> ignore
    @bridge.missing
  })
  invalidate_import.val = @bridge.value(() => {
    @bridge.invoke(clear_revision.val, []) |> ignore
    @bridge.put(revision_open.val, "disabled", @bridge.value(true)) |> ignore
    ({
      pending_import.val = @bridge.null_value
      pending_import.val
    })
    |> ignore
    @bridge.put(note_apply.val, "disabled", @bridge.value(true)) |> ignore
    @bridge.put(note_merge.val, "disabled", @bridge.value(true)) |> ignore
    @bridge.put(note_discard.val, "disabled", @bridge.value(true)) |> ignore
    @bridge.call(merge_preview.val, "replaceChildren", []) |> ignore
    ({
      import_epoch.val = @bridge.add(import_epoch.val, @bridge.value(1))
      import_epoch.val
    })
    |> ignore
    @bridge.missing
  })
  reset_editor.val = @bridge.value(() => {
    ({
      editing.val = @bridge.null_value
      editing.val
    })
    |> ignore
    ({
      anchor.val = @bridge.null_value
      anchor.val
    })
    |> ignore
    @bridge.put(note_text.val, "value", @bridge.value("")) |> ignore
    @bridge.invoke(show_anchor.val, []) |> ignore
    @bridge.missing
  })
  changed.val = @bridge.value((message : @bridge.V, arg_1 : @bridge.V) => {
    let label : @bridge.V = @bridge.defaulted(arg_1, () => {
      @bridge.value("Saved notebook change")
    })
    @bridge.invoke(remember_change.val, [label]) |> ignore
    ({
      revision.val = @bridge.add(revision.val, @bridge.value(1))
      revision.val
    })
    |> ignore
    @bridge.invoke(invalidate_import.val, []) |> ignore
    @bridge.put(note_import_status.val, "textContent", @bridge.value(""))
    |> ignore
    @bridge.invoke(render_notes.val, [message]) |> ignore
    @bridge.missing
  })
  button.val = @bridge.value((label : @bridge.V, action : @bridge.V) => {
    let node : @bridge.V = @bridge.call(
      @bridge.global("document"),
      "createElement",
      [@bridge.value("button")],
    )
    @bridge.put(node, "type", @bridge.value("button")) |> ignore
    @bridge.put(node, "textContent", label) |> ignore
    @bridge.call(node, "addEventListener", [@bridge.value("click"), action])
    |> ignore
    return node
  })
  render_notes.val = @bridge.value((arg_0 : @bridge.V) => {
    let message : @bridge.V = @bridge.defaulted(arg_0, () => @bridge.value(""))
    @bridge.call(note_list, "replaceChildren", []) |> ignore
    let mut shown : @bridge.V = @bridge.value(0)
    let visible : @bridge.V = @bridge.invoke(matching_notes.val, [])
    if @bridge.truth(
        @bridge.value(
          @bridge.equal(
            @bridge.get(note_order.val, "value"),
            @bridge.value("timeline"),
          ),
        ),
      ) {
      @bridge.call(visible, "sort", [timeline_compare.val]) |> ignore
    }
    @bridge.call(visible, "forEach", [
      @bridge.value((note : @bridge.V) => {
        ({
          shown = @bridge.add(shown, @bridge.value(1))
          shown
        })
        |> ignore
        let row : @bridge.V = @bridge.call(
          @bridge.global("document"),
          "createElement",
          [@bridge.value("li")],
        )
        @bridge.call(row, "appendChild", [
          @bridge.invoke(button.val, [
            @bridge.add(
              @bridge.add(
                @bridge.add(
                  @bridge.add(@bridge.value("#"), @bridge.get(note, "id")),
                  @bridge.value(" · "),
                ),
                @bridge.invoke(span_label.val, [note]),
              ),
              if @bridge.truth(@bridge.get(note, "resolved")) {
                @bridge.value(" · Resolved")
              } else {
                @bridge.value(" · Open")
              },
            ),
            @bridge.value(() => @bridge.invoke(visit_issue.val, [note])),
          ]),
        ])
        |> ignore
        if @bridge.truth(
            @bridge.and_then(selected_issue.val, () => {
              @bridge.value(
                @bridge.equal(
                  @bridge.get(note, "id"),
                  @bridge.get(selected_issue.val, "id"),
                ),
              )
            }),
          ) {
          @bridge.call(@bridge.get(row, "classList"), "toggle", [
            @bridge.value("current"),
            @bridge.value(true),
          ])
          |> ignore
          @bridge.call(row, "setAttribute", [
            @bridge.value("aria-current"),
            @bridge.value("true"),
          ])
          |> ignore
        }
        let words : @bridge.V = @bridge.call(
          @bridge.global("document"),
          "createElement",
          [@bridge.value("p")],
        )
        @bridge.put(words, "className", @bridge.value("words")) |> ignore
        @bridge.put(words, "textContent", @bridge.get(note, "text")) |> ignore
        @bridge.call(row, "appendChild", [words]) |> ignore
        let actions : @bridge.V = @bridge.call(
          @bridge.global("document"),
          "createElement",
          [@bridge.value("div")],
        )
        @bridge.put(actions, "className", @bridge.value("controls")) |> ignore
        @bridge.call(actions, "appendChild", [
          @bridge.invoke(button.val, [
            @bridge.value("Edit note"),
            @bridge.value(() => {
              ({
                editing.val = @bridge.get(note, "id")
                editing.val
              })
              |> ignore
              ({
                anchor.val = @bridge.object([
                  ("start_ms", @bridge.get(note, "start_ms")),
                  ("end_ms", @bridge.get(note, "end_ms")),
                ])
                anchor.val
              })
              |> ignore
              @bridge.put(note_text.val, "value", @bridge.get(note, "text"))
              |> ignore
              @bridge.invoke(show_anchor.val, []) |> ignore
              @bridge.call(note_text.val, "focus", []) |> ignore
              @bridge.missing
            }),
          ]),
        ])
        |> ignore
        @bridge.call(actions, "appendChild", [
          @bridge.invoke(button.val, [
            if @bridge.truth(@bridge.get(note, "resolved")) {
              @bridge.value("Reopen issue")
            } else {
              @bridge.value("Resolve issue")
            },
            @bridge.value(() => {
              @bridge.put(
                note,
                "resolved",
                @bridge.value(!@bridge.truth(@bridge.get(note, "resolved"))),
              )
              |> ignore
              @bridge.invoke(changed.val, [
                @bridge.value("Issue status changed locally."),
                if @bridge.truth(@bridge.get(note, "resolved")) {
                  @bridge.value("Resolve issue")
                } else {
                  @bridge.value("Reopen issue")
                },
              ])
              |> ignore
              @bridge.missing
            }),
          ]),
        ])
        |> ignore
        @bridge.call(row, "appendChild", [actions]) |> ignore
        @bridge.call(note_list, "appendChild", [row]) |> ignore
        @bridge.missing
      }),
    ])
    |> ignore
    @bridge.invoke(show_navigation.val, []) |> ignore
    @bridge.invoke(show_brief.val, []) |> ignore
    @bridge.invoke(show_history.val, []) |> ignore
    @bridge.put(
      note_status.val,
      "textContent",
      @bridge.add(
        @bridge.add(
          @bridge.add(
            @bridge.add(
              @bridge.add(
                @bridge.add(
                  @bridge.add(
                    @bridge.add(
                      if @bridge.truth(message) {
                        @bridge.add(message, @bridge.value(" "))
                      } else {
                        @bridge.value("")
                      },
                      shown,
                    ),
                    @bridge.value(" shown / "),
                  ),
                  @bridge.get(notes.val, "length"),
                ),
                @bridge.value(" notes; "),
              ),
              @bridge.get(
                @bridge.call(notes.val, "filter", [
                  @bridge.value((note : @bridge.V) => {
                    @bridge.value(!@bridge.truth(@bridge.get(note, "resolved")))
                  }),
                ]),
                "length",
              ),
            ),
            @bridge.value(" open. "),
          ),
          if @bridge.truth(
              @bridge.value(@bridge.equal(revision.val, last_download.val)),
            ) {
            @bridge.value("No changes since the last download request.")
          } else {
            @bridge.value("Download a notebook to keep these notes.")
          },
        ),
        @bridge.value(" No automatic storage or sending."),
      ),
    )
    |> ignore
    @bridge.missing
  })
  brief_notes.val = @bridge.value(() => {
    return @bridge.call(
      if @bridge.truth(
          @bridge.value(
            @bridge.equal(
              @bridge.get(brief_scope.val, "value"),
              @bridge.value("all"),
            ),
          ),
        ) {
        @bridge.call(notes.val, "slice", [])
      } else {
        @bridge.invoke(matching_notes.val, [])
      },
      "sort",
      [timeline_compare.val],
    )
  })
  show_brief.val = @bridge.value(() => {
    let selected : @bridge.V = @bridge.invoke(brief_notes.val, [])
    @bridge.put(
      brief_button.val,
      "disabled",
      @bridge.value(
        @bridge.equal(@bridge.get(selected, "length"), @bridge.value(0)),
      ),
    )
    |> ignore
    @bridge.put(
      brief_status.val,
      "textContent",
      @bridge.add(
        @bridge.add(
          @bridge.add(
            @bridge.add(
              @bridge.add(
                @bridge.get(selected, "length"),
                @bridge.value(" of "),
              ),
              @bridge.get(notes.val, "length"),
            ),
            @bridge.value(" saved notes in this brief; "),
          ),
          @bridge.value(
            @bridge.number(@bridge.get(notes.val, "length")) -
            @bridge.number(@bridge.get(selected, "length")),
          ),
        ),
        @bridge.value(
          " omitted. Timeline order. Includes saved wording and supplied caption/chapter context; excludes editor drafts. Download notebook separately to resume editing.",
        ),
      ),
    )
    |> ignore
    @bridge.missing
  })
  brief_escape.val = @bridge.value((value : @bridge.V) => {
    return @bridge.call(
      @bridge.call(
        @bridge.call(
          @bridge.call(
            @bridge.call(
              @bridge.invoke(@bridge.global("String"), [value]),
              "replace",
              [
                @bridge.construct(@bridge.global("RegExp"), [
                  @bridge.value("&"),
                  @bridge.value("g"),
                ]),
                @bridge.value("&amp;"),
              ],
            ),
            "replace",
            [
              @bridge.construct(@bridge.global("RegExp"), [
                @bridge.value("<"),
                @bridge.value("g"),
              ]),
              @bridge.value("&lt;"),
            ],
          ),
          "replace",
          [
            @bridge.construct(@bridge.global("RegExp"), [
              @bridge.value(">"),
              @bridge.value("g"),
            ]),
            @bridge.value("&gt;"),
          ],
        ),
        "replace",
        [
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("\""),
            @bridge.value("g"),
          ]),
          @bridge.value("&quot;"),
        ],
      ),
      "replace",
      [
        @bridge.construct(@bridge.global("RegExp"), [
          @bridge.value("'"),
          @bridge.value("g"),
        ]),
        @bridge.value("&#39;"),
      ],
    )
  })
  brief_excerpt.val = @bridge.value((text : @bridge.V) => {
    let characters : @bridge.V = @bridge.call(@bridge.global("Array"), "from", [
      text,
    ])
    return @bridge.add(
      @bridge.invoke(brief_escape.val, [
        @bridge.call(
          @bridge.call(characters, "slice", [
            @bridge.value(0),
            @bridge.value(600),
          ]),
          "join",
          [@bridge.value("")],
        ),
      ]),
      if @bridge.truth(
          @bridge.value(
            @bridge.number(@bridge.get(characters, "length")) >
            @bridge.number(@bridge.value(600)),
          ),
        ) {
        @bridge.value(" [excerpt shortened]")
      } else {
        @bridge.value("")
      },
    )
  })
  brief_intersects.val = @bridge.value((
    note : @bridge.V,
    start : @bridge.V,
    end : @bridge.V,
    arg_3 : @bridge.V,
  ) => {
    let terminal : @bridge.V = @bridge.defaulted(arg_3, () => {
      @bridge.value(false)
    })
    return if @bridge.truth(
        @bridge.value(
          @bridge.equal(@bridge.get(note, "end_ms"), @bridge.null_value),
        ),
      ) {
      @bridge.and_then(
        @bridge.value(
          @bridge.number(@bridge.get(note, "start_ms")) >= @bridge.number(start),
        ),
        () => {
          @bridge.alternative(
            @bridge.value(
              @bridge.number(@bridge.get(note, "start_ms")) <
              @bridge.number(end),
            ),
            () => {
              @bridge.and_then(terminal, () => {
                @bridge.value(@bridge.equal(@bridge.get(note, "start_ms"), end))
              })
            },
          )
        },
      )
    } else {
      @bridge.and_then(
        @bridge.value(
          @bridge.number(@bridge.get(note, "start_ms")) < @bridge.number(end),
        ),
        () => {
          @bridge.value(
            @bridge.number(@bridge.get(note, "end_ms")) > @bridge.number(start),
          )
        },
      )
    }
  })
  brief_context.val = @bridge.value((note : @bridge.V) => {
    let chapters : @bridge.V = @bridge.call(
      @bridge.call(scopes.val, "slice", [@bridge.value(1)]),
      "filter",
      [
        @bridge.value((scope : @bridge.V) => {
          @bridge.invoke(brief_intersects.val, [
            note,
            @bridge.get(scope, "start"),
            @bridge.get(scope, "end"),
            @bridge.value(
              @bridge.equal(
                @bridge.get(scope, "end"),
                @bridge.get(data.val, "duration_ms"),
              ),
            ),
          ])
        }),
      ],
    )
    let cues : @bridge.V = @bridge.call(
      @bridge.get(data.val, "cues"),
      "filter",
      [
        @bridge.value((cue : @bridge.V) => {
          @bridge.invoke(brief_intersects.val, [
            note,
            @bridge.get(cue, "start_ms"),
            @bridge.get(cue, "end_ms"),
          ])
        }),
      ],
    )
    let mut html : @bridge.V = @bridge.value(
      "<h3>Supplied chapter context</h3>",
    )
    ({
      html = @bridge.add(
        html,
        if @bridge.truth(@bridge.get(chapters, "length")) {
          @bridge.add(
            @bridge.add(
              @bridge.value("<ul>"),
              @bridge.call(
                @bridge.call(
                  @bridge.call(chapters, "slice", [
                    @bridge.value(0),
                    @bridge.value(12),
                  ]),
                  "map",
                  [
                    @bridge.value((chapter : @bridge.V) => {
                      @bridge.add(
                        @bridge.add(
                          @bridge.value("<li>"),
                          @bridge.invoke(brief_excerpt.val, [
                            @bridge.get(chapter, "title"),
                          ]),
                        ),
                        @bridge.value("</li>"),
                      )
                    }),
                  ],
                ),
                "join",
                [@bridge.value("")],
              ),
            ),
            @bridge.value("</ul>"),
          )
        } else {
          @bridge.value("<p>No chapter draft supplied.</p>")
        },
      )
      html
    })
    |> ignore
    if @bridge.truth(
        @bridge.value(
          @bridge.number(@bridge.get(chapters, "length")) >
          @bridge.number(@bridge.value(12)),
        ),
      ) {
      ({
        html = @bridge.add(
          html,
          @bridge.add(
            @bridge.add(
              @bridge.value("<p>"),
              @bridge.value(
                @bridge.number(@bridge.get(chapters, "length")) -
                @bridge.number(@bridge.value(12)),
              ),
            ),
            @bridge.value(" more overlapping chapter labels omitted.</p>"),
          ),
        )
        html
      })
      |> ignore
    }
    ({
      html = @bridge.add(
        html,
        @bridge.value("<h3>Supplied caption context</h3>"),
      )
      html
    })
    |> ignore
    ({
      html = @bridge.add(
        html,
        if @bridge.truth(@bridge.get(cues, "length")) {
          @bridge.add(
            @bridge.add(
              @bridge.value("<ul>"),
              @bridge.call(
                @bridge.call(
                  @bridge.call(cues, "slice", [
                    @bridge.value(0),
                    @bridge.value(8),
                  ]),
                  "map",
                  [
                    @bridge.value((cue : @bridge.V) => {
                      @bridge.add(
                        @bridge.add(
                          @bridge.add(
                            @bridge.add(
                              @bridge.add(
                                @bridge.add(
                                  @bridge.value("<li><span class=\"time\">"),
                                  @bridge.invoke(note_clock.val, [
                                    @bridge.get(cue, "start_ms"),
                                  ]),
                                ),
                                @bridge.value("–"),
                              ),
                              @bridge.invoke(note_clock.val, [
                                @bridge.get(cue, "end_ms"),
                              ]),
                            ),
                            @bridge.value("</span><p class=\"words\">"),
                          ),
                          @bridge.invoke(brief_excerpt.val, [
                            @bridge.get(cue, "text"),
                          ]),
                        ),
                        @bridge.value("</p></li>"),
                      )
                    }),
                  ],
                ),
                "join",
                [@bridge.value("")],
              ),
            ),
            @bridge.value("</ul>"),
          )
        } else {
          @bridge.add(
            @bridge.add(
              @bridge.value("<p>No supplied caption overlaps this "),
              if @bridge.truth(
                  @bridge.value(
                    @bridge.equal(
                      @bridge.get(note, "end_ms"),
                      @bridge.null_value,
                    ),
                  ),
                ) {
                @bridge.value("point")
              } else {
                @bridge.value("range")
              },
            ),
            @bridge.value(".</p>"),
          )
        },
      )
      html
    })
    |> ignore
    if @bridge.truth(
        @bridge.value(
          @bridge.number(@bridge.get(cues, "length")) >
          @bridge.number(@bridge.value(8)),
        ),
      ) {
      ({
        html = @bridge.add(
          html,
          @bridge.add(
            @bridge.add(
              @bridge.value("<p>"),
              @bridge.value(
                @bridge.number(@bridge.get(cues, "length")) -
                @bridge.number(@bridge.value(8)),
              ),
            ),
            @bridge.value(
              " more overlapping caption cues omitted. Inspect the screening for complete context.</p>",
            ),
          ),
        )
        html
      })
      |> ignore
    }
    return html
  })
  feedback_brief.val = @bridge.value((selected : @bridge.V) => {
    let open_value : Ref[@bridge.V] = Ref(@bridge.missing)
    let scope : @bridge.V = @bridge.alternative(
      @bridge.get(
        scopes.val,
        @bridge.text(
          @bridge.invoke(@bridge.global("Number"), [
            @bridge.get(note_chapter.val, "value"),
          ]),
        ),
      ),
      () => @bridge.get(scopes.val, @bridge.text(@bridge.value(0))),
    )
    let filters : @bridge.V = if @bridge.truth(
        @bridge.value(
          @bridge.equal(
            @bridge.get(brief_scope.val, "value"),
            @bridge.value("all"),
          ),
        ),
      ) {
      @bridge.value("All saved notes. Triage filters ignored.")
    } else {
      @bridge.add(
        @bridge.add(
          @bridge.add(
            @bridge.add(
              @bridge.add(
                @bridge.add(
                  @bridge.value("Current matches. Status: "),
                  @bridge.alternative(
                    @bridge.get(
                      @bridge.object([
                        ("all", @bridge.value("All")),
                        ("open", @bridge.value("Open")),
                        ("resolved", @bridge.value("Resolved")),
                      ]),
                      @bridge.text(@bridge.get(note_filter.val, "value")),
                    ),
                    () => @bridge.value("All"),
                  ),
                ),
                @bridge.value("; chapter: "),
              ),
              @bridge.get(scope, "title"),
            ),
            @bridge.value("; note text contains: "),
          ),
          if @bridge.truth(
              @bridge.call(@bridge.get(note_search.val, "value"), "trim", []),
            ) {
            @bridge.call(@bridge.global("JSON"), "stringify", [
              @bridge.call(@bridge.get(note_search.val, "value"), "trim", []),
            ])
          } else {
            @bridge.value("(any text)")
          },
        ),
        @bridge.value("."),
      )
    }
    open_value.val = @bridge.get(
      @bridge.call(selected, "filter", [
        @bridge.value((note : @bridge.V) => {
          @bridge.value(!@bridge.truth(@bridge.get(note, "resolved")))
        }),
      ]),
      "length",
    )
    let mut html : @bridge.V = @bridge.add(
      @bridge.add(
        @bridge.value(
          "<!doctype html>\n<html lang=\"en\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width, initial-scale=1\"><meta http-equiv=\"Content-Security-Policy\" content=\"default-src 'none'; style-src 'unsafe-inline'; base-uri 'none'; form-action 'none'\"><title>",
        ),
        @bridge.invoke(brief_escape.val, [@bridge.get(data.val, "title")]),
      ),
      @bridge.value(" — Feedback brief</title><style>"),
    )
    ({
      html = @bridge.add(
        html,
        @bridge.value(
          "body{max-width:60rem;margin:2rem auto;padding:0 1.2rem;color:#172326;background:white;font:16px/1.5 system-ui,sans-serif}h1{line-height:1.2}h2{font-size:1.2rem}h3{font-size:1rem;margin-bottom:.2rem}.words{white-space:pre-wrap;overflow-wrap:anywhere}.time{font-variant-numeric:tabular-nums}dd{margin:0 0 .6rem;overflow-wrap:anywhere}dt{font-weight:bold}article{border-top:1px solid #98a7ab;padding:1rem 0}li p{margin:.2rem 0}footer{border-top:1px solid #98a7ab;font-size:.9rem}@media print{body{max-width:none;margin:0;font-size:11pt}h2,h3{break-after:avoid}p,li{orphans:3;widows:3}article{break-inside:auto}}",
        ),
      )
      html
    })
    |> ignore
    ({
      html = @bridge.add(
        html,
        @bridge.add(
          @bridge.add(
            @bridge.add(
              @bridge.add(
                @bridge.add(
                  @bridge.add(
                    @bridge.add(
                      @bridge.add(
                        @bridge.add(
                          @bridge.add(
                            @bridge.add(
                              @bridge.add(
                                @bridge.add(
                                  @bridge.add(
                                    @bridge.add(
                                      @bridge.add(
                                        @bridge.add(
                                          @bridge.add(
                                            @bridge.value(
                                              "</style></head><body><header><h1>",
                                            ),
                                            @bridge.invoke(brief_escape.val, [
                                              @bridge.get(data.val, "title"),
                                            ]),
                                          ),
                                          @bridge.value(
                                            "</h1><p>Editorial feedback brief · saved-note snapshot</p><dl><dt>Recorded media SHA-256</dt><dd>",
                                          ),
                                        ),
                                        @bridge.invoke(brief_escape.val, [
                                          @bridge.get(
                                            source.val,
                                            "media_sha256",
                                          ),
                                        ]),
                                      ),
                                      @bridge.value(
                                        "</dd><dt>Screening duration</dt><dd>",
                                      ),
                                    ),
                                    @bridge.invoke(note_clock.val, [
                                      @bridge.get(data.val, "duration_ms"),
                                    ]),
                                  ),
                                  @bridge.value(
                                    "</dd><dt>Included scope</dt><dd class=\"words\">",
                                  ),
                                ),
                                @bridge.invoke(brief_escape.val, [filters]),
                              ),
                              @bridge.value("</dd></dl><p>"),
                            ),
                            @bridge.get(selected, "length"),
                          ),
                          @bridge.value(" of "),
                        ),
                        @bridge.get(notes.val, "length"),
                      ),
                      @bridge.value(" saved notes included; "),
                    ),
                    @bridge.value(
                      @bridge.number(@bridge.get(notes.val, "length")) -
                      @bridge.number(@bridge.get(selected, "length")),
                    ),
                  ),
                  @bridge.value(" omitted. Included: "),
                ),
                open_value.val,
              ),
              @bridge.value(" open, "),
            ),
            @bridge.value(
              @bridge.number(@bridge.get(selected, "length")) -
              @bridge.number(open_value.val),
            ),
          ),
          @bridge.value(
            " resolved. Timeline order, then local note ID.</p><p>Uncommitted editor text is excluded. IDs belong to this local notebook; no reviewer identity or acceptance is authenticated. Resolved means a local issue status only.</p></header><main>",
          ),
        ),
      )
      html
    })
    |> ignore
    @bridge.call(selected, "forEach", [
      @bridge.value((note : @bridge.V) => {
        ({
          html = @bridge.add(
            html,
            @bridge.add(
              @bridge.add(
                @bridge.add(
                  @bridge.add(
                    @bridge.add(
                      @bridge.add(
                        @bridge.add(
                          @bridge.add(
                            @bridge.add(
                              @bridge.add(
                                @bridge.add(
                                  @bridge.add(
                                    @bridge.value("<article><h2>Issue #"),
                                    @bridge.get(note, "id"),
                                  ),
                                  @bridge.value(" · <span class=\"time\">"),
                                ),
                                @bridge.invoke(span_label.val, [note]),
                              ),
                              @bridge.value("</span> · "),
                            ),
                            if @bridge.truth(@bridge.get(note, "resolved")) {
                              @bridge.value("Resolved")
                            } else {
                              @bridge.value("Open")
                            },
                          ),
                          @bridge.value(" · "),
                        ),
                        if @bridge.truth(
                            @bridge.value(
                              @bridge.equal(
                                @bridge.get(note, "end_ms"),
                                @bridge.null_value,
                              ),
                            ),
                          ) {
                          @bridge.value("Point")
                        } else {
                          @bridge.value("Range")
                        },
                      ),
                      @bridge.value("</h2><p class=\"words\">"),
                    ),
                    @bridge.invoke(brief_escape.val, [@bridge.get(note, "text")]),
                  ),
                  @bridge.value("</p>"),
                ),
                @bridge.invoke(brief_context.val, [note]),
              ),
              @bridge.value("</article>"),
            ),
          )
          html
        })
        |> ignore
        @bridge.missing
      }),
    ])
    |> ignore
    return @bridge.add(
      html,
      @bridge.value(
        "</main><footer><p>Local editorial reference only. This snapshot contains no media, automatic updates, client acceptance, rights clearance, QC approval, delivery receipt or publication permission. The recorded digest identifies the exported cut; this report does not rehash media or authenticate the copied folder. Caption and chapter context is operator-supplied, not verified speech or scene recognition.</p><p>Point context uses half-open caption/chapter intervals; a terminal point belongs to the final chapter. Range context includes positive overlaps, never just touching endpoints. Context shows at most 12 chapter labels and 8 caption cues per note, each limited to 600 Unicode code points with omissions marked. Note text and anchors are not shortened. Keep the full notebook JSON and screening folder to continue review. Use your browser’s Print command for a paper or PDF copy; this HTML cannot be reloaded as a notebook.</p></footer></body></html>\n",
      ),
    )
  })
  validate_notebook.val = @bridge.value((value : @bridge.V) => {
    if @bridge.truth(
        @bridge.alternative(
          @bridge.alternative(
            @bridge.alternative(
              @bridge.alternative(@bridge.value(!@bridge.truth(value)), () => {
                @bridge.value(
                  !@bridge.equal(
                    @bridge.get(value, "contract"),
                    @bridge.value("mooncast.screening-notebook.v1"),
                  ),
                )
              }),
              () => @bridge.value(!@bridge.truth(@bridge.get(value, "source"))),
            ),
            () => {
              @bridge.value(
                !@bridge.equal(
                  @bridge.get(@bridge.get(value, "source"), "media_sha256"),
                  @bridge.get(source.val, "media_sha256"),
                ),
              )
            },
          ),
          () => {
            @bridge.value(
              !@bridge.equal(
                @bridge.get(@bridge.get(value, "source"), "plan_json"),
                @bridge.get(source.val, "plan_json"),
              ),
            )
          },
        ),
      ) {
      return @bridge.throw_error(
        @bridge.invoke(@bridge.global("Error"), [
          @bridge.value(
            "This notebook belongs to different media or a different screening plan.",
          ),
        ]),
      )
    }
    if @bridge.truth(
        @bridge.alternative(
          @bridge.value(
            !@bridge.truth(
              @bridge.call(@bridge.global("Array"), "isArray", [
                @bridge.get(value, "notes"),
              ]),
            ),
          ),
          () => {
            @bridge.value(
              @bridge.number(@bridge.get(@bridge.get(value, "notes"), "length")) >
              @bridge.number(@bridge.value(500)),
            )
          },
        ),
      ) {
      return @bridge.throw_error(
        @bridge.invoke(@bridge.global("Error"), [
          @bridge.value("A notebook must contain at most 500 notes."),
        ]),
      )
    }
    let ids : @bridge.V = @bridge.construct(@bridge.global("Set"), [])
    return @bridge.call(@bridge.get(value, "notes"), "map", [
      @bridge.value((note : @bridge.V) => {
        if @bridge.truth(
            @bridge.alternative(
              @bridge.alternative(
                @bridge.alternative(
                  @bridge.alternative(
                    @bridge.alternative(
                      @bridge.alternative(
                        @bridge.alternative(
                          @bridge.alternative(
                            @bridge.alternative(
                              @bridge.alternative(
                                @bridge.alternative(
                                  @bridge.alternative(
                                    @bridge.alternative(
                                      @bridge.value(!@bridge.truth(note)),
                                      () => {
                                        @bridge.value(
                                          !@bridge.truth(
                                            @bridge.call(
                                              @bridge.global("Number"),
                                              "isSafeInteger",
                                              [@bridge.get(note, "id")],
                                            ),
                                          ),
                                        )
                                      },
                                    ),
                                    () => {
                                      @bridge.value(
                                        @bridge.number(@bridge.get(note, "id")) <=
                                        @bridge.number(@bridge.value(0)),
                                      )
                                    },
                                  ),
                                  () => {
                                    @bridge.value(
                                      @bridge.number(@bridge.get(note, "id")) >=
                                      @bridge.number(
                                        @bridge.get(
                                          @bridge.global("Number"),
                                          "MAX_SAFE_INTEGER",
                                        ),
                                      ),
                                    )
                                  },
                                ),
                                () => {
                                  @bridge.call(ids, "has", [
                                    @bridge.get(note, "id"),
                                  ])
                                },
                              ),
                              () => {
                                @bridge.value(
                                  !@bridge.truth(
                                    @bridge.call(
                                      @bridge.global("Number"),
                                      "isSafeInteger",
                                      [@bridge.get(note, "start_ms")],
                                    ),
                                  ),
                                )
                              },
                            ),
                            () => {
                              @bridge.value(
                                @bridge.number(@bridge.get(note, "start_ms")) <
                                @bridge.number(@bridge.value(0)),
                              )
                            },
                          ),
                          () => {
                            @bridge.value(
                              @bridge.number(@bridge.get(note, "start_ms")) >
                              @bridge.number(
                                @bridge.get(data.val, "duration_ms"),
                              ),
                            )
                          },
                        ),
                        () => {
                          @bridge.value(
                            !@bridge.truth(
                              @bridge.alternative(
                                @bridge.value(
                                  @bridge.equal(
                                    @bridge.get(note, "end_ms"),
                                    @bridge.null_value,
                                  ),
                                ),
                                () => {
                                  @bridge.and_then(
                                    @bridge.and_then(
                                      @bridge.call(
                                        @bridge.global("Number"),
                                        "isSafeInteger",
                                        [@bridge.get(note, "end_ms")],
                                      ),
                                      () => {
                                        @bridge.value(
                                          @bridge.number(
                                            @bridge.get(note, "end_ms"),
                                          ) >
                                          @bridge.number(
                                            @bridge.get(note, "start_ms"),
                                          ),
                                        )
                                      },
                                    ),
                                    () => {
                                      @bridge.value(
                                        @bridge.number(
                                          @bridge.get(note, "end_ms"),
                                        ) <=
                                        @bridge.number(
                                          @bridge.get(data.val, "duration_ms"),
                                        ),
                                      )
                                    },
                                  )
                                },
                              ),
                            ),
                          )
                        },
                      ),
                      () => {
                        @bridge.value(
                          !@bridge.equal(
                            @bridge.value(
                              @bridge.kind(@bridge.get(note, "text")),
                            ),
                            @bridge.value("string"),
                          ),
                        )
                      },
                    ),
                    () => {
                      @bridge.value(
                        !@bridge.truth(
                          @bridge.call(@bridge.get(note, "text"), "trim", []),
                        ),
                      )
                    },
                  ),
                  () => {
                    @bridge.value(
                      @bridge.number(
                        @bridge.get(@bridge.get(note, "text"), "length"),
                      ) >
                      @bridge.number(@bridge.value(2000)),
                    )
                  },
                ),
                () => {
                  @bridge.call(
                    @bridge.construct(@bridge.global("RegExp"), [
                      @bridge.value("\\u0000"),
                      @bridge.value(""),
                    ]),
                    "test",
                    [@bridge.get(note, "text")],
                  )
                },
              ),
              () => {
                @bridge.value(
                  !@bridge.equal(
                    @bridge.value(@bridge.kind(@bridge.get(note, "resolved"))),
                    @bridge.value("boolean"),
                  ),
                )
              },
            ),
          ) {
          return @bridge.throw_error(
            @bridge.invoke(@bridge.global("Error"), [
              @bridge.value(
                "A note has an invalid ID, time, text or issue status.",
              ),
            ]),
          )
        }
        @bridge.call(ids, "add", [@bridge.get(note, "id")]) |> ignore
        return @bridge.object([
          ("id", @bridge.get(note, "id")),
          ("start_ms", @bridge.get(note, "start_ms")),
          ("end_ms", @bridge.get(note, "end_ms")),
          ("text", @bridge.get(note, "text")),
          ("resolved", @bridge.get(note, "resolved")),
        ])
      }),
    ])
  })
  merge_notebooks.val = @bridge.value((loaded : @bridge.V) => {
    let source_ids : Ref[@bridge.V] = Ref(@bridge.missing)
    let exact_key : Ref[@bridge.V] = Ref(@bridge.missing)
    let remember_id : Ref[@bridge.V] = Ref(@bridge.missing)
    remember_id.val = @bridge.value((note : @bridge.V, location : @bridge.V) => {
      let entries : @bridge.V = @bridge.alternative(
        @bridge.call(source_ids.val, "get", [@bridge.get(note, "id")]),
        () => @bridge.list([]),
      )
      @bridge.call(entries, "push", [
        @bridge.object([
          ("key", @bridge.invoke(exact_key.val, [note])),
          ("location", location),
        ]),
      ])
      |> ignore
      @bridge.call(source_ids.val, "set", [@bridge.get(note, "id"), entries])
      |> ignore
      @bridge.missing
    })
    let merged : @bridge.V = @bridge.call(notes.val, "map", [
      @bridge.value((note : @bridge.V) => {
        let object_28870 = @bridge.object([])
        @bridge.call(@bridge.global("Object"), "assign", [object_28870, note])
        |> ignore
        object_28870
      }),
    ])
    let additions : @bridge.V = @bridge.list([])
    let conflicts : @bridge.V = @bridge.list([])
    source_ids.val = @bridge.construct(@bridge.global("Map"), [])
    let seen : @bridge.V = @bridge.construct(@bridge.global("Set"), [])
    let wording : @bridge.V = @bridge.construct(@bridge.global("Set"), [])
    let ids : @bridge.V = @bridge.construct(@bridge.global("Set"), [
      @bridge.call(notes.val, "map", [
        @bridge.value((note : @bridge.V) => @bridge.get(note, "id")),
      ]),
    ])
    let content_key : @bridge.V = @bridge.value((note : @bridge.V) => {
      @bridge.call(@bridge.global("JSON"), "stringify", [
        @bridge.list([
          @bridge.get(note, "start_ms"),
          @bridge.get(note, "end_ms"),
          @bridge.get(note, "text"),
        ]),
      ])
    })
    exact_key.val = @bridge.value((note : @bridge.V) => {
      @bridge.call(@bridge.global("JSON"), "stringify", [
        @bridge.list([
          @bridge.get(note, "start_ms"),
          @bridge.get(note, "end_ms"),
          @bridge.get(note, "text"),
          @bridge.get(note, "resolved"),
        ]),
      ])
    })
    @bridge.call(notes.val, "forEach", [
      @bridge.value((note : @bridge.V) => {
        @bridge.call(seen, "add", [@bridge.invoke(exact_key.val, [note])])
        |> ignore
        @bridge.call(wording, "add", [@bridge.invoke(content_key, [note])])
        |> ignore
        @bridge.invoke(remember_id.val, [
          note,
          @bridge.add(
            @bridge.value("Current notebook #"),
            @bridge.get(note, "id"),
          ),
        ])
        |> ignore
        @bridge.missing
      }),
    ])
    |> ignore
    let mut duplicates : @bridge.V = @bridge.value(0)
    let mut variants : @bridge.V = @bridge.value(0)
    let mut next_id : @bridge.V = @bridge.value(1)
    @bridge.call(loaded, "forEach", [
      @bridge.value((file : @bridge.V) => {
        @bridge.call(@bridge.get(file, "notes"), "forEach", [
          @bridge.value((note : @bridge.V) => {
            let exact : @bridge.V = @bridge.invoke(exact_key.val, [note])
            let content : @bridge.V = @bridge.invoke(content_key, [note])
            let duplicate : @bridge.V = @bridge.call(seen, "has", [exact])
            let divergent : @bridge.V = @bridge.call(
              @bridge.alternative(
                @bridge.call(source_ids.val, "get", [@bridge.get(note, "id")]),
                () => @bridge.list([]),
              ),
              "filter",
              [
                @bridge.value((entry : @bridge.V) => {
                  @bridge.value(
                    !@bridge.equal(@bridge.get(entry, "key"), exact),
                  )
                }),
              ],
            )
            if @bridge.truth(@bridge.get(divergent, "length")) {
              @bridge.call(conflicts, "push", [
                @bridge.object([
                  ("file", @bridge.get(file, "name")),
                  ("id", @bridge.get(note, "id")),
                  (
                    "prior",
                    @bridge.list(
                      @bridge.spread([
                        @bridge.call(@bridge.global("Array"), "from", [
                          @bridge.construct(@bridge.global("Set"), [
                            @bridge.call(divergent, "map", [
                              @bridge.value((entry : @bridge.V) => {
                                @bridge.get(entry, "location")
                              }),
                            ]),
                          ]),
                        ]),
                      ]),
                    ),
                  ),
                  ("duplicate", duplicate),
                ]),
              ])
              |> ignore
            }
            @bridge.invoke(remember_id.val, [
              note,
              @bridge.add(
                @bridge.add(@bridge.get(file, "name"), @bridge.value(" #")),
                @bridge.get(note, "id"),
              ),
            ])
            |> ignore
            if @bridge.truth(duplicate) {
              ({
                duplicates = @bridge.add(duplicates, @bridge.value(1))
                duplicates
              })
              |> ignore
              return @bridge.missing
            }
            let variant : @bridge.V = @bridge.call(wording, "has", [content])
            if @bridge.truth(variant) {
              ({
                variants = @bridge.add(variants, @bridge.value(1))
                variants
              })
              |> ignore
            }
            while @bridge.truth(@bridge.call(ids, "has", [next_id])) {
              ({
                next_id = @bridge.add(next_id, @bridge.value(1))
                next_id
              })
              |> ignore
            }
            let added : @bridge.V = {
              let object_30231 = @bridge.object([])
              @bridge.call(@bridge.global("Object"), "assign", [
                object_30231, note,
              ])
              |> ignore
              @bridge.put(object_30231, "id", next_id) |> ignore
              object_30231
            }
            @bridge.call(ids, "add", [next_id]) |> ignore
            @bridge.call(merged, "push", [added]) |> ignore
            @bridge.call(additions, "push", [
              @bridge.object([
                ("note", added),
                ("sourceId", @bridge.get(note, "id")),
                ("file", @bridge.get(file, "name")),
                ("variant", variant),
              ]),
            ])
            |> ignore
            @bridge.call(seen, "add", [exact]) |> ignore
            @bridge.call(wording, "add", [content]) |> ignore
            @bridge.missing
          }),
        ])
      }),
    ])
    |> ignore
    return @bridge.object([
      ("notes", merged),
      ("additions", additions),
      ("duplicates", duplicates),
      ("variants", variants),
      ("conflicts", conflicts),
    ])
  })
  clear_revision.val = @bridge.value(() => {
    ({
      pending_revision.val = @bridge.null_value
      pending_revision.val
    })
    |> ignore
    @bridge.put(revision_panel.val, "hidden", @bridge.value(true)) |> ignore
    @bridge.call(revision_list.val, "replaceChildren", []) |> ignore
    @bridge.put(revision_status.val, "textContent", @bridge.value("")) |> ignore
    @bridge.put(revision_apply.val, "disabled", @bridge.value(true)) |> ignore
    @bridge.missing
  })
  revision_choices.val = @bridge.value(() => {
    return if @bridge.truth(
        @bridge.and_then(pending_revision.val, () => {
          @bridge.value(
            @bridge.equal(
              @bridge.get(pending_revision.val, "revision"),
              revision.val,
            ),
          )
        }),
      ) {
      @bridge.call(@bridge.get(pending_revision.val, "candidates"), "filter", [
        @bridge.value((candidate : @bridge.V) => {
          @bridge.get(candidate, "selected")
        }),
      ])
    } else {
      @bridge.list([])
    }
  })
  show_revision_selection.val = @bridge.value(() => {
    if @bridge.truth(@bridge.value(!@bridge.truth(pending_revision.val))) {
      return @bridge.missing
    }
    let selected : @bridge.V = @bridge.invoke(revision_choices.val, [])
    let additions : @bridge.V = @bridge.get(
      @bridge.call(selected, "filter", [
        @bridge.value((candidate : @bridge.V) => {
          @bridge.value(!@bridge.truth(@bridge.get(candidate, "before")))
        }),
      ]),
      "length",
    )
    let updates : @bridge.V = @bridge.value(
      @bridge.number(@bridge.get(selected, "length")) -
      @bridge.number(additions),
    )
    let blocked_draft : @bridge.V = @bridge.call(selected, "some", [
      @bridge.value((candidate : @bridge.V) => {
        @bridge.and_then(@bridge.get(candidate, "before"), () => {
          @bridge.value(
            @bridge.equal(
              @bridge.get(@bridge.get(candidate, "before"), "id"),
              editing.val,
            ),
          )
        })
      }),
    ])
    let total : @bridge.V = @bridge.add(
      @bridge.get(notes.val, "length"),
      additions,
    )
    @bridge.put(
      revision_apply.val,
      "disabled",
      @bridge.alternative(
        @bridge.alternative(
          @bridge.value(
            @bridge.equal(@bridge.get(selected, "length"), @bridge.value(0)),
          ),
          () => {
            @bridge.value(
              @bridge.number(total) > @bridge.number(@bridge.value(500)),
            )
          },
        ),
        () => blocked_draft,
      ),
    )
    |> ignore
    @bridge.put(
      revision_status.val,
      "textContent",
      @bridge.add(
        @bridge.add(
          @bridge.add(
            @bridge.add(
              @bridge.add(
                @bridge.add(
                  @bridge.add(
                    @bridge.add(
                      @bridge.add(
                        @bridge.add(
                          @bridge.add(
                            @bridge.add(
                              @bridge.add(
                                @bridge.add(
                                  @bridge.add(
                                    @bridge.add(
                                      @bridge.get(pending_revision.val, "name"),
                                      @bridge.value(": "),
                                    ),
                                    @bridge.get(
                                      @bridge.get(
                                        pending_revision.val,
                                        "candidates",
                                      ),
                                      "length",
                                    ),
                                  ),
                                  @bridge.value(" proposed changes; "),
                                ),
                                @bridge.get(pending_revision.val, "unchanged"),
                              ),
                              @bridge.value(" identical notes; "),
                            ),
                            @bridge.get(pending_revision.val, "currentOnly"),
                          ),
                          @bridge.value(" current-only notes kept. Selected: "),
                        ),
                        updates,
                      ),
                      @bridge.value(" replacements, "),
                    ),
                    additions,
                  ),
                  @bridge.value(" additions; "),
                ),
                @bridge.value(
                  @bridge.number(
                    @bridge.get(
                      @bridge.get(pending_revision.val, "candidates"),
                      "length",
                    ),
                  ) -
                  @bridge.number(@bridge.get(selected, "length")),
                ),
              ),
              @bridge.value(" proposals not selected. Result: "),
            ),
            total,
          ),
          @bridge.value(" notes. "),
        ),
        if @bridge.truth(
            @bridge.value(
              @bridge.number(total) > @bridge.number(@bridge.value(500)),
            ),
          ) {
          @bridge.value(
            "Cannot apply: result exceeds 500 notes. Deselect additions.",
          )
        } else if @bridge.truth(blocked_draft) {
          @bridge.value(
            "Cannot apply: a selected issue is open in the note editor. Cancel that edit, or save it and review the file again.",
          )
        } else {
          @bridge.value(
            "Unselected and current-only notes stay unchanged. No deletion or automatic status reconciliation.",
          )
        },
      ),
    )
    |> ignore
    @bridge.missing
  })
  preview_import.val = @bridge.value((loaded : @bridge.V) => {
    let merge : @bridge.V = @bridge.invoke(merge_notebooks.val, [loaded])
    ({
      pending_import.val = @bridge.object([
        ("loaded", loaded),
        ("merge", merge),
        ("revision", revision.val),
      ])
      pending_import.val
    })
    |> ignore
    @bridge.put(
      note_apply.val,
      "disabled",
      @bridge.value(
        !@bridge.equal(@bridge.get(loaded, "length"), @bridge.value(1)),
      ),
    )
    |> ignore
    @bridge.put(
      revision_open.val,
      "disabled",
      @bridge.value(
        !@bridge.equal(@bridge.get(loaded, "length"), @bridge.value(1)),
      ),
    )
    |> ignore
    @bridge.put(
      note_merge.val,
      "disabled",
      @bridge.alternative(
        @bridge.value(
          @bridge.equal(
            @bridge.get(@bridge.get(merge, "additions"), "length"),
            @bridge.value(0),
          ),
        ),
        () => {
          @bridge.value(
            @bridge.number(@bridge.get(@bridge.get(merge, "notes"), "length")) >
            @bridge.number(@bridge.value(500)),
          )
        },
      ),
    )
    |> ignore
    @bridge.put(note_discard.val, "disabled", @bridge.value(false)) |> ignore
    let replacement : @bridge.V = if @bridge.truth(
        @bridge.value(
          @bridge.equal(@bridge.get(loaded, "length"), @bridge.value(1)),
        ),
      ) {
      @bridge.add(
        @bridge.add(
          @bridge.value(" Replace current notebook will replace "),
          @bridge.get(notes.val, "length"),
        ),
        @bridge.value(
          " current notes and any uncommitted editor text. Download current notes first if you want both.",
        ),
      )
    } else {
      @bridge.value(
        " Replacement is available only when selecting one notebook.",
      )
    }
    @bridge.put(
      note_import_status.val,
      "textContent",
      @bridge.add(
        @bridge.add(
          @bridge.add(
            @bridge.add(
              @bridge.add(
                @bridge.add(
                  @bridge.add(
                    @bridge.add(
                      @bridge.add(
                        @bridge.add(
                          @bridge.add(
                            @bridge.add(
                              @bridge.add(
                                @bridge.add(
                                  @bridge.add(
                                    @bridge.get(loaded, "length"),
                                    @bridge.value(" matching notebook(s): "),
                                  ),
                                  @bridge.call(loaded, "reduce", [
                                    @bridge.value((
                                      count : @bridge.V,
                                      file : @bridge.V,
                                    ) => {
                                      @bridge.add(
                                        count,
                                        @bridge.get(
                                          @bridge.get(file, "notes"),
                                          "length",
                                        ),
                                      )
                                    }),
                                    @bridge.value(0),
                                  ]),
                                ),
                                @bridge.value(
                                  " incoming notes. Merge preview: ",
                                ),
                              ),
                              @bridge.get(
                                @bridge.get(merge, "additions"),
                                "length",
                              ),
                            ),
                            @bridge.value(" additions, "),
                          ),
                          @bridge.get(merge, "duplicates"),
                        ),
                        @bridge.value(" exact duplicates skipped, "),
                      ),
                      @bridge.get(merge, "variants"),
                    ),
                    @bridge.value(
                      " differing-status additions kept separately, ",
                    ),
                  ),
                  @bridge.get(@bridge.get(merge, "conflicts"), "length"),
                ),
                @bridge.value(
                  " same-ID content conflicts. Merge keeps both distinct contents, assigning new local IDs to additions; ",
                ),
              ),
              @bridge.get(@bridge.get(merge, "notes"), "length"),
            ),
            @bridge.value(" total notes. "),
          ),
          if @bridge.truth(
              @bridge.value(
                @bridge.number(
                  @bridge.get(@bridge.get(merge, "notes"), "length"),
                ) >
                @bridge.number(@bridge.value(500)),
              ),
            ) {
            @bridge.value(
              "Merge blocked: the combined notebook exceeds 500 notes. Select fewer notebooks or keep separate notebooks.",
            )
          } else if @bridge.truth(
              @bridge.value(
                @bridge.equal(
                  @bridge.get(@bridge.get(merge, "additions"), "length"),
                  @bridge.value(0),
                ),
              ),
            ) {
            @bridge.value("Nothing new to merge.")
          } else {
            @bridge.value(
              "Merge keeps current notes and uncommitted editor text.",
            )
          },
        ),
        replacement,
      ),
    )
    |> ignore
    @bridge.call(loaded, "forEach", [
      @bridge.value((file : @bridge.V) => {
        let row : @bridge.V = @bridge.call(
          @bridge.global("document"),
          "createElement",
          [@bridge.value("li")],
        )
        @bridge.put(
          row,
          "textContent",
          @bridge.add(
            @bridge.add(
              @bridge.add(
                @bridge.add(
                  @bridge.value("Selected file: "),
                  @bridge.get(file, "name"),
                ),
                @bridge.value(" · "),
              ),
              @bridge.get(@bridge.get(file, "notes"), "length"),
            ),
            @bridge.value(" notes (filename is not reviewer identity)."),
          ),
        )
        |> ignore
        @bridge.call(merge_preview.val, "appendChild", [row]) |> ignore
        @bridge.missing
      }),
    ])
    |> ignore
    @bridge.call(@bridge.get(merge, "conflicts"), "forEach", [
      @bridge.value((conflict : @bridge.V) => {
        let row : @bridge.V = @bridge.call(
          @bridge.global("document"),
          "createElement",
          [@bridge.value("li")],
        )
        @bridge.put(
          row,
          "textContent",
          @bridge.add(
            @bridge.add(
              @bridge.add(
                @bridge.add(
                  @bridge.add(
                    @bridge.add(
                      @bridge.add(
                        @bridge.value("ID conflict: "),
                        @bridge.get(conflict, "file"),
                      ),
                      @bridge.value(" #"),
                    ),
                    @bridge.get(conflict, "id"),
                  ),
                  @bridge.value(" differs from "),
                ),
                @bridge.call(@bridge.get(conflict, "prior"), "join", [
                  @bridge.value(", "),
                ]),
              ),
              @bridge.value(". "),
            ),
            if @bridge.truth(@bridge.get(conflict, "duplicate")) {
              @bridge.value(
                "This exact content already exists and is coalesced; both distinct contents remain.",
              )
            } else {
              @bridge.value(
                "Keep both distinct contents; the incoming note receives a new local ID.",
              )
            },
          ),
        )
        |> ignore
        @bridge.call(merge_preview.val, "appendChild", [row]) |> ignore
        @bridge.missing
      }),
    ])
    |> ignore
    @bridge.call(
      @bridge.call(@bridge.get(merge, "additions"), "slice", [
        @bridge.value(0),
        @bridge.value(500),
      ]),
      "forEach",
      [
        @bridge.value((addition : @bridge.V) => {
          let row : @bridge.V = @bridge.call(
            @bridge.global("document"),
            "createElement",
            [@bridge.value("li")],
          )
          @bridge.put(row, "className", @bridge.value("words")) |> ignore
          @bridge.put(
            row,
            "textContent",
            @bridge.add(
              @bridge.add(
                @bridge.add(
                  @bridge.add(
                    @bridge.add(
                      @bridge.add(
                        @bridge.add(
                          @bridge.add(
                            @bridge.add(
                              @bridge.add(
                                @bridge.add(
                                  @bridge.add(
                                    @bridge.value("Add as #"),
                                    @bridge.get(
                                      @bridge.get(addition, "note"),
                                      "id",
                                    ),
                                  ),
                                  @bridge.value(" from "),
                                ),
                                @bridge.get(addition, "file"),
                              ),
                              @bridge.value(" (source #"),
                            ),
                            @bridge.get(addition, "sourceId"),
                          ),
                          @bridge.value("): "),
                        ),
                        @bridge.invoke(span_label.val, [
                          @bridge.get(addition, "note"),
                        ]),
                      ),
                      @bridge.value(" · "),
                    ),
                    if @bridge.truth(
                        @bridge.get(@bridge.get(addition, "note"), "resolved"),
                      ) {
                      @bridge.value("Resolved")
                    } else {
                      @bridge.value("Open")
                    },
                  ),
                  if @bridge.truth(@bridge.get(addition, "variant")) {
                    @bridge.value(" · Different status retained separately")
                  } else {
                    @bridge.value("")
                  },
                ),
                @bridge.value("\n"),
              ),
              @bridge.get(@bridge.get(addition, "note"), "text"),
            ),
          )
          |> ignore
          @bridge.call(merge_preview.val, "appendChild", [row]) |> ignore
          @bridge.missing
        }),
      ],
    )
    |> ignore
    if @bridge.truth(
        @bridge.value(
          @bridge.number(@bridge.get(@bridge.get(merge, "additions"), "length")) >
          @bridge.number(@bridge.value(500)),
        ),
      ) {
      let row : @bridge.V = @bridge.call(
        @bridge.global("document"),
        "createElement",
        [@bridge.value("li")],
      )
      @bridge.put(
        row,
        "textContent",
        @bridge.value(
          "Only the first 500 proposed additions are shown. This over-capacity merge cannot be applied.",
        ),
      )
      |> ignore
      @bridge.call(merge_preview.val, "appendChild", [row]) |> ignore
    }
    @bridge.missing
  })
  note_status.val = @bridge.call(@bridge.global("document"), "getElementById", [
    @bridge.value("review-status"),
  ])
  note_text.val = @bridge.call(@bridge.global("document"), "getElementById", [
    @bridge.value("review-text"),
  ])
  note_anchor.val = @bridge.call(@bridge.global("document"), "getElementById", [
    @bridge.value("review-anchor"),
  ])
  note_save.val = @bridge.call(@bridge.global("document"), "getElementById", [
    @bridge.value("review-save"),
  ])
  note_filter.val = @bridge.call(@bridge.global("document"), "getElementById", [
    @bridge.value("review-filter"),
  ])
  note_search.val = @bridge.call(@bridge.global("document"), "getElementById", [
    @bridge.value("review-search"),
  ])
  note_chapter.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("review-chapter")],
  )
  note_order.val = @bridge.call(@bridge.global("document"), "getElementById", [
    @bridge.value("review-order"),
  ])
  note_previous.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("review-previous")],
  )
  note_next.val = @bridge.call(@bridge.global("document"), "getElementById", [
    @bridge.value("review-next"),
  ])
  note_navigation.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("review-navigation")],
  )
  brief_scope.val = @bridge.call(@bridge.global("document"), "getElementById", [
    @bridge.value("review-brief-scope"),
  ])
  brief_button.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("review-brief-download")],
  )
  brief_status.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("review-brief-status")],
  )
  let mut brief_url : @bridge.V = @bridge.null_value
  @bridge.put(brief_scope.val, "value", @bridge.value("matching")) |> ignore
  selected_issue.val = @bridge.null_value
  scopes.val = @bridge.list([
    @bridge.object([
      ("title", @bridge.value("All chapters")),
      ("start", @bridge.value(0)),
      ("end", @bridge.get(data.val, "duration_ms")),
    ]),
  ])
  if @bridge.truth(
      @bridge.and_then(
        @bridge.get(@bridge.get(data.val, "chapters"), "length"),
        () => {
          @bridge.value(
            @bridge.number(
              @bridge.get(
                @bridge.get(
                  @bridge.get(data.val, "chapters"),
                  @bridge.text(@bridge.value(0)),
                ),
                "start_ms",
              ),
            ) >
            @bridge.number(@bridge.value(0)),
          )
        },
      ),
    ) {
    @bridge.call(scopes.val, "push", [
      @bridge.object([
        ("title", @bridge.value("Before first chapter")),
        ("start", @bridge.value(0)),
        (
          "end",
          @bridge.get(
            @bridge.get(
              @bridge.get(data.val, "chapters"),
              @bridge.text(@bridge.value(0)),
            ),
            "start_ms",
          ),
        ),
      ]),
    ])
    |> ignore
  }
  @bridge.call(@bridge.get(data.val, "chapters"), "forEach", [
    @bridge.value((chapter : @bridge.V, index : @bridge.V) => {
      @bridge.call(scopes.val, "push", [
        @bridge.object([
          (
            "title",
            @bridge.add(
              @bridge.add(
                @bridge.add(index, @bridge.value(1)),
                @bridge.value(". "),
              ),
              @bridge.get(chapter, "title"),
            ),
          ),
          ("start", @bridge.get(chapter, "start_ms")),
          (
            "end",
            if @bridge.truth(
                @bridge.value(
                  @bridge.number(@bridge.add(index, @bridge.value(1))) <
                  @bridge.number(
                    @bridge.get(@bridge.get(data.val, "chapters"), "length"),
                  ),
                ),
              ) {
              @bridge.get(
                @bridge.get(
                  @bridge.get(data.val, "chapters"),
                  @bridge.text(@bridge.add(index, @bridge.value(1))),
                ),
                "start_ms",
              )
            } else {
              @bridge.get(data.val, "duration_ms")
            },
          ),
        ]),
      ])
    }),
  ])
  |> ignore
  @bridge.call(scopes.val, "forEach", [
    @bridge.value((scope : @bridge.V, index : @bridge.V) => {
      let option : @bridge.V = @bridge.call(
        @bridge.global("document"),
        "createElement",
        [@bridge.value("option")],
      )
      @bridge.put(
        option,
        "value",
        @bridge.invoke(@bridge.global("String"), [index]),
      )
      |> ignore
      @bridge.put(option, "textContent", @bridge.get(scope, "title")) |> ignore
      @bridge.call(note_chapter.val, "appendChild", [option]) |> ignore
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.put(note_chapter.val, "value", @bridge.value("0")) |> ignore
  @bridge.put(note_order.val, "value", @bridge.value("created")) |> ignore
  @bridge.call(note_previous.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      let note : @bridge.V = @bridge.invoke(adjacent_issue.val, [
        @bridge.value(-@bridge.number(@bridge.value(1))),
      ])
      if @bridge.truth(note) {
        @bridge.invoke(visit_issue.val, [note]) |> ignore
      }
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.call(note_next.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      let note : @bridge.V = @bridge.invoke(adjacent_issue.val, [
        @bridge.value(1),
      ])
      if @bridge.truth(note) {
        @bridge.invoke(visit_issue.val, [note]) |> ignore
      }
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.call(note_search.val, "addEventListener", [
    @bridge.value("input"),
    reset_triage.val,
  ])
  |> ignore
  @bridge.call(note_chapter.val, "addEventListener", [
    @bridge.value("change"),
    reset_triage.val,
  ])
  |> ignore
  @bridge.call(note_order.val, "addEventListener", [
    @bridge.value("change"),
    @bridge.value(() => @bridge.invoke(render_notes.val, [])),
  ])
  |> ignore
  let note_file : @bridge.V = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("review-file")],
  )
  note_apply.val = @bridge.call(@bridge.global("document"), "getElementById", [
    @bridge.value("review-apply"),
  ])
  note_merge.val = @bridge.call(@bridge.global("document"), "getElementById", [
    @bridge.value("review-merge"),
  ])
  note_discard.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("review-discard-import")],
  )
  merge_preview.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("review-merge-preview")],
  )
  note_import_status.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("review-import-status")],
  )
  revision_open.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("review-revision-open")],
  )
  revision_panel.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("review-revision-panel")],
  )
  revision_list.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("review-revision-list")],
  )
  revision_status.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("review-revision-status")],
  )
  revision_apply.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("review-revision-apply")],
  )
  pending_revision.val = @bridge.null_value
  source.val = @bridge.object([
    (
      "media_sha256",
      @bridge.get(
        @bridge.call(@bridge.global("document"), "getElementById", [
          @bridge.value("screening-source-sha256"),
        ]),
        "textContent",
      ),
    ),
    ("plan_json", @bridge.call(@bridge.global("JSON"), "stringify", [data.val])),
  ])
  notes.val = @bridge.list([])
  editing.val = @bridge.null_value
  anchor.val = @bridge.null_value
  revision.val = @bridge.value(0)
  last_download.val = @bridge.value(-@bridge.number(@bridge.value(1)))
  import_epoch.val = @bridge.value(0)
  pending_import.val = @bridge.null_value
  let mut download_url : @bridge.V = @bridge.null_value
  undo_button.val = @bridge.call(@bridge.global("document"), "getElementById", [
    @bridge.value("review-undo"),
  ])
  redo_button.val = @bridge.call(@bridge.global("document"), "getElementById", [
    @bridge.value("review-redo"),
  ])
  history_status.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("review-history-status")],
  )
  history.val = @bridge.list([
    @bridge.object([("json", @bridge.value("[]")), ("label", @bridge.value(""))]),
  ])
  history_index.val = @bridge.value(0)
  @bridge.call(undo_button.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      @bridge.invoke(restore_history.val, [
        @bridge.value(-@bridge.number(@bridge.value(1))),
      ])
    }),
  ])
  |> ignore
  @bridge.call(redo_button.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => @bridge.invoke(restore_history.val, [@bridge.value(1)])),
  ])
  |> ignore
  @bridge.call(note_text.val, "addEventListener", [
    @bridge.value("input"),
    show_history.val,
  ])
  |> ignore
  @bridge.call(
    @bridge.call(@bridge.global("document"), "getElementById", [
      @bridge.value("review-point"),
    ]),
    "addEventListener",
    [
      @bridge.value("click"),
      @bridge.value(() => {
        if @bridge.truth(
            @bridge.alternative(
              @bridge.value(
                @bridge.equal(
                  @bridge.get(video.val, "readyState"),
                  @bridge.value(0),
                ),
              ),
              () => {
                @bridge.value(
                  !@bridge.truth(
                    @bridge.call(@bridge.global("Number"), "isFinite", [
                      @bridge.get(video.val, "currentTime"),
                    ]),
                  ),
                )
              },
            ),
          ) {
          @bridge.put(
            note_status.val,
            "textContent",
            @bridge.value("Load the video and choose a position first."),
          )
          |> ignore
          return @bridge.missing
        }
        ({
          anchor.val = @bridge.object([
            (
              "start_ms",
              @bridge.call(@bridge.global("Math"), "max", [
                @bridge.value(0),
                @bridge.call(@bridge.global("Math"), "min", [
                  @bridge.call(@bridge.global("Math"), "round", [
                    @bridge.value(
                      @bridge.number(@bridge.get(video.val, "currentTime")) *
                      @bridge.number(@bridge.value(1000)),
                    ),
                  ]),
                  @bridge.call(@bridge.global("Math"), "floor", [
                    @bridge.invoke(media_end.val, []),
                  ]),
                ]),
              ]),
            ),
            ("end_ms", @bridge.null_value),
          ])
          anchor.val
        })
        |> ignore
        @bridge.invoke(show_anchor.val, []) |> ignore
        @bridge.missing
      }),
    ],
  )
  |> ignore
  @bridge.call(
    @bridge.call(@bridge.global("document"), "getElementById", [
      @bridge.value("review-range"),
    ]),
    "addEventListener",
    [
      @bridge.value("click"),
      @bridge.value(() => {
        if @bridge.truth(
            @bridge.alternative(
              @bridge.alternative(
                @bridge.value(
                  !@bridge.truth(@bridge.invoke(valid_range.val, [])),
                ),
                () => {
                  @bridge.value(
                    !@bridge.truth(
                      @bridge.call(@bridge.global("Number"), "isSafeInteger", [
                        range_start.val,
                      ]),
                    ),
                  )
                },
              ),
              () => {
                @bridge.value(
                  !@bridge.truth(
                    @bridge.call(@bridge.global("Number"), "isSafeInteger", [
                      range_end.val,
                    ]),
                  ),
                )
              },
            ),
          ) {
          @bridge.put(
            note_status.val,
            "textContent",
            @bridge.value(
              "Mark a valid A–B range first. The note is unchanged.",
            ),
          )
          |> ignore
          return @bridge.missing
        }
        ({
          anchor.val = @bridge.object([
            ("start_ms", range_start.val),
            ("end_ms", range_end.val),
          ])
          anchor.val
        })
        |> ignore
        @bridge.invoke(show_anchor.val, []) |> ignore
        @bridge.missing
      }),
    ],
  )
  |> ignore
  @bridge.call(
    @bridge.call(@bridge.global("document"), "getElementById", [
      @bridge.value("review-cancel"),
    ]),
    "addEventListener",
    [@bridge.value("click"), reset_editor.val],
  )
  |> ignore
  @bridge.call(note_save.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      if @bridge.truth(
          @bridge.alternative(
            @bridge.alternative(
              @bridge.alternative(@bridge.value(!@bridge.truth(anchor.val)), () => {
                @bridge.value(
                  !@bridge.truth(
                    @bridge.call(@bridge.get(note_text.val, "value"), "trim", []),
                  ),
                )
              }),
              () => {
                @bridge.value(
                  @bridge.number(
                    @bridge.get(@bridge.get(note_text.val, "value"), "length"),
                  ) >
                  @bridge.number(@bridge.value(2000)),
                )
              },
            ),
            () => {
              @bridge.call(
                @bridge.construct(@bridge.global("RegExp"), [
                  @bridge.value("\\u0000"),
                  @bridge.value(""),
                ]),
                "test",
                [@bridge.get(note_text.val, "value")],
              )
            },
          ),
        ) {
        @bridge.put(
          note_status.val,
          "textContent",
          @bridge.value(
            "Capture a position or range and enter 1–2000 characters of nonblank text without NUL.",
          ),
        )
        |> ignore
        return @bridge.missing
      }
      if @bridge.truth(
          @bridge.and_then(
            @bridge.value(@bridge.equal(editing.val, @bridge.null_value)),
            () => {
              @bridge.value(
                @bridge.number(@bridge.get(notes.val, "length")) >=
                @bridge.number(@bridge.value(500)),
              )
            },
          ),
        ) {
        @bridge.put(
          note_status.val,
          "textContent",
          @bridge.value("This notebook is limited to 500 notes."),
        )
        |> ignore
        return @bridge.missing
      }
      let action_label : @bridge.V = if @bridge.truth(
          @bridge.value(@bridge.equal(editing.val, @bridge.null_value)),
        ) {
        @bridge.value("Add note")
      } else {
        @bridge.value("Edit note")
      }
      if @bridge.truth(
          @bridge.value(@bridge.equal(editing.val, @bridge.null_value)),
        ) {
        let mut id : @bridge.V = @bridge.value(1)
        while @bridge.truth(
                @bridge.call(notes.val, "some", [
                  @bridge.value((note : @bridge.V) => {
                    @bridge.value(@bridge.equal(@bridge.get(note, "id"), id))
                  }),
                ]),
              ) {
          ({
            id = @bridge.add(id, @bridge.value(1))
            id
          })
          |> ignore
        }
        @bridge.call(notes.val, "push", [
          {
            let object_18711 = @bridge.object([])
            @bridge.put(object_18711, "id", id) |> ignore
            @bridge.call(@bridge.global("Object"), "assign", [
              object_18711,
              anchor.val,
            ])
            |> ignore
            @bridge.put(
              object_18711,
              "text",
              @bridge.get(note_text.val, "value"),
            )
            |> ignore
            @bridge.put(object_18711, "resolved", @bridge.value(false))
            |> ignore
            object_18711
          },
        ])
        |> ignore
      } else {
        let note : @bridge.V = @bridge.call(notes.val, "find", [
          @bridge.value((note : @bridge.V) => {
            @bridge.value(@bridge.equal(@bridge.get(note, "id"), editing.val))
          }),
        ])
        @bridge.call(@bridge.global("Object"), "assign", [
          note,
          anchor.val,
          @bridge.object([("text", @bridge.get(note_text.val, "value"))]),
        ])
        |> ignore
        if @bridge.truth(
            @bridge.and_then(selected_issue.val, () => {
              @bridge.value(
                @bridge.equal(
                  @bridge.get(selected_issue.val, "id"),
                  @bridge.get(note, "id"),
                ),
              )
            }),
          ) {
          ({
            selected_issue.val = @bridge.object([
              ("id", @bridge.get(note, "id")),
              ("start_ms", @bridge.get(note, "start_ms")),
            ])
            selected_issue.val
          })
          |> ignore
        }
      }
      @bridge.invoke(reset_editor.val, []) |> ignore
      @bridge.invoke(changed.val, [
        @bridge.value("Note saved in this page session."),
        action_label,
      ])
      |> ignore
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.call(note_filter.val, "addEventListener", [
    @bridge.value("change"),
    reset_triage.val,
  ])
  |> ignore
  @bridge.call(
    @bridge.call(@bridge.global("document"), "getElementById", [
      @bridge.value("review-download"),
    ]),
    "addEventListener",
    [
      @bridge.value("click"),
      @bridge.value(() => {
        match
          @bridge.attempt(() => {
            let notebook : @bridge.V = @bridge.object([
              ("contract", @bridge.value("mooncast.screening-notebook.v1")),
              ("source", source.val),
              ("notes", notes.val),
            ])
            let blob : @bridge.V = @bridge.construct(@bridge.global("Blob"), [
              @bridge.list([
                @bridge.add(
                  @bridge.call(@bridge.global("JSON"), "stringify", [
                    notebook,
                    @bridge.null_value,
                    @bridge.value(2),
                  ]),
                  @bridge.value("\n"),
                ),
              ]),
              @bridge.object([("type", @bridge.value("application/json"))]),
            ])
            if @bridge.truth(
                @bridge.value(
                  @bridge.number(@bridge.get(blob, "size")) >
                  @bridge.number(
                    @bridge.value(
                      @bridge.number(
                        @bridge.value(
                          @bridge.number(@bridge.value(64)) *
                          @bridge.number(@bridge.value(1024)),
                        ),
                      ) *
                      @bridge.number(@bridge.value(1024)),
                    ),
                  ),
                ),
              ) {
              return Some(
                @bridge.throw_error(
                  @bridge.invoke(@bridge.global("Error"), [
                    @bridge.value("Notebook exceeds 64 MiB"),
                  ]),
                ),
              )
            }
            if @bridge.truth(download_url) {
              @bridge.call(@bridge.global("URL"), "revokeObjectURL", [
                download_url,
              ])
              |> ignore
            }
            ({
              download_url = @bridge.call(
                @bridge.global("URL"),
                "createObjectURL",
                [blob],
              )
              download_url
            })
            |> ignore
            let link : @bridge.V = @bridge.call(
              @bridge.global("document"),
              "createElement",
              [@bridge.value("a")],
            )
            @bridge.put(link, "href", download_url) |> ignore
            @bridge.put(link, "download", @bridge.value("screening-notes.json"))
            |> ignore
            @bridge.call(
              @bridge.get(@bridge.global("document"), "body"),
              "appendChild",
              [link],
            )
            |> ignore
            @bridge.call(link, "click", []) |> ignore
            @bridge.call(link, "remove", []) |> ignore
            ({
              last_download.val = revision.val
              last_download.val
            })
            |> ignore
            @bridge.invoke(render_notes.val, [
              @bridge.value(
                "Notebook download requested; check that your browser saved the file. Uncommitted text in the editor is not included.",
              ),
            ])
            |> ignore
            None
          }) {
          Ok(Some(result)) => return result
          Ok(None) => ()
          Err(_) =>
            @bridge.put(
              note_status.val,
              "textContent",
              @bridge.value(
                "This browser could not download the notebook. Your notes remain here; try again before closing this page.",
              ),
            )
            |> ignore
        }
        @bridge.missing
      }),
    ],
  )
  |> ignore
  @bridge.call(brief_scope.val, "addEventListener", [
    @bridge.value("change"),
    show_brief.val,
  ])
  |> ignore
  @bridge.call(brief_button.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      let selected : @bridge.V = @bridge.invoke(brief_notes.val, [])
      if @bridge.truth(
          @bridge.value(!@bridge.truth(@bridge.get(selected, "length"))),
        ) {
        @bridge.invoke(show_brief.val, []) |> ignore
        return @bridge.missing
      }
      match
        @bridge.attempt(() => {
          let blob : @bridge.V = @bridge.construct(@bridge.global("Blob"), [
            @bridge.list([@bridge.invoke(feedback_brief.val, [selected])]),
            @bridge.object([("type", @bridge.value("text/html;charset=utf-8"))]),
          ])
          if @bridge.truth(
              @bridge.value(
                @bridge.number(@bridge.get(blob, "size")) >
                @bridge.number(
                  @bridge.value(
                    @bridge.number(
                      @bridge.value(
                        @bridge.number(@bridge.value(16)) *
                        @bridge.number(@bridge.value(1024)),
                      ),
                    ) *
                    @bridge.number(@bridge.value(1024)),
                  ),
                ),
              ),
            ) {
            return Some(
              @bridge.throw_error(
                @bridge.invoke(@bridge.global("Error"), [
                  @bridge.value("Feedback brief exceeds 16 MiB"),
                ]),
              ),
            )
          }
          let url : @bridge.V = @bridge.call(
            @bridge.global("URL"),
            "createObjectURL",
            [blob],
          )
          if @bridge.truth(brief_url) {
            @bridge.call(@bridge.global("URL"), "revokeObjectURL", [brief_url])
            |> ignore
          }
          ({
            brief_url = url
            brief_url
          })
          |> ignore
          let link : @bridge.V = @bridge.call(
            @bridge.global("document"),
            "createElement",
            [@bridge.value("a")],
          )
          @bridge.put(link, "href", brief_url) |> ignore
          @bridge.put(
            link,
            "download",
            @bridge.value("screening-feedback.html"),
          )
          |> ignore
          @bridge.call(
            @bridge.get(@bridge.global("document"), "body"),
            "appendChild",
            [link],
          )
          |> ignore
          {
            let click = @bridge.attempt(() => {
              @bridge.call(link, "click", []) |> ignore
              None
            })
            @bridge.call(link, "remove", []) |> ignore
            match click {
              Ok(Some(result)) => return Some(result)
              Ok(None) => ()
              Err(failure) => return Some(@bridge.throw_error(failure))
            }
          }
          @bridge.put(
            brief_status.val,
            "textContent",
            @bridge.add(
              @bridge.add(
                @bridge.add(
                  @bridge.add(
                    @bridge.value("Feedback brief download requested for "),
                    @bridge.get(selected, "length"),
                  ),
                  @bridge.value(" of "),
                ),
                @bridge.get(notes.val, "length"),
              ),
              @bridge.value(
                " saved notes; check that your browser saved screening-feedback.html. Open it to read or print. Download notebook separately to keep editable notes.",
              ),
            ),
          )
          |> ignore
          None
        }) {
        Ok(Some(result)) => return result
        Ok(None) => ()
        Err(_) =>
          @bridge.put(
            brief_status.val,
            "textContent",
            @bridge.value(
              "This browser could not download the feedback brief. Notes and editor draft remain unchanged; try again or download the notebook before closing.",
            ),
          )
          |> ignore
      }
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.call(revision_open.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      if @bridge.truth(
          @bridge.alternative(
            @bridge.alternative(
              @bridge.value(!@bridge.truth(pending_import.val)),
              () => {
                @bridge.value(
                  !@bridge.equal(
                    @bridge.get(pending_import.val, "revision"),
                    revision.val,
                  ),
                )
              },
            ),
            () => {
              @bridge.value(
                !@bridge.equal(
                  @bridge.get(
                    @bridge.get(pending_import.val, "loaded"),
                    "length",
                  ),
                  @bridge.value(1),
                ),
              )
            },
          ),
        ) {
        return @bridge.missing
      }
      @bridge.invoke(clear_revision.val, []) |> ignore
      let file : @bridge.V = @bridge.get(
        @bridge.get(pending_import.val, "loaded"),
        @bridge.text(@bridge.value(0)),
      )
      let current : @bridge.V = @bridge.construct(@bridge.global("Map"), [
        @bridge.call(notes.val, "map", [
          @bridge.value((note : @bridge.V) => {
            @bridge.list([@bridge.get(note, "id"), note])
          }),
        ]),
      ])
      let incoming_ids : @bridge.V = @bridge.construct(@bridge.global("Set"), [
        @bridge.call(@bridge.get(file, "notes"), "map", [
          @bridge.value((note : @bridge.V) => @bridge.get(note, "id")),
        ]),
      ])
      let exact : @bridge.V = @bridge.value((note : @bridge.V) => {
        @bridge.call(@bridge.global("JSON"), "stringify", [
          @bridge.list([
            @bridge.get(note, "start_ms"),
            @bridge.get(note, "end_ms"),
            @bridge.get(note, "text"),
            @bridge.get(note, "resolved"),
          ]),
        ])
      })
      let candidates : @bridge.V = @bridge.call(
        @bridge.call(@bridge.get(file, "notes"), "filter", [
          @bridge.value((note : @bridge.V) => {
            @bridge.alternative(
              @bridge.value(
                !@bridge.truth(
                  @bridge.call(current, "has", [@bridge.get(note, "id")]),
                ),
              ),
              () => {
                @bridge.value(
                  !@bridge.equal(
                    @bridge.invoke(exact, [note]),
                    @bridge.invoke(exact, [
                      @bridge.call(current, "get", [@bridge.get(note, "id")]),
                    ]),
                  ),
                )
              },
            )
          }),
        ]),
        "map",
        [
          @bridge.value((note : @bridge.V) => {
            @bridge.object([
              (
                "before",
                if @bridge.truth(
                    @bridge.call(current, "has", [@bridge.get(note, "id")]),
                  ) {
                  let object_32843 = @bridge.object([])
                  @bridge.call(@bridge.global("Object"), "assign", [
                    object_32843,
                    @bridge.call(current, "get", [@bridge.get(note, "id")]),
                  ])
                  |> ignore
                  object_32843
                } else {
                  @bridge.null_value
                },
              ),
              (
                "after",
                {
                  let object_32884 = @bridge.object([])
                  @bridge.call(@bridge.global("Object"), "assign", [
                    object_32884, note,
                  ])
                  |> ignore
                  object_32884
                },
              ),
              ("selected", @bridge.value(false)),
            ])
          }),
        ],
      )
      let review : @bridge.V = @bridge.object([
        ("name", @bridge.get(file, "name")),
        ("revision", revision.val),
        ("candidates", candidates),
        (
          "unchanged",
          @bridge.value(
            @bridge.number(@bridge.get(@bridge.get(file, "notes"), "length")) -
            @bridge.number(@bridge.get(candidates, "length")),
          ),
        ),
        (
          "currentOnly",
          @bridge.get(
            @bridge.call(notes.val, "filter", [
              @bridge.value((note : @bridge.V) => {
                @bridge.value(
                  !@bridge.truth(
                    @bridge.call(incoming_ids, "has", [@bridge.get(note, "id")]),
                  ),
                )
              }),
            ]),
            "length",
          ),
        ),
      ])
      ({
        pending_revision.val = review
        pending_revision.val
      })
      |> ignore
      @bridge.put(revision_panel.val, "hidden", @bridge.value(false)) |> ignore
      @bridge.call(candidates, "forEach", [
        @bridge.value((candidate : @bridge.V) => {
          let before : Ref[@bridge.V] = Ref(@bridge.missing)
          let after : Ref[@bridge.V] = Ref(@bridge.missing)
          let row : @bridge.V = @bridge.call(
            @bridge.global("document"),
            "createElement",
            [@bridge.value("li")],
          )
          let label : @bridge.V = @bridge.call(
            @bridge.global("document"),
            "createElement",
            [@bridge.value("label")],
          )
          let choice : @bridge.V = @bridge.call(
            @bridge.global("document"),
            "createElement",
            [@bridge.value("input")],
          )
          @bridge.put(choice, "type", @bridge.value("checkbox")) |> ignore
          @bridge.put(choice, "checked", @bridge.value(false)) |> ignore
          @bridge.call(label, "appendChild", [choice]) |> ignore
          let title : @bridge.V = @bridge.call(
            @bridge.global("document"),
            "createElement",
            [@bridge.value("span")],
          )
          @bridge.put(
            title,
            "textContent",
            if @bridge.truth(@bridge.get(candidate, "before")) {
              @bridge.add(
                @bridge.add(
                  @bridge.value(" Replace local issue #"),
                  @bridge.get(@bridge.get(candidate, "after"), "id"),
                ),
                @bridge.value(" with this incoming version"),
              )
            } else {
              @bridge.add(
                @bridge.add(
                  @bridge.value(" Add incoming issue #"),
                  @bridge.get(@bridge.get(candidate, "after"), "id"),
                ),
                @bridge.value(" as a new local note"),
              )
            },
          )
          |> ignore
          @bridge.call(label, "appendChild", [title]) |> ignore
          @bridge.call(row, "appendChild", [label]) |> ignore
          before.val = @bridge.call(
            @bridge.global("document"),
            "createElement",
            [@bridge.value("p")],
          )
          @bridge.put(before.val, "className", @bridge.value("words")) |> ignore
          @bridge.put(
            before.val,
            "textContent",
            if @bridge.truth(@bridge.get(candidate, "before")) {
              @bridge.add(
                @bridge.add(
                  @bridge.add(
                    @bridge.add(
                      @bridge.add(
                        @bridge.add(
                          @bridge.add(
                            @bridge.value("Current #"),
                            @bridge.get(@bridge.get(candidate, "before"), "id"),
                          ),
                          @bridge.value(" · "),
                        ),
                        @bridge.invoke(span_label.val, [
                          @bridge.get(candidate, "before"),
                        ]),
                      ),
                      @bridge.value(" · "),
                    ),
                    if @bridge.truth(
                        @bridge.get(
                          @bridge.get(candidate, "before"),
                          "resolved",
                        ),
                      ) {
                      @bridge.value("Resolved")
                    } else {
                      @bridge.value("Open")
                    },
                  ),
                  @bridge.value("\n"),
                ),
                @bridge.get(@bridge.get(candidate, "before"), "text"),
              )
            } else {
              @bridge.value(
                "Current: no note with this ID. This addition is not deduplicated by wording.",
              )
            },
          )
          |> ignore
          after.val = @bridge.call(
            @bridge.global("document"),
            "createElement",
            [@bridge.value("p")],
          )
          @bridge.put(after.val, "className", @bridge.value("words")) |> ignore
          @bridge.put(
            after.val,
            "textContent",
            @bridge.add(
              @bridge.add(
                @bridge.add(
                  @bridge.add(
                    @bridge.add(
                      @bridge.add(
                        @bridge.add(
                          @bridge.value("Incoming #"),
                          @bridge.get(@bridge.get(candidate, "after"), "id"),
                        ),
                        @bridge.value(" · "),
                      ),
                      @bridge.invoke(span_label.val, [
                        @bridge.get(candidate, "after"),
                      ]),
                    ),
                    @bridge.value(" · "),
                  ),
                  if @bridge.truth(
                      @bridge.get(@bridge.get(candidate, "after"), "resolved"),
                    ) {
                    @bridge.value("Resolved")
                  } else {
                    @bridge.value("Open")
                  },
                ),
                @bridge.value("\n"),
              ),
              @bridge.get(@bridge.get(candidate, "after"), "text"),
            ),
          )
          |> ignore
          @bridge.call(row, "appendChild", [before.val]) |> ignore
          @bridge.call(row, "appendChild", [after.val]) |> ignore
          @bridge.call(revision_list.val, "appendChild", [row]) |> ignore
          @bridge.call(choice, "addEventListener", [
            @bridge.value("change"),
            @bridge.value(() => {
              if @bridge.truth(
                  @bridge.alternative(
                    @bridge.value(!@bridge.equal(pending_revision.val, review)),
                    () => {
                      @bridge.value(
                        !@bridge.equal(
                          @bridge.get(review, "revision"),
                          revision.val,
                        ),
                      )
                    },
                  ),
                ) {
                return @bridge.missing
              }
              @bridge.put(candidate, "selected", @bridge.get(choice, "checked"))
              |> ignore
              @bridge.invoke(show_revision_selection.val, []) |> ignore
              @bridge.missing
            }),
          ])
          |> ignore
          @bridge.missing
        }),
      ])
      |> ignore
      @bridge.invoke(show_revision_selection.val, []) |> ignore
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.call(
    @bridge.call(@bridge.global("document"), "getElementById", [
      @bridge.value("review-revision-cancel"),
    ]),
    "addEventListener",
    [@bridge.value("click"), clear_revision.val],
  )
  |> ignore
  @bridge.call(revision_apply.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      if @bridge.truth(
          @bridge.alternative(
            @bridge.alternative(
              @bridge.alternative(
                @bridge.value(!@bridge.truth(pending_revision.val)),
                () => @bridge.value(!@bridge.truth(pending_import.val)),
              ),
              () => {
                @bridge.value(
                  !@bridge.equal(
                    @bridge.get(pending_revision.val, "revision"),
                    revision.val,
                  ),
                )
              },
            ),
            () => {
              @bridge.value(
                !@bridge.equal(
                  @bridge.get(pending_import.val, "revision"),
                  revision.val,
                ),
              )
            },
          ),
        ) {
        return @bridge.missing
      }
      let selected : @bridge.V = @bridge.invoke(revision_choices.val, [])
      let additions : @bridge.V = @bridge.call(selected, "filter", [
        @bridge.value((candidate : @bridge.V) => {
          @bridge.value(!@bridge.truth(@bridge.get(candidate, "before")))
        }),
      ])
      if @bridge.truth(
          @bridge.alternative(
            @bridge.alternative(
              @bridge.value(!@bridge.truth(@bridge.get(selected, "length"))),
              () => {
                @bridge.value(
                  @bridge.number(
                    @bridge.add(
                      @bridge.get(notes.val, "length"),
                      @bridge.get(additions, "length"),
                    ),
                  ) >
                  @bridge.number(@bridge.value(500)),
                )
              },
            ),
            () => {
              @bridge.call(selected, "some", [
                @bridge.value((candidate : @bridge.V) => {
                  @bridge.and_then(@bridge.get(candidate, "before"), () => {
                    @bridge.value(
                      @bridge.equal(
                        @bridge.get(@bridge.get(candidate, "before"), "id"),
                        editing.val,
                      ),
                    )
                  })
                }),
              ])
            },
          ),
        ) {
        @bridge.invoke(show_revision_selection.val, []) |> ignore
        return @bridge.missing
      }
      let replacements : @bridge.V = @bridge.construct(@bridge.global("Map"), [
        @bridge.call(
          @bridge.call(selected, "filter", [
            @bridge.value((candidate : @bridge.V) => {
              @bridge.get(candidate, "before")
            }),
          ]),
          "map",
          [
            @bridge.value((candidate : @bridge.V) => {
              @bridge.list([
                @bridge.get(@bridge.get(candidate, "before"), "id"),
                @bridge.get(candidate, "after"),
              ])
            }),
          ],
        ),
      ])
      ({
        notes.val = @bridge.call(
          @bridge.call(notes.val, "map", [
            @bridge.value((note : @bridge.V) => {
              let object_35423 = @bridge.object([])
              @bridge.call(@bridge.global("Object"), "assign", [
                object_35423,
                @bridge.alternative(
                  @bridge.call(replacements, "get", [@bridge.get(note, "id")]),
                  () => note,
                ),
              ])
              |> ignore
              object_35423
            }),
          ]),
          "concat",
          [
            @bridge.call(additions, "map", [
              @bridge.value((candidate : @bridge.V) => {
                let object_35501 = @bridge.object([])
                @bridge.call(@bridge.global("Object"), "assign", [
                  object_35501,
                  @bridge.get(candidate, "after"),
                ])
                |> ignore
                object_35501
              }),
            ]),
          ],
        )
        notes.val
      })
      |> ignore
      if @bridge.truth(
          @bridge.and_then(selected_issue.val, () => {
            @bridge.call(replacements, "has", [
              @bridge.get(selected_issue.val, "id"),
            ])
          }),
        ) {
        ({
          selected_issue.val = @bridge.object([
            ("id", @bridge.get(selected_issue.val, "id")),
            (
              "start_ms",
              @bridge.get(
                @bridge.call(replacements, "get", [
                  @bridge.get(selected_issue.val, "id"),
                ]),
                "start_ms",
              ),
            ),
          ])
          selected_issue.val
        })
        |> ignore
      }
      @bridge.invoke(changed.val, [
        @bridge.add(
          @bridge.add(
            @bridge.add(
              @bridge.add(
                @bridge.value("Applied "),
                @bridge.get(replacements, "size"),
              ),
              @bridge.value(" reviewed replacements and "),
            ),
            @bridge.get(additions, "length"),
          ),
          @bridge.value(
            " additions. Other saved notes and editor draft kept. Download the notebook to keep these revisions.",
          ),
        ),
        @bridge.value("Apply selected revisions"),
      ])
      |> ignore
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.call(note_file, "addEventListener", [
    @bridge.value("change"),
    @bridge.value(() => {
      @bridge.promise(() => {
        @bridge.invoke(invalidate_import.val, []) |> ignore
        let epoch : @bridge.V = import_epoch.val
        let source_revision : @bridge.V = revision.val
        let files : @bridge.V = @bridge.call(@bridge.global("Array"), "from", [
          @bridge.alternative(@bridge.get(note_file, "files"), () => {
            @bridge.list([])
          }),
        ])
        @bridge.put(note_file, "value", @bridge.value("")) |> ignore
        if @bridge.truth(
            @bridge.value(!@bridge.truth(@bridge.get(files, "length"))),
          ) {
          @bridge.put(
            note_import_status.val,
            "textContent",
            @bridge.value("No notebook selected. Current notes are unchanged."),
          )
          |> ignore
          return @bridge.missing
        }
        if @bridge.truth(
            @bridge.value(
              @bridge.number(@bridge.get(files, "length")) >
              @bridge.number(@bridge.value(10)),
            ),
          ) {
          @bridge.put(
            note_import_status.val,
            "textContent",
            @bridge.value(
              "Select at most 10 notebooks at a time. Current notes are unchanged.",
            ),
          )
          |> ignore
          return @bridge.missing
        }
        if @bridge.truth(
            @bridge.value(
              @bridge.number(
                @bridge.call(files, "reduce", [
                  @bridge.value((size : @bridge.V, file : @bridge.V) => {
                    @bridge.add(size, @bridge.get(file, "size"))
                  }),
                  @bridge.value(0),
                ]),
              ) >
              @bridge.number(
                @bridge.value(
                  @bridge.number(
                    @bridge.value(
                      @bridge.number(@bridge.value(64)) *
                      @bridge.number(@bridge.value(1024)),
                    ),
                  ) *
                  @bridge.number(@bridge.value(1024)),
                ),
              ),
            ),
          ) {
          @bridge.put(
            note_import_status.val,
            "textContent",
            @bridge.value(
              "Notebook selection exceeds 64 MiB. Current notes are unchanged.",
            ),
          )
          |> ignore
          return @bridge.missing
        }
        @bridge.put(note_discard.val, "disabled", @bridge.value(false))
        |> ignore
        @bridge.put(
          note_import_status.val,
          "textContent",
          @bridge.value("Reading notebooks; current notes are unchanged."),
        )
        |> ignore
        match
          @bridge.attempt_async(() => {
            let loaded : @bridge.V = @bridge.list([])
            for index = @bridge.value(0)
                @bridge.truth(
                 @bridge.value(
                   @bridge.number(index) <
                   @bridge.number(@bridge.get(files, "length")),
                 ),
               )
                index = @bridge.add(index, @bridge.value(1)) {
              let file : @bridge.V = @bridge.get(files, @bridge.text(index))
              let name : @bridge.V = @bridge.add(
                @bridge.add(
                  @bridge.value("Notebook "),
                  @bridge.add(index, @bridge.value(1)),
                ),
                if @bridge.truth(@bridge.get(file, "name")) {
                  @bridge.add(
                    @bridge.add(@bridge.value(" ("), @bridge.get(file, "name")),
                    @bridge.value(")"),
                  )
                } else {
                  @bridge.value("")
                },
              )
              match
                @bridge.attempt_async(() => {
                  let raw : @bridge.V = @bridge.wait(() => {
                    @bridge.call(file, "text", [])
                  })
                  if @bridge.truth(
                      @bridge.alternative(
                        @bridge.value(!@bridge.equal(epoch, import_epoch.val)),
                        () => {
                          @bridge.value(
                            !@bridge.equal(source_revision, revision.val),
                          )
                        },
                      ),
                    ) {
                    return Some(@bridge.missing)
                  }
                  @bridge.checked(() => {
                    @bridge.call(loaded, "push", [
                      @bridge.object([
                        ("name", name),
                        (
                          "notes",
                          @bridge.invoke(validate_notebook.val, [
                            @bridge.call(@bridge.global("JSON"), "parse", [raw]),
                          ]),
                        ),
                      ]),
                    ])
                  })
                  |> ignore
                  None
                }) {
                Ok(Some(result)) => return Some(result)
                Ok(None) => ()
                Err(failure) => {
                  let error : @bridge.V = failure
                  return Some(
                    @bridge.invalid(
                      @bridge.invoke(@bridge.global("Error"), [
                        @bridge.add(
                          @bridge.add(name, @bridge.value(": ")),
                          @bridge.get(error, "message"),
                        ),
                      ]),
                    ),
                  )
                }
              }
            }
            @bridge.checked(() => @bridge.invoke(preview_import.val, [loaded]))
            |> ignore
            None
          }) {
          Ok(Some(result)) => return result
          Ok(None) => ()
          Err(failure) => {
            let error : @bridge.V = failure
            if @bridge.truth(
                @bridge.value(@bridge.equal(epoch, import_epoch.val)),
              ) {
              @bridge.invoke(invalidate_import.val, []) |> ignore
              @bridge.put(
                note_import_status.val,
                "textContent",
                @bridge.add(
                  @bridge.add(
                    @bridge.value("Cannot load notebook selection: "),
                    @bridge.get(error, "message"),
                  ),
                  @bridge.value(
                    " Current notes are unchanged; no selected file was applied.",
                  ),
                ),
              )
              |> ignore
            }
          }
        }
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.call(note_apply.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      if @bridge.truth(
          @bridge.alternative(
            @bridge.alternative(
              @bridge.value(!@bridge.truth(pending_import.val)),
              () => {
                @bridge.value(
                  !@bridge.equal(
                    @bridge.get(pending_import.val, "revision"),
                    revision.val,
                  ),
                )
              },
            ),
            () => {
              @bridge.value(
                !@bridge.equal(
                  @bridge.get(
                    @bridge.get(pending_import.val, "loaded"),
                    "length",
                  ),
                  @bridge.value(1),
                ),
              )
            },
          ),
        ) {
        return @bridge.missing
      }
      ({
        notes.val = @bridge.get(
          @bridge.get(
            @bridge.get(pending_import.val, "loaded"),
            @bridge.text(@bridge.value(0)),
          ),
          "notes",
        )
        notes.val
      })
      |> ignore
      ({
        selected_issue.val = @bridge.null_value
        selected_issue.val
      })
      |> ignore
      @bridge.invoke(reset_editor.val, []) |> ignore
      @bridge.invoke(changed.val, [
        @bridge.value(
          "Matching notebook loaded. Earlier notes were replaced only by this explicit action.",
        ),
        @bridge.value("Replace notebook"),
      ])
      |> ignore
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.call(note_merge.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      if @bridge.truth(
          @bridge.alternative(
            @bridge.alternative(
              @bridge.alternative(
                @bridge.value(!@bridge.truth(pending_import.val)),
                () => {
                  @bridge.value(
                    !@bridge.equal(
                      @bridge.get(pending_import.val, "revision"),
                      revision.val,
                    ),
                  )
                },
              ),
              () => {
                @bridge.value(
                  @bridge.number(
                    @bridge.get(
                      @bridge.get(
                        @bridge.get(pending_import.val, "merge"),
                        "notes",
                      ),
                      "length",
                    ),
                  ) >
                  @bridge.number(@bridge.value(500)),
                )
              },
            ),
            () => {
              @bridge.value(
                @bridge.equal(
                  @bridge.get(
                    @bridge.get(
                      @bridge.get(pending_import.val, "merge"),
                      "additions",
                    ),
                    "length",
                  ),
                  @bridge.value(0),
                ),
              )
            },
          ),
        ) {
        return @bridge.missing
      }
      let added : @bridge.V = @bridge.get(
        @bridge.get(@bridge.get(pending_import.val, "merge"), "additions"),
        "length",
      )
      let duplicates : @bridge.V = @bridge.get(
        @bridge.get(pending_import.val, "merge"),
        "duplicates",
      )
      ({
        notes.val = @bridge.get(
          @bridge.get(pending_import.val, "merge"),
          "notes",
        )
        notes.val
      })
      |> ignore
      @bridge.invoke(changed.val, [
        @bridge.add(
          @bridge.add(
            @bridge.add(
              @bridge.add(@bridge.value("Merged "), added),
              @bridge.value(" notes; skipped "),
            ),
            duplicates,
          ),
          @bridge.value(
            " exact duplicates. Existing notes and editor draft kept. Download to keep the combined notebook.",
          ),
        ),
        @bridge.value("Merge notebooks"),
      ])
      |> ignore
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.call(note_discard.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      @bridge.invoke(invalidate_import.val, []) |> ignore
      @bridge.put(
        note_import_status.val,
        "textContent",
        @bridge.value(
          "Loaded notebooks discarded. Current notes and editor draft are unchanged.",
        ),
      )
      |> ignore
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.invoke(clear_revision.val, []) |> ignore
  @bridge.put(revision_open.val, "disabled", @bridge.value(true)) |> ignore
  @bridge.invoke(show_anchor.val, []) |> ignore
  @bridge.invoke(render_notes.val, []) |> ignore
}
