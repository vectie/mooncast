///|
fn caption_timing(harness : @bridge.V) -> Unit {
  let test_value : Ref[@bridge.V] = Ref(@bridge.missing)
  let verify : Ref[@bridge.V] = Ref(@bridge.missing)
  let cues : Ref[@bridge.V] = Ref(@bridge.missing)
  let inspect_ordinary_draft : Ref[@bridge.V] = Ref(@bridge.missing)
  inspect_ordinary_draft.val = @bridge.value((
    value : @bridge.V,
    expected : @bridge.V,
  ) => {
    @bridge.call(verify.val, "deepEqual", [
      @bridge.call(
        @bridge.call(@bridge.global("Object"), "keys", [value]),
        "sort",
        [],
      ),
      @bridge.list([
        @bridge.value("contract"),
        @bridge.value("cues"),
        @bridge.value("duration_ms"),
        @bridge.value("source_file"),
      ]),
    ])
    |> ignore
    @bridge.call(verify.val, "equal", [
      @bridge.get(value, "contract"),
      @bridge.value("mooncast.caption-draft.v1"),
    ])
    |> ignore
    @bridge.call(verify.val, "equal", [
      @bridge.get(value, "duration_ms"),
      @bridge.value(6000),
    ])
    |> ignore
    @bridge.call(verify.val, "match", [
      @bridge.get(value, "source_file"),
      @bridge.construct(@bridge.global("RegExp"), [
        @bridge.value("^screening media\\.mp4; recorded SHA-256: [a-f0-9]{64}$"),
        @bridge.value(""),
      ]),
    ])
    |> ignore
    @bridge.call(verify.val, "deepEqual", [@bridge.get(value, "cues"), expected])
    |> ignore
    @bridge.call(@bridge.get(value, "cues"), "forEach", [
      @bridge.value((cue : @bridge.V, index : @bridge.V) => {
        @bridge.call(verify.val, "deepEqual", [
          @bridge.call(
            @bridge.call(@bridge.global("Object"), "keys", [cue]),
            "sort",
            [],
          ),
          @bridge.list([
            @bridge.value("end_ms"),
            @bridge.value("start_ms"),
            @bridge.value("text"),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.and_then(
            @bridge.call(@bridge.global("Number"), "isInteger", [
              @bridge.get(cue, "start_ms"),
            ]),
            () => {
              @bridge.call(@bridge.global("Number"), "isInteger", [
                @bridge.get(cue, "end_ms"),
              ])
            },
          ),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.and_then(
            @bridge.and_then(
              @bridge.value(
                @bridge.number(@bridge.get(cue, "start_ms")) >=
                @bridge.number(@bridge.value(0)),
              ),
              () => {
                @bridge.value(
                  @bridge.number(@bridge.get(cue, "start_ms")) <
                  @bridge.number(@bridge.get(cue, "end_ms")),
                )
              },
            ),
            () => {
              @bridge.value(
                @bridge.number(@bridge.get(cue, "end_ms")) <=
                @bridge.number(@bridge.get(value, "duration_ms")),
              )
            },
          ),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.alternative(
            @bridge.value(@bridge.equal(index, @bridge.value(0))),
            () => {
              @bridge.value(
                @bridge.number(@bridge.get(cue, "start_ms")) >=
                @bridge.number(
                  @bridge.get(
                    @bridge.get(
                      @bridge.get(value, "cues"),
                      @bridge.text(
                        @bridge.value(
                          @bridge.number(index) -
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
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.and_then(
            @bridge.and_then(
              @bridge.call(@bridge.get(cue, "text"), "trim", []),
              () => {
                @bridge.value(
                  @bridge.number(
                    @bridge.get(@bridge.get(cue, "text"), "length"),
                  ) <=
                  @bridge.number(@bridge.value(2000)),
                )
              },
            ),
            () => {
              @bridge.value(
                !@bridge.truth(
                  @bridge.call(
                    @bridge.construct(@bridge.global("RegExp"), [
                      @bridge.value("[<>\\x00-\\x09\\x0b-\\x1f]"),
                      @bridge.value(""),
                    ]),
                    "test",
                    [@bridge.get(cue, "text")],
                  ),
                ),
              )
            },
          ),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.call(
            @bridge.call(@bridge.get(cue, "text"), "split", [
              @bridge.value("\n"),
            ]),
            "every",
            [
              @bridge.value((line : @bridge.V) => @bridge.call(line, "trim", [])),
            ],
          ),
        ])
        |> ignore
        @bridge.missing
      }),
    ])
    |> ignore
    @bridge.missing
  })
  test_value.val = @bridge.invoke(loader(), [@bridge.value("node:test")])
  verify.val = @bridge.invoke(loader(), [@bridge.value("node:assert/strict")])
  let fs : @bridge.V = @bridge.invoke(loader(), [@bridge.value("node:fs")])
  let path : @bridge.V = @bridge.invoke(loader(), [@bridge.value("node:path")])
  let os : @bridge.V = @bridge.invoke(loader(), [@bridge.value("node:os")])
  let crypto : @bridge.V = @bridge.invoke(loader(), [
    @bridge.value("node:crypto"),
  ])
  let group_49626 : @bridge.V = harness
  let setup : @bridge.V = @bridge.get(group_49626, "setup")
  cues.val = @bridge.list([
    @bridge.object([
      ("start_ms", @bridge.value(125)),
      ("end_ms", @bridge.value(2400)),
      ("text", @bridge.value("Original first line")),
    ]),
    @bridge.object([
      ("start_ms", @bridge.value(1800)),
      ("end_ms", @bridge.value(3200)),
      ("text", @bridge.value("Overlapping speaker")),
    ]),
    @bridge.object([
      ("start_ms", @bridge.value(4250)),
      ("end_ms", @bridge.value(5875)),
      ("text", @bridge.value("Closing line")),
    ]),
  ])
  let fixture : @bridge.V = @bridge.value((options : @bridge.V) => {
    @bridge.invoke(setup, [
      {
        let object_49867 = @bridge.object([])
        @bridge.put(object_49867, "data", @bridge.object([("cues", cues.val)]))
        |> ignore
        @bridge.call(@bridge.global("Object"), "assign", [object_49867, options])
        |> ignore
        object_49867
      },
    ])
  })
  let edit : @bridge.V = @bridge.value((app : @bridge.V, index : @bridge.V) => {
    @bridge.call(
      @bridge.get(@bridge.get(app, "editButtons"), @bridge.text(index)),
      "emit",
      [@bridge.value("click")],
    )
  })
  let input : @bridge.V = @bridge.value((
    app : @bridge.V,
    id : @bridge.V,
    value : @bridge.V,
  ) => {
    @bridge.promise(() => {
      @bridge.put(
        @bridge.call(app, "get", [id]),
        "value",
        @bridge.invoke(@bridge.global("String"), [value]),
      )
      |> ignore
      @bridge.wait(() => {
        @bridge.call(@bridge.call(app, "get", [id]), "emit", [
          @bridge.value("input"),
        ])
      })
      |> ignore
      @bridge.missing
    })
  })
  let timing : @bridge.V = @bridge.value((
    app : @bridge.V,
    start : @bridge.V,
    end : @bridge.V,
  ) => {
    @bridge.promise(() => {
      @bridge.wait(() => {
        @bridge.invoke(input, [app, @bridge.value("caption-edit-start"), start])
      })
      |> ignore
      @bridge.wait(() => {
        @bridge.invoke(input, [app, @bridge.value("caption-edit-end"), end])
      })
      |> ignore
      @bridge.missing
    })
  })
  let preview : @bridge.V = @bridge.value((app : @bridge.V) => {
    @bridge.call(app, "click", [@bridge.value("caption-preview")])
  })
  let apply : @bridge.V = @bridge.value((app : @bridge.V) => {
    @bridge.call(app, "click", [@bridge.value("caption-edit-save")])
  })
  let words : @bridge.V = @bridge.value((app : @bridge.V, arg_1 : @bridge.V) => {
    let index : @bridge.V = @bridge.defaulted(arg_1, () => @bridge.value(0))
    @bridge.get(
      @bridge.call(
        @bridge.get(@bridge.get(app, "cueRows"), @bridge.text(index)),
        "querySelector",
        [@bridge.value(".words")],
      ),
      "textContent",
    )
  })
  let times : @bridge.V = @bridge.value((app : @bridge.V, arg_1 : @bridge.V) => {
    let index : @bridge.V = @bridge.defaulted(arg_1, () => @bridge.value(0))
    @bridge.get(
      @bridge.call(
        @bridge.get(@bridge.get(app, "cueRows"), @bridge.text(index)),
        "querySelector",
        [@bridge.value(".time")],
      ),
      "textContent",
    )
  })
  let retime : @bridge.V = @bridge.value((
    app : @bridge.V,
    index : @bridge.V,
    start : @bridge.V,
    end : @bridge.V,
  ) => {
    @bridge.promise(() => {
      @bridge.wait(() => @bridge.invoke(edit, [app, index])) |> ignore
      @bridge.wait(() => @bridge.invoke(timing, [app, start, end])) |> ignore
      @bridge.wait(() => @bridge.invoke(preview, [app])) |> ignore
      @bridge.call(verify.val, "equal", [
        @bridge.get(
          @bridge.call(app, "get", [@bridge.value("caption-edit-save")]),
          "disabled",
        ),
        @bridge.value(false),
      ])
      |> ignore
      @bridge.wait(() => @bridge.invoke(apply, [app])) |> ignore
      @bridge.missing
    })
  })
  let download : @bridge.V = @bridge.value((app : @bridge.V, arg_1 : @bridge.V) => {
    let format : @bridge.V = @bridge.defaulted(arg_1, () => {
      @bridge.value("json")
    })
    @bridge.promise(() => {
      let n : @bridge.V = @bridge.get(@bridge.get(app, "downloads"), "length")
      @bridge.wait(() => {
        @bridge.call(app, "click", [
          @bridge.add(@bridge.value("caption-download-"), format),
        ])
      })
      |> ignore
      @bridge.call(verify.val, "equal", [
        @bridge.get(@bridge.get(app, "downloads"), "length"),
        @bridge.add(n, @bridge.value(1)),
      ])
      |> ignore
      return @bridge.call(@bridge.get(app, "downloads"), "at", [
        @bridge.value(-@bridge.number(@bridge.value(1))),
      ])
    })
  })
  let draft : @bridge.V = @bridge.value((app : @bridge.V) => {
    @bridge.promise(() => {
      @bridge.call(@bridge.global("JSON"), "parse", [
        @bridge.resolve(
          @bridge.call(
            @bridge.get(
              @bridge.resolve(@bridge.invoke(download, [app])),
              "blob",
            ),
            "text",
            [],
          ),
        ),
      ])
    })
  })
  let clock : @bridge.V = @bridge.value((ms : @bridge.V) => {
    @bridge.value(
      "" +
      @bridge.text(
        @bridge.call(
          @bridge.invoke(@bridge.global("String"), [
            @bridge.call(@bridge.global("Math"), "floor", [
              @bridge.value(
                @bridge.number(ms) / @bridge.number(@bridge.value(3600000)),
              ),
            ]),
          ]),
          "padStart",
          [@bridge.value(2), @bridge.value("0")],
        ),
      ) +
      ":" +
      @bridge.text(
        @bridge.call(
          @bridge.invoke(@bridge.global("String"), [
            @bridge.value(
              @bridge.number(
                @bridge.call(@bridge.global("Math"), "floor", [
                  @bridge.value(
                    @bridge.number(ms) / @bridge.number(@bridge.value(60000)),
                  ),
                ]),
              ) %
              @bridge.number(@bridge.value(60)),
            ),
          ]),
          "padStart",
          [@bridge.value(2), @bridge.value("0")],
        ),
      ) +
      ":" +
      @bridge.text(
        @bridge.call(
          @bridge.invoke(@bridge.global("String"), [
            @bridge.value(
              @bridge.number(
                @bridge.call(@bridge.global("Math"), "floor", [
                  @bridge.value(
                    @bridge.number(ms) / @bridge.number(@bridge.value(1000)),
                  ),
                ]),
              ) %
              @bridge.number(@bridge.value(60)),
            ),
          ]),
          "padStart",
          [@bridge.value(2), @bridge.value("0")],
        ),
      ) +
      "." +
      @bridge.text(
        @bridge.call(
          @bridge.invoke(@bridge.global("String"), [
            @bridge.value(
              @bridge.number(ms) % @bridge.number(@bridge.value(1000)),
            ),
          ]),
          "padStart",
          [@bridge.value(3), @bridge.value("0")],
        ),
      ) +
      "",
    )
  })
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "shipped HTML declares labeled timing controls, explicit preview/apply/cancel, initial disabled states",
    ),
    @bridge.value(() => {
      let source : @bridge.V = @bridge.call(
        @bridge.call(fs, "readFileSync", [
          @bridge.call(path, "join", [
            script_dir(),
            @bridge.value("../editor/screening/output.mbt"),
          ]),
          @bridge.value("utf8"),
        ]),
        "replace",
        [
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("\\\\\""),
            @bridge.value("g"),
          ]),
          @bridge.value("\""),
        ],
      )
      for
        item_52255 in @bridge.entries(
          @bridge.list([
            @bridge.value("caption-edit-start"),
            @bridge.value("caption-edit-end"),
            @bridge.value("caption-capture-start"),
            @bridge.value("caption-capture-end"),
            @bridge.value("caption-restore-timing"),
            @bridge.value("caption-preview"),
          ]),
        ) {
        let id : @bridge.V = item_52255
        @bridge.call(verify.val, "match", [
          source,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.add(
              @bridge.add(@bridge.value("id=\""), id),
              @bridge.value("\"[^>]*disabled"),
            ),
          ]),
        ])
        |> ignore
      }
      for
        item_52465 in @bridge.entries(
          @bridge.list([
            @bridge.value("caption-edit-start"),
            @bridge.value("caption-edit-end"),
          ]),
        ) {
        let id : @bridge.V = item_52465
        @bridge.call(verify.val, "match", [
          source,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.add(
              @bridge.add(@bridge.value("<label for=\""), id),
              @bridge.value("\">"),
            ),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          source,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.add(
              @bridge.add(@bridge.value("id=\""), id),
              @bridge.value("\"[^>]*inputmode=\"numeric\""),
            ),
          ]),
        ])
        |> ignore
      }
      @bridge.call(verify.val, "match", [
        source,
        @bridge.construct(@bridge.global("RegExp"), [
          @bridge.value("id=\"caption-preview-status\" role=\"status\" hidden"),
          @bridge.value(""),
        ]),
      ])
      |> ignore
      @bridge.call(verify.val, "match", [
        source,
        @bridge.construct(@bridge.global("RegExp"), [
          @bridge.value("id=\"caption-edit-save\"[^>]*>Apply correction"),
          @bridge.value(""),
        ]),
      ])
      |> ignore
      @bridge.call(verify.val, "match", [
        source,
        @bridge.construct(@bridge.global("RegExp"), [
          @bridge.value("id=\"caption-edit-cancel\"[^>]*>Cancel edit"),
          @bridge.value(""),
        ]),
      ])
      |> ignore
      let native : @bridge.V = @bridge.call(fs, "readFileSync", [
        @bridge.call(path, "join", [
          script_dir(),
          @bridge.value("../editor/captions/draft.mbt"),
        ]),
        @bridge.value("utf8"),
      ])
      @bridge.call(verify.val, "match", [
        native,
        @bridge.construct(@bridge.global("RegExp"), [
          @bridge.value("cue\\.start_ms >= previous"),
          @bridge.value(""),
        ]),
      ])
      |> ignore
      @bridge.call(verify.val, "match", [
        native,
        @bridge.construct(@bridge.global("RegExp"), [
          @bridge.value("cue\\.end_ms <= self\\.duration_ms"),
          @bridge.value(""),
        ]),
      ])
      |> ignore
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "fallback timing preview connects transcript time, seek and overlap display; cancel restores applied cue",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [])
        @bridge.put(
          @bridge.get(app, "video"),
          "currentTime",
          @bridge.value(2.8),
        )
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "paused", @bridge.value(false))
        |> ignore
        @bridge.put(
          @bridge.get(app, "video"),
          "playbackRate",
          @bridge.value(1.5),
        )
        |> ignore
        @bridge.wait(() => @bridge.invoke(edit, [app, @bridge.value(0)]))
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(timing, [app, @bridge.value(500), @bridge.value(3500)])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(input, [
            app,
            @bridge.value("caption-edit-text"),
            @bridge.value("Preview wording"),
          ])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.invoke(words, [app]),
          @bridge.get(
            @bridge.get(cues.val, @bridge.text(@bridge.value(0))),
            "text",
          ),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-save")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview, [app])) |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.invoke(words, [app]),
          @bridge.value("Preview wording"),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.invoke(times, [app]),
          @bridge.value("00:00:00.500–00:00:03.500"),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.get(
                    @bridge.get(app, "cueRows"),
                    @bridge.text(@bridge.value(0)),
                  ),
                  "children",
                ),
                @bridge.text(@bridge.value(0)),
              ),
              "dataset",
            ),
            "seekMs",
          ),
          @bridge.value("500"),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-fallback")]),
            "textContent",
          ),
          @bridge.value("Preview wording\nOverlapping speaker"),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.get(app, "cueRows"),
                @bridge.text(@bridge.value(0)),
              ),
              "attrs",
            ),
            @bridge.text(@bridge.value("aria-current")),
          ),
          @bridge.value("true"),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.value(
            !@bridge.truth(
              @bridge.get(
                @bridge.call(app, "get", [
                  @bridge.value("caption-preview-status"),
                ]),
                "hidden",
              ),
            ),
          ),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-preview-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value(
              "00:00:00.125–00:00:02.400 → 00:00:00.500–00:00:03.500",
            ),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.get(
              @bridge.get(app, "editButtons"),
              @bridge.text(@bridge.value(0)),
            ),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("preview"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "video"), "currentTime"),
          @bridge.value(2.8),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "video"), "paused"),
          @bridge.value(false),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "video"), "playbackRate"),
          @bridge.value(1.5),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "video"), "plays"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.get(app, "cueRows"),
                  @bridge.text(@bridge.value(0)),
                ),
                "children",
              ),
              @bridge.text(@bridge.value(0)),
            ),
            "emit",
            [@bridge.value("click")],
          )
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "video"), "currentTime"),
          @bridge.value(0.5),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-edit-cancel")])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.invoke(words, [app]),
          @bridge.get(
            @bridge.get(cues.val, @bridge.text(@bridge.value(0))),
            "text",
          ),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.invoke(times, [app]),
          @bridge.value("00:00:00.125–00:00:02.400"),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.get(
                    @bridge.get(app, "cueRows"),
                    @bridge.text(@bridge.value(0)),
                  ),
                  "children",
                ),
                @bridge.text(@bridge.value(0)),
              ),
              "dataset",
            ),
            "seekMs",
          ),
          @bridge.value("125"),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-preview-status")]),
            "hidden",
          ),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "video"), "currentTime"),
          @bridge.value(0.5),
        ])
        |> ignore
        @bridge.invoke(inspect_ordinary_draft.val, [
          @bridge.wait(() => @bridge.invoke(draft, [app])),
          cues.val,
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "timing cannot apply before preview; repeated apply and explicit cancel retain the applied correction",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [])
        @bridge.wait(() => @bridge.invoke(edit, [app, @bridge.value(1)]))
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(timing, [app, @bridge.value(1500), @bridge.value(4001)])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(apply, [app])) |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Preview the timing correction"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.get(
                    @bridge.get(app, "cueRows"),
                    @bridge.text(@bridge.value(1)),
                  ),
                  "children",
                ),
                @bridge.text(@bridge.value(0)),
              ),
              "dataset",
            ),
            "seekMs",
          ),
          @bridge.value("1800"),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview, [app])) |> ignore
        @bridge.wait(() => @bridge.invoke(apply, [app])) |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.invoke(times, [app, @bridge.value(1)]),
          @bridge.value("00:00:01.500–00:00:04.001"),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-save")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(apply, [app])) |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-edit-cancel")])
        })
        |> ignore
        let expected : @bridge.V = @bridge.call(cues.val, "map", [
          @bridge.value((cue : @bridge.V) => {
            let object_55229 = @bridge.object([])
            @bridge.call(@bridge.global("Object"), "assign", [object_55229, cue])
            |> ignore
            object_55229
          }),
        ])
        @bridge.put(
          @bridge.get(expected, @bridge.text(@bridge.value(1))),
          "start_ms",
          @bridge.value(1500),
        )
        |> ignore
        @bridge.put(
          @bridge.get(expected, @bridge.text(@bridge.value(1))),
          "end_ms",
          @bridge.value(4001),
        )
        |> ignore
        @bridge.invoke(inspect_ordinary_draft.val, [
          @bridge.wait(() => @bridge.invoke(draft, [app])),
          expected,
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("1 of 3 captions corrected"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "invalid intervals and order changes are rejected without sorting, clipping or losing draft input",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : Ref[@bridge.V] = Ref(@bridge.missing)
        let cases : @bridge.V = @bridge.list([
          @bridge.list([@bridge.value(""), @bridge.value(2500)]),
          @bridge.list([@bridge.value("-1"), @bridge.value(2500)]),
          @bridge.list([@bridge.value("0.5"), @bridge.value(2500)]),
          @bridge.list([@bridge.value("1e3"), @bridge.value(2500)]),
          @bridge.list([@bridge.value(" 500"), @bridge.value(2500)]),
          @bridge.list([@bridge.value("NaN"), @bridge.value(2500)]),
          @bridge.list([@bridge.value("Infinity"), @bridge.value(2500)]),
          @bridge.list([@bridge.value("9007199254740993"), @bridge.value(2500)]),
          @bridge.list([@bridge.value(500), @bridge.value("")]),
          @bridge.list([@bridge.value(500), @bridge.value("2500.1")]),
          @bridge.list([@bridge.value(500), @bridge.value(500)]),
          @bridge.list([@bridge.value(501), @bridge.value(500)]),
          @bridge.list([@bridge.value(500), @bridge.value(6001)]),
          @bridge.list([@bridge.value(1801), @bridge.value(3000)]),
        ])
        for item_55752 in @bridge.entries(cases) {
          let group_55762 : @bridge.V = item_55752
          let start : @bridge.V = @bridge.get(group_55762, "0")
          let end : @bridge.V = @bridge.get(group_55762, "1")
          let app : @bridge.V = @bridge.invoke(fixture, [])
          @bridge.wait(() => @bridge.invoke(edit, [app, @bridge.value(0)]))
          |> ignore
          @bridge.wait(() => @bridge.invoke(timing, [app, start, end]))
          |> ignore
          @bridge.wait(() => @bridge.invoke(preview, [app])) |> ignore
          @bridge.wait(() => @bridge.invoke(apply, [app])) |> ignore
          @bridge.invoke(verify.val, [
            @bridge.get(
              @bridge.call(app, "get", [@bridge.value("caption-preview-status")]),
              "hidden",
            ),
            @bridge.value(
              "" + @bridge.text(start) + "," + @bridge.text(end) + "",
            ),
          ])
          |> ignore
          @bridge.call(verify.val, "equal", [
            @bridge.invoke(words, [app]),
            @bridge.get(
              @bridge.get(cues.val, @bridge.text(@bridge.value(0))),
              "text",
            ),
          ])
          |> ignore
          @bridge.call(verify.val, "equal", [
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.get(
                    @bridge.get(
                      @bridge.get(app, "cueRows"),
                      @bridge.text(@bridge.value(0)),
                    ),
                    "children",
                  ),
                  @bridge.text(@bridge.value(0)),
                ),
                "dataset",
              ),
              "seekMs",
            ),
            @bridge.value("125"),
          ])
          |> ignore
          @bridge.call(verify.val, "equal", [
            @bridge.get(
              @bridge.call(app, "get", [@bridge.value("caption-edit-start")]),
              "value",
            ),
            @bridge.invoke(@bridge.global("String"), [start]),
          ])
          |> ignore
          @bridge.call(verify.val, "equal", [
            @bridge.get(
              @bridge.call(app, "get", [@bridge.value("caption-edit-end")]),
              "value",
            ),
            @bridge.invoke(@bridge.global("String"), [end]),
          ])
          |> ignore
          @bridge.wait(() => {
            @bridge.call(app, "click", [@bridge.value("caption-download-json")])
          })
          |> ignore
          @bridge.call(verify.val, "equal", [
            @bridge.get(@bridge.get(app, "downloads"), "length"),
            @bridge.value(0),
          ])
          |> ignore
          @bridge.wait(() => {
            @bridge.call(app, "click", [@bridge.value("caption-edit-cancel")])
          })
          |> ignore
          @bridge.invoke(inspect_ordinary_draft.val, [
            @bridge.wait(() => @bridge.invoke(draft, [app])),
            cues.val,
          ])
          |> ignore
        }
        app.val = @bridge.invoke(fixture, [])
        @bridge.wait(() => @bridge.invoke(edit, [app.val, @bridge.value(1)]))
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(timing, [
            app.val,
            @bridge.value(124),
            @bridge.value(3000),
          ])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview, [app.val])) |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.call(app.val, "get", [@bridge.value("caption-edit-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("existing order"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.get(
            @bridge.call(app.val, "get", [
              @bridge.value("caption-preview-status"),
            ]),
            "hidden",
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(timing, [
            app.val,
            @bridge.value(500),
            @bridge.value(3000),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(input, [
            app.val,
            @bridge.value("caption-edit-text"),
            @bridge.value("<bad>"),
          ])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview, [app.val])) |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.call(app.val, "get", [@bridge.value("caption-edit-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("plain text"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.get(
            @bridge.call(app.val, "get", [
              @bridge.value("caption-preview-status"),
            ]),
            "hidden",
          ),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "equal starts, overlaps, a one-millisecond cue and exact terminal duration are legal",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [])
        @bridge.wait(() => {
          @bridge.invoke(retime, [
            app,
            @bridge.value(0),
            @bridge.value(1800),
            @bridge.value(1801),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(retime, [
            app,
            @bridge.value(1),
            @bridge.value(1800),
            @bridge.value(6000),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(retime, [
            app,
            @bridge.value(2),
            @bridge.value(1800),
            @bridge.value(5999),
          ])
        })
        |> ignore
        let expected : @bridge.V = @bridge.list([
          {
            let object_57029 = @bridge.object([])
            @bridge.call(@bridge.global("Object"), "assign", [
              object_57029,
              @bridge.get(cues.val, @bridge.text(@bridge.value(0))),
            ])
            |> ignore
            @bridge.put(object_57029, "start_ms", @bridge.value(1800)) |> ignore
            @bridge.put(object_57029, "end_ms", @bridge.value(1801)) |> ignore
            object_57029
          },
          {
            let object_57068 = @bridge.object([])
            @bridge.call(@bridge.global("Object"), "assign", [
              object_57068,
              @bridge.get(cues.val, @bridge.text(@bridge.value(1))),
            ])
            |> ignore
            @bridge.put(object_57068, "start_ms", @bridge.value(1800)) |> ignore
            @bridge.put(object_57068, "end_ms", @bridge.value(6000)) |> ignore
            object_57068
          },
          {
            let object_57107 = @bridge.object([])
            @bridge.call(@bridge.global("Object"), "assign", [
              object_57107,
              @bridge.get(cues.val, @bridge.text(@bridge.value(2))),
            ])
            |> ignore
            @bridge.put(object_57107, "start_ms", @bridge.value(1800)) |> ignore
            @bridge.put(object_57107, "end_ms", @bridge.value(5999)) |> ignore
            object_57107
          },
        ])
        @bridge.invoke(inspect_ordinary_draft.val, [
          @bridge.wait(() => @bridge.invoke(draft, [app])),
          expected,
        ])
        |> ignore
        @bridge.put(
          @bridge.get(app, "video"),
          "currentTime",
          @bridge.value(1.8),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(@bridge.get(app, "video"), "emit", [
            @bridge.value("timeupdate"),
          ])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-fallback")]),
            "textContent",
          ),
          @bridge.call(
            @bridge.call(cues.val, "map", [
              @bridge.value((cue : @bridge.V) => @bridge.get(cue, "text")),
            ]),
            "join",
            [@bridge.value("\n")],
          ),
        ])
        |> ignore
        @bridge.put(
          @bridge.get(app, "video"),
          "currentTime",
          @bridge.value(1.801),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(@bridge.get(app, "video"), "emit", [
            @bridge.value("timeupdate"),
          ])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-fallback")]),
            "textContent",
          ),
          @bridge.call(
            @bridge.call(
              @bridge.call(cues.val, "slice", [@bridge.value(1)]),
              "map",
              [@bridge.value((cue : @bridge.V) => @bridge.get(cue, "text"))],
            ),
            "join",
            [@bridge.value("\n")],
          ),
        ])
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(6))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(@bridge.get(app, "video"), "emit", [
            @bridge.value("timeupdate"),
          ])
        })
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-fallback")]),
            "hidden",
          ),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "capture uses rounded playback milliseconds on the deliberate selection and rejects unavailable positions",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [])
        @bridge.wait(() => @bridge.invoke(edit, [app, @bridge.value(1)]))
        |> ignore
        @bridge.put(
          @bridge.get(app, "video"),
          "currentTime",
          @bridge.value(1.2345),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-capture-start")])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-start")]),
            "value",
          ),
          @bridge.value("1235"),
        ])
        |> ignore
        @bridge.put(
          @bridge.get(app, "video"),
          "currentTime",
          @bridge.value(4.5678),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(@bridge.get(app, "video"), "emit", [
            @bridge.value("timeupdate"),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-capture-end")])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-end")]),
            "value",
          ),
          @bridge.value("4568"),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-anchor")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("caption 2 of 3"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.get(
                    @bridge.get(app, "cueRows"),
                    @bridge.text(@bridge.value(1)),
                  ),
                  "children",
                ),
                @bridge.text(@bridge.value(0)),
              ),
              "dataset",
            ),
            "seekMs",
          ),
          @bridge.value("1800"),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview, [app])) |> ignore
        @bridge.wait(() => @bridge.invoke(apply, [app])) |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.invoke(times, [app, @bridge.value(1)]),
          @bridge.value("00:00:01.235–00:00:04.568"),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "video"), "currentTime"),
          @bridge.value(4.5678),
        ])
        |> ignore
        let prior : @bridge.V = @bridge.list([
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-start")]),
            "value",
          ),
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-end")]),
            "value",
          ),
        ])
        for
          item_58447 in @bridge.entries(
            @bridge.list([
              @bridge.list([@bridge.value(0), @bridge.value(1)]),
              @bridge.list([@bridge.value(1), @bridge.global("NaN")]),
              @bridge.list([@bridge.value(1), @bridge.global("Infinity")]),
              @bridge.list([
                @bridge.value(1),
                @bridge.value(-@bridge.number(@bridge.value(0.001))),
              ]),
              @bridge.list([@bridge.value(1), @bridge.value(6.1)]),
            ]),
          ) {
          let group_58457 : @bridge.V = item_58447
          let ready : @bridge.V = @bridge.get(group_58457, "0")
          let time : @bridge.V = @bridge.get(group_58457, "1")
          @bridge.put(@bridge.get(app, "video"), "readyState", ready) |> ignore
          @bridge.put(@bridge.get(app, "video"), "currentTime", time) |> ignore
          @bridge.wait(() => {
            @bridge.call(app, "click", [@bridge.value("caption-capture-start")])
          })
          |> ignore
          @bridge.wait(() => {
            @bridge.call(app, "click", [@bridge.value("caption-capture-end")])
          })
          |> ignore
          @bridge.call(verify.val, "deepEqual", [
            @bridge.list([
              @bridge.get(
                @bridge.call(app, "get", [@bridge.value("caption-edit-start")]),
                "value",
              ),
              @bridge.get(
                @bridge.call(app, "get", [@bridge.value("caption-edit-end")]),
                "value",
              ),
            ]),
            prior,
          ])
          |> ignore
          @bridge.call(verify.val, "match", [
            @bridge.get(
              @bridge.call(app, "get", [@bridge.value("caption-edit-status")]),
              "textContent",
            ),
            @bridge.construct(@bridge.global("RegExp"), [
              @bridge.value("Editor values are kept"),
              @bridge.value(""),
            ]),
          ])
          |> ignore
        }
        @bridge.put(@bridge.get(app, "video"), "readyState", @bridge.value(1))
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "duration", @bridge.value(4))
        |> ignore
        @bridge.put(
          @bridge.get(app, "video"),
          "currentTime",
          @bridge.value(4.1),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-capture-end")])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-end")]),
            "value",
          ),
          @bridge.get(prior, @bridge.text(@bridge.value(1))),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "native cue timing and text preview, cancel, repeated preview and apply never duplicate cues",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [
          @bridge.object([("nativeCaptions", @bridge.value(true))]),
        ])
        let track : @bridge.V = @bridge.get(
          @bridge.get(@bridge.get(app, "video"), "tracks"),
          @bridge.text(@bridge.value(0)),
        )
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("captions-toggle")])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(edit, [app, @bridge.value(2)]))
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(timing, [app, @bridge.value(5000), @bridge.value(5999)])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(input, [
            app,
            @bridge.value("caption-edit-text"),
            @bridge.value("Café & 🌱"),
          ])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview, [app])) |> ignore
        @bridge.wait(() => @bridge.invoke(preview, [app])) |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(track, "cues"), "length"),
          @bridge.value(3),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(track, "cues"),
              @bridge.text(@bridge.value(2)),
            ),
            "startTime",
          ),
          @bridge.value(5),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(track, "cues"),
              @bridge.text(@bridge.value(2)),
            ),
            "endTime",
          ),
          @bridge.value(5.999),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(track, "cues"),
              @bridge.text(@bridge.value(2)),
            ),
            "text",
          ),
          @bridge.value("Café &amp; 🌱"),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(track, "mode"),
          @bridge.value("disabled"),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-edit-cancel")])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(track, "cues"),
              @bridge.text(@bridge.value(2)),
            ),
            "startTime",
          ),
          @bridge.value(4.25),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(track, "cues"),
              @bridge.text(@bridge.value(2)),
            ),
            "endTime",
          ),
          @bridge.value(5.875),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(track, "cues"),
              @bridge.text(@bridge.value(2)),
            ),
            "text",
          ),
          @bridge.get(
            @bridge.get(cues.val, @bridge.text(@bridge.value(2))),
            "text",
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(retime, [
            app,
            @bridge.value(2),
            @bridge.value(5999),
            @bridge.value(6000),
          ])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(track, "cues"),
              @bridge.text(@bridge.value(2)),
            ),
            "startTime",
          ),
          @bridge.value(5.999),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(track, "cues"),
              @bridge.text(@bridge.value(2)),
            ),
            "endTime",
          ),
          @bridge.value(6),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("captions-toggle")])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(track, "mode"),
          @bridge.value("showing"),
        ])
        |> ignore
        @bridge.put(
          @bridge.get(app, "video"),
          "currentTime",
          @bridge.value(5.999),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(@bridge.get(app, "video"), "emit", [
            @bridge.value("timeupdate"),
          ])
        })
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-fallback")]),
            "hidden",
          ),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(@bridge.get(app, "video"), "tracks"),
            "length",
          ),
          @bridge.value(1),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(track, "cues"), "length"),
          @bridge.value(3),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "each native cue mutation failure disables the track and uses the exact preview/applied fallback",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        for
          item_60249 in @bridge.entries(
            @bridge.list([
              @bridge.value("rejectStartUpdate"),
              @bridge.value("rejectEndUpdate"),
              @bridge.value("rejectTextUpdate"),
            ]),
          ) {
          let failure : @bridge.V = item_60249
          let app : @bridge.V = @bridge.invoke(fixture, [
            @bridge.object([("nativeCaptions", @bridge.value(true))]),
          ])
          @bridge.put(
            @bridge.get(app, "video"),
            @bridge.text(failure),
            @bridge.value(true),
          )
          |> ignore
          @bridge.put(
            @bridge.get(app, "video"),
            "currentTime",
            @bridge.value(3.3),
          )
          |> ignore
          @bridge.wait(() => @bridge.invoke(edit, [app, @bridge.value(0)]))
          |> ignore
          @bridge.wait(() => {
            @bridge.invoke(timing, [
              app,
              @bridge.value(500),
              @bridge.value(3500),
            ])
          })
          |> ignore
          @bridge.wait(() => {
            @bridge.invoke(input, [
              app,
              @bridge.value("caption-edit-text"),
              @bridge.add(@bridge.value("Replacement "), failure),
            ])
          })
          |> ignore
          @bridge.wait(() => @bridge.invoke(preview, [app])) |> ignore
          @bridge.call(verify.val, "equal", [
            @bridge.get(
              @bridge.get(
                @bridge.get(@bridge.get(app, "video"), "tracks"),
                @bridge.text(@bridge.value(0)),
              ),
              "mode",
            ),
            @bridge.value("disabled"),
          ])
          |> ignore
          @bridge.call(verify.val, "equal", [
            @bridge.get(
              @bridge.call(app, "get", [@bridge.value("caption-fallback")]),
              "textContent",
            ),
            @bridge.add(@bridge.value("Replacement "), failure),
          ])
          |> ignore
          @bridge.invoke(verify.val, [
            @bridge.value(
              !@bridge.truth(
                @bridge.get(
                  @bridge.call(app, "get", [@bridge.value("caption-fallback")]),
                  "hidden",
                ),
              ),
            ),
          ])
          |> ignore
          @bridge.wait(() => {
            @bridge.call(app, "click", [@bridge.value("caption-edit-cancel")])
          })
          |> ignore
          @bridge.invoke(verify.val, [
            @bridge.get(
              @bridge.call(app, "get", [@bridge.value("caption-fallback")]),
              "hidden",
            ),
          ])
          |> ignore
          @bridge.wait(() => {
            @bridge.invoke(retime, [
              app,
              @bridge.value(0),
              @bridge.value(500),
              @bridge.value(3500),
            ])
          })
          |> ignore
          @bridge.call(verify.val, "equal", [
            @bridge.get(
              @bridge.call(app, "get", [@bridge.value("caption-fallback")]),
              "textContent",
            ),
            @bridge.get(
              @bridge.get(cues.val, @bridge.text(@bridge.value(0))),
              "text",
            ),
          ])
          |> ignore
          let value : @bridge.V = @bridge.wait(() => {
            @bridge.invoke(draft, [app])
          })
          @bridge.call(verify.val, "equal", [
            @bridge.get(
              @bridge.get(
                @bridge.get(value, "cues"),
                @bridge.text(@bridge.value(0)),
              ),
              "end_ms",
            ),
            @bridge.value(3500),
          ])
          |> ignore
        }
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "typing or capturing after preview restores applied presentation and requires a fresh preview",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [
          @bridge.object([("nativeCaptions", @bridge.value(true))]),
        ])
        @bridge.wait(() => @bridge.invoke(edit, [app, @bridge.value(0)]))
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(timing, [app, @bridge.value(500), @bridge.value(3500)])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(input, [
            app,
            @bridge.value("caption-edit-text"),
            @bridge.value("Orchard"),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(input, [
            app,
            @bridge.value("search"),
            @bridge.value("Orchard"),
          ])
        })
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.call(@bridge.get(app, "cueRows"), "every", [
            @bridge.value((row : @bridge.V) => @bridge.get(row, "hidden")),
          ]),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview, [app])) |> ignore
        @bridge.invoke(verify.val, [
          @bridge.value(
            !@bridge.truth(
              @bridge.get(
                @bridge.get(
                  @bridge.get(app, "cueRows"),
                  @bridge.text(@bridge.value(0)),
                ),
                "hidden",
              ),
            ),
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(input, [
            app,
            @bridge.value("caption-edit-end"),
            @bridge.value(3600),
          ])
        })
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-preview-status")]),
            "hidden",
          ),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.get(
            @bridge.get(
              @bridge.get(app, "cueRows"),
              @bridge.text(@bridge.value(0)),
            ),
            "hidden",
          ),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.get(@bridge.get(app, "video"), "tracks"),
                  @bridge.text(@bridge.value(0)),
                ),
                "cues",
              ),
              @bridge.text(@bridge.value(0)),
            ),
            "endTime",
          ),
          @bridge.value(2.4),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-save")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(apply, [app])) |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.get(@bridge.get(app, "video"), "tracks"),
                  @bridge.text(@bridge.value(0)),
                ),
                "cues",
              ),
              @bridge.text(@bridge.value(0)),
            ),
            "endTime",
          ),
          @bridge.value(2.4),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview, [app])) |> ignore
        @bridge.put(
          @bridge.get(app, "video"),
          "currentTime",
          @bridge.value(0.6),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-capture-start")])
        })
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-preview-status")]),
            "hidden",
          ),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-start")]),
            "value",
          ),
          @bridge.value("600"),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview, [app])) |> ignore
        @bridge.wait(() => @bridge.invoke(apply, [app])) |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.get(@bridge.get(app, "video"), "tracks"),
                  @bridge.text(@bridge.value(0)),
                ),
                "cues",
              ),
              @bridge.text(@bridge.value(0)),
            ),
            "startTime",
          ),
          @bridge.value(0.6),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.value(
            !@bridge.truth(
              @bridge.get(
                @bridge.get(
                  @bridge.get(app, "cueRows"),
                  @bridge.text(@bridge.value(0)),
                ),
                "hidden",
              ),
            ),
          ),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "stale preview cannot apply or leak into export if controls change without an input event",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [])
        @bridge.wait(() => @bridge.invoke(edit, [app, @bridge.value(0)]))
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(timing, [app, @bridge.value(500), @bridge.value(3500)])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview, [app])) |> ignore
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("caption-edit-end")]),
          "value",
          @bridge.value("3600"),
        )
        |> ignore
        @bridge.wait(() => @bridge.invoke(apply, [app])) |> ignore
        @bridge.invoke(verify.val, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-preview-status")]),
            "hidden",
          ),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.invoke(times, [app]),
          @bridge.value("00:00:00.125–00:00:02.400"),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview, [app])) |> ignore
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("caption-edit-start")]),
          "value",
          @bridge.value("125"),
        )
        |> ignore
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("caption-edit-end")]),
          "value",
          @bridge.value("2400"),
        )
        |> ignore
        @bridge.invoke(inspect_ordinary_draft.val, [
          @bridge.wait(() => @bridge.invoke(draft, [app])),
          cues.val,
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-preview-status")]),
            "hidden",
          ),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.invoke(times, [app]),
          @bridge.value("00:00:00.125–00:00:02.400"),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "unfinished and previewed timing protect both downloads and newer caption selections",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let value : Ref[@bridge.V] = Ref(@bridge.missing)
        let app : @bridge.V = @bridge.invoke(fixture, [])
        @bridge.wait(() => {
          @bridge.invoke(retime, [
            app,
            @bridge.value(0),
            @bridge.value(250),
            @bridge.value(2600),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(timing, [app, @bridge.value(500), @bridge.value(3500)])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview, [app])) |> ignore
        @bridge.wait(() => @bridge.invoke(edit, [app, @bridge.value(2)]))
        |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-anchor")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("caption 1 of 3"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-start")]),
            "value",
          ),
          @bridge.value("500"),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-download-json")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-download-vtt")])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "downloads"), "length"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-edit-cancel")])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(edit, [app, @bridge.value(2)]))
        |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-anchor")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("caption 3 of 3"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-start")]),
            "value",
          ),
          @bridge.value("4250"),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.invoke(times, [app]),
          @bridge.value("00:00:00.250–00:00:02.600"),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(timing, [app, @bridge.value(4400), @bridge.value(5800)])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview, [app])) |> ignore
        @bridge.wait(() => @bridge.invoke(apply, [app])) |> ignore
        value.val = @bridge.wait(() => @bridge.invoke(draft, [app]))
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(value.val, "cues"),
              @bridge.text(@bridge.value(0)),
            ),
            "start_ms",
          ),
          @bridge.value(250),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(value.val, "cues"),
              @bridge.text(@bridge.value(2)),
            ),
            "start_ms",
          ),
          @bridge.value(4400),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "restore supplied timing is a draft and is constrained by already applied neighboring starts",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [])
        @bridge.wait(() => {
          @bridge.invoke(retime, [
            app,
            @bridge.value(0),
            @bridge.value(1000),
            @bridge.value(3000),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(input, [
            app,
            @bridge.value("caption-edit-text"),
            @bridge.value("Keep wording"),
          ])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(apply, [app])) |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-restore-timing")])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-start")]),
            "value",
          ),
          @bridge.value("125"),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.invoke(times, [app]),
          @bridge.value("00:00:01.000–00:00:03.000"),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-edit-cancel")])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(edit, [app, @bridge.value(0)]))
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-start")]),
            "value",
          ),
          @bridge.value("1000"),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-restore-timing")])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview, [app])) |> ignore
        @bridge.wait(() => @bridge.invoke(apply, [app])) |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.invoke(words, [app]),
          @bridge.value("Keep wording"),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.invoke(times, [app]),
          @bridge.value("00:00:00.125–00:00:02.400"),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(edit, [app, @bridge.value(1)]))
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(timing, [app, @bridge.value(100), @bridge.value(3200)])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview, [app])) |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("existing order"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-preview-status")]),
            "hidden",
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-edit-cancel")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(retime, [
            app,
            @bridge.value(0),
            @bridge.value(0),
            @bridge.value(2400),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(retime, [
            app,
            @bridge.value(1),
            @bridge.value(100),
            @bridge.value(3200),
          ])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(edit, [app, @bridge.value(0)]))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-restore-timing")])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview, [app])) |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("existing order"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-preview-status")]),
            "hidden",
          ),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "preview/apply leave A–B repeat, pause, speed and pending media seek behavior intact",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [])
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(1))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("range-start")])
        })
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(4))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("range-end")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("range-repeat")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(input, [
            app,
            @bridge.value("speed"),
            @bridge.value(1.5),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.call(app, "get", [@bridge.value("speed")]),
            "emit",
            [@bridge.value("change")],
          )
        })
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(2))
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(retime, [
            app,
            @bridge.value(0),
            @bridge.value(500),
            @bridge.value(3500),
          ])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "video"), "currentTime"),
          @bridge.value(2),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "video"), "paused"),
          @bridge.value(true),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "video"), "plays"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "video"), "playbackRate"),
          @bridge.value(1.5),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.call(app, "get", [@bridge.value("range-repeat")]),
              "attrs",
            ),
            @bridge.text(@bridge.value("aria-pressed")),
          ),
          @bridge.value("true"),
        ])
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "paused", @bridge.value(false))
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(4))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(@bridge.get(app, "video"), "emit", [
            @bridge.value("timeupdate"),
          ])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "video"), "currentTime"),
          @bridge.value(1),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("range-clear")])
        })
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "readyState", @bridge.value(0))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.get(app, "cueRows"),
                  @bridge.text(@bridge.value(0)),
                ),
                "children",
              ),
              @bridge.text(@bridge.value(0)),
            ),
            "emit",
            [@bridge.value("click")],
          )
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.get(app, "chapterButtons"),
              @bridge.text(@bridge.value(0)),
            ),
            "emit",
            [@bridge.value("click")],
          )
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(edit, [app, @bridge.value(2)]))
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(timing, [app, @bridge.value(5000), @bridge.value(5900)])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview, [app])) |> ignore
        @bridge.put(@bridge.get(app, "video"), "readyState", @bridge.value(1))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(@bridge.get(app, "video"), "emit", [
            @bridge.value("loadedmetadata"),
          ])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "video"), "currentTime"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-anchor")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("caption 3 of 3"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "media errors and duration changes retain caption draft/preview and do not apply it",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [])
        @bridge.wait(() => @bridge.invoke(edit, [app, @bridge.value(1)]))
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(timing, [app, @bridge.value(1500), @bridge.value(3800)])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview, [app])) |> ignore
        @bridge.put(@bridge.get(app, "video"), "duration", @bridge.value(3))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(@bridge.get(app, "video"), "emit", [
            @bridge.value("durationchange"),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(@bridge.get(app, "video"), "emit", [
            @bridge.value("error"),
          ])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-start")]),
            "value",
          ),
          @bridge.value("1500"),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-end")]),
            "value",
          ),
          @bridge.value("3800"),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.value(
            !@bridge.truth(
              @bridge.get(
                @bridge.call(app, "get", [
                  @bridge.value("caption-preview-status"),
                ]),
                "hidden",
              ),
            ),
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-edit-cancel")])
        })
        |> ignore
        @bridge.invoke(inspect_ordinary_draft.val, [
          @bridge.wait(() => @bridge.invoke(draft, [app])),
          cues.val,
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("playback-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("could not play"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "caption retiming keeps original notebook identity, revision history and supplied brief context",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [])
        @bridge.wait(() => {
          @bridge.call(app, "add", [
            @bridge.value("Review original passage"),
            @bridge.value(1),
          ])
        })
        |> ignore
        let before : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        @bridge.wait(() => {
          @bridge.invoke(input, [
            app,
            @bridge.value("review-text"),
            @bridge.value("Unfinished note"),
          ])
        })
        |> ignore
        let history : @bridge.V = @bridge.get(
          @bridge.call(app, "get", [@bridge.value("review-history-status")]),
          "textContent",
        )
        @bridge.wait(() => @bridge.invoke(edit, [app, @bridge.value(0)]))
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(timing, [app, @bridge.value(1500), @bridge.value(3500)])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(input, [
            app,
            @bridge.value("caption-edit-text"),
            @bridge.value("Changed caption"),
          ])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview, [app])) |> ignore
        @bridge.wait(() => @bridge.invoke(apply, [app])) |> ignore
        @bridge.call(verify.val, "deepEqual", [
          @bridge.wait(() => @bridge.call(app, "exported", [])),
          before,
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-text")]),
            "value",
          ),
          @bridge.value("Unfinished note"),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-history-status")]),
            "textContent",
          ),
          history,
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-brief-download")])
        })
        |> ignore
        let brief : @bridge.V = @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.call(@bridge.get(app, "downloads"), "at", [
                @bridge.value(-@bridge.number(@bridge.value(1))),
              ]),
              "blob",
            ),
            "text",
            [],
          )
        })
        @bridge.invoke(verify.val, [
          @bridge.call(brief, "includes", [
            @bridge.get(
              @bridge.get(cues.val, @bridge.text(@bridge.value(0))),
              "text",
            ),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(brief, "includes", [@bridge.value("Changed caption")]),
            ),
          ),
        ])
        |> ignore
        @bridge.wait(() => @bridge.call(app, "load", [before])) |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-import-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("matching notebook"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "deepEqual", [
          @bridge.get(@bridge.get(app, "data"), "cues"),
          cues.val,
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "real JSON/VTT retiming bytes persist with ordinary contracts; reopen preserves edits, original reload does not",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [])
        let original : @bridge.V = @bridge.get(
          @bridge.call(app, "get", [@bridge.value("screening-data")]),
          "textContent",
        )
        @bridge.wait(() => {
          @bridge.invoke(retime, [
            app,
            @bridge.value(0),
            @bridge.value(0),
            @bridge.value(2999),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(retime, [
            app,
            @bridge.value(2),
            @bridge.value(5001),
            @bridge.value(6000),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(input, [
            app,
            @bridge.value("caption-edit-text"),
            @bridge.value("Final & Café 🌱\nSecond line."),
          ])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(apply, [app])) |> ignore
        let expected : @bridge.V = @bridge.list([
          {
            let object_67837 = @bridge.object([])
            @bridge.call(@bridge.global("Object"), "assign", [
              object_67837,
              @bridge.get(cues.val, @bridge.text(@bridge.value(0))),
            ])
            |> ignore
            @bridge.put(object_67837, "start_ms", @bridge.value(0)) |> ignore
            @bridge.put(object_67837, "end_ms", @bridge.value(2999)) |> ignore
            object_67837
          },
          {
            let object_67873 = @bridge.object([])
            @bridge.call(@bridge.global("Object"), "assign", [
              object_67873,
              @bridge.get(cues.val, @bridge.text(@bridge.value(1))),
            ])
            |> ignore
            object_67873
          },
          {
            let object_67886 = @bridge.object([])
            @bridge.call(@bridge.global("Object"), "assign", [
              object_67886,
              @bridge.get(cues.val, @bridge.text(@bridge.value(2))),
            ])
            |> ignore
            @bridge.put(object_67886, "start_ms", @bridge.value(5001)) |> ignore
            @bridge.put(object_67886, "end_ms", @bridge.value(6000)) |> ignore
            @bridge.put(
              object_67886,
              "text",
              @bridge.value("Final & Café 🌱\nSecond line."),
            )
            |> ignore
            object_67886
          },
        ])
        let json : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(download, [app])
        })
        let vtt : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(download, [app, @bridge.value("vtt")])
        })
        let directory : @bridge.V = @bridge.alternative(
          @bridge.get(
            @bridge.get(@bridge.global("process"), "env"),
            "MOONCAST_EVIDENCE_DIR",
          ),
          () => {
            @bridge.call(fs, "mkdtempSync", [
              @bridge.call(path, "join", [
                @bridge.call(os, "tmpdir", []),
                @bridge.value("mooncast-caption-timing-"),
              ]),
            ])
          },
        )
        @bridge.call(fs, "mkdirSync", [
          directory,
          @bridge.object([("recursive", @bridge.value(true))]),
        ])
        |> ignore
        let json_path : @bridge.V = @bridge.call(path, "join", [
          directory,
          @bridge.value("retimed-captions.json"),
        ])
        let vtt_path : @bridge.V = @bridge.call(path, "join", [
          directory,
          @bridge.value("retimed-captions.vtt"),
        ])
        @bridge.call(fs, "writeFileSync", [
          json_path,
          @bridge.call(@bridge.global("Buffer"), "from", [
            @bridge.wait(() => {
              @bridge.call(@bridge.get(json, "blob"), "arrayBuffer", [])
            }),
          ]),
          @bridge.object([("flag", @bridge.value("wx"))]),
        ])
        |> ignore
        @bridge.call(fs, "writeFileSync", [
          vtt_path,
          @bridge.call(@bridge.global("Buffer"), "from", [
            @bridge.wait(() => {
              @bridge.call(@bridge.get(vtt, "blob"), "arrayBuffer", [])
            }),
          ]),
          @bridge.object([("flag", @bridge.value("wx"))]),
        ])
        |> ignore
        let reopened : @bridge.V = @bridge.call(
          @bridge.global("JSON"),
          "parse",
          [@bridge.call(fs, "readFileSync", [json_path, @bridge.value("utf8")])],
        )
        @bridge.invoke(inspect_ordinary_draft.val, [reopened, expected])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.call(fs, "readFileSync", [vtt_path, @bridge.value("utf8")]),
          @bridge.add(
            @bridge.value("WEBVTT\n\n"),
            @bridge.call(
              @bridge.call(expected, "map", [
                @bridge.value((cue : @bridge.V, index : @bridge.V) => {
                  @bridge.value(
                    "" +
                    @bridge.text(@bridge.add(index, @bridge.value(1))) +
                    "\n" +
                    @bridge.text(
                      @bridge.invoke(clock, [@bridge.get(cue, "start_ms")]),
                    ) +
                    " --> " +
                    @bridge.text(
                      @bridge.invoke(clock, [@bridge.get(cue, "end_ms")]),
                    ) +
                    "\n" +
                    @bridge.text(
                      @bridge.call(@bridge.get(cue, "text"), "replace", [
                        @bridge.construct(@bridge.global("RegExp"), [
                          @bridge.value("&"),
                          @bridge.value("g"),
                        ]),
                        @bridge.value("&amp;"),
                      ]),
                    ) +
                    "\n",
                  )
                }),
              ]),
              "join",
              [@bridge.value("\n")],
            ),
          ),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("screening-data")]),
            "textContent",
          ),
          original,
        ])
        |> ignore
        @bridge.invoke(inspect_ordinary_draft.val, [
          @bridge.wait(() => {
            @bridge.invoke(draft, [@bridge.invoke(fixture, [])])
          }),
          cues.val,
        ])
        |> ignore
        let next : @bridge.V = @bridge.invoke(setup, [
          @bridge.object([
            (
              "data",
              @bridge.object([
                ("cues", @bridge.get(reopened, "cues")),
                ("duration_ms", @bridge.get(reopened, "duration_ms")),
              ]),
            ),
          ]),
        ])
        @bridge.invoke(inspect_ordinary_draft.val, [
          @bridge.wait(() => @bridge.invoke(draft, [next])),
          expected,
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(retime, [
            next,
            @bridge.value(1),
            @bridge.value(2000),
            @bridge.value(3500),
          ])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.wait(() => @bridge.invoke(draft, [next])),
                "cues",
              ),
              @bridge.text(@bridge.value(2)),
            ),
            "start_ms",
          ),
          @bridge.value(5001),
        ])
        |> ignore
        @bridge.call(@bridge.global("console"), "log", [
          @bridge.call(@bridge.global("JSON"), "stringify", [
            @bridge.object([
              ("timing_roundtrip", directory),
              (
                "sha256",
                @bridge.object([
                  (
                    "json",
                    @bridge.call(
                      @bridge.call(
                        @bridge.call(crypto, "createHash", [
                          @bridge.value("sha256"),
                        ]),
                        "update",
                        [@bridge.call(fs, "readFileSync", [json_path])],
                      ),
                      "digest",
                      [@bridge.value("hex")],
                    ),
                  ),
                  (
                    "vtt",
                    @bridge.call(
                      @bridge.call(
                        @bridge.call(crypto, "createHash", [
                          @bridge.value("sha256"),
                        ]),
                        "update",
                        [@bridge.call(fs, "readFileSync", [vtt_path])],
                      ),
                      "digest",
                      [@bridge.value("hex")],
                    ),
                  ),
                ]),
              ),
              (
                "qualification",
                @bridge.value(
                  "Production JS with DOM/media doubles; real output bytes, independent ordinary-draft validation, native consumer unrun.",
                ),
              ),
            ]),
          ]),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "no-caption and failed-download paths never claim persisted timing or lose applied data",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let empty : @bridge.V = @bridge.invoke(setup, [
          @bridge.object([
            ("data", @bridge.object([("cues", @bridge.list([]))])),
          ]),
        ])
        for
          item_69616 in @bridge.entries(
            @bridge.list([
              @bridge.value("caption-edit-start"),
              @bridge.value("caption-edit-end"),
              @bridge.value("caption-capture-start"),
              @bridge.value("caption-capture-end"),
              @bridge.value("caption-preview"),
              @bridge.value("caption-restore-timing"),
            ]),
          ) {
          let id : @bridge.V = item_69616
          @bridge.invoke(verify.val, [
            @bridge.get(@bridge.call(empty, "get", [id]), "disabled"),
          ])
          |> ignore
        }
        @bridge.wait(() => {
          @bridge.call(empty, "click", [@bridge.value("caption-capture-start")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(empty, "click", [@bridge.value("caption-restore-timing")])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview, [empty])) |> ignore
        @bridge.wait(() => @bridge.invoke(apply, [empty])) |> ignore
        @bridge.invoke(verify.val, [
          @bridge.get(
            @bridge.call(empty, "get", [@bridge.value("caption-preview-status")]),
            "hidden",
          ),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(empty, "downloads"), "length"),
          @bridge.value(0),
        ])
        |> ignore
        let app : @bridge.V = @bridge.invoke(fixture, [
          @bridge.object([("downloadError", @bridge.value(true))]),
        ])
        @bridge.wait(() => {
          @bridge.invoke(retime, [
            app,
            @bridge.value(0),
            @bridge.value(500),
            @bridge.value(3500),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-download-json")])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "downloads"), "length"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Could not download"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.invoke(times, [app]),
          @bridge.value("00:00:00.500–00:00:03.500"),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-start")]),
            "value",
          ),
          @bridge.value("500"),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
}
