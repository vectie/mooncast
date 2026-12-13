///|
fn caption_resume(harness : @bridge.V) -> Unit {
  let draft : Ref[@bridge.V] = Ref(@bridge.missing)
  let load : Ref[@bridge.V] = Ref(@bridge.missing)
  draft.val = @bridge.value((app : @bridge.V) => {
    @bridge.promise(() => {
      @bridge.wait(() => {
        @bridge.call(app, "click", [@bridge.value("caption-download-json")])
      })
      |> ignore
      return @bridge.call(@bridge.global("JSON"), "parse", [
        @bridge.wait(() => {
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
        }),
      ])
    })
  })
  load.val = @bridge.value((app : @bridge.V, value : @bridge.V) => {
    @bridge.promise(() => {
      let text : @bridge.V = if @bridge.truth(
          @bridge.value(
            @bridge.equal(
              @bridge.value(@bridge.kind(value)),
              @bridge.value("string"),
            ),
          ),
        ) {
        value
      } else {
        @bridge.call(@bridge.global("JSON"), "stringify", [value])
      }
      @bridge.put(
        @bridge.call(app, "get", [@bridge.value("caption-resume-file")]),
        "files",
        @bridge.list([
          @bridge.object([
            (
              "size",
              @bridge.call(@bridge.global("Buffer"), "byteLength", [text]),
            ),
            ("text", @bridge.value(() => @bridge.promise(() => text))),
          ]),
        ]),
      )
      |> ignore
      @bridge.wait(() => {
        @bridge.call(
          @bridge.call(app, "get", [@bridge.value("caption-resume-file")]),
          "emit",
          [@bridge.value("change")],
        )
      })
      |> ignore
      @bridge.missing
    })
  })
  let test_value : @bridge.V = @bridge.invoke(loader(), [
    @bridge.value("node:test"),
  ])
  let verify : @bridge.V = @bridge.invoke(loader(), [
    @bridge.value("node:assert/strict"),
  ])
  let group_38175 : @bridge.V = harness
  let setup : @bridge.V = @bridge.get(group_38175, "setup")
  let fixture : @bridge.V = @bridge.value((options : @bridge.V) => {
    @bridge.invoke(setup, [
      {
        let object_38227 = @bridge.object([])
        @bridge.call(@bridge.global("Object"), "assign", [object_38227, options])
        |> ignore
        @bridge.put(
          object_38227,
          "data",
          @bridge.object([
            (
              "cues",
              @bridge.list([
                @bridge.object([
                  ("start_ms", @bridge.value(0)),
                  ("end_ms", @bridge.value(1000)),
                  ("text", @bridge.value("First 🌙")),
                ]),
                @bridge.object([
                  ("start_ms", @bridge.value(1200)),
                  ("end_ms", @bridge.value(4000)),
                  ("text", @bridge.value("Second")),
                ]),
              ]),
            ),
          ]),
        )
        |> ignore
        object_38227
      },
    ])
  })
  let words : @bridge.V = @bridge.value((app : @bridge.V) => {
    @bridge.call(@bridge.get(app, "cueRows"), "map", [
      @bridge.value((row : @bridge.V) => {
        @bridge.get(
          @bridge.call(row, "querySelector", [@bridge.value(".words")]),
          "textContent",
        )
      }),
    ])
  })
  @bridge.invoke(test_value, [
    @bridge.value(
      "downloaded correction can be reopened, previewed, applied and continued without rewriting supplied context",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let original : @bridge.V = @bridge.invoke(fixture, [])
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.get(original, "editButtons"),
              @bridge.text(@bridge.value(0)),
            ),
            "emit",
            [@bridge.value("click")],
          )
        })
        |> ignore
        @bridge.put(
          @bridge.call(original, "get", [@bridge.value("caption-edit-text")]),
          "value",
          @bridge.value("Resumed & literal 🌖"),
        )
        |> ignore
        @bridge.put(
          @bridge.call(original, "get", [@bridge.value("caption-edit-start")]),
          "value",
          @bridge.value("200"),
        )
        |> ignore
        @bridge.put(
          @bridge.call(original, "get", [@bridge.value("caption-edit-end")]),
          "value",
          @bridge.value("1100"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(original, "click", [@bridge.value("caption-preview")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(original, "click", [@bridge.value("caption-edit-save")])
        })
        |> ignore
        let saved : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(draft.val, [original])
        })
        let app : @bridge.V = @bridge.invoke(fixture, [
          @bridge.object([("nativeCaptions", @bridge.value(true))]),
        ])
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.get(app, "editButtons"),
              @bridge.text(@bridge.value(0)),
            ),
            "emit",
            [@bridge.value("click")],
          )
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(load.val, [app, saved])) |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.invoke(words, [app]),
          @bridge.list([@bridge.value("First 🌙"), @bridge.value("Second")]),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.call(app, "get", [@bridge.value("caption-resume-list")]),
              "children",
            ),
            "length",
          ),
          @bridge.value(1),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.call(app, "get", [@bridge.value("caption-resume-list")]),
                "children",
              ),
              @bridge.text(@bridge.value(0)),
            ),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Resumed & literal"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-resume-apply")])
        })
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.invoke(words, [app]),
          @bridge.list([
            @bridge.value("Resumed & literal 🌖"),
            @bridge.value("Second"),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-text")]),
            "value",
          ),
          @bridge.get(
            @bridge.get(
              @bridge.get(saved, "cues"),
              @bridge.text(@bridge.value(0)),
            ),
            "text",
          ),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-start")]),
            "value",
          ),
          @bridge.value("200"),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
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
          @bridge.value(0.2),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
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
            "text",
          ),
          @bridge.value("Resumed &amp; literal 🌖"),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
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
          @bridge.value("200"),
        ])
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.get(
            @bridge.wait(() => @bridge.invoke(draft.val, [app])),
            "cues",
          ),
          @bridge.get(saved, "cues"),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(@bridge.get(app, "data"), "cues"),
              @bridge.text(@bridge.value(0)),
            ),
            "text",
          ),
          @bridge.value("First 🌙"),
        ])
        |> ignore
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("caption-edit-text")]),
          "value",
          @bridge.value("Continue editing"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-edit-save")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.wait(() => @bridge.invoke(draft.val, [app])),
                "cues",
              ),
              @bridge.text(@bridge.value(0)),
            ),
            "text",
          ),
          @bridge.value("Continue editing"),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "wrong identity, duration, schema, cue counts and malformed cues reject whole draft",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [])
        let base : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(draft.val, [app])
        })
        let invalid : @bridge.V = @bridge.list([
          @bridge.null_value,
          @bridge.list([]),
          {
            let object_40420 = @bridge.object([])
            @bridge.call(@bridge.global("Object"), "assign", [
              object_40420, base,
            ])
            |> ignore
            @bridge.put(object_40420, "source_file", @bridge.value("other"))
            |> ignore
            object_40420
          },
          {
            let object_40451 = @bridge.object([])
            @bridge.call(@bridge.global("Object"), "assign", [
              object_40451, base,
            ])
            |> ignore
            @bridge.put(object_40451, "duration_ms", @bridge.value(6001))
            |> ignore
            object_40451
          },
          {
            let object_40478 = @bridge.object([])
            @bridge.call(@bridge.global("Object"), "assign", [
              object_40478, base,
            ])
            |> ignore
            @bridge.put(object_40478, "contract", @bridge.value("other"))
            |> ignore
            object_40478
          },
          {
            let object_40505 = @bridge.object([])
            @bridge.call(@bridge.global("Object"), "assign", [
              object_40505, base,
            ])
            |> ignore
            @bridge.put(object_40505, "cues", @bridge.list([])) |> ignore
            object_40505
          },
          {
            let object_40523 = @bridge.object([])
            @bridge.call(@bridge.global("Object"), "assign", [
              object_40523, base,
            ])
            |> ignore
            @bridge.put(
              object_40523,
              "cues",
              @bridge.list([
                @bridge.get(
                  @bridge.get(base, "cues"),
                  @bridge.text(@bridge.value(0)),
                ),
                {
                  let object_40551 = @bridge.object([])
                  @bridge.call(@bridge.global("Object"), "assign", [
                    object_40551,
                    @bridge.get(
                      @bridge.get(base, "cues"),
                      @bridge.text(@bridge.value(1)),
                    ),
                  ])
                  |> ignore
                  @bridge.put(object_40551, "text", @bridge.value("<script>"))
                  |> ignore
                  object_40551
                },
              ]),
            )
            |> ignore
            object_40523
          },
          {
            let object_40587 = @bridge.object([])
            @bridge.call(@bridge.global("Object"), "assign", [
              object_40587, base,
            ])
            |> ignore
            @bridge.put(
              object_40587,
              "cues",
              @bridge.list([
                {
                  let object_40602 = @bridge.object([])
                  @bridge.call(@bridge.global("Object"), "assign", [
                    object_40602,
                    @bridge.get(
                      @bridge.get(base, "cues"),
                      @bridge.text(@bridge.value(0)),
                    ),
                  ])
                  |> ignore
                  @bridge.put(
                    object_40602,
                    "start_ms",
                    @bridge.value(-@bridge.number(@bridge.value(1))),
                  )
                  |> ignore
                  object_40602
                },
                @bridge.get(
                  @bridge.get(base, "cues"),
                  @bridge.text(@bridge.value(1)),
                ),
              ]),
            )
            |> ignore
            object_40587
          },
          {
            let object_40647 = @bridge.object([])
            @bridge.call(@bridge.global("Object"), "assign", [
              object_40647, base,
            ])
            |> ignore
            @bridge.put(
              object_40647,
              "cues",
              @bridge.list([
                @bridge.get(
                  @bridge.get(base, "cues"),
                  @bridge.text(@bridge.value(0)),
                ),
                {
                  let object_40675 = @bridge.object([])
                  @bridge.call(@bridge.global("Object"), "assign", [
                    object_40675,
                    @bridge.get(
                      @bridge.get(base, "cues"),
                      @bridge.text(@bridge.value(1)),
                    ),
                  ])
                  |> ignore
                  @bridge.put(object_40675, "end_ms", @bridge.value(9000))
                  |> ignore
                  object_40675
                },
              ]),
            )
            |> ignore
            object_40647
          },
          {
            let object_40707 = @bridge.object([])
            @bridge.call(@bridge.global("Object"), "assign", [
              object_40707, base,
            ])
            |> ignore
            @bridge.put(
              object_40707,
              "cues",
              @bridge.list([
                {
                  let object_40722 = @bridge.object([])
                  @bridge.call(@bridge.global("Object"), "assign", [
                    object_40722,
                    @bridge.get(
                      @bridge.get(base, "cues"),
                      @bridge.text(@bridge.value(0)),
                    ),
                  ])
                  |> ignore
                  @bridge.put(object_40722, "start_ms", @bridge.value(1400))
                  |> ignore
                  @bridge.put(object_40722, "end_ms", @bridge.value(1600))
                  |> ignore
                  object_40722
                },
                @bridge.get(
                  @bridge.get(base, "cues"),
                  @bridge.text(@bridge.value(1)),
                ),
              ]),
            )
            |> ignore
            object_40707
          },
          {
            let object_40781 = @bridge.object([])
            @bridge.call(@bridge.global("Object"), "assign", [
              object_40781, base,
            ])
            |> ignore
            @bridge.put(
              object_40781,
              "cues",
              @bridge.list([
                @bridge.get(
                  @bridge.get(base, "cues"),
                  @bridge.text(@bridge.value(0)),
                ),
                {
                  let object_40809 = @bridge.object([])
                  @bridge.call(@bridge.global("Object"), "assign", [
                    object_40809,
                    @bridge.get(
                      @bridge.get(base, "cues"),
                      @bridge.text(@bridge.value(1)),
                    ),
                  ])
                  |> ignore
                  @bridge.put(object_40809, "text", @bridge.value(5)) |> ignore
                  object_40809
                },
              ]),
            )
            |> ignore
            object_40781
          },
          @bridge.value("{bad"),
        ])
        for item_40846 in @bridge.entries(invalid) {
          let value : @bridge.V = item_40846
          @bridge.wait(() => @bridge.invoke(load.val, [app, value])) |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(
              @bridge.call(app, "get", [@bridge.value("caption-resume-apply")]),
              "disabled",
            ),
            @bridge.value(true),
          ])
          |> ignore
          @bridge.wait(() => {
            @bridge.call(app, "click", [@bridge.value("caption-resume-apply")])
          })
          |> ignore
          @bridge.call(verify, "deepEqual", [
            @bridge.invoke(words, [app]),
            @bridge.list([@bridge.value("First 🌙"), @bridge.value("Second")]),
          ])
          |> ignore
          @bridge.call(verify, "match", [
            @bridge.get(
              @bridge.call(app, "get", [@bridge.value("caption-resume-status")]),
              "textContent",
            ),
            @bridge.construct(@bridge.global("RegExp"), [
              @bridge.value("Could not reopen"),
              @bridge.value(""),
            ]),
          ])
          |> ignore
        }
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "dirty edits and stale previews cannot overwrite current captions",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [])
        let saved : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(draft.val, [app])
        })
        @bridge.put(
          @bridge.get(
            @bridge.get(saved, "cues"),
            @bridge.text(@bridge.value(0)),
          ),
          "text",
          @bridge.value("Incoming"),
        )
        |> ignore
        @bridge.wait(() => @bridge.invoke(load.val, [app, saved])) |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.get(app, "editButtons"),
              @bridge.text(@bridge.value(1)),
            ),
            "emit",
            [@bridge.value("click")],
          )
        })
        |> ignore
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("caption-edit-text")]),
          "value",
          @bridge.value("New local"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-edit-save")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-resume-apply")])
        })
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.invoke(words, [app]),
          @bridge.list([@bridge.value("First 🌙"), @bridge.value("New local")]),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-resume-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("changed after preview"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(load.val, [app, saved])) |> ignore
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("caption-edit-text")]),
          "value",
          @bridge.value("Unsaved"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-resume-apply")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-text")]),
            "value",
          ),
          @bridge.value("Unsaved"),
        ])
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.invoke(words, [app]),
          @bridge.list([@bridge.value("First 🌙"), @bridge.value("New local")]),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(load.val, [app, saved])) |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-resume-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Apply or cancel"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "late reads are ignored after cancel or newer file; interrupted read leaves applied draft intact",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [])
        let saved : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(draft.val, [app])
        })
        @bridge.put(
          @bridge.get(
            @bridge.get(saved, "cues"),
            @bridge.text(@bridge.value(0)),
          ),
          "text",
          @bridge.value("Late"),
        )
        |> ignore
        let mut resolve : @bridge.V = @bridge.missing
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("caption-resume-file")]),
          "files",
          @bridge.list([
            @bridge.object([
              ("size", @bridge.value(100)),
              (
                "text",
                @bridge.value(() => {
                  @bridge.construct(@bridge.global("Promise"), [
                    @bridge.value((r : @bridge.V) => {
                      ({
                        resolve = r
                        resolve
                      })
                      |> ignore
                      @bridge.missing
                    }),
                  ])
                }),
              ),
            ]),
          ]),
        )
        |> ignore
        let pending : @bridge.V = @bridge.call(
          @bridge.call(app, "get", [@bridge.value("caption-resume-file")]),
          "emit",
          [@bridge.value("change")],
        )
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-resume-cancel")])
        })
        |> ignore
        @bridge.invoke(resolve, [
          @bridge.call(@bridge.global("JSON"), "stringify", [saved]),
        ])
        |> ignore
        @bridge.wait(() => pending) |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-resume-apply")]),
            "disabled",
          ),
          @bridge.value(true),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-resume-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("dismissed"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("caption-resume-file")]),
          "files",
          @bridge.list([
            @bridge.object([
              ("size", @bridge.value(100)),
              (
                "text",
                @bridge.value(() => {
                  @bridge.construct(@bridge.global("Promise"), [
                    @bridge.value((r : @bridge.V) => {
                      ({
                        resolve = r
                        resolve
                      })
                      |> ignore
                      @bridge.missing
                    }),
                  ])
                }),
              ),
            ]),
          ]),
        )
        |> ignore
        let old : @bridge.V = @bridge.call(
          @bridge.call(app, "get", [@bridge.value("caption-resume-file")]),
          "emit",
          [@bridge.value("change")],
        )
        let newest : @bridge.V = {
          let object_42658 = @bridge.object([])
          @bridge.call(@bridge.global("Object"), "assign", [object_42658, saved])
          |> ignore
          @bridge.put(
            object_42658,
            "cues",
            @bridge.call(@bridge.get(saved, "cues"), "map", [
              @bridge.value((c : @bridge.V) => {
                let object_42692 = @bridge.object([])
                @bridge.call(@bridge.global("Object"), "assign", [
                  object_42692, c,
                ])
                |> ignore
                @bridge.put(object_42692, "text", @bridge.value("New file"))
                |> ignore
                object_42692
              }),
            ]),
          )
          |> ignore
          object_42658
        }
        @bridge.wait(() => @bridge.invoke(load.val, [app, newest])) |> ignore
        @bridge.invoke(resolve, [
          @bridge.call(@bridge.global("JSON"), "stringify", [saved]),
        ])
        |> ignore
        @bridge.wait(() => old) |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-resume-apply")])
        })
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.invoke(words, [app]),
          @bridge.list([@bridge.value("New file"), @bridge.value("New file")]),
        ])
        |> ignore
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("caption-resume-file")]),
          "files",
          @bridge.list([
            @bridge.object([
              ("size", @bridge.value(100)),
              (
                "text",
                @bridge.value(() => {
                  @bridge.promise(() => {
                    return @bridge.throw_error(
                      @bridge.invoke(@bridge.global("Error"), [
                        @bridge.value("read interrupted"),
                      ]),
                    )
                  })
                }),
              ),
            ]),
          ]),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.call(app, "get", [@bridge.value("caption-resume-file")]),
            "emit",
            [@bridge.value("change")],
          )
        })
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-resume-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("read interrupted"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.invoke(words, [app]),
          @bridge.list([@bridge.value("New file"), @bridge.value("New file")]),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "no-op and size limits; file reading racing applied changes is refused",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [])
        let saved : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(draft.val, [app])
        })
        @bridge.wait(() => @bridge.invoke(load.val, [app, saved])) |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-resume-apply")]),
            "disabled",
          ),
          @bridge.value(true),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-resume-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("0 of 2"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("caption-resume-file")]),
          "files",
          @bridge.list([
            @bridge.object([
              ("size", @bridge.value(16777217)),
              (
                "text",
                @bridge.value(() => {
                  @bridge.promise(() => {
                    return @bridge.throw_error(
                      @bridge.invoke(@bridge.global("Error"), [
                        @bridge.value("must not read"),
                      ]),
                    )
                  })
                }),
              ),
            ]),
          ]),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.call(app, "get", [@bridge.value("caption-resume-file")]),
            "emit",
            [@bridge.value("change")],
          )
        })
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-resume-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("16 MiB"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        let mut resolve : @bridge.V = @bridge.missing
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("caption-resume-file")]),
          "files",
          @bridge.list([
            @bridge.object([
              ("size", @bridge.value(100)),
              (
                "text",
                @bridge.value(() => {
                  @bridge.construct(@bridge.global("Promise"), [
                    @bridge.value((r : @bridge.V) => {
                      ({
                        resolve = r
                        resolve
                      })
                      |> ignore
                      @bridge.missing
                    }),
                  ])
                }),
              ),
            ]),
          ]),
        )
        |> ignore
        let pending : @bridge.V = @bridge.call(
          @bridge.call(app, "get", [@bridge.value("caption-resume-file")]),
          "emit",
          [@bridge.value("change")],
        )
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.get(app, "editButtons"),
              @bridge.text(@bridge.value(0)),
            ),
            "emit",
            [@bridge.value("click")],
          )
        })
        |> ignore
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("caption-edit-text")]),
          "value",
          @bridge.value("Local"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-edit-save")])
        })
        |> ignore
        @bridge.invoke(resolve, [
          @bridge.call(@bridge.global("JSON"), "stringify", [saved]),
        ])
        |> ignore
        @bridge.wait(() => pending) |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-resume-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("changed during file reading"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.invoke(words, [app]),
          @bridge.list([@bridge.value("Local"), @bridge.value("Second")]),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
}
