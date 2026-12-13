///|
priv struct MarkerRow {
  marker : @bridge.V
  node : @bridge.V
  edit : @bridge.V
  remove : @bridge.V
  start : Double
  end : Double
  mut current : Bool
}

///|
/// Author and validate session chapters without altering supplied chapters.
fn install_chapters(
  data : Ref[@bridge.V],
  video : Ref[@bridge.V],
  pending_seek : Ref[@bridge.V],
  media_end : Ref[@bridge.V],
  clock : Ref[@bridge.V],
  seek : Ref[@bridge.V],
  authored_list : @bridge.V,
) -> Unit {
  let chapter_status : Ref[@bridge.V] = Ref(@bridge.missing)
  let chapter_panel : Ref[@bridge.V] = Ref(@bridge.missing)
  let chapter_title : Ref[@bridge.V] = Ref(@bridge.missing)
  let chapter_start : Ref[@bridge.V] = Ref(@bridge.missing)
  let chapter_capture : Ref[@bridge.V] = Ref(@bridge.missing)
  let chapter_recapture : Ref[@bridge.V] = Ref(@bridge.missing)
  let chapter_preview_button : Ref[@bridge.V] = Ref(@bridge.missing)
  let chapter_apply : Ref[@bridge.V] = Ref(@bridge.missing)
  let chapter_cancel : Ref[@bridge.V] = Ref(@bridge.missing)
  let chapter_download : Ref[@bridge.V] = Ref(@bridge.missing)
  let chapter_preview_status : Ref[@bridge.V] = Ref(@bridge.missing)
  let authored : Ref[@bridge.V] = Ref(@bridge.missing)
  let selected_marker : Ref[@bridge.V] = Ref(@bridge.missing)
  let chapter_editing : Ref[@bridge.V] = Ref(@bridge.missing)
  let chapter_preview : Ref[@bridge.V] = Ref(@bridge.missing)
  let chapter_media_error : Ref[@bridge.V] = Ref(@bridge.missing)
  let mut authored_rows : Array[MarkerRow] = []
  let supported_duration : Ref[@bridge.V] = Ref(@bridge.missing)
  let chapter_clock : Ref[@bridge.V] = Ref(@bridge.missing)
  let chapter_key : Ref[@bridge.V] = Ref(@bridge.missing)
  let chapter_preview_matches : Ref[@bridge.V] = Ref(@bridge.missing)
  let chapter_title_error : Ref[@bridge.V] = Ref(@bridge.missing)
  let validate_chapters : Ref[@bridge.V] = Ref(@bridge.missing)
  let chapter_candidate : Ref[@bridge.V] = Ref(@bridge.missing)
  let update_authored_current : Ref[@bridge.V] = Ref(@bridge.missing)
  let chapter_position_available : Ref[@bridge.V] = Ref(@bridge.missing)
  let preview_chapter_start : Ref[@bridge.V] = Ref(@bridge.missing)
  let render_authored : Ref[@bridge.V] = Ref(@bridge.missing)
  let show_chapter_author : Ref[@bridge.V] = Ref(@bridge.missing)
  let capture_chapter_position : Ref[@bridge.V] = Ref(@bridge.missing)
  chapter_clock.val = @bridge.value((ms : @bridge.V) => {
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
  chapter_key.val = @bridge.value(() => {
    return @bridge.call(@bridge.global("JSON"), "stringify", [
      @bridge.list([
        @bridge.get(chapter_start.val, "value"),
        @bridge.get(chapter_title.val, "value"),
      ]),
    ])
  })
  chapter_preview_matches.val = @bridge.value(() => {
    return @bridge.and_then(
      @bridge.value(!@bridge.equal(chapter_preview.val, @bridge.null_value)),
      () => {
        @bridge.value(
          @bridge.equal(
            @bridge.get(chapter_preview.val, "key"),
            @bridge.invoke(chapter_key.val, []),
          ),
        )
      },
    )
  })
  chapter_title_error.val = @bridge.value((title : @bridge.V) => {
    if @bridge.truth(
        @bridge.alternative(
          @bridge.alternative(
            @bridge.value(!@bridge.truth(@bridge.call(title, "trim", []))),
            () => {
              @bridge.value(
                @bridge.number(@bridge.get(title, "length")) >
                @bridge.number(@bridge.value(200)),
              )
            },
          ),
          () => {
            @bridge.call(
              @bridge.construct(@bridge.global("RegExp"), [
                @bridge.value("[\\x00-\\x1f\\x7f\\u2028\\u2029]"),
                @bridge.value(""),
              ]),
              "test",
              [title],
            )
          },
        ),
      ) {
      return @bridge.value(
        "Use a nonblank single-line chapter label of at most 200 UTF-16 units.",
      )
    }
    if @bridge.truth(
        @bridge.call(
          @bridge.call(@bridge.global("Array"), "from", [title]),
          "some",
          [
            @bridge.value((character : @bridge.V) => {
              @bridge.and_then(
                @bridge.value(
                  @bridge.equal(
                    @bridge.get(character, "length"),
                    @bridge.value(1),
                  ),
                ),
                () => {
                  @bridge.call(
                    @bridge.construct(@bridge.global("RegExp"), [
                      @bridge.value("[\\ud800-\\udfff]"),
                      @bridge.value(""),
                    ]),
                    "test",
                    [character],
                  )
                },
              )
            }),
          ],
        ),
      ) {
      return @bridge.value("Use valid Unicode in the chapter label.")
    }
    if @bridge.truth(@bridge.call(title, "endsWith", [@bridge.value("\\")])) {
      return @bridge.value(
        "A chapter label cannot end in a backslash in this FFmetadata profile.",
      )
    }
    return @bridge.value("")
  })
  validate_chapters.val = @bridge.value((markers : @bridge.V) => {
    if @bridge.truth(
        @bridge.alternative(
          @bridge.alternative(
            @bridge.value(!@bridge.truth(supported_duration.val)),
            () => {
              @bridge.value(
                @bridge.number(@bridge.get(markers, "length")) <
                @bridge.number(@bridge.value(1)),
              )
            },
          ),
          () => {
            @bridge.value(
              @bridge.number(@bridge.get(markers, "length")) >
              @bridge.number(@bridge.value(1000)),
            )
          },
        ),
      ) {
      return @bridge.throw_error(
        @bridge.invoke(@bridge.global("Error"), [
          @bridge.value(
            "Use 1–1000 chapter markers within a supported screening of at most two hours.",
          ),
        ]),
      )
    }
    let mut previous : @bridge.V = @bridge.value(
      -@bridge.number(@bridge.value(1)),
    )
    @bridge.call(markers, "forEach", [
      @bridge.value((marker : @bridge.V) => {
        if @bridge.truth(
            @bridge.alternative(
              @bridge.alternative(
                @bridge.value(
                  !@bridge.truth(
                    @bridge.call(@bridge.global("Number"), "isSafeInteger", [
                      @bridge.get(marker, "start_ms"),
                    ]),
                  ),
                ),
                () => {
                  @bridge.value(
                    @bridge.number(@bridge.get(marker, "start_ms")) <=
                    @bridge.number(previous),
                  )
                },
              ),
              () => {
                @bridge.value(
                  @bridge.number(@bridge.get(marker, "start_ms")) >=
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
                    "Chapter starts must be distinct whole milliseconds from 0 through ",
                  ),
                  @bridge.value(
                    @bridge.number(@bridge.get(data.val, "duration_ms")) -
                    @bridge.number(@bridge.value(1)),
                  ),
                ),
                @bridge.value("."),
              ),
            ]),
          )
        }
        let error : @bridge.V = @bridge.invoke(chapter_title_error.val, [
          @bridge.get(marker, "title"),
        ])
        if @bridge.truth(error) {
          return @bridge.throw_error(
            @bridge.invoke(@bridge.global("Error"), [error]),
          )
        }
        ({
          previous = @bridge.get(marker, "start_ms")
          previous
        })
        |> ignore
        @bridge.missing
      }),
    ])
    |> ignore
    return markers
  })
  chapter_candidate.val = @bridge.value(() => {
    if @bridge.truth(
        @bridge.alternative(
          @bridge.value(!@bridge.truth(chapter_editing.val)),
          () => {
            @bridge.value(
              !@bridge.truth(
                @bridge.call(
                  @bridge.construct(@bridge.global("RegExp"), [
                    @bridge.value("^[0-9]+$"),
                    @bridge.value(""),
                  ]),
                  "test",
                  [@bridge.get(chapter_start.val, "value")],
                ),
              ),
            )
          },
        ),
      ) {
      return @bridge.throw_error(
        @bridge.invoke(@bridge.global("Error"), [
          @bridge.value(
            "Enter the chapter start as whole nonnegative milliseconds.",
          ),
        ]),
      )
    }
    let marker : @bridge.V = @bridge.object([
      (
        "start_ms",
        @bridge.invoke(@bridge.global("Number"), [
          @bridge.get(chapter_start.val, "value"),
        ]),
      ),
      ("title", @bridge.get(chapter_title.val, "value")),
    ])
    let markers : @bridge.V = @bridge.call(
      @bridge.call(
        @bridge.call(authored.val, "filter", [
          @bridge.value((item : @bridge.V) => {
            @bridge.value(!@bridge.equal(item, selected_marker.val))
          }),
        ]),
        "concat",
        [@bridge.list([marker])],
      ),
      "sort",
      [
        @bridge.value((a : @bridge.V, b : @bridge.V) => {
          @bridge.value(
            @bridge.number(@bridge.get(a, "start_ms")) -
            @bridge.number(@bridge.get(b, "start_ms")),
          )
        }),
      ],
    )
    return @bridge.invoke(validate_chapters.val, [markers])
  })
  update_authored_current.val = @bridge.value(() => {
    let seconds : Double = video.val.get_with_string("currentTime")
    for row in authored_rows {
      let active = row.start <= seconds && seconds < row.end
      if active != row.current {
        row.current = active
        @bridge.call(@bridge.get(row.node, "classList"), "toggle", [
          @bridge.value("current"),
          @bridge.value(active),
        ])
        |> ignore
        if active {
          @bridge.call(row.node, "setAttribute", [
            @bridge.value("aria-current"),
            @bridge.value("true"),
          ])
          |> ignore
        } else {
          @bridge.call(row.node, "removeAttribute", [
            @bridge.value("aria-current"),
          ])
          |> ignore
        }
      }
    }
    @bridge.missing
  })
  chapter_position_available.val = @bridge.value(() => {
    return @bridge.and_then(
      @bridge.and_then(
        @bridge.and_then(
          @bridge.and_then(
            @bridge.and_then(
              @bridge.and_then(
                @bridge.and_then(supported_duration.val, () => {
                  @bridge.value(!@bridge.truth(chapter_media_error.val))
                }),
                () => {
                  @bridge.value(!@bridge.truth(@bridge.get(video.val, "error")))
                },
              ),
              () => {
                @bridge.value(
                  @bridge.number(@bridge.get(video.val, "readyState")) >
                  @bridge.number(@bridge.value(0)),
                )
              },
            ),
            () => {
              @bridge.value(!@bridge.truth(@bridge.get(video.val, "seeking")))
            },
          ),
          () => {
            @bridge.value(@bridge.equal(pending_seek.val, @bridge.null_value))
          },
        ),
        () => {
          @bridge.call(@bridge.global("Number"), "isFinite", [
            @bridge.get(video.val, "duration"),
          ])
        },
      ),
      () => {
        @bridge.value(
          @bridge.number(@bridge.get(video.val, "duration")) >
          @bridge.number(@bridge.value(0)),
        )
      },
    )
  })
  preview_chapter_start.val = @bridge.value((start : @bridge.V) => {
    if @bridge.truth(
        @bridge.alternative(
          @bridge.value(
            !@bridge.truth(@bridge.invoke(chapter_position_available.val, [])),
          ),
          () => {
            @bridge.value(
              @bridge.number(start) >=
              @bridge.number(@bridge.invoke(media_end.val, [])),
            )
          },
        ),
      ) {
      @bridge.invoke(show_chapter_author.val, [
        @bridge.value(
          "Load a playable video and finish seeking before previewing this marker. Authored chapters and editor values are kept.",
        ),
      ])
      |> ignore
      return @bridge.missing
    }
    @bridge.invoke(seek.val, [start]) |> ignore
    @bridge.invoke(update_authored_current.val, []) |> ignore
    if @bridge.truth(
        @bridge.value(
          @bridge.number(
            @bridge.call(@bridge.global("Math"), "abs", [
              @bridge.value(
                @bridge.number(
                  @bridge.value(
                    @bridge.number(@bridge.get(video.val, "currentTime")) *
                    @bridge.number(@bridge.value(1000)),
                  ),
                ) -
                @bridge.number(start),
              ),
            ]),
          ) >
          @bridge.number(@bridge.value(0.51)),
        ),
      ) {
      @bridge.invoke(show_chapter_author.val, [
        @bridge.value(
          "Could not reach the marker. Authored chapters and editor values are kept.",
        ),
      ])
      |> ignore
      return @bridge.missing
    }
    @bridge.invoke(show_chapter_author.val, [
      @bridge.add(
        @bridge.add(
          @bridge.value("Preview position "),
          @bridge.invoke(chapter_clock.val, [start]),
        ),
        @bridge.value(". Seeking never starts playback."),
      ),
    ])
    |> ignore
    @bridge.missing
  })
  render_authored.val = @bridge.value(() => {
    // Keep rows whose marker, index and end time still match. A keystroke
    // in the chapter editor should not reconstruct thousands of buttons.
    let markers : @bridge.V = if @bridge.truth(
        @bridge.invoke(chapter_preview_matches.val, []),
      ) {
      @bridge.get(chapter_preview.val, "markers")
    } else {
      authored.val
    }
    let previous = authored_rows
    let count : Int32 = markers.get_with_string("length")
    let mut changed = count != previous.length()
    let next : Array[MarkerRow] = []
    for i in 0..<count {
      let marker : @bridge.V = markers.get_with_index(i)
      let index = @bridge.value(i)
      let end_ms = if i + 1 < count {
        @bridge.get(markers.get_with_index(i + 1), "start_ms")
      } else {
        @bridge.get(data.val, "duration_ms")
      }
      let end = @bridge.number(end_ms) / 1000.0
      if previous.get(i) is Some(old) &&
        old.end == end &&
        @bridge.equal(old.marker, marker) {
        old.edit.set_with_string("disabled", chapter_editing.val)
        old.remove.set_with_string("disabled", chapter_editing.val)
        next.push(old)
        continue
      }
      changed = true
      let row : @bridge.V = @bridge.call(
        @bridge.global("document"),
        "createElement",
        [@bridge.value("li")],
      )
      let preview : @bridge.V = @bridge.call(
        @bridge.global("document"),
        "createElement",
        [@bridge.value("button")],
      )
      @bridge.put(preview, "type", @bridge.value("button")) |> ignore
      @bridge.put(
        preview,
        "textContent",
        @bridge.add(
          @bridge.add(
            @bridge.add(
              @bridge.add(
                @bridge.add(
                  @bridge.value("Preview "),
                  @bridge.invoke(chapter_clock.val, [
                    @bridge.get(marker, "start_ms"),
                  ]),
                ),
                @bridge.value("–"),
              ),
              @bridge.invoke(chapter_clock.val, [end_ms]),
            ),
            @bridge.value(" · "),
          ),
          @bridge.get(marker, "title"),
        ),
      )
      |> ignore
      @bridge.call(preview, "addEventListener", [
        @bridge.value("click"),
        @bridge.value(() => {
          @bridge.invoke(preview_chapter_start.val, [
            @bridge.get(marker, "start_ms"),
          ])
        }),
      ])
      |> ignore
      @bridge.call(row, "appendChild", [preview]) |> ignore
      let controls : @bridge.V = @bridge.call(
        @bridge.global("document"),
        "createElement",
        [@bridge.value("div")],
      )
      @bridge.call(controls, "setAttribute", [
        @bridge.value("class"),
        @bridge.value("controls"),
      ])
      |> ignore
      let edit : @bridge.V = @bridge.call(
        @bridge.global("document"),
        "createElement",
        [@bridge.value("button")],
      )
      @bridge.put(edit, "type", @bridge.value("button")) |> ignore
      @bridge.put(
        edit,
        "textContent",
        @bridge.add(
          @bridge.value("Edit marker "),
          @bridge.add(index, @bridge.value(1)),
        ),
      )
      |> ignore
      @bridge.put(edit, "disabled", chapter_editing.val) |> ignore
      @bridge.call(edit, "addEventListener", [
        @bridge.value("click"),
        @bridge.value(() => {
          if @bridge.truth(
              @bridge.alternative(chapter_editing.val, () => {
                @bridge.value(
                  !@bridge.truth(
                    @bridge.call(authored.val, "includes", [marker]),
                  ),
                )
              }),
            ) {
            @bridge.invoke(show_chapter_author.val, [
              @bridge.value(
                "Apply or cancel the current marker before editing another.",
              ),
            ])
            |> ignore
            return @bridge.missing
          }
          ({
            chapter_editing.val = @bridge.value(true)
            chapter_editing.val
          })
          |> ignore
          ({
            selected_marker.val = marker
            selected_marker.val
          })
          |> ignore
          @bridge.put(
            chapter_start.val,
            "value",
            @bridge.invoke(@bridge.global("String"), [
              @bridge.get(marker, "start_ms"),
            ]),
          )
          |> ignore
          @bridge.put(chapter_title.val, "value", @bridge.get(marker, "title"))
          |> ignore
          @bridge.invoke(render_authored.val, []) |> ignore
          @bridge.invoke(show_chapter_author.val, [
            @bridge.value(
              "Edit the label or start, then preview and apply. Cancel keeps the saved marker.",
            ),
          ])
          |> ignore
          @bridge.call(chapter_title.val, "focus", []) |> ignore
          @bridge.missing
        }),
      ])
      |> ignore
      let remove : @bridge.V = @bridge.call(
        @bridge.global("document"),
        "createElement",
        [@bridge.value("button")],
      )
      @bridge.put(remove, "type", @bridge.value("button")) |> ignore
      @bridge.put(
        remove,
        "textContent",
        @bridge.add(
          @bridge.value("Remove marker "),
          @bridge.add(index, @bridge.value(1)),
        ),
      )
      |> ignore
      @bridge.put(remove, "disabled", chapter_editing.val) |> ignore
      @bridge.call(remove, "addEventListener", [
        @bridge.value("click"),
        @bridge.value(() => {
          if @bridge.truth(chapter_editing.val) {
            @bridge.invoke(show_chapter_author.val, [
              @bridge.value(
                "Apply or cancel the current marker before removing a marker.",
              ),
            ])
            |> ignore
            return @bridge.missing
          }
          ({
            authored.val = @bridge.call(authored.val, "filter", [
              @bridge.value((item : @bridge.V) => {
                @bridge.value(!@bridge.equal(item, marker))
              }),
            ])
            authored.val
          })
          |> ignore
          @bridge.invoke(render_authored.val, []) |> ignore
          @bridge.invoke(show_chapter_author.val, [
            @bridge.value(
              "Marker removed from this session. Remaining intervals now end at the next marker or screening duration. Download to keep your work.",
            ),
          ])
          |> ignore
          @bridge.missing
        }),
      ])
      |> ignore
      @bridge.call(controls, "appendChild", [edit]) |> ignore
      @bridge.call(controls, "appendChild", [remove]) |> ignore
      @bridge.call(row, "appendChild", [controls]) |> ignore
      next.push({
        marker,
        node: row,
        edit,
        remove,
        start: @bridge.number(@bridge.get(marker, "start_ms")) / 1000.0,
        end,
        current: false,
      })
    }
    authored_rows = next
    if changed {
      @bridge.call(
        authored_list,
        "replaceChildren",
        FixedArray::makei(next.length(), i => next[i].node),
      )
      |> ignore
    }
    @bridge.invoke(update_authored_current.val, []) |> ignore
    @bridge.missing
  })
  show_chapter_author.val = @bridge.value((arg_0 : @bridge.V) => {
    let message : @bridge.V = @bridge.defaulted(arg_0, () => @bridge.value(""))
    @bridge.put(
      chapter_capture.val,
      "disabled",
      @bridge.alternative(
        @bridge.alternative(
          @bridge.value(!@bridge.truth(supported_duration.val)),
          () => chapter_editing.val,
        ),
        () => {
          @bridge.value(
            @bridge.number(@bridge.get(authored.val, "length")) >=
            @bridge.number(@bridge.value(1000)),
          )
        },
      ),
    )
    |> ignore
    @bridge.put(
      chapter_panel.val,
      "hidden",
      @bridge.value(!@bridge.truth(chapter_editing.val)),
    )
    |> ignore
    @bridge.call(
      @bridge.list([
        chapter_start.val,
        chapter_title.val,
        chapter_recapture.val,
        chapter_preview_button.val,
        chapter_cancel.val,
      ]),
      "forEach",
      [
        @bridge.value((control : @bridge.V) => {
          @bridge.put(
            control,
            "disabled",
            @bridge.value(!@bridge.truth(chapter_editing.val)),
          )
          |> ignore
          @bridge.missing
        }),
      ],
    )
    |> ignore
    @bridge.put(
      chapter_apply.val,
      "disabled",
      @bridge.alternative(@bridge.value(!@bridge.truth(chapter_editing.val)), () => {
        @bridge.value(
          !@bridge.truth(@bridge.invoke(chapter_preview_matches.val, [])),
        )
      }),
    )
    |> ignore
    @bridge.put(
      chapter_download.val,
      "disabled",
      @bridge.alternative(
        @bridge.alternative(
          @bridge.value(!@bridge.truth(supported_duration.val)),
          () => {
            @bridge.value(!@bridge.truth(@bridge.get(authored.val, "length")))
          },
        ),
        () => chapter_editing.val,
      ),
    )
    |> ignore
    @bridge.put(
      chapter_preview_status.val,
      "hidden",
      @bridge.value(
        !@bridge.truth(@bridge.invoke(chapter_preview_matches.val, [])),
      ),
    )
    |> ignore
    @bridge.put(
      chapter_preview_status.val,
      "textContent",
      if @bridge.truth(@bridge.invoke(chapter_preview_matches.val, [])) {
        @bridge.add(
          @bridge.add(
            @bridge.add(
              @bridge.add(
                @bridge.value("Unsaved preview: "),
                @bridge.get(
                  @bridge.get(chapter_preview.val, "markers"),
                  "length",
                ),
              ),
              @bridge.value(" marker(s), contiguous intervals, final end "),
            ),
            @bridge.get(data.val, "duration_ms"),
          ),
          @bridge.value(
            " ms. Apply marker to keep this version, or Cancel edit.",
          ),
        )
      } else {
        @bridge.value("")
      },
    )
    |> ignore
    @bridge.put(
      chapter_status.val,
      "textContent",
      @bridge.add(
        @bridge.add(
          if @bridge.truth(message) {
            @bridge.add(message, @bridge.value(" "))
          } else {
            @bridge.value("")
          },
          @bridge.get(authored.val, "length"),
        ),
        @bridge.value(
          " session marker(s). Supplied chapters and notebook context remain unchanged. Download FFmetadata before closing; this page does not save automatically.",
        ),
      ),
    )
    |> ignore
    @bridge.missing
  })
  capture_chapter_position.val = @bridge.value((recapture : @bridge.V) => {
    if @bridge.truth(
        @bridge.alternative(
          @bridge.and_then(@bridge.value(!@bridge.truth(recapture)), () => {
            chapter_editing.val
          }),
          () => {
            @bridge.and_then(recapture, () => {
              @bridge.value(!@bridge.truth(chapter_editing.val))
            })
          },
        ),
      ) {
      @bridge.invoke(show_chapter_author.val, [
        @bridge.value(
          "Apply or cancel the current marker before capturing another.",
        ),
      ])
      |> ignore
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
              @bridge.alternative(
                @bridge.alternative(
                  @bridge.alternative(
                    @bridge.value(
                      !@bridge.truth(
                        @bridge.invoke(chapter_position_available.val, []),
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
                    @bridge.number(
                      @bridge.value(
                        @bridge.number(@bridge.get(video.val, "currentTime")) *
                        @bridge.number(@bridge.value(1000)),
                      ),
                    ) >=
                    @bridge.number(@bridge.invoke(media_end.val, [])),
                  )
                },
              ),
              () => {
                @bridge.value(
                  !@bridge.truth(
                    @bridge.call(@bridge.global("Number"), "isSafeInteger", [
                      position,
                    ]),
                  ),
                )
              },
            ),
            () => {
              @bridge.value(
                @bridge.number(position) < @bridge.number(@bridge.value(0)),
              )
            },
          ),
          () => {
            @bridge.value(
              @bridge.number(position) >=
              @bridge.number(
                @bridge.call(@bridge.global("Math"), "min", [
                  @bridge.get(data.val, "duration_ms"),
                  @bridge.invoke(media_end.val, []),
                ]),
              ),
            )
          },
        ),
      ) {
      @bridge.invoke(show_chapter_author.val, [
        @bridge.value(
          "Load the video and choose a stable position before its end to capture a chapter start. Editor values are kept.",
        ),
      ])
      |> ignore
      return @bridge.missing
    }
    if @bridge.truth(
        @bridge.call(authored.val, "some", [
          @bridge.value((marker : @bridge.V) => {
            @bridge.and_then(
              @bridge.value(!@bridge.equal(marker, selected_marker.val)),
              () => {
                @bridge.value(
                  @bridge.equal(@bridge.get(marker, "start_ms"), position),
                )
              },
            )
          }),
        ]),
      ) {
      @bridge.invoke(show_chapter_author.val, [
        @bridge.add(
          @bridge.add(@bridge.value("A marker already starts at "), position),
          @bridge.value(" ms. Edit that marker or choose another position."),
        ),
      ])
      |> ignore
      return @bridge.missing
    }
    if @bridge.truth(
        @bridge.and_then(@bridge.value(!@bridge.truth(recapture)), () => {
          @bridge.value(
            @bridge.number(@bridge.get(authored.val, "length")) >=
            @bridge.number(@bridge.value(1000)),
          )
        }),
      ) {
      @bridge.invoke(show_chapter_author.val, [
        @bridge.value(
          "The session already has 1000 markers. Remove one before adding another.",
        ),
      ])
      |> ignore
      return @bridge.missing
    }
    ({
      chapter_preview.val = @bridge.null_value
      chapter_preview.val
    })
    |> ignore
    ({
      chapter_editing.val = @bridge.value(true)
      chapter_editing.val
    })
    |> ignore
    @bridge.put(
      chapter_start.val,
      "value",
      @bridge.invoke(@bridge.global("String"), [position]),
    )
    |> ignore
    if @bridge.truth(@bridge.value(!@bridge.truth(recapture))) {
      ({
        selected_marker.val = @bridge.null_value
        selected_marker.val
      })
      |> ignore
      @bridge.put(chapter_title.val, "value", @bridge.value("")) |> ignore
    }
    @bridge.invoke(render_authored.val, []) |> ignore
    @bridge.invoke(show_chapter_author.val, [
      @bridge.add(
        @bridge.add(@bridge.value("Captured "), position),
        @bridge.value(
          " ms. Label the marker, preview the resulting intervals, then apply.",
        ),
      ),
    ])
    |> ignore
    @bridge.call(chapter_title.val, "focus", []) |> ignore
    @bridge.missing
  })
  chapter_status.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("chapter-author-status")],
  )
  chapter_panel.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("chapter-author-editor")],
  )
  chapter_title.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("chapter-author-label")],
  )
  chapter_start.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("chapter-author-start")],
  )
  chapter_capture.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("chapter-author-capture")],
  )
  chapter_recapture.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("chapter-author-recapture")],
  )
  chapter_preview_button.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("chapter-author-preview")],
  )
  chapter_apply.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("chapter-author-apply")],
  )
  chapter_cancel.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("chapter-author-cancel")],
  )
  chapter_download.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("chapter-author-download")],
  )
  chapter_preview_status.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("chapter-author-preview-status")],
  )
  authored.val = @bridge.list([])
  selected_marker.val = @bridge.null_value
  chapter_editing.val = @bridge.value(false)
  chapter_preview.val = @bridge.null_value
  let mut chapter_url : @bridge.V = @bridge.null_value
  chapter_media_error.val = @bridge.value(false)
  supported_duration.val = @bridge.and_then(
    @bridge.and_then(
      @bridge.call(@bridge.global("Number"), "isSafeInteger", [
        @bridge.get(data.val, "duration_ms"),
      ]),
      () => {
        @bridge.value(
          @bridge.number(@bridge.get(data.val, "duration_ms")) >
          @bridge.number(@bridge.value(0)),
        )
      },
    ),
    () => {
      @bridge.value(
        @bridge.number(@bridge.get(data.val, "duration_ms")) <=
        @bridge.number(@bridge.value(7200000)),
      )
    },
  )
  @bridge.call(chapter_capture.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      @bridge.invoke(capture_chapter_position.val, [@bridge.value(false)])
    }),
  ])
  |> ignore
  @bridge.call(chapter_recapture.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      @bridge.invoke(capture_chapter_position.val, [@bridge.value(true)])
    }),
  ])
  |> ignore
  @bridge.call(
    @bridge.list([chapter_start.val, chapter_title.val]),
    "forEach",
    [
      @bridge.value((control : @bridge.V) => {
        @bridge.call(control, "addEventListener", [
          @bridge.value("input"),
          @bridge.value(() => {
            ({
              chapter_preview.val = @bridge.null_value
              chapter_preview.val
            })
            |> ignore
            @bridge.invoke(render_authored.val, []) |> ignore
            @bridge.invoke(show_chapter_author.val, [
              @bridge.value("Editor changed. Preview again before applying."),
            ])
            |> ignore
            @bridge.missing
          }),
        ])
      }),
    ],
  )
  |> ignore
  @bridge.call(chapter_preview_button.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      if @bridge.truth(@bridge.value(!@bridge.truth(chapter_editing.val))) {
        return @bridge.missing
      }
      ({
        chapter_preview.val = @bridge.null_value
        chapter_preview.val
      })
      |> ignore
      match
        @bridge.attempt(() => {
          ({
            chapter_preview.val = @bridge.object([
              ("markers", @bridge.invoke(chapter_candidate.val, [])),
              ("key", @bridge.invoke(chapter_key.val, [])),
            ])
            chapter_preview.val
          })
          |> ignore
          @bridge.invoke(render_authored.val, []) |> ignore
          @bridge.invoke(show_chapter_author.val, [
            @bridge.value(
              "Previewing unsaved chapter intervals below. Use a Preview row to seek.",
            ),
          ])
          |> ignore
          None
        }) {
        Ok(Some(result)) => return result
        Ok(None) => ()
        Err(failure) => {
          let error : @bridge.V = failure
          @bridge.invoke(render_authored.val, []) |> ignore
          @bridge.invoke(show_chapter_author.val, [
            @bridge.get(error, "message"),
          ])
          |> ignore
        }
      }
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.call(chapter_apply.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      if @bridge.truth(@bridge.value(!@bridge.truth(chapter_editing.val))) {
        return @bridge.missing
      }
      if @bridge.truth(
          @bridge.value(
            !@bridge.truth(@bridge.invoke(chapter_preview_matches.val, [])),
          ),
        ) {
        ({
          chapter_preview.val = @bridge.null_value
          chapter_preview.val
        })
        |> ignore
        @bridge.invoke(render_authored.val, []) |> ignore
        @bridge.invoke(show_chapter_author.val, [
          @bridge.value("Preview the current marker before applying it."),
        ])
        |> ignore
        return @bridge.missing
      }
      match
        @bridge.attempt(() => {
          ({
            authored.val = @bridge.invoke(chapter_candidate.val, [])
            authored.val
          })
          |> ignore
          None
        }) {
        Ok(Some(result)) => return result
        Ok(None) => ()
        Err(failure) => {
          let error : @bridge.V = failure
          ({
            chapter_preview.val = @bridge.null_value
            chapter_preview.val
          })
          |> ignore
          @bridge.invoke(render_authored.val, []) |> ignore
          @bridge.invoke(show_chapter_author.val, [
            @bridge.get(error, "message"),
          ])
          |> ignore
          return @bridge.missing
        }
      }
      ({
        chapter_editing.val = @bridge.value(false)
        chapter_editing.val
      })
      |> ignore
      ({
        selected_marker.val = @bridge.null_value
        selected_marker.val
      })
      |> ignore
      ({
        chapter_preview.val = @bridge.null_value
        chapter_preview.val
      })
      |> ignore
      @bridge.put(
        chapter_start.val,
        "value",
        @bridge.put(chapter_title.val, "value", @bridge.value("")),
      )
      |> ignore
      @bridge.invoke(render_authored.val, []) |> ignore
      @bridge.invoke(show_chapter_author.val, [
        @bridge.value(
          "Marker applied for this session. Download to keep the authored chapters.",
        ),
      ])
      |> ignore
      @bridge.call(chapter_capture.val, "focus", []) |> ignore
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.call(chapter_cancel.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      ({
        chapter_editing.val = @bridge.value(false)
        chapter_editing.val
      })
      |> ignore
      ({
        selected_marker.val = @bridge.null_value
        selected_marker.val
      })
      |> ignore
      ({
        chapter_preview.val = @bridge.null_value
        chapter_preview.val
      })
      |> ignore
      @bridge.put(
        chapter_start.val,
        "value",
        @bridge.put(chapter_title.val, "value", @bridge.value("")),
      )
      |> ignore
      @bridge.invoke(render_authored.val, []) |> ignore
      @bridge.invoke(show_chapter_author.val, [
        @bridge.value("Editor closed. Applied markers are unchanged."),
      ])
      |> ignore
      @bridge.call(chapter_capture.val, "focus", []) |> ignore
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.call(chapter_download.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      if @bridge.truth(chapter_editing.val) {
        @bridge.invoke(show_chapter_author.val, [
          @bridge.value(
            "Download blocked; apply or cancel the current marker first.",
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
            @bridge.invoke(validate_chapters.val, [authored.val]) |> ignore
            let escape_title : @bridge.V = @bridge.value((title : @bridge.V) => {
              @bridge.call(title, "replace", [
                @bridge.construct(@bridge.global("RegExp"), [
                  @bridge.value("[\\\\=;#]"),
                  @bridge.value("g"),
                ]),
                @bridge.value((character : @bridge.V) => {
                  @bridge.add(@bridge.value("\\"), character)
                }),
              ])
            })
            let text : @bridge.V = @bridge.add(
              @bridge.value(";FFMETADATA1\n"),
              @bridge.call(
                @bridge.call(authored.val, "map", [
                  @bridge.value((marker : @bridge.V, index : @bridge.V) => {
                    @bridge.add(
                      @bridge.add(
                        @bridge.add(
                          @bridge.add(
                            @bridge.add(
                              @bridge.add(
                                @bridge.value(
                                  "[CHAPTER]\nTIMEBASE=1/1000\nSTART=",
                                ),
                                @bridge.get(marker, "start_ms"),
                              ),
                              @bridge.value("\nEND="),
                            ),
                            if @bridge.truth(
                                @bridge.value(
                                  @bridge.number(
                                    @bridge.add(index, @bridge.value(1)),
                                  ) <
                                  @bridge.number(
                                    @bridge.get(authored.val, "length"),
                                  ),
                                ),
                              ) {
                              @bridge.get(
                                @bridge.get(
                                  authored.val,
                                  @bridge.text(
                                    @bridge.add(index, @bridge.value(1)),
                                  ),
                                ),
                                "start_ms",
                              )
                            } else {
                              @bridge.get(data.val, "duration_ms")
                            },
                          ),
                          @bridge.value("\ntitle="),
                        ),
                        @bridge.invoke(escape_title, [
                          @bridge.get(marker, "title"),
                        ]),
                      ),
                      @bridge.value("\n"),
                    )
                  }),
                ]),
                "join",
                [@bridge.value("")],
              ),
            )
            let blob : @bridge.V = @bridge.construct(@bridge.global("Blob"), [
              @bridge.list([text]),
              @bridge.object([
                ("type", @bridge.value("text/plain;charset=utf-8")),
              ]),
            ])
            if @bridge.truth(
                @bridge.value(
                  @bridge.number(@bridge.get(blob, "size")) >
                  @bridge.number(@bridge.value(2097152)),
                ),
              ) {
              return Some(
                @bridge.throw_error(
                  @bridge.invoke(@bridge.global("Error"), [
                    @bridge.value("Chapter sidecar exceeds 2 MiB."),
                  ]),
                ),
              )
            }
            if @bridge.truth(chapter_url) {
              @bridge.call(@bridge.global("URL"), "revokeObjectURL", [
                chapter_url,
              ])
              |> ignore
            }
            ({
              chapter_url = @bridge.call(
                @bridge.global("URL"),
                "createObjectURL",
                [blob],
              )
              chapter_url
            })
            |> ignore
            ({
              link = @bridge.call(@bridge.global("document"), "createElement", [
                @bridge.value("a"),
              ])
              link
            })
            |> ignore
            @bridge.put(link, "href", chapter_url) |> ignore
            @bridge.put(
              link,
              "download",
              @bridge.value("screening-authored-chapters.ffmetadata"),
            )
            |> ignore
            @bridge.call(
              @bridge.get(@bridge.global("document"), "body"),
              "appendChild",
              [link],
            )
            |> ignore
            @bridge.call(link, "click", []) |> ignore
            @bridge.invoke(show_chapter_author.val, [
              @bridge.value(
                "FFmetadata download requested. Check that your browser saved it. Import into a separately selected matching-cut draft only when every millisecond boundary lands exactly on its native tick clock.",
              ),
            ])
            |> ignore
            None
          }) {
          Ok(Some(result)) => return result
          Ok(None) => ()
          Err(failure) => {
            let error : @bridge.V = failure
            @bridge.invoke(show_chapter_author.val, [
              @bridge.add(
                @bridge.add(
                  @bridge.value("Could not download chapters: "),
                  @bridge.get(error, "message"),
                ),
                @bridge.value(" Session markers are kept."),
              ),
            ])
            |> ignore
          }
        }
      }
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.call(video.val, "addEventListener", [
    @bridge.value("timeupdate"),
    update_authored_current.val,
  ])
  |> ignore
  @bridge.call(video.val, "addEventListener", [
    @bridge.value("seeked"),
    update_authored_current.val,
  ])
  |> ignore
  @bridge.call(video.val, "addEventListener", [
    @bridge.value("error"),
    @bridge.value(() => {
      ({
        chapter_media_error.val = @bridge.value(true)
        chapter_media_error.val
      })
      |> ignore
      @bridge.invoke(show_chapter_author.val, [
        @bridge.value(
          "Video playback failed. Chapter markers and editor values are kept; saved markers can still be downloaded.",
        ),
      ])
      |> ignore
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.call(video.val, "addEventListener", [
    @bridge.value("loadedmetadata"),
    @bridge.value(() => {
      ({
        chapter_media_error.val = @bridge.invoke(@bridge.global("Boolean"), [
          @bridge.get(video.val, "error"),
        ])
        chapter_media_error.val
      })
      |> ignore
      @bridge.invoke(update_authored_current.val, []) |> ignore
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.invoke(render_authored.val, []) |> ignore
  @bridge.invoke(show_chapter_author.val, []) |> ignore
}
