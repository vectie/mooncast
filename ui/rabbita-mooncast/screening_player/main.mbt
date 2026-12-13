///|
/// Restore playback and editing state for this offline screening document.
fn start() -> @bridge.V {
  let data : Ref[@bridge.V] = Ref(@bridge.missing)
  let video : Ref[@bridge.V] = Ref(@bridge.missing)
  let status : Ref[@bridge.V] = Ref(@bridge.missing)
  let search : Ref[@bridge.V] = Ref(@bridge.missing)
  let count : Ref[@bridge.V] = Ref(@bridge.missing)
  let fallback : Ref[@bridge.V] = Ref(@bridge.missing)
  let cue_rows : Ref[@bridge.V] = Ref(@bridge.missing)
  let chapter_buttons : Ref[@bridge.V] = Ref(@bridge.missing)
  let pending_seek : Ref[@bridge.V] = Ref(@bridge.missing)
  let captions_on : Ref[@bridge.V] = Ref(@bridge.missing)
  let track : Ref[@bridge.V] = Ref(@bridge.missing)
  let caption_cues : Ref[@bridge.V] = Ref(@bridge.missing)
  let caption_preview : Ref[@bridge.V] = Ref(@bridge.missing)
  let displayed_caption : Ref[@bridge.V] = Ref(@bridge.missing)
  let range_status : Ref[@bridge.V] = Ref(@bridge.missing)
  let repeat_button : Ref[@bridge.V] = Ref(@bridge.missing)
  let range_start : Ref[@bridge.V] = Ref(@bridge.missing)
  let range_end : Ref[@bridge.V] = Ref(@bridge.missing)
  let repeating : Ref[@bridge.V] = Ref(@bridge.missing)
  let repeat_revision : Ref[@bridge.V] = Ref(@bridge.missing)
  let range_clock : Ref[@bridge.V] = Ref(@bridge.missing)
  let media_end : Ref[@bridge.V] = Ref(@bridge.missing)
  let valid_range : Ref[@bridge.V] = Ref(@bridge.missing)
  let show_range : Ref[@bridge.V] = Ref(@bridge.missing)
  let stop_repeat : Ref[@bridge.V] = Ref(@bridge.missing)
  let mark_range : Ref[@bridge.V] = Ref(@bridge.missing)
  let clock : Ref[@bridge.V] = Ref(@bridge.missing)
  let update : Ref[@bridge.V] = Ref(@bridge.missing)
  let seek : Ref[@bridge.V] = Ref(@bridge.missing)
  let filter_cues : Ref[@bridge.V] = Ref(@bridge.missing)
  displayed_caption.val = @bridge.value((index : @bridge.V) => {
    return if @bridge.truth(
        @bridge.and_then(caption_preview.val, () => {
          @bridge.value(
            @bridge.equal(@bridge.get(caption_preview.val, "index"), index),
          )
        }),
      ) {
      @bridge.get(caption_preview.val, "cue")
    } else {
      @bridge.get(caption_cues.val, @bridge.text(index))
    }
  })
  range_clock.val = @bridge.value((ms : @bridge.V) => {
    return @bridge.add(
      @bridge.call(
        @bridge.value(@bridge.number(ms) / @bridge.number(@bridge.value(1000))),
        "toFixed",
        [@bridge.value(3)],
      ),
      @bridge.value(" s"),
    )
  })
  media_end.val = @bridge.value(() => {
    return if @bridge.truth(
        @bridge.call(@bridge.global("Number"), "isFinite", [
          @bridge.get(video.val, "duration"),
        ]),
      ) {
      @bridge.call(@bridge.global("Math"), "min", [
        @bridge.value(
          @bridge.number(@bridge.get(video.val, "duration")) *
          @bridge.number(@bridge.value(1000)),
        ),
        @bridge.get(data.val, "duration_ms"),
      ])
    } else {
      @bridge.get(data.val, "duration_ms")
    }
  })
  valid_range.val = @bridge.value(() => {
    return @bridge.and_then(
      @bridge.and_then(
        @bridge.and_then(
          @bridge.value(!@bridge.equal(range_start.val, @bridge.null_value)),
          () => @bridge.value(!@bridge.equal(range_end.val, @bridge.null_value)),
        ),
        () => {
          @bridge.value(
            @bridge.number(range_start.val) < @bridge.number(range_end.val),
          )
        },
      ),
      () => {
        @bridge.value(
          @bridge.number(range_end.val) <=
          @bridge.number(@bridge.invoke(media_end.val, [])),
        )
      },
    )
  })
  show_range.val = @bridge.value((arg_0 : @bridge.V) => {
    let message : @bridge.V = @bridge.defaulted(arg_0, () => @bridge.value(""))
    @bridge.put(
      repeat_button.val,
      "disabled",
      @bridge.value(!@bridge.truth(@bridge.invoke(valid_range.val, []))),
    )
    |> ignore
    @bridge.call(repeat_button.val, "setAttribute", [
      @bridge.value("aria-pressed"),
      @bridge.invoke(@bridge.global("String"), [repeating.val]),
    ])
    |> ignore
    @bridge.put(
      repeat_button.val,
      "textContent",
      if @bridge.truth(repeating.val) {
        @bridge.value("Repeat on")
      } else {
        @bridge.value("Repeat off")
      },
    )
    |> ignore
    @bridge.put(
      range_status.val,
      "textContent",
      @bridge.alternative(message, () => {
        @bridge.add(
          @bridge.add(
            @bridge.add(
              @bridge.add(
                @bridge.value("A: "),
                if @bridge.truth(
                    @bridge.value(
                      @bridge.equal(range_start.val, @bridge.null_value),
                    ),
                  ) {
                  @bridge.value("unset")
                } else {
                  @bridge.invoke(range_clock.val, [range_start.val])
                },
              ),
              @bridge.value(" · B: "),
            ),
            if @bridge.truth(
                @bridge.value(@bridge.equal(range_end.val, @bridge.null_value)),
              ) {
              @bridge.value("unset")
            } else {
              @bridge.invoke(range_clock.val, [range_end.val])
            },
          ),
          if @bridge.truth(repeating.val) {
            @bridge.value(". Repeating while playing.")
          } else {
            @bridge.value(". Mark A then B; turn on repeat and press Play.")
          },
        )
      }),
    )
    |> ignore
    @bridge.missing
  })
  stop_repeat.val = @bridge.value((arg_0 : @bridge.V) => {
    let message : @bridge.V = @bridge.defaulted(arg_0, () => @bridge.value(""))
    ({
      repeating.val = @bridge.value(false)
      repeating.val
    })
    |> ignore
    ({
      repeat_revision.val = @bridge.add(repeat_revision.val, @bridge.value(1))
      repeat_revision.val
    })
    |> ignore
    @bridge.invoke(show_range.val, [message]) |> ignore
    @bridge.missing
  })
  mark_range.val = @bridge.value((end : @bridge.V) => {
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
      @bridge.invoke(show_range.val, [
        @bridge.value(
          "Load the video and choose a position before marking a range.",
        ),
      ])
      |> ignore
      return @bridge.missing
    }
    let position : @bridge.V = @bridge.call(@bridge.global("Math"), "max", [
      @bridge.value(0),
      @bridge.call(@bridge.global("Math"), "min", [
        @bridge.call(@bridge.global("Math"), "round", [
          @bridge.value(
            @bridge.number(@bridge.get(video.val, "currentTime")) *
            @bridge.number(@bridge.value(1000)),
          ),
        ]),
        @bridge.invoke(media_end.val, []),
      ]),
    ])
    if @bridge.truth(
        @bridge.and_then(end, () => {
          @bridge.alternative(
            @bridge.value(@bridge.equal(range_start.val, @bridge.null_value)),
            () => {
              @bridge.value(
                @bridge.number(position) <= @bridge.number(range_start.val),
              )
            },
          )
        }),
      ) {
      @bridge.invoke(show_range.val, [
        @bridge.value(
          "Mark A first, then mark B at a later position. The previous range is unchanged.",
        ),
      ])
      |> ignore
      return @bridge.missing
    }
    if @bridge.truth(end) {
      ({
        range_end.val = position
        range_end.val
      })
      |> ignore
    } else {
      ({
        range_start.val = position
        range_start.val
      })
      |> ignore
      if @bridge.truth(
          @bridge.and_then(
            @bridge.value(!@bridge.equal(range_end.val, @bridge.null_value)),
            () => {
              @bridge.value(
                @bridge.number(range_end.val) <= @bridge.number(range_start.val),
              )
            },
          ),
        ) {
        ({
          range_end.val = @bridge.null_value
          range_end.val
        })
        |> ignore
      }
    }
    @bridge.invoke(stop_repeat.val, []) |> ignore
    @bridge.missing
  })
  clock.val = @bridge.value((ms : @bridge.V) => {
    let seconds : @bridge.V = @bridge.call(@bridge.global("Math"), "floor", [
      @bridge.value(@bridge.number(ms) / @bridge.number(@bridge.value(1000))),
    ])
    return @bridge.add(
      @bridge.add(
        @bridge.add(
          @bridge.add(
            @bridge.call(
              @bridge.invoke(@bridge.global("String"), [
                @bridge.call(@bridge.global("Math"), "floor", [
                  @bridge.value(
                    @bridge.number(seconds) /
                    @bridge.number(@bridge.value(3600)),
                  ),
                ]),
              ]),
              "padStart",
              [@bridge.value(2), @bridge.value("0")],
            ),
            @bridge.value(":"),
          ),
          @bridge.call(
            @bridge.invoke(@bridge.global("String"), [
              @bridge.value(
                @bridge.number(
                  @bridge.call(@bridge.global("Math"), "floor", [
                    @bridge.value(
                      @bridge.number(seconds) /
                      @bridge.number(@bridge.value(60)),
                    ),
                  ]),
                ) %
                @bridge.number(@bridge.value(60)),
              ),
            ]),
            "padStart",
            [@bridge.value(2), @bridge.value("0")],
          ),
        ),
        @bridge.value(":"),
      ),
      @bridge.call(
        @bridge.invoke(@bridge.global("String"), [
          @bridge.value(
            @bridge.number(seconds) % @bridge.number(@bridge.value(60)),
          ),
        ]),
        "padStart",
        [@bridge.value(2), @bridge.value("0")],
      ),
    )
  })
  update.val = @bridge.value(() => {
    let ms : @bridge.V = @bridge.call(@bridge.global("Math"), "floor", [
      @bridge.value(
        @bridge.number(@bridge.get(video.val, "currentTime")) *
        @bridge.number(@bridge.value(1000)),
      ),
    ])
    let active : @bridge.V = @bridge.list([])
    @bridge.call(cue_rows.val, "forEach", [
      @bridge.value((row : @bridge.V, index : @bridge.V) => {
        let cue : @bridge.V = @bridge.invoke(displayed_caption.val, [index])
        let current : @bridge.V = @bridge.and_then(
          @bridge.value(
            @bridge.number(@bridge.get(cue, "start_ms")) <= @bridge.number(ms),
          ),
          () => {
            @bridge.value(
              @bridge.number(ms) < @bridge.number(@bridge.get(cue, "end_ms")),
            )
          },
        )
        @bridge.call(@bridge.get(row, "classList"), "toggle", [
          @bridge.value("current"),
          current,
        ])
        |> ignore
        if @bridge.truth(current) {
          @bridge.call(row, "setAttribute", [
            @bridge.value("aria-current"),
            @bridge.value("true"),
          ])
          |> ignore
          @bridge.call(active, "push", [@bridge.get(cue, "text")]) |> ignore
        } else {
          @bridge.call(row, "removeAttribute", [@bridge.value("aria-current")])
          |> ignore
        }
        @bridge.missing
      }),
    ])
    |> ignore
    @bridge.call(chapter_buttons.val, "forEach", [
      @bridge.value((button : @bridge.V, index : @bridge.V) => {
        let chapter : @bridge.V = @bridge.get(
          @bridge.get(data.val, "chapters"),
          @bridge.text(index),
        )
        let end : @bridge.V = if @bridge.truth(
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
        }
        let current : @bridge.V = @bridge.and_then(
          @bridge.value(
            @bridge.number(@bridge.get(chapter, "start_ms")) <=
            @bridge.number(ms),
          ),
          () => @bridge.value(@bridge.number(ms) < @bridge.number(end)),
        )
        @bridge.call(@bridge.get(button, "classList"), "toggle", [
          @bridge.value("current"),
          current,
        ])
        |> ignore
        if @bridge.truth(current) {
          @bridge.call(button, "setAttribute", [
            @bridge.value("aria-current"),
            @bridge.value("true"),
          ])
          |> ignore
        } else {
          @bridge.call(button, "removeAttribute", [
            @bridge.value("aria-current"),
          ])
          |> ignore
        }
        @bridge.missing
      }),
    ])
    |> ignore
    @bridge.put(
      fallback.val,
      "textContent",
      @bridge.call(active, "join", [@bridge.value("\n")]),
    )
    |> ignore
    @bridge.put(
      fallback.val,
      "hidden",
      @bridge.alternative(
        @bridge.alternative(@bridge.value(!@bridge.truth(captions_on.val)), () => {
          @bridge.value(!@bridge.equal(track.val, @bridge.null_value))
        }),
        () => {
          @bridge.value(
            @bridge.equal(@bridge.get(active, "length"), @bridge.value(0)),
          )
        },
      ),
    )
    |> ignore
    @bridge.missing
  })
  seek.val = @bridge.value((ms : @bridge.V) => {
    let duration : @bridge.V = if @bridge.truth(
        @bridge.call(@bridge.global("Number"), "isFinite", [
          @bridge.get(video.val, "duration"),
        ]),
      ) {
      @bridge.call(@bridge.global("Math"), "min", [
        @bridge.value(
          @bridge.number(@bridge.get(video.val, "duration")) *
          @bridge.number(@bridge.value(1000)),
        ),
        @bridge.get(data.val, "duration_ms"),
      ])
    } else {
      @bridge.get(data.val, "duration_ms")
    }
    let target : @bridge.V = @bridge.call(@bridge.global("Math"), "max", [
      @bridge.value(0),
      @bridge.call(@bridge.global("Math"), "min", [ms, duration]),
    ])
    if @bridge.truth(
        @bridge.value(
          @bridge.equal(@bridge.get(video.val, "readyState"), @bridge.value(0)),
        ),
      ) {
      ({
        pending_seek.val = target
        pending_seek.val
      })
      |> ignore
      @bridge.put(
        status.val,
        "textContent",
        @bridge.add(
          @bridge.add(
            @bridge.value("Loading video; selected position "),
            @bridge.invoke(clock.val, [target]),
          ),
          @bridge.value("."),
        ),
      )
      |> ignore
      @bridge.call(video.val, "load", []) |> ignore
      return @bridge.missing
    }
    match
      @bridge.attempt(() => {
        @bridge.put(
          video.val,
          "currentTime",
          @bridge.value(
            @bridge.number(target) / @bridge.number(@bridge.value(1000)),
          ),
        )
        |> ignore
        @bridge.put(
          status.val,
          "textContent",
          @bridge.add(
            @bridge.add(
              @bridge.value("Position "),
              @bridge.invoke(clock.val, [target]),
            ),
            if @bridge.truth(@bridge.get(video.val, "paused")) {
              @bridge.value(". Press Play to continue.")
            } else {
              @bridge.value(". Playback continues.")
            },
          ),
        )
        |> ignore
        @bridge.invoke(update.val, []) |> ignore
        None
      }) {
      Ok(Some(result)) => return result
      Ok(None) => ()
      Err(_) => {
        @bridge.invoke(stop_repeat.val, [
          @bridge.value(
            "Repeat stopped because the selected position could not be reached.",
          ),
        ])
        |> ignore
        @bridge.put(
          status.val,
          "textContent",
          @bridge.value(
            "Unable to seek. Open media.mp4 directly or try another local browser.",
          ),
        )
        |> ignore
      }
    }
    @bridge.missing
  })
  filter_cues.val = @bridge.value(() => {
    let query : @bridge.V = @bridge.call(
      @bridge.call(@bridge.get(search.val, "value"), "trim", []),
      "toLocaleLowerCase",
      [],
    )
    let mut visible : @bridge.V = @bridge.value(0)
    @bridge.call(cue_rows.val, "forEach", [
      @bridge.value((row : @bridge.V, index : @bridge.V) => {
        @bridge.put(
          row,
          "hidden",
          @bridge.value(
            !@bridge.truth(
              @bridge.call(
                @bridge.call(
                  @bridge.get(
                    @bridge.invoke(displayed_caption.val, [index]),
                    "text",
                  ),
                  "toLocaleLowerCase",
                  [],
                ),
                "includes",
                [query],
              ),
            ),
          ),
        )
        |> ignore
        if @bridge.truth(
            @bridge.value(!@bridge.truth(@bridge.get(row, "hidden"))),
          ) {
          ({
            visible = @bridge.add(visible, @bridge.value(1))
            visible
          })
          |> ignore
        }
        @bridge.missing
      }),
    ])
    |> ignore
    @bridge.put(
      count.val,
      "textContent",
      @bridge.add(
        @bridge.add(
          @bridge.add(visible, @bridge.value(" of ")),
          @bridge.get(cue_rows.val, "length"),
        ),
        @bridge.value(" cues"),
      ),
    )
    |> ignore
    @bridge.missing
  })
  data.val = @bridge.call(@bridge.global("JSON"), "parse", [
    @bridge.get(
      @bridge.call(@bridge.global("document"), "getElementById", [
        @bridge.value("screening-data"),
      ]),
      "textContent",
    ),
  ])
  video.val = @bridge.call(@bridge.global("document"), "getElementById", [
    @bridge.value("player"),
  ])
  status.val = @bridge.call(@bridge.global("document"), "getElementById", [
    @bridge.value("playback-status"),
  ])
  search.val = @bridge.call(@bridge.global("document"), "getElementById", [
    @bridge.value("search"),
  ])
  count.val = @bridge.call(@bridge.global("document"), "getElementById", [
    @bridge.value("search-count"),
  ])
  let caption_button : @bridge.V = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("captions-toggle")],
  )
  fallback.val = @bridge.call(@bridge.global("document"), "getElementById", [
    @bridge.value("caption-fallback"),
  ])
  cue_rows.val = @bridge.call(@bridge.global("Array"), "from", [
    @bridge.call(@bridge.global("document"), "querySelectorAll", [
      @bridge.value("[data-cue-index]"),
    ]),
  ])
  chapter_buttons.val = @bridge.call(@bridge.global("Array"), "from", [
    @bridge.call(@bridge.global("document"), "querySelectorAll", [
      @bridge.value("[data-chapter-index]"),
    ]),
  ])
  pending_seek.val = @bridge.null_value
  captions_on.val = @bridge.value(
    @bridge.number(@bridge.get(@bridge.get(data.val, "cues"), "length")) >
    @bridge.number(@bridge.value(0)),
  )
  track.val = @bridge.null_value
  caption_cues.val = @bridge.call(@bridge.get(data.val, "cues"), "map", [
    @bridge.value((cue : @bridge.V) => {
      let object_756 = @bridge.object([])
      @bridge.call(@bridge.global("Object"), "assign", [object_756, cue])
      |> ignore
      object_756
    }),
  ])
  let caption_track_cues : @bridge.V = @bridge.list([])
  caption_preview.val = @bridge.null_value
  range_status.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("range-status")],
  )
  repeat_button.val = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("range-repeat")],
  )
  range_start.val = @bridge.null_value
  range_end.val = @bridge.null_value
  repeating.val = @bridge.value(false)
  repeat_revision.val = @bridge.value(0)
  @bridge.call(
    @bridge.call(@bridge.global("document"), "getElementById", [
      @bridge.value("range-start"),
    ]),
    "addEventListener",
    [
      @bridge.value("click"),
      @bridge.value(() => @bridge.invoke(mark_range.val, [@bridge.value(false)])),
    ],
  )
  |> ignore
  @bridge.call(
    @bridge.call(@bridge.global("document"), "getElementById", [
      @bridge.value("range-end"),
    ]),
    "addEventListener",
    [
      @bridge.value("click"),
      @bridge.value(() => @bridge.invoke(mark_range.val, [@bridge.value(true)])),
    ],
  )
  |> ignore
  @bridge.call(
    @bridge.call(@bridge.global("document"), "getElementById", [
      @bridge.value("range-clear"),
    ]),
    "addEventListener",
    [
      @bridge.value("click"),
      @bridge.value(() => {
        ({
          range_start.val = @bridge.null_value
          range_start.val
        })
        |> ignore
        ({
          range_end.val = @bridge.null_value
          range_end.val
        })
        |> ignore
        @bridge.invoke(stop_repeat.val, []) |> ignore
        @bridge.missing
      }),
    ],
  )
  |> ignore
  @bridge.call(repeat_button.val, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      if @bridge.truth(repeating.val) {
        @bridge.invoke(stop_repeat.val, []) |> ignore
        return @bridge.missing
      }
      if @bridge.truth(
          @bridge.alternative(
            @bridge.value(!@bridge.truth(@bridge.invoke(valid_range.val, []))),
            () => {
              @bridge.value(
                @bridge.equal(
                  @bridge.get(video.val, "readyState"),
                  @bridge.value(0),
                ),
              )
            },
          ),
        ) {
        @bridge.invoke(show_range.val, [
          @bridge.value("Choose a valid loaded A–B range first."),
        ])
        |> ignore
        return @bridge.missing
      }
      ({
        repeating.val = @bridge.value(true)
        repeating.val
      })
      |> ignore
      ({
        repeat_revision.val = @bridge.add(repeat_revision.val, @bridge.value(1))
        repeat_revision.val
      })
      |> ignore
      if @bridge.truth(
          @bridge.alternative(
            @bridge.value(
              @bridge.number(
                @bridge.value(
                  @bridge.number(@bridge.get(video.val, "currentTime")) *
                  @bridge.number(@bridge.value(1000)),
                ),
              ) <
              @bridge.number(range_start.val),
            ),
            () => {
              @bridge.value(
                @bridge.number(
                  @bridge.value(
                    @bridge.number(@bridge.get(video.val, "currentTime")) *
                    @bridge.number(@bridge.value(1000)),
                  ),
                ) >=
                @bridge.number(range_end.val),
              )
            },
          ),
        ) {
        @bridge.invoke(seek.val, [range_start.val]) |> ignore
      }
      @bridge.invoke(show_range.val, []) |> ignore
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.call(video.val, "addEventListener", [
    @bridge.value("timeupdate"),
    @bridge.value(() => {
      if @bridge.truth(@bridge.value(!@bridge.truth(repeating.val))) {
        return @bridge.missing
      }
      if @bridge.truth(
          @bridge.value(!@bridge.truth(@bridge.invoke(valid_range.val, []))),
        ) {
        @bridge.invoke(stop_repeat.val, [
          @bridge.value("The media duration changed. Mark a new range."),
        ])
        |> ignore
        return @bridge.missing
      }
      if @bridge.truth(
          @bridge.and_then(
            @bridge.and_then(
              @bridge.value(!@bridge.truth(@bridge.get(video.val, "paused"))),
              () => {
                @bridge.value(!@bridge.truth(@bridge.get(video.val, "seeking")))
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
                @bridge.number(range_end.val),
              )
            },
          ),
        ) {
        @bridge.invoke(seek.val, [range_start.val]) |> ignore
      }
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.call(video.val, "addEventListener", [
    @bridge.value("seeking"),
    @bridge.value(() => {
      if @bridge.truth(
          @bridge.and_then(repeating.val, () => {
            @bridge.alternative(
              @bridge.value(
                @bridge.number(
                  @bridge.value(
                    @bridge.number(@bridge.get(video.val, "currentTime")) *
                    @bridge.number(@bridge.value(1000)),
                  ),
                ) <
                @bridge.number(range_start.val),
              ),
              () => {
                @bridge.value(
                  @bridge.number(
                    @bridge.value(
                      @bridge.number(@bridge.get(video.val, "currentTime")) *
                      @bridge.number(@bridge.value(1000)),
                    ),
                  ) >
                  @bridge.number(range_end.val),
                )
              },
            )
          }),
        ) {
        @bridge.invoke(stop_repeat.val, [
          @bridge.value("Repeat stopped after seeking outside the range."),
        ])
        |> ignore
      }
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.call(video.val, "addEventListener", [
    @bridge.value("ended"),
    @bridge.value(() => {
      if @bridge.truth(
          @bridge.alternative(@bridge.value(!@bridge.truth(repeating.val)), () => {
            @bridge.value(!@bridge.truth(@bridge.invoke(valid_range.val, [])))
          }),
        ) {
        return @bridge.missing
      }
      let revision : @bridge.V = repeat_revision.val
      @bridge.invoke(seek.val, [range_start.val]) |> ignore
      if @bridge.truth(@bridge.value(!@bridge.truth(repeating.val))) {
        return @bridge.missing
      }
      match
        @bridge.attempt(() => {
          let playback : @bridge.V = @bridge.call(video.val, "play", [])
          if @bridge.truth(
              @bridge.and_then(playback, () => {
                @bridge.value(
                  @bridge.equal(
                    @bridge.value(@bridge.kind(@bridge.get(playback, "catch"))),
                    @bridge.value("function"),
                  ),
                )
              }),
            ) {
            @bridge.call(playback, "catch", [
              @bridge.value(() => {
                if @bridge.truth(
                    @bridge.value(@bridge.equal(revision, repeat_revision.val)),
                  ) {
                  @bridge.invoke(stop_repeat.val, [
                    @bridge.value(
                      "Repeat could not resume. Press Play to continue.",
                    ),
                  ])
                  |> ignore
                }
                @bridge.missing
              }),
            ])
            |> ignore
          }
          None
        }) {
        Ok(Some(result)) => return result
        Ok(None) => ()
        Err(_) =>
          @bridge.invoke(stop_repeat.val, [
            @bridge.value("Repeat could not resume. Press Play to continue."),
          ])
          |> ignore
      }
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.call(video.val, "addEventListener", [
    @bridge.value("durationchange"),
    @bridge.value(() => {
      if @bridge.truth(
          @bridge.and_then(repeating.val, () => {
            @bridge.value(!@bridge.truth(@bridge.invoke(valid_range.val, [])))
          }),
        ) {
        @bridge.invoke(stop_repeat.val, [
          @bridge.value("The media duration changed. Mark a new range."),
        ])
        |> ignore
      } else {
        @bridge.invoke(show_range.val, []) |> ignore
      }
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.call(video.val, "addEventListener", [
    @bridge.value("error"),
    @bridge.value(() => {
      @bridge.invoke(stop_repeat.val, [
        @bridge.value("Repeat stopped because the media could not play."),
      ])
    }),
  ])
  |> ignore
  @bridge.invoke(show_range.val, []) |> ignore
  let note_list : @bridge.V = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("review-notes")],
  )
  if @bridge.truth(note_list) {
    install_notebook(
      data, video, range_start, range_end, media_end, valid_range, stop_repeat, clock,
      seek, note_list,
    )
  }
  @bridge.call(
    @bridge.call(@bridge.global("document"), "querySelectorAll", [
      @bridge.value("[data-seek-ms]"),
    ]),
    "forEach",
    [
      @bridge.value((button : @bridge.V) => {
        @bridge.call(button, "addEventListener", [
          @bridge.value("click"),
          @bridge.value(() => {
            @bridge.invoke(seek.val, [
              @bridge.invoke(@bridge.global("Number"), [
                @bridge.get(@bridge.get(button, "dataset"), "seekMs"),
              ]),
            ])
          }),
        ])
        |> ignore
        @bridge.missing
      }),
    ],
  )
  |> ignore
  @bridge.call(
    @bridge.call(@bridge.global("document"), "querySelectorAll", [
      @bridge.value("[data-nudge-ms]"),
    ]),
    "forEach",
    [
      @bridge.value((button : @bridge.V) => {
        @bridge.call(button, "addEventListener", [
          @bridge.value("click"),
          @bridge.value(() => {
            @bridge.invoke(seek.val, [
              @bridge.add(
                if @bridge.truth(
                    @bridge.value(
                      @bridge.equal(pending_seek.val, @bridge.null_value),
                    ),
                  ) {
                  @bridge.value(
                    @bridge.number(@bridge.get(video.val, "currentTime")) *
                    @bridge.number(@bridge.value(1000)),
                  )
                } else {
                  pending_seek.val
                },
                @bridge.invoke(@bridge.global("Number"), [
                  @bridge.get(@bridge.get(button, "dataset"), "nudgeMs"),
                ]),
              ),
            ])
          }),
        ])
        |> ignore
        @bridge.missing
      }),
    ],
  )
  |> ignore
  @bridge.call(video.val, "addEventListener", [
    @bridge.value("loadedmetadata"),
    @bridge.value(() => {
      if @bridge.truth(
          @bridge.value(!@bridge.equal(pending_seek.val, @bridge.null_value)),
        ) {
        let target : @bridge.V = pending_seek.val
        ({
          pending_seek.val = @bridge.null_value
          pending_seek.val
        })
        |> ignore
        @bridge.invoke(seek.val, [target]) |> ignore
      }
      @bridge.invoke(update.val, []) |> ignore
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.call(video.val, "addEventListener", [
    @bridge.value("timeupdate"),
    update.val,
  ])
  |> ignore
  @bridge.call(video.val, "addEventListener", [
    @bridge.value("seeked"),
    update.val,
  ])
  |> ignore
  @bridge.call(video.val, "addEventListener", [
    @bridge.value("error"),
    @bridge.value(() => {
      @bridge.put(
        status.val,
        "textContent",
        @bridge.value(
          "This browser could not play media.mp4. Download it below and open it in a local H.264/AAC player; the transcript remains available.",
        ),
      )
      |> ignore
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.call(
    @bridge.call(@bridge.global("document"), "getElementById", [
      @bridge.value("speed"),
    ]),
    "addEventListener",
    [
      @bridge.value("change"),
      @bridge.value((event : @bridge.V) => {
        @bridge.put(
          video.val,
          "playbackRate",
          @bridge.invoke(@bridge.global("Number"), [
            @bridge.get(@bridge.get(event, "target"), "value"),
          ]),
        )
        |> ignore
        @bridge.missing
      }),
    ],
  )
  |> ignore
  @bridge.call(search.val, "addEventListener", [
    @bridge.value("input"),
    filter_cues.val,
  ])
  |> ignore
  if @bridge.truth(
      @bridge.and_then(
        @bridge.and_then(captions_on.val, () => {
          @bridge.value(
            @bridge.equal(
              @bridge.value(
                @bridge.kind(@bridge.get(video.val, "addTextTrack")),
              ),
              @bridge.value("function"),
            ),
          )
        }),
        () => {
          @bridge.value(
            @bridge.equal(
              @bridge.value(@bridge.kind(@bridge.global("VTTCue"))),
              @bridge.value("function"),
            ),
          )
        },
      ),
    ) {
    match
      @bridge.attempt(() => {
        ({
          track.val = @bridge.call(video.val, "addTextTrack", [
            @bridge.value("captions"),
            @bridge.value("Screening captions"),
            @bridge.value("und"),
          ])
          track.val
        })
        |> ignore
        @bridge.call(caption_cues.val, "forEach", [
          @bridge.value((cue : @bridge.V) => {
            let item : @bridge.V = @bridge.construct(@bridge.global("VTTCue"), [
              @bridge.value(
                @bridge.number(@bridge.get(cue, "start_ms")) /
                @bridge.number(@bridge.value(1000)),
              ),
              @bridge.value(
                @bridge.number(@bridge.get(cue, "end_ms")) /
                @bridge.number(@bridge.value(1000)),
              ),
              @bridge.call(@bridge.get(cue, "text"), "replace", [
                @bridge.construct(@bridge.global("RegExp"), [
                  @bridge.value("&"),
                  @bridge.value("g"),
                ]),
                @bridge.value("&amp;"),
              ]),
            ])
            @bridge.call(track.val, "addCue", [item]) |> ignore
            @bridge.call(caption_track_cues, "push", [item]) |> ignore
            @bridge.missing
          }),
        ])
        |> ignore
        @bridge.put(track.val, "mode", @bridge.value("showing")) |> ignore
        None
      }) {
      Ok(Some(result)) => return result
      Ok(None) => ()
      Err(_) => {
        if @bridge.truth(track.val) {
          @bridge.put(track.val, "mode", @bridge.value("disabled")) |> ignore
        }
        ({
          track.val = @bridge.null_value
          track.val
        })
        |> ignore
      }
    }
  }
  @bridge.call(caption_button, "addEventListener", [
    @bridge.value("click"),
    @bridge.value(() => {
      ({
        captions_on.val = @bridge.value(!@bridge.truth(captions_on.val))
        captions_on.val
      })
      |> ignore
      @bridge.call(caption_button, "setAttribute", [
        @bridge.value("aria-pressed"),
        @bridge.invoke(@bridge.global("String"), [captions_on.val]),
      ])
      |> ignore
      @bridge.put(
        caption_button,
        "textContent",
        if @bridge.truth(captions_on.val) {
          @bridge.value("Captions on")
        } else {
          @bridge.value("Captions off")
        },
      )
      |> ignore
      if @bridge.truth(track.val) {
        @bridge.put(
          track.val,
          "mode",
          if @bridge.truth(captions_on.val) {
            @bridge.value("showing")
          } else {
            @bridge.value("disabled")
          },
        )
        |> ignore
      }
      @bridge.invoke(update.val, []) |> ignore
      @bridge.missing
    }),
  ])
  |> ignore
  let authored_list : @bridge.V = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("chapter-author-list")],
  )
  if @bridge.truth(authored_list) {
    install_chapters(
      data, video, pending_seek, media_end, clock, seek, authored_list,
    )
  }
  let caption_editor : @bridge.V = @bridge.call(
    @bridge.global("document"),
    "getElementById",
    [@bridge.value("caption-edit-text")],
  )
  if @bridge.truth(caption_editor) {
    install_caption_editor(
      data, video, cue_rows, track, caption_cues, caption_preview, displayed_caption,
      media_end, clock, update, filter_cues, caption_track_cues, caption_editor,
    )
  }
  @bridge.invoke(update.val, []) |> ignore

  @bridge.missing
}

///|
fn main {
  start() |> ignore
}
