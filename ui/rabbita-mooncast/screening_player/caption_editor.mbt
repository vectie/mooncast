///|
/// Edit captions, apply timing corrections and resume saved drafts.
fn install_caption_editor(
  data : Ref[@bridge.V],
  video : Ref[@bridge.V],
  cue_rows : Ref[@bridge.V],
  track : Ref[@bridge.V],
  caption_cues : Ref[@bridge.V],
  caption_preview : Ref[@bridge.V],
  displayed_caption : Ref[@bridge.V],
  media_end : Ref[@bridge.V],
  clock : Ref[@bridge.V],
  update : Ref[@bridge.V],
  filter_cues : Ref[@bridge.V],
  caption_track_cues : @bridge.V,
  caption_editor : @bridge.V,
) -> Unit {
  let caption_status : Ref[@bridge.V] = Ref(@bridge.missing)
  let caption_anchor : Ref[@bridge.V] = Ref(@bridge.missing)
  let caption_save : Ref[@bridge.V] = Ref(@bridge.missing)
  let caption_cancel : Ref[@bridge.V] = Ref(@bridge.missing)
  let caption_restore : Ref[@bridge.V] = Ref(@bridge.missing)
  let caption_start : Ref[@bridge.V] = Ref(@bridge.missing)
  let caption_end : Ref[@bridge.V] = Ref(@bridge.missing)
  let caption_capture_start : Ref[@bridge.V] = Ref(@bridge.missing)
  let caption_capture_end : Ref[@bridge.V] = Ref(@bridge.missing)
  let caption_restore_timing : Ref[@bridge.V] = Ref(@bridge.missing)
  let caption_preview_button : Ref[@bridge.V] = Ref(@bridge.missing)
  let caption_preview_status : Ref[@bridge.V] = Ref(@bridge.missing)
  let caption_json : Ref[@bridge.V] = Ref(@bridge.missing)
  let caption_vtt : Ref[@bridge.V] = Ref(@bridge.missing)
  let edit_buttons : Ref[@bridge.V] = Ref(@bridge.missing)
  let selected_caption : Ref[@bridge.V] = Ref(@bridge.missing)
  let caption_url : Ref[@bridge.V] = Ref(@bridge.missing)
  let timing_dirty : Ref[@bridge.V] = Ref(@bridge.missing)
  let caption_dirty : Ref[@bridge.V] = Ref(@bridge.missing)
  let editor_key : Ref[@bridge.V] = Ref(@bridge.missing)
  let preview_matches : Ref[@bridge.V] = Ref(@bridge.missing)
  let caption_clock : Ref[@bridge.V] = Ref(@bridge.missing)
  let cue_changed : Ref[@bridge.V] = Ref(@bridge.missing)
  let show_caption_editor : Ref[@bridge.V] = Ref(@bridge.missing)
  let caption_text_error : Ref[@bridge.V] = Ref(@bridge.missing)
  let editor_cue : Ref[@bridge.V] = Ref(@bridge.missing)
  let sync_caption_presentation : Ref[@bridge.V] = Ref(@bridge.missing)
  let clear_caption_preview : Ref[@bridge.V] = Ref(@bridge.missing)
  let discard_stale_preview : Ref[@bridge.V] = Ref(@bridge.missing)
  let capture_caption_position : Ref[@bridge.V] = Ref(@bridge.missing)
  let bulk_list : Ref[@bridge.V] = Ref(@bridge.missing)
  let bulk_apply : Ref[@bridge.V] = Ref(@bridge.missing)
  let replacement : Ref[@bridge.V] = Ref(@bridge.missing)
  let reset_replacement : Ref[@bridge.V] = Ref(@bridge.missing)
  let corrected_caption_draft : Ref[@bridge.V] = Ref(@bridge.missing)
  let resume_apply : Ref[@bridge.V] = Ref(@bridge.missing)
  let resume_list : Ref[@bridge.V] = Ref(@bridge.missing)
  let resume_epoch : Ref[@bridge.V] = Ref(@bridge.missing)
  let resumed : Ref[@bridge.V] = Ref(@bridge.missing)
  let reset_resume : Ref[@bridge.V] = Ref(@bridge.missing)
  let imported_caption_draft : Ref[@bridge.V] = Ref(@bridge.missing)
  let clock_mode : Ref[@bridge.V] = Ref(@bridge.missing)
  let clock_fields : Ref[@bridge.V] = Ref(@bridge.missing)
  let clock_list : Ref[@bridge.V] = Ref(@bridge.missing)
  let clock_apply : Ref[@bridge.V] = Ref(@bridge.missing)
  let clock_change : Ref[@bridge.V] = Ref(@bridge.missing)
  let clock_key : Ref[@bridge.V] = Ref(@bridge.missing)
  let reset_clock : Ref[@bridge.V] = Ref(@bridge.missing)
  let download_captions : Ref[@bridge.V] = Ref(@bridge.missing)
  timing_dirty.val = @bridge.value(() => {
    return @bridge.and_then(
      @bridge.value(!@bridge.equal(selected_caption.val, @bridge.null_value)),
      () => {
        @bridge.alternative(
          @bridge.value(
            !@bridge.equal(
              @bridge.get(caption_start.val, "value"),
              @bridge.invoke(@bridge.global("String"), [
                @bridge.get(
                  @bridge.get(
                    caption_cues.val,
                    @bridge.text(selected_caption.val),
                  ),
                  "start_ms",
                ),
              ]),
            ),
          ),
          () => {
            @bridge.value(
              !@bridge.equal(
                @bridge.get(caption_end.val, "value"),
                @bridge.invoke(@bridge.global("String"), [
                  @bridge.get(
                    @bridge.get(
                      caption_cues.val,
                      @bridge.text(selected_caption.val),
                    ),
                    "end_ms",
                  ),
                ]),
              ),
            )
          },
        )
      },
    )
  })
  caption_dirty.val = @bridge.value(() => {
    return @bridge.and_then(
      @bridge.value(!@bridge.equal(selected_caption.val, @bridge.null_value)),
      () => {
        @bridge.alternative(@bridge.invoke(timing_dirty.val, []), () => {
          @bridge.value(
            !@bridge.equal(
              @bridge.get(caption_editor, "value"),
              @bridge.get(
                @bridge.get(
                  caption_cues.val,
                  @bridge.text(selected_caption.val),
                ),
                "text",
              ),
            ),
          )
        })
      },
    )
  })
  editor_key.val = @bridge.value(() => {
    return @bridge.call(@bridge.global("JSON"), "stringify", [
      @bridge.list([
        selected_caption.val,
        @bridge.get(caption_start.val, "value"),
        @bridge.get(caption_end.val, "value"),
        @bridge.get(caption_editor, "value"),
      ]),
    ])
  })
  preview_matches.val = @bridge.value(() => {
    return @bridge.and_then(
      @bridge.value(!@bridge.equal(caption_preview.val, @bridge.null_value)),
      () => {
        @bridge.value(
          @bridge.equal(
            @bridge.get(caption_preview.val, "key"),
            @bridge.invoke(editor_key.val, []),
          ),
        )
      },
    )
  })
  caption_clock.val = @bridge.value((ms : @bridge.V) => {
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
  cue_changed.val = @bridge.value((cue : @bridge.V, original : @bridge.V) => {
    return @bridge.alternative(
      @bridge.alternative(
        @bridge.value(
          !@bridge.equal(
            @bridge.get(cue, "text"),
            @bridge.get(original, "text"),
          ),
        ),
        () => {
          @bridge.value(
            !@bridge.equal(
              @bridge.get(cue, "start_ms"),
              @bridge.get(original, "start_ms"),
            ),
          )
        },
      ),
      () => {
        @bridge.value(
          !@bridge.equal(
            @bridge.get(cue, "end_ms"),
            @bridge.get(original, "end_ms"),
          ),
        )
      },
    )
  })
  show_caption_editor.val = @bridge.value((arg_0 : @bridge.V) => {
    let message : @bridge.V = @bridge.defaulted(arg_0, () => @bridge.value(""))
    let changed : @bridge.V = @bridge.get(
      @bridge.call(caption_cues.val, "filter", [
        @bridge.value((cue : @bridge.V, index : @bridge.V) => {
          @bridge.invoke(cue_changed.val, [
            cue,
            @bridge.get(@bridge.get(data.val, "cues"), @bridge.text(index)),
          ])
        }),
      ]),
      "length",
    )
    let dirty : @bridge.V = @bridge.invoke(caption_dirty.val, [])
    @bridge.call(
      @bridge.list([
        caption_editor,
        caption_start.val,
        caption_end.val,
        caption_capture_start.val,
        caption_capture_end.val,
        caption_restore_timing.val,
      ]),
      "forEach",
      [
        @bridge.value((control : @bridge.V) => {
          @bridge.put(
            control,
            "disabled",
            @bridge.value(
              @bridge.equal(selected_caption.val, @bridge.null_value),
            ),
          )
          |> ignore
          @bridge.missing
        }),
      ],
    )
    |> ignore
    @bridge.put(
      caption_save.val,
      "disabled",
      @bridge.alternative(@bridge.value(!@bridge.truth(dirty)), () => {
        @bridge.and_then(@bridge.invoke(timing_dirty.val, []), () => {
          @bridge.value(!@bridge.truth(@bridge.invoke(preview_matches.val, [])))
        })
      }),
    )
    |> ignore
    @bridge.put(
      caption_preview_button.val,
      "disabled",
      @bridge.value(!@bridge.truth(dirty)),
    )
    |> ignore
    @bridge.put(
      caption_cancel.val,
      "disabled",
      @bridge.value(@bridge.equal(selected_caption.val, @bridge.null_value)),
    )
    |> ignore
    @bridge.put(
      caption_restore.val,
      "disabled",
      @bridge.value(@bridge.equal(selected_caption.val, @bridge.null_value)),
    )
    |> ignore
    @bridge.put(
      caption_json.val,
      "disabled",
      @bridge.put(
        caption_vtt.val,
        "disabled",
        @bridge.alternative(
          @bridge.value(!@bridge.truth(@bridge.get(caption_cues.val, "length"))),
          () => dirty,
        ),
      ),
    )
    |> ignore
    @bridge.put(
      caption_anchor.val,
      "textContent",
      if @bridge.truth(
          @bridge.value(@bridge.equal(selected_caption.val, @bridge.null_value)),
        ) {
        @bridge.value("Choose Edit caption beside a transcript cue.")
      } else {
        @bridge.add(
          @bridge.add(
            @bridge.add(
              @bridge.add(
                @bridge.add(
                  @bridge.add(
                    @bridge.add(
                      @bridge.add(
                        @bridge.value("Editing caption "),
                        @bridge.add(selected_caption.val, @bridge.value(1)),
                      ),
                      @bridge.value(" of "),
                    ),
                    @bridge.get(caption_cues.val, "length"),
                  ),
                  @bridge.value(": "),
                ),
                @bridge.invoke(caption_clock.val, [
                  @bridge.get(
                    @bridge.get(
                      caption_cues.val,
                      @bridge.text(selected_caption.val),
                    ),
                    "start_ms",
                  ),
                ]),
              ),
              @bridge.value("–"),
            ),
            @bridge.invoke(caption_clock.val, [
              @bridge.get(
                @bridge.get(
                  caption_cues.val,
                  @bridge.text(selected_caption.val),
                ),
                "end_ms",
              ),
            ]),
          ),
          @bridge.value(
            ". Applied session timing. Enter whole milliseconds; preview timing before applying.",
          ),
        )
      },
    )
    |> ignore
    @bridge.put(
      caption_preview_status.val,
      "hidden",
      @bridge.value(@bridge.equal(caption_preview.val, @bridge.null_value)),
    )
    |> ignore
    @bridge.put(
      caption_preview_status.val,
      "textContent",
      if @bridge.truth(
          @bridge.value(@bridge.equal(caption_preview.val, @bridge.null_value)),
        ) {
        @bridge.value("")
      } else {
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
                            @bridge.value("Preview only for caption "),
                            @bridge.add(
                              @bridge.get(caption_preview.val, "index"),
                              @bridge.value(1),
                            ),
                          ),
                          @bridge.value(": "),
                        ),
                        @bridge.invoke(caption_clock.val, [
                          @bridge.get(
                            @bridge.get(
                              caption_cues.val,
                              @bridge.text(
                                @bridge.get(caption_preview.val, "index"),
                              ),
                            ),
                            "start_ms",
                          ),
                        ]),
                      ),
                      @bridge.value("–"),
                    ),
                    @bridge.invoke(caption_clock.val, [
                      @bridge.get(
                        @bridge.get(
                          caption_cues.val,
                          @bridge.text(
                            @bridge.get(caption_preview.val, "index"),
                          ),
                        ),
                        "end_ms",
                      ),
                    ]),
                  ),
                  @bridge.value(" → "),
                ),
                @bridge.invoke(caption_clock.val, [
                  @bridge.get(
                    @bridge.get(caption_preview.val, "cue"),
                    "start_ms",
                  ),
                ]),
              ),
              @bridge.value("–"),
            ),
            @bridge.invoke(caption_clock.val, [
              @bridge.get(@bridge.get(caption_preview.val, "cue"), "end_ms"),
            ]),
          ),
          @bridge.value(
            ". Transcript, seek buttons and captions show this unsaved preview. Apply correction to keep it for this session, or Cancel edit to restore the applied version.",
          ),
        )
      },
    )
    |> ignore
    @bridge.put(
      caption_status.val,
      "textContent",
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
                changed,
              ),
              @bridge.value(" of "),
            ),
            @bridge.get(caption_cues.val, "length"),
          ),
          @bridge.value(" captions corrected in this session. "),
        ),
        if @bridge.truth(dirty) {
          @bridge.value(
            "Unsaved correction: preview timing, then apply or cancel before switching captions or downloading.",
          )
        } else {
          @bridge.value(
            "Download corrected captions to keep applied corrections before closing. Original files are unchanged.",
          )
        },
      ),
    )
    |> ignore
    @bridge.missing
  })
  caption_text_error.val = @bridge.value((text : @bridge.V) => {
    if @bridge.truth(
        @bridge.alternative(
          @bridge.alternative(
            @bridge.value(!@bridge.truth(@bridge.call(text, "trim", []))),
            () => {
              @bridge.value(
                @bridge.number(@bridge.get(text, "length")) >
                @bridge.number(@bridge.value(2000)),
              )
            },
          ),
          () => {
            @bridge.call(
              @bridge.construct(@bridge.global("RegExp"), [
                @bridge.value("[<>]"),
                @bridge.value(""),
              ]),
              "test",
              [text],
            )
          },
        ),
      ) {
      return @bridge.value(
        "Use 1–2000 characters of plain text without angle brackets.",
      )
    }
    if @bridge.truth(
        @bridge.call(
          @bridge.call(text, "split", [@bridge.value("\n")]),
          "some",
          [
            @bridge.value((line : @bridge.V) => {
              @bridge.value(!@bridge.truth(@bridge.call(line, "trim", [])))
            }),
          ],
        ),
      ) {
      return @bridge.value(
        "Blank caption lines are not supported; use one newline between nonblank lines.",
      )
    }
    if @bridge.truth(
        @bridge.call(
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("[\\x00-\\x09\\x0b-\\x1f]"),
            @bridge.value(""),
          ]),
          "test",
          [text],
        ),
      ) {
      return @bridge.value(
        "Control characters, including tabs and carriage returns, are not supported.",
      )
    }
    return @bridge.value("")
  })
  editor_cue.val = @bridge.value(() => {
    if @bridge.truth(
        @bridge.alternative(
          @bridge.value(
            !@bridge.truth(
              @bridge.call(
                @bridge.construct(@bridge.global("RegExp"), [
                  @bridge.value("^\\d+$"),
                  @bridge.value(""),
                ]),
                "test",
                [@bridge.get(caption_start.val, "value")],
              ),
            ),
          ),
          () => {
            @bridge.value(
              !@bridge.truth(
                @bridge.call(
                  @bridge.construct(@bridge.global("RegExp"), [
                    @bridge.value("^\\d+$"),
                    @bridge.value(""),
                  ]),
                  "test",
                  [@bridge.get(caption_end.val, "value")],
                ),
              ),
            )
          },
        ),
      ) {
      return @bridge.throw_error(
        @bridge.invoke(@bridge.global("Error"), [
          @bridge.value(
            "Enter start and end as whole, nonnegative milliseconds.",
          ),
        ]),
      )
    }
    let cue : @bridge.V = @bridge.object([
      (
        "start_ms",
        @bridge.invoke(@bridge.global("Number"), [
          @bridge.get(caption_start.val, "value"),
        ]),
      ),
      (
        "end_ms",
        @bridge.invoke(@bridge.global("Number"), [
          @bridge.get(caption_end.val, "value"),
        ]),
      ),
      ("text", @bridge.get(caption_editor, "value")),
    ])
    if @bridge.truth(
        @bridge.alternative(
          @bridge.alternative(
            @bridge.alternative(
              @bridge.value(
                !@bridge.truth(
                  @bridge.call(@bridge.global("Number"), "isSafeInteger", [
                    @bridge.get(cue, "start_ms"),
                  ]),
                ),
              ),
              () => {
                @bridge.value(
                  !@bridge.truth(
                    @bridge.call(@bridge.global("Number"), "isSafeInteger", [
                      @bridge.get(cue, "end_ms"),
                    ]),
                  ),
                )
              },
            ),
            () => {
              @bridge.value(
                @bridge.number(@bridge.get(cue, "start_ms")) >=
                @bridge.number(@bridge.get(cue, "end_ms")),
              )
            },
          ),
          () => {
            @bridge.value(
              @bridge.number(@bridge.get(cue, "end_ms")) >
              @bridge.number(@bridge.get(data.val, "duration_ms")),
            )
          },
        ),
      ) {
      return @bridge.throw_error(
        @bridge.invoke(@bridge.global("Error"), [
          @bridge.add(
            @bridge.add(
              @bridge.value(
                "Start must precede end, and both must be inside the screening duration of ",
              ),
              @bridge.get(data.val, "duration_ms"),
            ),
            @bridge.value(" ms."),
          ),
        ]),
      )
    }
    if @bridge.truth(
        @bridge.alternative(
          @bridge.and_then(
            @bridge.value(
              @bridge.number(selected_caption.val) >
              @bridge.number(@bridge.value(0)),
            ),
            () => {
              @bridge.value(
                @bridge.number(@bridge.get(cue, "start_ms")) <
                @bridge.number(
                  @bridge.get(
                    @bridge.get(
                      caption_cues.val,
                      @bridge.text(
                        @bridge.value(
                          @bridge.number(selected_caption.val) -
                          @bridge.number(@bridge.value(1)),
                        ),
                      ),
                    ),
                    "start_ms",
                  ),
                ),
              )
            },
          ),
          () => {
            @bridge.and_then(
              @bridge.value(
                @bridge.number(
                  @bridge.add(selected_caption.val, @bridge.value(1)),
                ) <
                @bridge.number(@bridge.get(caption_cues.val, "length")),
              ),
              () => {
                @bridge.value(
                  @bridge.number(@bridge.get(cue, "start_ms")) >
                  @bridge.number(
                    @bridge.get(
                      @bridge.get(
                        caption_cues.val,
                        @bridge.text(
                          @bridge.add(selected_caption.val, @bridge.value(1)),
                        ),
                      ),
                      "start_ms",
                    ),
                  ),
                )
              },
            )
          },
        ),
      ) {
      return @bridge.throw_error(
        @bridge.invoke(@bridge.global("Error"), [
          @bridge.value(
            "Keep cue starts in their existing order. Equal starts and overlapping ends are allowed; cues are never silently sorted.",
          ),
        ]),
      )
    }
    let error : @bridge.V = @bridge.invoke(caption_text_error.val, [
      @bridge.get(cue, "text"),
    ])
    if @bridge.truth(error) {
      return @bridge.throw_error(
        @bridge.invoke(@bridge.global("Error"), [error]),
      )
    }
    return cue
  })
  sync_caption_presentation.val = @bridge.value((index : @bridge.V) => {
    let cue : @bridge.V = @bridge.invoke(displayed_caption.val, [index])
    let row : @bridge.V = @bridge.get(cue_rows.val, @bridge.text(index))
    let words : @bridge.V = @bridge.and_then(row, () => {
      @bridge.call(row, "querySelector", [@bridge.value(".words")])
    })
    let time : @bridge.V = @bridge.and_then(row, () => {
      @bridge.call(row, "querySelector", [@bridge.value(".time")])
    })
    let seek_button : @bridge.V = @bridge.and_then(row, () => {
      @bridge.call(row, "querySelector", [@bridge.value("[data-seek-ms]")])
    })
    if @bridge.truth(words) {
      @bridge.put(words, "textContent", @bridge.get(cue, "text")) |> ignore
    }
    if @bridge.truth(time) {
      @bridge.put(
        time,
        "textContent",
        @bridge.add(
          @bridge.add(
            @bridge.invoke(caption_clock.val, [@bridge.get(cue, "start_ms")]),
            @bridge.value("–"),
          ),
          @bridge.invoke(caption_clock.val, [@bridge.get(cue, "end_ms")]),
        ),
      )
      |> ignore
    }
    if @bridge.truth(seek_button) {
      @bridge.put(
        @bridge.get(seek_button, "dataset"),
        "seekMs",
        @bridge.invoke(@bridge.global("String"), [@bridge.get(cue, "start_ms")]),
      )
      |> ignore
      @bridge.call(seek_button, "setAttribute", [
        @bridge.value("data-seek-ms"),
        @bridge.invoke(@bridge.global("String"), [@bridge.get(cue, "start_ms")]),
      ])
      |> ignore
    }
    let button : @bridge.V = @bridge.call(edit_buttons.val, "find", [
      @bridge.value((item : @bridge.V) => {
        @bridge.value(
          @bridge.equal(
            @bridge.invoke(@bridge.global("Number"), [
              @bridge.get(@bridge.get(item, "dataset"), "captionEditIndex"),
            ]),
            index,
          ),
        )
      }),
    ])
    if @bridge.truth(button) {
      @bridge.put(
        button,
        "textContent",
        @bridge.add(
          @bridge.add(
            @bridge.value("Edit caption "),
            @bridge.add(index, @bridge.value(1)),
          ),
          if @bridge.truth(
              @bridge.and_then(caption_preview.val, () => {
                @bridge.value(
                  @bridge.equal(
                    @bridge.get(caption_preview.val, "index"),
                    index,
                  ),
                )
              }),
            ) {
            @bridge.value(" (preview)")
          } else if @bridge.truth(
              @bridge.invoke(cue_changed.val, [
                cue,
                @bridge.get(@bridge.get(data.val, "cues"), @bridge.text(index)),
              ]),
            ) {
            @bridge.value(" (corrected)")
          } else {
            @bridge.value("")
          },
        ),
      )
      |> ignore
    }
    if @bridge.truth(track.val) {
      match
        @bridge.attempt(() => {
          let item : @bridge.V = @bridge.get(
            caption_track_cues,
            @bridge.text(index),
          )
          if @bridge.truth(
              @bridge.value(
                @bridge.number(
                  @bridge.value(
                    @bridge.number(@bridge.get(cue, "start_ms")) /
                    @bridge.number(@bridge.value(1000)),
                  ),
                ) >=
                @bridge.number(@bridge.get(item, "endTime")),
              ),
            ) {
            @bridge.put(
              item,
              "endTime",
              @bridge.value(
                @bridge.number(@bridge.get(cue, "end_ms")) /
                @bridge.number(@bridge.value(1000)),
              ),
            )
            |> ignore
            @bridge.put(
              item,
              "startTime",
              @bridge.value(
                @bridge.number(@bridge.get(cue, "start_ms")) /
                @bridge.number(@bridge.value(1000)),
              ),
            )
            |> ignore
          } else {
            @bridge.put(
              item,
              "startTime",
              @bridge.value(
                @bridge.number(@bridge.get(cue, "start_ms")) /
                @bridge.number(@bridge.value(1000)),
              ),
            )
            |> ignore
            @bridge.put(
              item,
              "endTime",
              @bridge.value(
                @bridge.number(@bridge.get(cue, "end_ms")) /
                @bridge.number(@bridge.value(1000)),
              ),
            )
            |> ignore
          }
          @bridge.put(
            item,
            "text",
            @bridge.call(@bridge.get(cue, "text"), "replace", [
              @bridge.construct(@bridge.global("RegExp"), [
                @bridge.value("&"),
                @bridge.value("g"),
              ]),
              @bridge.value("&amp;"),
            ]),
          )
          |> ignore
          None
        }) {
        Ok(Some(result)) => return result
        Ok(None) => ()
        Err(_) => {
          match
            @bridge.attempt(() => {
              @bridge.put(track.val, "mode", @bridge.value("disabled"))
              |> ignore
              None
            }) {
            Ok(Some(result)) => return result
            Ok(None) => ()
            Err(_) => ()
          }
          ({
            track.val = @bridge.null_value
            track.val
          })
          |> ignore
        }
      }
    }
    @bridge.invoke(filter_cues.val, []) |> ignore
    @bridge.invoke(update.val, []) |> ignore
    @bridge.missing
  })
  clear_caption_preview.val = @bridge.value(() => {
    if @bridge.truth(@bridge.value(!@bridge.truth(caption_preview.val))) {
      return @bridge.missing
    }
    let index : @bridge.V = @bridge.get(caption_preview.val, "index")
    ({
      caption_preview.val = @bridge.null_value
      caption_preview.val
    })
    |> ignore
    @bridge.invoke(sync_caption_presentation.val, [index]) |> ignore
    @bridge.missing
  })
  discard_stale_preview.val = @bridge.value(() => {
    if @bridge.truth(
        @bridge.and_then(caption_preview.val, () => {
          @bridge.value(!@bridge.truth(@bridge.invoke(preview_matches.val, [])))
        }),
      ) {
      @bridge.invoke(clear_caption_preview.val, []) |> ignore
    }
    @bridge.missing
  })
  capture_caption_position.val = @bridge.value((control : @bridge.V) => {
    if @bridge.truth(
        @bridge.value(@bridge.equal(selected_caption.val, @bridge.null_value)),
      ) {
      return @bridge.missing
    }
    let position : @bridge.V = @bridge.call(@bridge.global("Math"), "round", [
      @bridge.value(
        @bridge.number(@bridge.get(video.val, "currentTime")) *
        @bridge.number(@bridge.value(1000)),
      ),
    ])
    if @bridge.truth(
        @bridge.alternative(
          @bridge.alternative(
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
            () => {
              @bridge.value(
                @bridge.number(@bridge.get(video.val, "currentTime")) <
                @bridge.number(@bridge.value(0)),
              )
            },
          ),
          () => {
            @bridge.value(
              @bridge.number(position) >
              @bridge.number(
                @bridge.call(@bridge.global("Math"), "floor", [
                  @bridge.invoke(media_end.val, []),
                ]),
              ),
            )
          },
        ),
      ) {
      @bridge.invoke(show_caption_editor.val, [
        @bridge.value(
          "Load the video and choose a position inside its duration before capturing timing. Editor values are kept.",
        ),
      ])
      |> ignore
      return @bridge.missing
    }
    @bridge.invoke(clear_caption_preview.val, []) |> ignore
    @bridge.put(
      control,
      "value",
      @bridge.invoke(@bridge.global("String"), [position]),
    )
    |> ignore
    @bridge.invoke(show_caption_editor.val, [
      @bridge.add(
        @bridge.add(@bridge.value("Captured "), position),
        @bridge.value(
          " ms in the selected caption draft. Preview to validate the complete interval.",
        ),
      ),
    ])
    |> ignore
    @bridge.missing
  })
  reset_replacement.val = @bridge.value(() => {
    ({
      replacement.val = @bridge.null_value
      replacement.val
    })
    |> ignore
    @bridge.put(bulk_apply.val, "disabled", @bridge.value(true)) |> ignore
    @bridge.call(bulk_list.val, "replaceChildren", []) |> ignore
    @bridge.missing
  })
  corrected_caption_draft.val = @bridge.value(() => {
    if @bridge.truth(
        @bridge.alternative(
          @bridge.alternative(
            @bridge.alternative(
              @bridge.alternative(
                @bridge.value(
                  !@bridge.truth(@bridge.get(caption_cues.val, "length")),
                ),
                () => {
                  @bridge.value(
                    @bridge.number(@bridge.get(caption_cues.val, "length")) >
                    @bridge.number(@bridge.value(5000)),
                  )
                },
              ),
              () => {
                @bridge.value(
                  !@bridge.truth(
                    @bridge.call(@bridge.global("Number"), "isInteger", [
                      @bridge.get(data.val, "duration_ms"),
                    ]),
                  ),
                )
              },
            ),
            () => {
              @bridge.value(
                @bridge.number(@bridge.get(data.val, "duration_ms")) <
                @bridge.number(@bridge.value(1)),
              )
            },
          ),
          () => {
            @bridge.value(
              @bridge.number(@bridge.get(data.val, "duration_ms")) >
              @bridge.number(@bridge.value(7200000)),
            )
          },
        ),
      ) {
      return @bridge.throw_error(
        @bridge.invoke(@bridge.global("Error"), [
          @bridge.value("The screening has no supported caption draft."),
        ]),
      )
    }
    let mut previous : @bridge.V = @bridge.value(
      -@bridge.number(@bridge.value(1)),
    )
    @bridge.call(caption_cues.val, "forEach", [
      @bridge.value((cue : @bridge.V) => {
        if @bridge.truth(
            @bridge.alternative(
              @bridge.alternative(
                @bridge.alternative(
                  @bridge.alternative(
                    @bridge.alternative(
                      @bridge.value(
                        !@bridge.truth(
                          @bridge.call(@bridge.global("Number"), "isInteger", [
                            @bridge.get(cue, "start_ms"),
                          ]),
                        ),
                      ),
                      () => {
                        @bridge.value(
                          !@bridge.truth(
                            @bridge.call(
                              @bridge.global("Number"),
                              "isInteger",
                              [@bridge.get(cue, "end_ms")],
                            ),
                          ),
                        )
                      },
                    ),
                    () => {
                      @bridge.value(
                        @bridge.number(@bridge.get(cue, "start_ms")) <
                        @bridge.number(@bridge.value(0)),
                      )
                    },
                  ),
                  () => {
                    @bridge.value(
                      @bridge.number(@bridge.get(cue, "start_ms")) <
                      @bridge.number(previous),
                    )
                  },
                ),
                () => {
                  @bridge.value(
                    @bridge.number(@bridge.get(cue, "end_ms")) <=
                    @bridge.number(@bridge.get(cue, "start_ms")),
                  )
                },
              ),
              () => {
                @bridge.value(
                  @bridge.number(@bridge.get(cue, "end_ms")) >
                  @bridge.number(@bridge.get(data.val, "duration_ms")),
                )
              },
            ),
          ) {
          return @bridge.throw_error(
            @bridge.invoke(@bridge.global("Error"), [
              @bridge.value("Caption timing is outside the supported draft."),
            ]),
          )
        }
        let error : @bridge.V = @bridge.invoke(caption_text_error.val, [
          @bridge.get(cue, "text"),
        ])
        if @bridge.truth(error) {
          return @bridge.throw_error(
            @bridge.invoke(@bridge.global("Error"), [error]),
          )
        }
        ({
          previous = @bridge.get(cue, "start_ms")
          previous
        })
        |> ignore
        @bridge.missing
      }),
    ])
    |> ignore
    let digest : @bridge.V = @bridge.get(
      @bridge.call(@bridge.global("document"), "getElementById", [
        @bridge.value("screening-source-sha256"),
      ]),
      "textContent",
    )
    if @bridge.truth(
        @bridge.value(
          !@bridge.truth(
            @bridge.call(
              @bridge.construct(@bridge.global("RegExp"), [
                @bridge.value("^[a-f0-9]{64}$"),
                @bridge.value(""),
              ]),
              "test",
              [digest],
            ),
          ),
        ),
      ) {
      return @bridge.throw_error(
        @bridge.invoke(@bridge.global("Error"), [
          @bridge.value("The recorded media identity is unavailable."),
        ]),
      )
    }
    return @bridge.object([
      ("contract", @bridge.value("mooncast.caption-draft.v1")),
      (
        "source_file",
        @bridge.add(
          @bridge.value("screening media.mp4; recorded SHA-256: "),
          digest,
        ),
      ),
      ("duration_ms", @bridge.get(data.val, "duration_ms")),
      (
        "cues",
        @bridge.call(caption_cues.val, "map", [
          @bridge.value((cue : @bridge.V) => {
            @bridge.object([
              ("start_ms", @bridge.get(cue, "start_ms")),
              ("end_ms", @bridge.get(cue, "end_ms")),
              ("text", @bridge.get(cue, "text")),
            ])
          }),
        ]),
      ),
    ])
  })
  reset_resume.val = @bridge.value(() => {
    ({
      let prior = resume_epoch.val
      ({
        resume_epoch.val = @bridge.add(resume_epoch.val, @bridge.value(1))
        resume_epoch.val
      })
      |> ignore
      prior
    })
    |> ignore
    ({
      resumed.val = @bridge.null_value
      resumed.val
    })
    |> ignore
    @bridge.put(resume_apply.val, "disabled", @bridge.value(true)) |> ignore
    @bridge.call(resume_list.val, "replaceChildren", []) |> ignore
    @bridge.missing
  })
  imported_caption_draft.val = @bridge.value((text : @bridge.V) => {
    let expected : @bridge.V = @bridge.invoke(corrected_caption_draft.val, [])
    let loaded : @bridge.V = @bridge.call(@bridge.global("JSON"), "parse", [
      text,
    ])
    if @bridge.truth(
        @bridge.alternative(
          @bridge.alternative(
            @bridge.alternative(@bridge.value(!@bridge.truth(loaded)), () => {
              @bridge.value(
                !@bridge.equal(
                  @bridge.get(loaded, "contract"),
                  @bridge.get(expected, "contract"),
                ),
              )
            }),
            () => {
              @bridge.value(
                !@bridge.equal(
                  @bridge.get(loaded, "source_file"),
                  @bridge.get(expected, "source_file"),
                ),
              )
            },
          ),
          () => {
            @bridge.value(
              !@bridge.equal(
                @bridge.get(loaded, "duration_ms"),
                @bridge.get(expected, "duration_ms"),
              ),
            )
          },
        ),
      ) {
      return @bridge.throw_error(
        @bridge.invoke(@bridge.global("Error"), [
          @bridge.value(
            "Use a corrected-caption JSON downloaded from this recorded media SHA-256 and screening duration.",
          ),
        ]),
      )
    }
    if @bridge.truth(
        @bridge.alternative(
          @bridge.value(
            !@bridge.truth(
              @bridge.call(@bridge.global("Array"), "isArray", [
                @bridge.get(loaded, "cues"),
              ]),
            ),
          ),
          () => {
            @bridge.value(
              !@bridge.equal(
                @bridge.get(@bridge.get(loaded, "cues"), "length"),
                @bridge.get(caption_cues.val, "length"),
              ),
            )
          },
        ),
      ) {
      return @bridge.throw_error(
        @bridge.invoke(@bridge.global("Error"), [
          @bridge.value(
            "The saved draft must have the same cue count. This player resumes wording and timing; it cannot add or remove cues.",
          ),
        ]),
      )
    }
    let mut previous : @bridge.V = @bridge.value(
      -@bridge.number(@bridge.value(1)),
    )
    return @bridge.call(@bridge.get(loaded, "cues"), "map", [
      @bridge.value((cue : @bridge.V, index : @bridge.V) => {
        if @bridge.truth(
            @bridge.alternative(
              @bridge.alternative(
                @bridge.alternative(
                  @bridge.alternative(
                    @bridge.alternative(
                      @bridge.alternative(@bridge.value(!@bridge.truth(cue)), () => {
                        @bridge.value(
                          !@bridge.truth(
                            @bridge.call(
                              @bridge.global("Number"),
                              "isSafeInteger",
                              [@bridge.get(cue, "start_ms")],
                            ),
                          ),
                        )
                      }),
                      () => {
                        @bridge.value(
                          !@bridge.truth(
                            @bridge.call(
                              @bridge.global("Number"),
                              "isSafeInteger",
                              [@bridge.get(cue, "end_ms")],
                            ),
                          ),
                        )
                      },
                    ),
                    () => {
                      @bridge.value(
                        @bridge.number(@bridge.get(cue, "start_ms")) <
                        @bridge.number(@bridge.value(0)),
                      )
                    },
                  ),
                  () => {
                    @bridge.value(
                      @bridge.number(@bridge.get(cue, "start_ms")) <
                      @bridge.number(previous),
                    )
                  },
                ),
                () => {
                  @bridge.value(
                    @bridge.number(@bridge.get(cue, "end_ms")) <=
                    @bridge.number(@bridge.get(cue, "start_ms")),
                  )
                },
              ),
              () => {
                @bridge.value(
                  @bridge.number(@bridge.get(cue, "end_ms")) >
                  @bridge.number(@bridge.get(data.val, "duration_ms")),
                )
              },
            ),
          ) {
          return @bridge.throw_error(
            @bridge.invoke(@bridge.global("Error"), [
              @bridge.add(
                @bridge.add(
                  @bridge.value("Caption "),
                  @bridge.add(index, @bridge.value(1)),
                ),
                @bridge.value(" has invalid timing or out-of-order starts."),
              ),
            ]),
          )
        }
        if @bridge.truth(
            @bridge.value(
              !@bridge.equal(
                @bridge.value(@bridge.kind(@bridge.get(cue, "text"))),
                @bridge.value("string"),
              ),
            ),
          ) {
          return @bridge.throw_error(
            @bridge.invoke(@bridge.global("Error"), [
              @bridge.add(
                @bridge.add(
                  @bridge.value("Caption "),
                  @bridge.add(index, @bridge.value(1)),
                ),
                @bridge.value(" needs plain-text wording."),
              ),
            ]),
          )
        }
        let error : @bridge.V = @bridge.invoke(caption_text_error.val, [
          @bridge.get(cue, "text"),
        ])
        if @bridge.truth(error) {
          return @bridge.throw_error(
            @bridge.invoke(@bridge.global("Error"), [
              @bridge.add(
                @bridge.add(
                  @bridge.add(
                    @bridge.value("Caption "),
                    @bridge.add(index, @bridge.value(1)),
                  ),
                  @bridge.value(": "),
                ),
                error,
              ),
            ]),
          )
        }
        ({
          previous = @bridge.get(cue, "start_ms")
          previous
        })
        |> ignore
        return @bridge.object([
          ("start_ms", @bridge.get(cue, "start_ms")),
          ("end_ms", @bridge.get(cue, "end_ms")),
          ("text", @bridge.get(cue, "text")),
        ])
      }),
    ])
  })
  clock_key.val = @bridge.value(() => {
    return @bridge.call(@bridge.global("JSON"), "stringify", [
      @bridge.list(
        @bridge.spread([
          @bridge.list([@bridge.get(clock_mode.val, "value")]),
          @bridge.call(@bridge.global("Array"), "from", [
            @bridge.call(clock_fields.val, "map", [
              @bridge.value((field : @bridge.V) => @bridge.get(field, "value")),
            ]),
          ]),
        ]),
      ),
    ])
  })
  reset_clock.val = @bridge.value(() => {
    ({
      clock_change.val = @bridge.null_value
      clock_change.val
    })
    |> ignore
    @bridge.put(clock_apply.val, "disabled", @bridge.value(true)) |> ignore
    @bridge.call(clock_list.val, "replaceChildren", []) |> ignore
    @bridge.missing
  })
  download_captions.val = @bridge.value((format : @bridge.V) => {
    @bridge.invoke(discard_stale_preview.val, []) |> ignore
    if @bridge.truth(@bridge.invoke(caption_dirty.val, [])) {
      @bridge.invoke(show_caption_editor.val, [
        @bridge.value(
          "Download blocked; apply or cancel the current correction first.",
        ),
      ])
      |> ignore
      return @bridge.missing
    }
    let mut link : @bridge.V = @bridge.null_value
    {
      defer (if @bridge.truth(link) {
        @bridge.call(link, "remove", []) |> ignore
      })
      match
        @bridge.attempt(() => {
          let draft : @bridge.V = @bridge.invoke(corrected_caption_draft.val, [])
          let text : @bridge.V = if @bridge.truth(
              @bridge.value(@bridge.equal(format, @bridge.value("json"))),
            ) {
            @bridge.add(
              @bridge.call(@bridge.global("JSON"), "stringify", [
                draft,
                @bridge.null_value,
                @bridge.value(2),
              ]),
              @bridge.value("\n"),
            )
          } else {
            @bridge.add(
              @bridge.value("WEBVTT\n\n"),
              @bridge.call(
                @bridge.call(@bridge.get(draft, "cues"), "map", [
                  @bridge.value((cue : @bridge.V, index : @bridge.V) => {
                    @bridge.add(
                      @bridge.add(
                        @bridge.add(
                          @bridge.add(
                            @bridge.add(
                              @bridge.add(
                                @bridge.add(
                                  @bridge.add(index, @bridge.value(1)),
                                  @bridge.value("\n"),
                                ),
                                @bridge.invoke(caption_clock.val, [
                                  @bridge.get(cue, "start_ms"),
                                ]),
                              ),
                              @bridge.value(" --> "),
                            ),
                            @bridge.invoke(caption_clock.val, [
                              @bridge.get(cue, "end_ms"),
                            ]),
                          ),
                          @bridge.value("\n"),
                        ),
                        @bridge.call(@bridge.get(cue, "text"), "replace", [
                          @bridge.construct(@bridge.global("RegExp"), [
                            @bridge.value("&"),
                            @bridge.value("g"),
                          ]),
                          @bridge.value("&amp;"),
                        ]),
                      ),
                      @bridge.value("\n"),
                    )
                  }),
                ]),
                "join",
                [@bridge.value("\n")],
              ),
            )
          }
          let blob : @bridge.V = @bridge.construct(@bridge.global("Blob"), [
            @bridge.list([text]),
            @bridge.object([
              (
                "type",
                if @bridge.truth(
                    @bridge.value(@bridge.equal(format, @bridge.value("json"))),
                  ) {
                  @bridge.value("application/json;charset=utf-8")
                } else {
                  @bridge.value("text/vtt;charset=utf-8")
                },
              ),
            ]),
          ])
          if @bridge.truth(
              @bridge.value(
                @bridge.number(@bridge.get(blob, "size")) >
                @bridge.number(
                  if @bridge.truth(
                      @bridge.value(
                        @bridge.equal(format, @bridge.value("json")),
                      ),
                    ) {
                    @bridge.value(16777216)
                  } else {
                    @bridge.value(2097152)
                  },
                ),
              ),
            ) {
            return Some(
              @bridge.throw_error(
                @bridge.invoke(@bridge.global("Error"), [
                  @bridge.add(
                    @bridge.add(
                      @bridge.value("Corrected export exceeds the "),
                      if @bridge.truth(
                          @bridge.value(
                            @bridge.equal(format, @bridge.value("json")),
                          ),
                        ) {
                        @bridge.value("16")
                      } else {
                        @bridge.value("2")
                      },
                    ),
                    @bridge.value(
                      " MiB limit; shorten captions or use separate drafts.",
                    ),
                  ),
                ]),
              ),
            )
          }
          if @bridge.truth(caption_url.val) {
            @bridge.call(@bridge.global("URL"), "revokeObjectURL", [
              caption_url.val,
            ])
            |> ignore
          }
          ({
            caption_url.val = @bridge.call(
              @bridge.global("URL"),
              "createObjectURL",
              [blob],
            )
            caption_url.val
          })
          |> ignore
          ({
            link = @bridge.call(@bridge.global("document"), "createElement", [
              @bridge.value("a"),
            ])
            link
          })
          |> ignore
          @bridge.put(link, "href", caption_url.val) |> ignore
          @bridge.put(
            link,
            "download",
            @bridge.add(@bridge.value("screening-corrected-captions."), format),
          )
          |> ignore
          @bridge.call(
            @bridge.get(@bridge.global("document"), "body"),
            "appendChild",
            [link],
          )
          |> ignore
          @bridge.call(link, "click", []) |> ignore
          @bridge.invoke(show_caption_editor.val, [
            @bridge.add(
              @bridge.add(
                @bridge.value("Corrected "),
                @bridge.call(format, "toUpperCase", []),
              ),
              @bridge.value(
                " download requested. Check that your browser saved it; downloading does not approve or import it.",
              ),
            ),
          ])
          |> ignore
          None
        }) {
        Ok(Some(result)) => return result
        Ok(None) => ()
        Err(failure) => {
          let error : @bridge.V = failure
          @bridge.invoke(show_caption_editor.val, [
            @bridge.add(
              @bridge.add(
                @bridge.value("Could not download corrected captions: "),
                @bridge.get(error, "message"),
              ),
              @bridge.value(" Applied corrections and editor values are kept."),
            ),
          ])
          |> ignore
        }
      }
    }
    @bridge.missing
  })
  caption_status.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("caption-edit-status")],
  )
  caption_anchor.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("caption-edit-anchor")],
  )
  caption_save.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("caption-edit-save")],
  )
  caption_cancel.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("caption-edit-cancel")],
  )
  caption_restore.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("caption-edit-restore")],
  )
  caption_start.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("caption-edit-start")],
  )
  caption_end.val = @bridge.call(@bridge.global("document"), "getElementById", [
    @bridge.value("caption-edit-end"),
  ])
  caption_capture_start.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("caption-capture-start")],
  )
  caption_capture_end.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("caption-capture-end")],
  )
  caption_restore_timing.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("caption-restore-timing")],
  )
  caption_preview_button.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("caption-preview")],
  )
  caption_preview_status.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("caption-preview-status")],
  )
  caption_json.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("caption-download-json")],
  )
  caption_vtt.val = @bridge.call(@bridge.global("document"), "getElementById", [
    @bridge.value("caption-download-vtt"),
  ])
  edit_buttons.val = @bridge.call(@bridge.global("Array"), "from", [
    @bridge.call(@bridge.global("document"), "querySelectorAll", [
      @bridge.value("[data-caption-edit-index]"),
    ]),
  ])
  selected_caption.val = @bridge.null_value
  caption_url.val = @bridge.null_value
  @bridge.call(edit_buttons.val, "forEach", [
    @bridge.value((button : @bridge.V) => {
      @bridge.call(button, "addEventListener", [
        @bridge.value("click"),
        @bridge.value(() => {
          let index : @bridge.V = @bridge.invoke(@bridge.global("Number"), [
            @bridge.get(@bridge.get(button, "dataset"), "captionEditIndex"),
          ])
          if @bridge.truth(
              @bridge.alternative(
                @bridge.alternative(
                  @bridge.value(
                    !@bridge.truth(
                      @bridge.call(@bridge.global("Number"), "isInteger", [
                        index,
                      ]),
                    ),
                  ),
                  () => {
                    @bridge.value(
                      @bridge.number(index) < @bridge.number(@bridge.value(0)),
                    )
                  },
                ),
                () => {
                  @bridge.value(
                    @bridge.number(index) >=
                    @bridge.number(@bridge.get(caption_cues.val, "length")),
                  )
                },
              ),
            ) {
            return @bridge.missing
          }
          @bridge.invoke(discard_stale_preview.val, []) |> ignore
          if @bridge.truth(@bridge.invoke(caption_dirty.val, [])) {
            @bridge.invoke(show_caption_editor.val, [
              @bridge.value("Current correction was kept."),
            ])
            |> ignore
            return @bridge.missing
          }
          @bridge.invoke(clear_caption_preview.val, []) |> ignore
          ({
            selected_caption.val = index
            selected_caption.val
          })
          |> ignore
          @bridge.put(
            caption_editor,
            "value",
            @bridge.get(
              @bridge.get(caption_cues.val, @bridge.text(index)),
              "text",
            ),
          )
          |> ignore
          @bridge.put(
            caption_start.val,
            "value",
            @bridge.invoke(@bridge.global("String"), [
              @bridge.get(
                @bridge.get(caption_cues.val, @bridge.text(index)),
                "start_ms",
              ),
            ]),
          )
          |> ignore
          @bridge.put(
            caption_end.val,
            "value",
            @bridge.invoke(@bridge.global("String"), [
              @bridge.get(
                @bridge.get(caption_cues.val, @bridge.text(index)),
                "end_ms",
              ),
            ]),
          )
          |> ignore
          @bridge.invoke(show_caption_editor.val, []) |> ignore
          @bridge.call(caption_editor, "focus", []) |> ignore
          @bridge.missing
        }),
      ])
    }),
  ])
  |> ignore
  @bridge.call(
    @bridge.list([caption_editor, caption_start.val, caption_end.val]),
    "forEach",
    [
      @bridge.value((control : @bridge.V) => {
        @bridge.call(control, "addEventListener", [
          @bridge.value("input"),
          @bridge.value(() => {
            @bridge.invoke(clear_caption_preview.val, []) |> ignore
            @bridge.invoke(show_caption_editor.val, []) |> ignore
            @bridge.missing
          }),
        ])
      }),
    ],
  )
  |> ignore
  @bridge.call(caption_cancel.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      @bridge.invoke(clear_caption_preview.val, []) |> ignore
      ({
        selected_caption.val = @bridge.null_value
        selected_caption.val
      })
      |> ignore
      @bridge.put(caption_editor, "value", @bridge.value("")) |> ignore
      @bridge.put(caption_start.val, "value", @bridge.value("")) |> ignore
      @bridge.put(caption_end.val, "value", @bridge.value("")) |> ignore
      @bridge.invoke(show_caption_editor.val, [
        @bridge.value("Editor closed; previously applied corrections kept."),
      ])
      |> ignore
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.call(caption_restore.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      if @bridge.truth(
          @bridge.value(@bridge.equal(selected_caption.val, @bridge.null_value)),
        ) {
        return @bridge.missing
      }
      @bridge.invoke(clear_caption_preview.val, []) |> ignore
      @bridge.put(
        caption_editor,
        "value",
        @bridge.get(
          @bridge.get(
            @bridge.get(data.val, "cues"),
            @bridge.text(selected_caption.val),
          ),
          "text",
        ),
      )
      |> ignore
      @bridge.invoke(show_caption_editor.val, [
        @bridge.value(
          "Supplied wording is in the editor. Apply to keep it, or cancel to keep the applied correction.",
        ),
      ])
      |> ignore
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.call(caption_restore_timing.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      if @bridge.truth(
          @bridge.value(@bridge.equal(selected_caption.val, @bridge.null_value)),
        ) {
        return @bridge.missing
      }
      @bridge.invoke(clear_caption_preview.val, []) |> ignore
      @bridge.put(
        caption_start.val,
        "value",
        @bridge.invoke(@bridge.global("String"), [
          @bridge.get(
            @bridge.get(
              @bridge.get(data.val, "cues"),
              @bridge.text(selected_caption.val),
            ),
            "start_ms",
          ),
        ]),
      )
      |> ignore
      @bridge.put(
        caption_end.val,
        "value",
        @bridge.invoke(@bridge.global("String"), [
          @bridge.get(
            @bridge.get(
              @bridge.get(data.val, "cues"),
              @bridge.text(selected_caption.val),
            ),
            "end_ms",
          ),
        ]),
      )
      |> ignore
      @bridge.invoke(show_caption_editor.val, [
        @bridge.value(
          "Supplied timing is in the editor. Preview and apply it, or cancel to keep the applied correction. Neighboring applied starts still constrain this restoration.",
        ),
      ])
      |> ignore
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.call(caption_capture_start.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      @bridge.invoke(capture_caption_position.val, [caption_start.val])
    }),
  ])
  |> ignore
  @bridge.call(caption_capture_end.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      @bridge.invoke(capture_caption_position.val, [caption_end.val])
    }),
  ])
  |> ignore
  @bridge.call(caption_preview_button.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      if @bridge.truth(
          @bridge.alternative(
            @bridge.value(
              @bridge.equal(selected_caption.val, @bridge.null_value),
            ),
            () => {
              @bridge.value(
                !@bridge.truth(@bridge.invoke(caption_dirty.val, [])),
              )
            },
          ),
        ) {
        @bridge.invoke(clear_caption_preview.val, []) |> ignore
        @bridge.invoke(show_caption_editor.val, []) |> ignore
        return @bridge.missing
      }
      @bridge.invoke(clear_caption_preview.val, []) |> ignore
      match
        @bridge.attempt(() => {
          ({
            caption_preview.val = @bridge.object([
              ("index", selected_caption.val),
              ("cue", @bridge.invoke(editor_cue.val, [])),
              ("key", @bridge.invoke(editor_key.val, [])),
            ])
            caption_preview.val
          })
          |> ignore
          @bridge.invoke(sync_caption_presentation.val, [selected_caption.val])
          |> ignore
          @bridge.invoke(show_caption_editor.val, [
            @bridge.value(
              "Unsaved correction is previewing. Playback position, speed and repeat are unchanged.",
            ),
          ])
          |> ignore
          None
        }) {
        Ok(Some(result)) => return result
        Ok(None) => ()
        Err(failure) => {
          let error : @bridge.V = failure
          @bridge.invoke(show_caption_editor.val, [
            @bridge.get(error, "message"),
          ])
          |> ignore
        }
      }
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.call(caption_save.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      @bridge.invoke(discard_stale_preview.val, []) |> ignore
      if @bridge.truth(
          @bridge.alternative(
            @bridge.value(
              @bridge.equal(selected_caption.val, @bridge.null_value),
            ),
            () => {
              @bridge.value(
                !@bridge.truth(@bridge.invoke(caption_dirty.val, [])),
              )
            },
          ),
        ) {
        @bridge.invoke(show_caption_editor.val, []) |> ignore
        return @bridge.missing
      }
      let mut cue : @bridge.V = @bridge.missing
      match
        @bridge.attempt(() => {
          ({
            cue = @bridge.invoke(editor_cue.val, [])
            cue
          })
          |> ignore
          None
        }) {
        Ok(Some(result)) => return result
        Ok(None) => ()
        Err(failure) => {
          let error : @bridge.V = failure
          @bridge.invoke(show_caption_editor.val, [
            @bridge.get(error, "message"),
          ])
          |> ignore
          return @bridge.missing
        }
      }
      if @bridge.truth(
          @bridge.and_then(@bridge.invoke(timing_dirty.val, []), () => {
            @bridge.value(
              !@bridge.truth(@bridge.invoke(preview_matches.val, [])),
            )
          }),
        ) {
        @bridge.invoke(show_caption_editor.val, [
          @bridge.value("Preview the timing correction before applying it."),
        ])
        |> ignore
        return @bridge.missing
      }
      let index : @bridge.V = selected_caption.val
      ({
        caption_preview.val = @bridge.null_value
        caption_preview.val
      })
      |> ignore
      @bridge.put(caption_cues.val, @bridge.text(index), cue) |> ignore
      @bridge.put(
        caption_start.val,
        "value",
        @bridge.invoke(@bridge.global("String"), [@bridge.get(cue, "start_ms")]),
      )
      |> ignore
      @bridge.put(
        caption_end.val,
        "value",
        @bridge.invoke(@bridge.global("String"), [@bridge.get(cue, "end_ms")]),
      )
      |> ignore
      @bridge.invoke(sync_caption_presentation.val, [index]) |> ignore
      @bridge.invoke(show_caption_editor.val, [
        @bridge.value(
          "Correction applied for this session in the transcript and captions. Download to keep it.",
        ),
      ])
      |> ignore
      @bridge.missing
    }),
  ])
  |> ignore
  let bulk_find : @bridge.V = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("caption-replace-find")],
  )
  let bulk_with : @bridge.V = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("caption-replace-with")],
  )
  let bulk_status : @bridge.V = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("caption-replace-status")],
  )
  bulk_list.val = @bridge.call(@bridge.global("document"), "getElementById", [
    @bridge.value("caption-replace-list"),
  ])
  bulk_apply.val = @bridge.call(@bridge.global("document"), "getElementById", [
    @bridge.value("caption-replace-apply"),
  ])
  replacement.val = @bridge.null_value
  @bridge.call(@bridge.list([bulk_find, bulk_with]), "forEach", [
    @bridge.value((control : @bridge.V) => {
      @bridge.call(control, "addEventListener", [
        @bridge.value("input"),
        @bridge.value(() => {
          @bridge.invoke(reset_replacement.val, []) |> ignore
          @bridge.put(
            bulk_status,
            "textContent",
            @bridge.value("Replacement changed. Preview again before applying."),
          )
          |> ignore
          @bridge.missing
        }),
      ])
    }),
  ])
  |> ignore
  @bridge.call(
    @bridge.call(@bridge.global("document"), "getElementById", [
      @bridge.value("caption-replace-preview"),
    ]),
    "addEventListener",
    [
      @bridge.value("click"),
      @bridge.value(() => {
        let value : Ref[@bridge.V] = Ref(@bridge.missing)
        @bridge.invoke(reset_replacement.val, []) |> ignore
        if @bridge.truth(
            @bridge.alternative(@bridge.invoke(caption_dirty.val, []), () => {
              caption_preview.val
            }),
          ) {
          @bridge.put(
            bulk_status,
            "textContent",
            @bridge.value("Apply or cancel the single-caption edit first."),
          )
          |> ignore
          return @bridge.missing
        }
        let needle : @bridge.V = @bridge.get(bulk_find, "value")
        value.val = @bridge.get(bulk_with, "value")
        if @bridge.truth(
            @bridge.alternative(
              @bridge.alternative(@bridge.value(!@bridge.truth(needle)), () => {
                @bridge.value(
                  @bridge.number(@bridge.get(needle, "length")) >
                  @bridge.number(@bridge.value(2000)),
                )
              }),
              () => {
                @bridge.value(
                  @bridge.number(@bridge.get(value.val, "length")) >
                  @bridge.number(@bridge.value(2000)),
                )
              },
            ),
          ) {
          @bridge.put(
            bulk_status,
            "textContent",
            @bridge.value(
              "Enter a nonempty literal search, up to 2000 characters per field.",
            ),
          )
          |> ignore
          return @bridge.missing
        }
        let changes : @bridge.V = @bridge.list([])
        for index = @bridge.value(0)
            @bridge.truth(
             @bridge.value(
               @bridge.number(index) <
               @bridge.number(@bridge.get(caption_cues.val, "length")),
             ),
           )
            index = @bridge.add(index, @bridge.value(1)) {
          let before : @bridge.V = @bridge.get(
            @bridge.get(caption_cues.val, @bridge.text(index)),
            "text",
          )
          let after : @bridge.V = @bridge.call(
            @bridge.call(before, "split", [needle]),
            "join",
            [value.val],
          )
          if @bridge.truth(@bridge.value(@bridge.equal(after, before))) {
            continue
          }
          let error : @bridge.V = @bridge.invoke(caption_text_error.val, [after])
          if @bridge.truth(error) {
            @bridge.put(
              bulk_status,
              "textContent",
              @bridge.add(
                @bridge.add(
                  @bridge.add(
                    @bridge.add(
                      @bridge.value("Caption "),
                      @bridge.add(index, @bridge.value(1)),
                    ),
                    @bridge.value(": "),
                  ),
                  error,
                ),
                @bridge.value(" Nothing changed."),
              ),
            )
            |> ignore
            return @bridge.missing
          }
          @bridge.call(changes, "push", [
            @bridge.object([
              ("index", index),
              ("before", before),
              ("after", after),
            ]),
          ])
          |> ignore
        }
        @bridge.call(changes, "forEach", [
          @bridge.value((change : @bridge.V) => {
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
                        @bridge.value("Caption "),
                        @bridge.add(
                          @bridge.get(change, "index"),
                          @bridge.value(1),
                        ),
                      ),
                      @bridge.value(": "),
                    ),
                    @bridge.get(change, "before"),
                  ),
                  @bridge.value(" → "),
                ),
                @bridge.get(change, "after"),
              ),
            )
            |> ignore
            @bridge.call(bulk_list.val, "appendChild", [row]) |> ignore
            @bridge.missing
          }),
        ])
        |> ignore
        ({
          replacement.val = @bridge.object([
            (
              "source",
              @bridge.call(@bridge.global("JSON"), "stringify", [
                caption_cues.val,
              ]),
            ),
            ("needle", needle),
            ("value", value.val),
            ("changes", changes),
          ])
          replacement.val
        })
        |> ignore
        @bridge.put(
          bulk_apply.val,
          "disabled",
          @bridge.value(!@bridge.truth(@bridge.get(changes, "length"))),
        )
        |> ignore
        @bridge.put(
          bulk_status,
          "textContent",
          @bridge.add(
            @bridge.get(changes, "length"),
            @bridge.value(
              " captions would change. Case-sensitive literal replacement across all applied captions, including hidden search results. Timings stay unchanged. Review every change below.",
            ),
          ),
        )
        |> ignore
        @bridge.missing
      }),
    ],
  )
  |> ignore
  @bridge.call(bulk_apply.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      if @bridge.truth(@bridge.value(!@bridge.truth(replacement.val))) {
        return @bridge.missing
      }
      if @bridge.truth(
          @bridge.alternative(
            @bridge.alternative(
              @bridge.alternative(
                @bridge.alternative(@bridge.invoke(caption_dirty.val, []), () => {
                  caption_preview.val
                }),
                () => {
                  @bridge.value(
                    !@bridge.equal(
                      @bridge.get(replacement.val, "source"),
                      @bridge.call(@bridge.global("JSON"), "stringify", [
                        caption_cues.val,
                      ]),
                    ),
                  )
                },
              ),
              () => {
                @bridge.value(
                  !@bridge.equal(
                    @bridge.get(replacement.val, "needle"),
                    @bridge.get(bulk_find, "value"),
                  ),
                )
              },
            ),
            () => {
              @bridge.value(
                !@bridge.equal(
                  @bridge.get(replacement.val, "value"),
                  @bridge.get(bulk_with, "value"),
                ),
              )
            },
          ),
        ) {
        @bridge.invoke(reset_replacement.val, []) |> ignore
        @bridge.put(
          bulk_status,
          "textContent",
          @bridge.value(
            "Caption edits or replacement inputs changed. Preview again; nothing applied.",
          ),
        )
        |> ignore
        return @bridge.missing
      }
      let changes : @bridge.V = @bridge.get(replacement.val, "changes")
      @bridge.call(changes, "forEach", [
        @bridge.value((change : @bridge.V) => {
          @bridge.put(
            caption_cues.val,
            @bridge.text(@bridge.get(change, "index")),
            {
              let object_70754 = @bridge.object([])
              @bridge.call(@bridge.global("Object"), "assign", [
                object_70754,
                @bridge.get(
                  caption_cues.val,
                  @bridge.text(@bridge.get(change, "index")),
                ),
              ])
              |> ignore
              @bridge.put(object_70754, "text", @bridge.get(change, "after"))
              |> ignore
              object_70754
            },
          )
          |> ignore
          @bridge.missing
        }),
      ])
      |> ignore
      if @bridge.truth(
          @bridge.value(
            !@bridge.equal(selected_caption.val, @bridge.null_value),
          ),
        ) {
        @bridge.put(
          caption_editor,
          "value",
          @bridge.get(
            @bridge.get(caption_cues.val, @bridge.text(selected_caption.val)),
            "text",
          ),
        )
        |> ignore
      }
      @bridge.call(changes, "forEach", [
        @bridge.value((change : @bridge.V) => {
          @bridge.invoke(sync_caption_presentation.val, [
            @bridge.get(change, "index"),
          ])
        }),
      ])
      |> ignore
      @bridge.invoke(reset_replacement.val, []) |> ignore
      @bridge.invoke(show_caption_editor.val, []) |> ignore
      @bridge.put(
        bulk_status,
        "textContent",
        @bridge.add(
          @bridge.get(changes, "length"),
          @bridge.value(
            " caption corrections applied for this session. Download corrected captions to keep them. Original files are unchanged.",
          ),
        ),
      )
      |> ignore
      @bridge.missing
    }),
  ])
  |> ignore
  let resume_file : @bridge.V = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("caption-resume-file")],
  )
  resume_apply.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("caption-resume-apply")],
  )
  let resume_status : @bridge.V = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("caption-resume-status")],
  )
  resume_list.val = @bridge.call(@bridge.global("document"), "getElementById", [
    @bridge.value("caption-resume-list"),
  ])
  resume_epoch.val = @bridge.value(0)
  resumed.val = @bridge.null_value
  @bridge.call(resume_file, "addEventListener", [
    @bridge.value("change"),
    @bridge.value(() => {
      @bridge.promise(() => {
        @bridge.invoke(reset_resume.val, []) |> ignore
        let epoch : @bridge.V = resume_epoch.val
        let file : @bridge.V = @bridge.and_then(
          @bridge.get(resume_file, "files"),
          () => {
            @bridge.get(
              @bridge.get(resume_file, "files"),
              @bridge.text(@bridge.value(0)),
            )
          },
        )
        if @bridge.truth(@bridge.value(!@bridge.truth(file))) {
          @bridge.put(
            resume_status,
            "textContent",
            @bridge.value("No saved draft selected. Applied captions are kept."),
          )
          |> ignore
          return @bridge.missing
        }
        if @bridge.truth(
            @bridge.alternative(@bridge.invoke(caption_dirty.val, []), () => {
              caption_preview.val
            }),
          ) {
          @bridge.put(
            resume_status,
            "textContent",
            @bridge.value(
              "Apply or cancel the single-caption edit, then select the saved file again.",
            ),
          )
          |> ignore
          return @bridge.missing
        }
        let source : @bridge.V = @bridge.call(
          @bridge.global("JSON"),
          "stringify",
          [caption_cues.val],
        )
        @bridge.put(
          resume_status,
          "textContent",
          @bridge.value("Reading saved caption draft…"),
        )
        |> ignore
        match
          @bridge.attempt_async(() => {
            if @bridge.truth(
                @bridge.alternative(
                  @bridge.alternative(
                    @bridge.value(
                      !@bridge.truth(
                        @bridge.call(@bridge.global("Number"), "isFinite", [
                          @bridge.get(file, "size"),
                        ]),
                      ),
                    ),
                    () => {
                      @bridge.value(
                        @bridge.number(@bridge.get(file, "size")) <
                        @bridge.number(@bridge.value(0)),
                      )
                    },
                  ),
                  () => {
                    @bridge.value(
                      @bridge.number(@bridge.get(file, "size")) >
                      @bridge.number(@bridge.value(16777216)),
                    )
                  },
                ),
              ) {
              return Some(
                @bridge.invalid(
                  @bridge.invoke(@bridge.global("Error"), [
                    @bridge.value(
                      "Choose a corrected-caption JSON up to 16 MiB.",
                    ),
                  ]),
                ),
              )
            }
            let text : @bridge.V = @bridge.wait(() => {
              @bridge.call(file, "text", [])
            })
            if @bridge.truth(
                @bridge.value(!@bridge.equal(epoch, resume_epoch.val)),
              ) {
              return Some(@bridge.missing)
            }
            if @bridge.truth(
                @bridge.value(
                  @bridge.number(
                    @bridge.get(
                      @bridge.construct(@bridge.global("Blob"), [
                        @bridge.list([text]),
                      ]),
                      "size",
                    ),
                  ) >
                  @bridge.number(@bridge.value(16777216)),
                ),
              ) {
              return Some(
                @bridge.invalid(
                  @bridge.invoke(@bridge.global("Error"), [
                    @bridge.value("Saved caption draft exceeds 16 MiB."),
                  ]),
                ),
              )
            }
            if @bridge.truth(
                @bridge.alternative(
                  @bridge.alternative(@bridge.invoke(caption_dirty.val, []), () => {
                    caption_preview.val
                  }),
                  () => {
                    @bridge.value(
                      !@bridge.equal(
                        source,
                        @bridge.call(@bridge.global("JSON"), "stringify", [
                          caption_cues.val,
                        ]),
                      ),
                    )
                  },
                ),
              ) {
              return Some(
                @bridge.invalid(
                  @bridge.invoke(@bridge.global("Error"), [
                    @bridge.value(
                      "Captions changed during file reading. Select the file again.",
                    ),
                  ]),
                ),
              )
            }
            let cues : @bridge.V = @bridge.checked(() => {
              @bridge.invoke(imported_caption_draft.val, [text])
            })
            let changed : @bridge.V = @bridge.list([])
            @bridge.call(cues, "forEach", [
              @bridge.value((cue : @bridge.V, index : @bridge.V) => {
                if @bridge.truth(
                    @bridge.invoke(cue_changed.val, [
                      cue,
                      @bridge.get(caption_cues.val, @bridge.text(index)),
                    ]),
                  ) {
                  @bridge.call(changed, "push", [index]) |> ignore
                }
                @bridge.missing
              }),
            ])
            |> ignore
            @bridge.call(changed, "forEach", [
              @bridge.value((index : @bridge.V) => {
                let before : @bridge.V = @bridge.get(
                  caption_cues.val,
                  @bridge.text(index),
                )
                let after : @bridge.V = @bridge.get(cues, @bridge.text(index))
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
                                @bridge.add(
                                  @bridge.add(
                                    @bridge.add(
                                      @bridge.add(
                                        @bridge.add(
                                          @bridge.add(
                                            @bridge.value("Caption "),
                                            @bridge.add(index, @bridge.value(1)),
                                          ),
                                          @bridge.value(": "),
                                        ),
                                        @bridge.invoke(caption_clock.val, [
                                          @bridge.get(before, "start_ms"),
                                        ]),
                                      ),
                                      @bridge.value("–"),
                                    ),
                                    @bridge.invoke(caption_clock.val, [
                                      @bridge.get(before, "end_ms"),
                                    ]),
                                  ),
                                  @bridge.value(" "),
                                ),
                                @bridge.get(before, "text"),
                              ),
                              @bridge.value(" → "),
                            ),
                            @bridge.invoke(caption_clock.val, [
                              @bridge.get(after, "start_ms"),
                            ]),
                          ),
                          @bridge.value("–"),
                        ),
                        @bridge.invoke(caption_clock.val, [
                          @bridge.get(after, "end_ms"),
                        ]),
                      ),
                      @bridge.value(" "),
                    ),
                    @bridge.get(after, "text"),
                  ),
                )
                |> ignore
                @bridge.call(resume_list.val, "appendChild", [row]) |> ignore
                @bridge.missing
              }),
            ])
            |> ignore
            ({
              resumed.val = @bridge.object([
                ("source", source),
                ("cues", cues),
                ("changed", changed),
              ])
              resumed.val
            })
            |> ignore
            @bridge.put(
              resume_apply.val,
              "disabled",
              @bridge.value(!@bridge.truth(@bridge.get(changed, "length"))),
            )
            |> ignore
            @bridge.put(
              resume_status,
              "textContent",
              @bridge.add(
                @bridge.add(
                  @bridge.add(
                    @bridge.get(changed, "length"),
                    @bridge.value(" of "),
                  ),
                  @bridge.get(cues, "length"),
                ),
                @bridge.value(
                  " captions differ. Review the complete before/after list, then replace the applied caption draft. Download current corrections first if you need a recovery copy. No captions changed yet.",
                ),
              ),
            )
            |> ignore
            None
          }) {
          Ok(Some(result)) => return result
          Ok(None) => ()
          Err(failure) => {
            let error : @bridge.V = failure
            if @bridge.truth(
                @bridge.value(@bridge.equal(epoch, resume_epoch.val)),
              ) {
              @bridge.invoke(reset_resume.val, []) |> ignore
              @bridge.put(
                resume_status,
                "textContent",
                @bridge.add(
                  @bridge.add(
                    @bridge.value("Could not reopen captions: "),
                    @bridge.get(error, "message"),
                  ),
                  @bridge.value(" Applied captions are kept."),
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
  @bridge.call(resume_apply.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      if @bridge.truth(
          @bridge.alternative(@bridge.value(!@bridge.truth(resumed.val)), () => {
            @bridge.value(
              !@bridge.truth(
                @bridge.get(@bridge.get(resumed.val, "changed"), "length"),
              ),
            )
          }),
        ) {
        return @bridge.missing
      }
      if @bridge.truth(
          @bridge.alternative(
            @bridge.alternative(@bridge.invoke(caption_dirty.val, []), () => {
              caption_preview.val
            }),
            () => {
              @bridge.value(
                !@bridge.equal(
                  @bridge.get(resumed.val, "source"),
                  @bridge.call(@bridge.global("JSON"), "stringify", [
                    caption_cues.val,
                  ]),
                ),
              )
            },
          ),
        ) {
        @bridge.invoke(reset_resume.val, []) |> ignore
        @bridge.put(
          resume_status,
          "textContent",
          @bridge.value(
            "Caption edits changed after preview. Select the file again; nothing applied.",
          ),
        )
        |> ignore
        return @bridge.missing
      }
      let loaded : @bridge.V = resumed.val
      let count : @bridge.V = @bridge.get(
        @bridge.get(loaded, "changed"),
        "length",
      )
      @bridge.call(@bridge.get(loaded, "cues"), "forEach", [
        @bridge.value((cue : @bridge.V, index : @bridge.V) => {
          @bridge.put(
            caption_cues.val,
            @bridge.text(index),
            {
              let object_76725 = @bridge.object([])
              @bridge.call(@bridge.global("Object"), "assign", [
                object_76725, cue,
              ])
              |> ignore
              object_76725
            },
          )
          |> ignore
          @bridge.missing
        }),
      ])
      |> ignore
      if @bridge.truth(
          @bridge.value(
            !@bridge.equal(selected_caption.val, @bridge.null_value),
          ),
        ) {
        let cue : @bridge.V = @bridge.get(
          caption_cues.val,
          @bridge.text(selected_caption.val),
        )
        @bridge.put(caption_editor, "value", @bridge.get(cue, "text")) |> ignore
        @bridge.put(
          caption_start.val,
          "value",
          @bridge.invoke(@bridge.global("String"), [
            @bridge.get(cue, "start_ms"),
          ]),
        )
        |> ignore
        @bridge.put(
          caption_end.val,
          "value",
          @bridge.invoke(@bridge.global("String"), [@bridge.get(cue, "end_ms")]),
        )
        |> ignore
      }
      @bridge.call(@bridge.get(loaded, "changed"), "forEach", [
        @bridge.value((index : @bridge.V) => {
          @bridge.invoke(sync_caption_presentation.val, [index])
        }),
      ])
      |> ignore
      @bridge.invoke(reset_resume.val, []) |> ignore
      @bridge.invoke(reset_replacement.val, []) |> ignore
      @bridge.invoke(show_caption_editor.val, []) |> ignore
      @bridge.put(
        resume_status,
        "textContent",
        @bridge.add(
          @bridge.add(@bridge.value("Reopened "), count),
          @bridge.value(
            " changed captions for this session. Continue editing and download again before closing. Original screening and feedback context are unchanged.",
          ),
        ),
      )
      |> ignore
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.call(
    @bridge.call(@bridge.global("document"), "getElementById", [
      @bridge.value("caption-resume-cancel"),
    ]),
    "addEventListener",
    [
      @bridge.value("click"),
      @bridge.value(() => {
        @bridge.invoke(reset_resume.val, []) |> ignore
        @bridge.put(resume_file, "value", @bridge.value("")) |> ignore
        @bridge.put(
          resume_status,
          "textContent",
          @bridge.value(
            "Saved draft preview dismissed. Applied captions are kept.",
          ),
        )
        |> ignore
        @bridge.missing
      }),
    ],
  )
  |> ignore
  clock_mode.val = @bridge.call(@bridge.global("document"), "getElementById", [
    @bridge.value("caption-clock-mode"),
  ])
  clock_fields.val = @bridge.call(
    @bridge.list([
      @bridge.value("offset"),
      @bridge.value("source-first"),
      @bridge.value("target-first"),
      @bridge.value("source-last"),
      @bridge.value("target-last"),
    ]),
    "map",
    [
      @bridge.value((name : @bridge.V) => {
        @bridge.call(@bridge.global("document"), "getElementById", [
          @bridge.add(@bridge.value("caption-clock-"), name),
        ])
      }),
    ],
  )
  let clock_status : @bridge.V = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("caption-clock-status")],
  )
  clock_list.val = @bridge.call(@bridge.global("document"), "getElementById", [
    @bridge.value("caption-clock-list"),
  ])
  clock_apply.val = @bridge.call(@bridge.global("document"), "getElementById", [
    @bridge.value("caption-clock-apply"),
  ])
  clock_change.val = @bridge.null_value
  @bridge.put(clock_mode.val, "value", @bridge.value("offset")) |> ignore
  @bridge.put(
    @bridge.get(clock_fields.val, @bridge.text(@bridge.value(0))),
    "value",
    @bridge.value("0"),
  )
  |> ignore
  @bridge.call(
    @bridge.list(
      @bridge.spread([
        @bridge.list([clock_mode.val]),
        @bridge.call(@bridge.global("Array"), "from", [clock_fields.val]),
      ]),
    ),
    "forEach",
    [
      @bridge.value((field : @bridge.V) => {
        @bridge.call(field, "addEventListener", [
          @bridge.value("input"),
          @bridge.value(() => {
            @bridge.invoke(reset_clock.val, []) |> ignore
            @bridge.put(
              clock_status,
              "textContent",
              @bridge.value(
                "Clock inputs changed. Preview the new timing before applying.",
              ),
            )
            |> ignore
            @bridge.missing
          }),
        ])
      }),
    ],
  )
  |> ignore
  @bridge.call(
    @bridge.list([@bridge.value("first"), @bridge.value("last")]),
    "forEach",
    [
      @bridge.value((name : @bridge.V, index : @bridge.V) => {
        @bridge.call(
          @bridge.call(@bridge.global("document"), "getElementById", [
            @bridge.add(@bridge.value("caption-clock-capture-"), name),
          ]),
          "addEventListener",
          [
            @bridge.value("click"),
            @bridge.value(() => {
              let ms : @bridge.V = @bridge.call(
                @bridge.global("Math"),
                "round",
                [
                  @bridge.value(
                    @bridge.number(@bridge.get(video.val, "currentTime")) *
                    @bridge.number(@bridge.value(1000)),
                  ),
                ],
              )
              if @bridge.truth(
                  @bridge.alternative(
                    @bridge.alternative(
                      @bridge.value(
                        !@bridge.truth(
                          @bridge.call(
                            @bridge.global("Number"),
                            "isSafeInteger",
                            [ms],
                          ),
                        ),
                      ),
                      () => {
                        @bridge.value(
                          @bridge.number(ms) < @bridge.number(@bridge.value(0)),
                        )
                      },
                    ),
                    () => {
                      @bridge.value(
                        @bridge.number(ms) >
                        @bridge.number(@bridge.get(data.val, "duration_ms")),
                      )
                    },
                  ),
                ) {
                @bridge.put(
                  clock_status,
                  "textContent",
                  @bridge.value(
                    "Current player position is outside the screening duration.",
                  ),
                )
                |> ignore
                return @bridge.missing
              }
              @bridge.put(
                @bridge.get(
                  clock_fields.val,
                  @bridge.text(
                    if @bridge.truth(index) {
                      @bridge.value(4)
                    } else {
                      @bridge.value(2)
                    },
                  ),
                ),
                "value",
                @bridge.invoke(@bridge.global("String"), [ms]),
              )
              |> ignore
              @bridge.invoke(reset_clock.val, []) |> ignore
              @bridge.put(
                clock_status,
                "textContent",
                @bridge.add(
                  @bridge.add(
                    @bridge.add(
                      @bridge.add(@bridge.value("Captured target "), name),
                      @bridge.value(" at "),
                    ),
                    @bridge.invoke(caption_clock.val, [ms]),
                  ),
                  @bridge.value(
                    ". Enter the matching time in the current captions, then preview.",
                  ),
                ),
              )
              |> ignore
              @bridge.missing
            }),
          ],
        )
      }),
    ],
  )
  |> ignore
  @bridge.call(
    @bridge.call(@bridge.global("document"), "getElementById", [
      @bridge.value("caption-clock-preview"),
    ]),
    "addEventListener",
    [
      @bridge.value("click"),
      @bridge.value(() => {
        @bridge.invoke(reset_clock.val, []) |> ignore
        match
          @bridge.attempt(() => {
            if @bridge.truth(
                @bridge.alternative(@bridge.invoke(caption_dirty.val, []), () => {
                  caption_preview.val
                }),
              ) {
              return Some(
                @bridge.throw_error(
                  @bridge.invoke(@bridge.global("Error"), [
                    @bridge.value(
                      "Apply or cancel the single-caption edit first.",
                    ),
                  ]),
                ),
              )
            }
            let draft : @bridge.V = @bridge.invoke(
              corrected_caption_draft.val,
              [],
            )
            let integer : @bridge.V = @bridge.value((field : @bridge.V) => {
              if @bridge.truth(
                  @bridge.value(
                    !@bridge.truth(
                      @bridge.call(
                        @bridge.construct(@bridge.global("RegExp"), [
                          @bridge.value("^-?\\d+$"),
                          @bridge.value(""),
                        ]),
                        "test",
                        [@bridge.get(field, "value")],
                      ),
                    ),
                  ),
                ) {
                return @bridge.throw_error(
                  @bridge.invoke(@bridge.global("Error"), [
                    @bridge.value("Enter whole milliseconds."),
                  ]),
                )
              }
              let n : @bridge.V = @bridge.invoke(@bridge.global("Number"), [
                @bridge.get(field, "value"),
              ])
              if @bridge.truth(
                  @bridge.alternative(
                    @bridge.value(
                      !@bridge.truth(
                        @bridge.call(
                          @bridge.global("Number"),
                          "isSafeInteger",
                          [n],
                        ),
                      ),
                    ),
                    () => {
                      @bridge.value(
                        @bridge.number(
                          @bridge.call(@bridge.global("Math"), "abs", [n]),
                        ) >
                        @bridge.number(@bridge.value(7200000)),
                      )
                    },
                  ),
                ) {
                return @bridge.throw_error(
                  @bridge.invoke(@bridge.global("Error"), [
                    @bridge.value("Clock values must be within two hours."),
                  ]),
                )
              }
              return n
            })
            let mut map : @bridge.V = @bridge.missing
            if @bridge.truth(
                @bridge.value(
                  @bridge.equal(
                    @bridge.get(clock_mode.val, "value"),
                    @bridge.value("offset"),
                  ),
                ),
              ) {
              let offset : @bridge.V = @bridge.invoke(integer, [
                @bridge.get(clock_fields.val, @bridge.text(@bridge.value(0))),
              ])
              ({
                map = @bridge.value((time : @bridge.V) => {
                  let value : @bridge.V = @bridge.add(time, offset)
                  if @bridge.truth(
                      @bridge.alternative(
                        @bridge.value(
                          @bridge.number(value) <
                          @bridge.number(@bridge.value(0)),
                        ),
                        () => {
                          @bridge.value(
                            @bridge.number(value) >
                            @bridge.number(@bridge.get(draft, "duration_ms")),
                          )
                        },
                      ),
                    ) {
                    return @bridge.throw_error(
                      @bridge.invoke(@bridge.global("Error"), [
                        @bridge.value(
                          "A synchronized cue falls outside the duration; no cues were clipped.",
                        ),
                      ]),
                    )
                  }
                  return value
                })
                map
              })
              |> ignore
            } else if @bridge.truth(
                @bridge.value(
                  @bridge.equal(
                    @bridge.get(clock_mode.val, "value"),
                    @bridge.value("anchors"),
                  ),
                ),
              ) {
              let group_79923 : @bridge.V = @bridge.call(
                @bridge.call(clock_fields.val, "slice", [@bridge.value(1)]),
                "map",
                [integer],
              )
              let s1 : @bridge.V = @bridge.get(group_79923, "0")
              let t1 : @bridge.V = @bridge.get(group_79923, "1")
              let s2 : @bridge.V = @bridge.get(group_79923, "2")
              let t2 : @bridge.V = @bridge.get(group_79923, "3")
              if @bridge.truth(
                  @bridge.alternative(
                    @bridge.alternative(
                      @bridge.alternative(
                        @bridge.alternative(
                          @bridge.alternative(
                            @bridge.value(
                              @bridge.number(s1) <
                              @bridge.number(@bridge.value(0)),
                            ),
                            () => {
                              @bridge.value(
                                @bridge.number(s2) <= @bridge.number(s1),
                              )
                            },
                          ),
                          () => {
                            @bridge.value(
                              @bridge.number(s2) >
                              @bridge.number(@bridge.get(draft, "duration_ms")),
                            )
                          },
                        ),
                        () => {
                          @bridge.value(
                            @bridge.number(t1) <
                            @bridge.number(@bridge.value(0)),
                          )
                        },
                      ),
                      () => {
                        @bridge.value(@bridge.number(t2) <= @bridge.number(t1))
                      },
                    ),
                    () => {
                      @bridge.value(
                        @bridge.number(t2) >
                        @bridge.number(@bridge.get(draft, "duration_ms")),
                      )
                    },
                  ),
                ) {
                return Some(
                  @bridge.throw_error(
                    @bridge.invoke(@bridge.global("Error"), [
                      @bridge.value(
                        "Use two increasing source and target points inside the duration.",
                      ),
                    ]),
                  ),
                )
              }
              let span : @bridge.V = @bridge.value(
                @bridge.number(s2) - @bridge.number(s1),
              )
              let target_span : @bridge.V = @bridge.value(
                @bridge.number(t2) - @bridge.number(t1),
              )
              ({
                map = @bridge.value((time : @bridge.V) => {
                  let numerator : @bridge.V = @bridge.add(
                    @bridge.value(@bridge.number(t1) * @bridge.number(span)),
                    @bridge.value(
                      @bridge.number(
                        @bridge.value(@bridge.number(time) - @bridge.number(s1)),
                      ) *
                      @bridge.number(target_span),
                    ),
                  )
                  if @bridge.truth(
                      @bridge.alternative(
                        @bridge.value(
                          @bridge.number(numerator) <
                          @bridge.number(@bridge.value(0)),
                        ),
                        () => {
                          @bridge.value(
                            @bridge.number(numerator) >
                            @bridge.number(
                              @bridge.value(
                                @bridge.number(
                                  @bridge.get(draft, "duration_ms"),
                                ) *
                                @bridge.number(span),
                              ),
                            ),
                          )
                        },
                      ),
                    ) {
                    return @bridge.throw_error(
                      @bridge.invoke(@bridge.global("Error"), [
                        @bridge.value(
                          "A synchronized cue falls outside the duration; no cues were clipped.",
                        ),
                      ]),
                    )
                  }
                  return @bridge.call(@bridge.global("Math"), "floor", [
                    @bridge.value(
                      @bridge.number(
                        @bridge.add(
                          numerator,
                          @bridge.call(@bridge.global("Math"), "floor", [
                            @bridge.value(
                              @bridge.number(span) /
                              @bridge.number(@bridge.value(2)),
                            ),
                          ]),
                        ),
                      ) /
                      @bridge.number(span),
                    ),
                  ])
                })
                map
              })
              |> ignore
            } else {
              return Some(
                @bridge.throw_error(
                  @bridge.invoke(@bridge.global("Error"), [
                    @bridge.value("Choose offset or two anchors."),
                  ]),
                ),
              )
            }
            let cues : @bridge.V = @bridge.call(
              @bridge.get(draft, "cues"),
              "map",
              [
                @bridge.value((cue : @bridge.V) => {
                  let object_80616 = @bridge.object([])
                  @bridge.call(@bridge.global("Object"), "assign", [
                    object_80616, cue,
                  ])
                  |> ignore
                  @bridge.put(
                    object_80616,
                    "start_ms",
                    @bridge.invoke(map, [@bridge.get(cue, "start_ms")]),
                  )
                  |> ignore
                  @bridge.put(
                    object_80616,
                    "end_ms",
                    @bridge.invoke(map, [@bridge.get(cue, "end_ms")]),
                  )
                  |> ignore
                  object_80616
                }),
              ],
            )
            if @bridge.truth(
                @bridge.call(cues, "some", [
                  @bridge.value((cue : @bridge.V) => {
                    @bridge.value(
                      @bridge.number(@bridge.get(cue, "end_ms")) <=
                      @bridge.number(@bridge.get(cue, "start_ms")),
                    )
                  }),
                ]),
              ) {
              return Some(
                @bridge.throw_error(
                  @bridge.invoke(@bridge.global("Error"), [
                    @bridge.value(
                      "A cue would become shorter than one millisecond.",
                    ),
                  ]),
                ),
              )
            }
            let changed : @bridge.V = @bridge.list([])
            @bridge.call(cues, "forEach", [
              @bridge.value((cue : @bridge.V, index : @bridge.V) => {
                if @bridge.truth(
                    @bridge.invoke(cue_changed.val, [
                      cue,
                      @bridge.get(caption_cues.val, @bridge.text(index)),
                    ]),
                  ) {
                  @bridge.call(changed, "push", [index]) |> ignore
                }
                @bridge.missing
              }),
            ])
            |> ignore
            @bridge.call(changed, "forEach", [
              @bridge.value((index : @bridge.V) => {
                let row : @bridge.V = @bridge.call(
                  @bridge.global("document"),
                  "createElement",
                  [@bridge.value("li")],
                )
                let before : @bridge.V = @bridge.get(
                  caption_cues.val,
                  @bridge.text(index),
                )
                let after : @bridge.V = @bridge.get(cues, @bridge.text(index))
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
                                        @bridge.value("Caption "),
                                        @bridge.add(index, @bridge.value(1)),
                                      ),
                                      @bridge.value(": "),
                                    ),
                                    @bridge.invoke(caption_clock.val, [
                                      @bridge.get(before, "start_ms"),
                                    ]),
                                  ),
                                  @bridge.value("–"),
                                ),
                                @bridge.invoke(caption_clock.val, [
                                  @bridge.get(before, "end_ms"),
                                ]),
                              ),
                              @bridge.value(" → "),
                            ),
                            @bridge.invoke(caption_clock.val, [
                              @bridge.get(after, "start_ms"),
                            ]),
                          ),
                          @bridge.value("–"),
                        ),
                        @bridge.invoke(caption_clock.val, [
                          @bridge.get(after, "end_ms"),
                        ]),
                      ),
                      @bridge.value(" "),
                    ),
                    @bridge.get(after, "text"),
                  ),
                )
                |> ignore
                @bridge.call(clock_list.val, "appendChild", [row]) |> ignore
                @bridge.missing
              }),
            ])
            |> ignore
            ({
              clock_change.val = @bridge.object([
                (
                  "source",
                  @bridge.call(@bridge.global("JSON"), "stringify", [
                    caption_cues.val,
                  ]),
                ),
                ("key", @bridge.invoke(clock_key.val, [])),
                ("cues", cues),
                ("changed", changed),
              ])
              clock_change.val
            })
            |> ignore
            @bridge.put(
              clock_apply.val,
              "disabled",
              @bridge.value(!@bridge.truth(@bridge.get(changed, "length"))),
            )
            |> ignore
            @bridge.put(
              clock_status,
              "textContent",
              @bridge.add(
                @bridge.get(changed, "length"),
                @bridge.value(
                  " captions would change. Applied captions and playback are unchanged until Apply. Wording, gaps and overlaps use the same clock mapping; all times round to nearest millisecond, exact halves upward.",
                ),
              ),
            )
            |> ignore
            None
          }) {
          Ok(Some(result)) => return result
          Ok(None) => ()
          Err(failure) => {
            let error : @bridge.V = failure
            @bridge.put(
              clock_status,
              "textContent",
              @bridge.add(
                @bridge.get(error, "message"),
                @bridge.value(" Nothing changed."),
              ),
            )
            |> ignore
          }
        }
        @bridge.missing
      }),
    ],
  )
  |> ignore
  @bridge.call(clock_apply.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      if @bridge.truth(@bridge.value(!@bridge.truth(clock_change.val))) {
        return @bridge.missing
      }
      if @bridge.truth(
          @bridge.alternative(
            @bridge.alternative(
              @bridge.alternative(@bridge.invoke(caption_dirty.val, []), () => {
                caption_preview.val
              }),
              () => {
                @bridge.value(
                  !@bridge.equal(
                    @bridge.get(clock_change.val, "source"),
                    @bridge.call(@bridge.global("JSON"), "stringify", [
                      caption_cues.val,
                    ]),
                  ),
                )
              },
            ),
            () => {
              @bridge.value(
                !@bridge.equal(
                  @bridge.get(clock_change.val, "key"),
                  @bridge.invoke(clock_key.val, []),
                ),
              )
            },
          ),
        ) {
        @bridge.invoke(reset_clock.val, []) |> ignore
        @bridge.put(
          clock_status,
          "textContent",
          @bridge.value(
            "Captions or clock inputs changed. Preview again; nothing applied.",
          ),
        )
        |> ignore
        return @bridge.missing
      }
      let change : @bridge.V = clock_change.val
      @bridge.call(@bridge.get(change, "cues"), "forEach", [
        @bridge.value((cue : @bridge.V, index : @bridge.V) => {
          @bridge.put(
            caption_cues.val,
            @bridge.text(index),
            {
              let object_82222 = @bridge.object([])
              @bridge.call(@bridge.global("Object"), "assign", [
                object_82222, cue,
              ])
              |> ignore
              object_82222
            },
          )
          |> ignore
          @bridge.missing
        }),
      ])
      |> ignore
      if @bridge.truth(
          @bridge.value(
            !@bridge.equal(selected_caption.val, @bridge.null_value),
          ),
        ) {
        let cue : @bridge.V = @bridge.get(
          caption_cues.val,
          @bridge.text(selected_caption.val),
        )
        @bridge.put(
          caption_start.val,
          "value",
          @bridge.invoke(@bridge.global("String"), [
            @bridge.get(cue, "start_ms"),
          ]),
        )
        |> ignore
        @bridge.put(
          caption_end.val,
          "value",
          @bridge.invoke(@bridge.global("String"), [@bridge.get(cue, "end_ms")]),
        )
        |> ignore
      }
      @bridge.call(@bridge.get(change, "changed"), "forEach", [
        @bridge.value((index : @bridge.V) => {
          @bridge.invoke(sync_caption_presentation.val, [index])
        }),
      ])
      |> ignore
      @bridge.invoke(reset_clock.val, []) |> ignore
      @bridge.invoke(reset_resume.val, []) |> ignore
      @bridge.invoke(reset_replacement.val, []) |> ignore
      @bridge.invoke(show_caption_editor.val, []) |> ignore
      @bridge.put(
        clock_status,
        "textContent",
        @bridge.add(
          @bridge.add(
            @bridge.value("Synchronized "),
            @bridge.get(@bridge.get(change, "changed"), "length"),
          ),
          @bridge.value(
            " captions. Continue screening and download corrected captions before closing.",
          ),
        ),
      )
      |> ignore
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.call(
    @bridge.call(@bridge.global("document"), "getElementById", [
      @bridge.value("caption-clock-cancel"),
    ]),
    "addEventListener",
    [
      @bridge.value("click"),
      @bridge.value(() => {
        @bridge.invoke(reset_clock.val, []) |> ignore
        @bridge.put(
          clock_status,
          "textContent",
          @bridge.value("Clock preview dismissed. Applied captions are kept."),
        )
        |> ignore
        @bridge.missing
      }),
    ],
  )
  |> ignore
  @bridge.call(caption_json.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      @bridge.invoke(download_captions.val, [@bridge.value("json")])
    }),
  ])
  |> ignore
  @bridge.call(caption_vtt.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      @bridge.invoke(download_captions.val, [@bridge.value("vtt")])
    }),
  ])
  |> ignore
  @bridge.invoke(show_caption_editor.val, []) |> ignore
}
