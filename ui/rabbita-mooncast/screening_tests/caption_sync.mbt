///|
fn caption_sync(harness : @bridge.V) -> Unit {
  let draft : Ref[@bridge.V] = Ref(@bridge.missing)
  let preview : Ref[@bridge.V] = Ref(@bridge.missing)
  let apply : Ref[@bridge.V] = Ref(@bridge.missing)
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
  preview.val = @bridge.value((app : @bridge.V) => {
    @bridge.promise(() => {
      @bridge.wait(() => {
        @bridge.call(app, "click", [@bridge.value("caption-clock-preview")])
      })
      |> ignore
      @bridge.missing
    })
  })
  apply.val = @bridge.value((app : @bridge.V) => {
    @bridge.promise(() => {
      @bridge.wait(() => {
        @bridge.call(app, "click", [@bridge.value("caption-clock-apply")])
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
  let group_44250 : @bridge.V = harness
  let setup : @bridge.V = @bridge.get(group_44250, "setup")
  let cues : @bridge.V = @bridge.list([
    @bridge.object([
      ("start_ms", @bridge.value(500)),
      ("end_ms", @bridge.value(1500)),
      ("text", @bridge.value("First 🌙")),
    ]),
    @bridge.object([
      ("start_ms", @bridge.value(1000)),
      ("end_ms", @bridge.value(2500)),
      ("text", @bridge.value("Overlapping voice")),
    ]),
    @bridge.object([
      ("start_ms", @bridge.value(4000)),
      ("end_ms", @bridge.value(5000)),
      ("text", @bridge.value("Closing")),
    ]),
  ])
  let fixture : @bridge.V = @bridge.value((options : @bridge.V) => {
    @bridge.invoke(setup, [
      {
        let object_44459 = @bridge.object([])
        @bridge.put(object_44459, "data", @bridge.object([("cues", cues)]))
        |> ignore
        @bridge.call(@bridge.global("Object"), "assign", [object_44459, options])
        |> ignore
        object_44459
      },
    ])
  })
  let set : @bridge.V = @bridge.value((
    app : @bridge.V,
    name : @bridge.V,
    value : @bridge.V,
  ) => {
    @bridge.put(
      @bridge.call(app, "get", [
        @bridge.add(@bridge.value("caption-clock-"), name),
      ]),
      "value",
      @bridge.invoke(@bridge.global("String"), [value]),
    )
    |> ignore
    @bridge.missing
  })
  @bridge.invoke(test_value, [
    @bridge.value(
      "offset previews then changes every cue and its player presentation, preserving words and overlap",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [
          @bridge.object([("nativeCaptions", @bridge.value(true))]),
        ])
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(2))
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "paused", @bridge.value(false))
        |> ignore
        @bridge.invoke(set, [app, @bridge.value("offset"), @bridge.value(250)])
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview.val, [app])) |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.call(app, "get", [@bridge.value("caption-clock-list")]),
              "children",
            ),
            "length",
          ),
          @bridge.value(3),
        ])
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.get(
            @bridge.wait(() => @bridge.invoke(draft.val, [app])),
            "cues",
          ),
          cues,
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(apply.val, [app])) |> ignore
        let expected : @bridge.V = @bridge.call(cues, "map", [
          @bridge.value((c : @bridge.V) => {
            let object_45265 = @bridge.object([])
            @bridge.call(@bridge.global("Object"), "assign", [object_45265, c])
            |> ignore
            @bridge.put(
              object_45265,
              "start_ms",
              @bridge.add(@bridge.get(c, "start_ms"), @bridge.value(250)),
            )
            |> ignore
            @bridge.put(
              object_45265,
              "end_ms",
              @bridge.add(@bridge.get(c, "end_ms"), @bridge.value(250)),
            )
            |> ignore
            object_45265
          }),
        ])
        @bridge.call(verify, "deepEqual", [
          @bridge.get(
            @bridge.wait(() => @bridge.invoke(draft.val, [app])),
            "cues",
          ),
          expected,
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
          @bridge.value(0.75),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.call(
                @bridge.get(
                  @bridge.get(app, "cueRows"),
                  @bridge.text(@bridge.value(0)),
                ),
                "querySelector",
                [@bridge.value("[data-seek-ms]")],
              ),
              "dataset",
            ),
            "seekMs",
          ),
          @bridge.value("750"),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "video"), "currentTime"),
          @bridge.value(2),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "video"), "paused"),
          @bridge.value(false),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "video"), "plays"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(apply.val, [app])) |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.get(
            @bridge.wait(() => @bridge.invoke(draft.val, [app])),
            "cues",
          ),
          expected,
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "two captured speech targets correct drift; downloaded result reopens in existing resume workflow",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [])
        @bridge.invoke(set, [
          app,
          @bridge.value("mode"),
          @bridge.value("anchors"),
        ])
        |> ignore
        @bridge.invoke(set, [
          app,
          @bridge.value("source-first"),
          @bridge.value(500),
        ])
        |> ignore
        @bridge.invoke(set, [
          app,
          @bridge.value("source-last"),
          @bridge.value(4500),
        ])
        |> ignore
        @bridge.put(
          @bridge.get(app, "video"),
          "currentTime",
          @bridge.value(0.75),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [
            @bridge.value("caption-clock-capture-first"),
          ])
        })
        |> ignore
        @bridge.put(
          @bridge.get(app, "video"),
          "currentTime",
          @bridge.value(5.15),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [
            @bridge.value("caption-clock-capture-last"),
          ])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [
              @bridge.value("caption-clock-target-first"),
            ]),
            "value",
          ),
          @bridge.value("750"),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [
              @bridge.value("caption-clock-target-last"),
            ]),
            "value",
          ),
          @bridge.value("5150"),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview.val, [app])) |> ignore
        @bridge.wait(() => @bridge.invoke(apply.val, [app])) |> ignore
        let saved : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(draft.val, [app])
        })
        @bridge.call(verify, "deepEqual", [
          @bridge.get(saved, "cues"),
          @bridge.call(cues, "map", [
            @bridge.value((c : @bridge.V) => {
              let object_46328 = @bridge.object([])
              @bridge.call(@bridge.global("Object"), "assign", [object_46328, c])
              |> ignore
              @bridge.put(
                object_46328,
                "start_ms",
                @bridge.add(
                  @bridge.value(750),
                  @bridge.value(
                    @bridge.number(
                      @bridge.value(
                        @bridge.number(@bridge.get(c, "start_ms")) -
                        @bridge.number(@bridge.value(500)),
                      ),
                    ) *
                    @bridge.number(@bridge.value(1.1)),
                  ),
                ),
              )
              |> ignore
              @bridge.put(
                object_46328,
                "end_ms",
                @bridge.add(
                  @bridge.value(750),
                  @bridge.value(
                    @bridge.number(
                      @bridge.value(
                        @bridge.number(@bridge.get(c, "end_ms")) -
                        @bridge.number(@bridge.value(500)),
                      ),
                    ) *
                    @bridge.number(@bridge.value(1.1)),
                  ),
                ),
              )
              |> ignore
              object_46328
            }),
          ]),
        ])
        |> ignore
        let reopened : @bridge.V = @bridge.invoke(fixture, [])
        let raw : @bridge.V = @bridge.call(
          @bridge.global("JSON"),
          "stringify",
          [saved],
        )
        @bridge.put(
          @bridge.call(reopened, "get", [@bridge.value("caption-resume-file")]),
          "files",
          @bridge.list([
            @bridge.object([
              (
                "size",
                @bridge.call(@bridge.global("Buffer"), "byteLength", [raw]),
              ),
              ("text", @bridge.value(() => @bridge.promise(() => raw))),
            ]),
          ]),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.call(reopened, "get", [@bridge.value("caption-resume-file")]),
            "emit",
            [@bridge.value("change")],
          )
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(reopened, "click", [
            @bridge.value("caption-resume-apply"),
          ])
        })
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.get(
            @bridge.wait(() => @bridge.invoke(draft.val, [reopened])),
            "cues",
          ),
          @bridge.get(saved, "cues"),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "clock math matches native Int64 formula including half-up, odd span and bounded large products",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        for
          item_46924 in @bridge.entries(
            @bridge.list([
              @bridge.list([
                @bridge.value(6000),
                @bridge.value(1),
                @bridge.value(2),
                @bridge.list([
                  @bridge.value(0),
                  @bridge.value(0),
                  @bridge.value(2),
                  @bridge.value(3),
                ]),
              ]),
              @bridge.list([
                @bridge.value(6000),
                @bridge.value(1),
                @bridge.value(5),
                @bridge.list([
                  @bridge.value(0),
                  @bridge.value(0),
                  @bridge.value(3),
                  @bridge.value(4),
                ]),
              ]),
              @bridge.list([
                @bridge.value(7200000),
                @bridge.value(1000000),
                @bridge.value(6000000),
                @bridge.list([
                  @bridge.value(0),
                  @bridge.value(0),
                  @bridge.value(7000000),
                  @bridge.value(7100000),
                ]),
              ]),
            ]),
          ) {
          let group_46934 : @bridge.V = item_46924
          let duration : @bridge.V = @bridge.get(group_46934, "0")
          let source : @bridge.V = @bridge.get(group_46934, "1")
          let target : @bridge.V = @bridge.get(group_46934, "2")
          let anchors : @bridge.V = @bridge.get(group_46934, "3")
          let source_cues : @bridge.V = @bridge.list([
            @bridge.object([
              ("start_ms", source),
              ("end_ms", target),
              ("text", @bridge.value("Exact clock")),
            ]),
          ])
          let app : @bridge.V = @bridge.invoke(setup, [
            @bridge.object([
              (
                "data",
                @bridge.object([
                  ("duration_ms", duration),
                  ("cues", source_cues),
                ]),
              ),
            ]),
          ])
          @bridge.invoke(set, [
            app,
            @bridge.value("mode"),
            @bridge.value("anchors"),
          ])
          |> ignore
          @bridge.call(
            @bridge.list([
              @bridge.value("source-first"),
              @bridge.value("target-first"),
              @bridge.value("source-last"),
              @bridge.value("target-last"),
            ]),
            "forEach",
            [
              @bridge.value((key : @bridge.V, i : @bridge.V) => {
                @bridge.invoke(set, [
                  app,
                  key,
                  @bridge.get(anchors, @bridge.text(i)),
                ])
              }),
            ],
          )
          |> ignore
          @bridge.wait(() => @bridge.invoke(preview.val, [app])) |> ignore
          @bridge.wait(() => @bridge.invoke(apply.val, [app])) |> ignore
          // Independently map the two source anchors with exact integer arithmetic.
          let source_a = (anchors.get_with_index(0) : Int32).to_int64()
          let time_a = (anchors.get_with_index(1) : Int32).to_int64()
          let source_b = (anchors.get_with_index(2) : Int32).to_int64()
          let time_b = (anchors.get_with_index(3) : Int32).to_int64()
          let span = source_b - source_a
          let expected = @bridge.value((position : Int32) => {
            ((
              time_a * span +
              (position.to_int64() - source_a) * (time_b - time_a) +
              span / 2L
            ) /
            span).to_int()
          })
          @bridge.call(verify, "deepEqual", [
            @bridge.get(
              @bridge.wait(() => @bridge.invoke(draft.val, [app])),
              "cues",
            ),
            @bridge.list([
              @bridge.object([
                ("start_ms", @bridge.invoke(expected, [source])),
                ("end_ms", @bridge.invoke(expected, [target])),
                ("text", @bridge.value("Exact clock")),
              ]),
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
      "out-of-range mapping and collapsed cue keep all current captions; cancel keeps draft",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [])
        @bridge.invoke(set, [
          app,
          @bridge.value("offset"),
          @bridge.value(-@bridge.number(@bridge.value(501))),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview.val, [app])) |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-clock-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("outside"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(apply.val, [app])) |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.get(
            @bridge.wait(() => @bridge.invoke(draft.val, [app])),
            "cues",
          ),
          cues,
        ])
        |> ignore
        @bridge.invoke(set, [
          app,
          @bridge.value("mode"),
          @bridge.value("anchors"),
        ])
        |> ignore
        @bridge.call(
          @bridge.list([
            @bridge.value("source-first"),
            @bridge.value("target-first"),
            @bridge.value("source-last"),
            @bridge.value("target-last"),
          ]),
          "forEach",
          [
            @bridge.value((key : @bridge.V, i : @bridge.V) => {
              @bridge.invoke(set, [
                app,
                key,
                @bridge.get(
                  @bridge.list([
                    @bridge.value(0),
                    @bridge.value(0),
                    @bridge.value(6000),
                    @bridge.value(1),
                  ]),
                  @bridge.text(i),
                ),
              ])
            }),
          ],
        )
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview.val, [app])) |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-clock-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("shorter than"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(apply.val, [app])) |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.get(
            @bridge.wait(() => @bridge.invoke(draft.val, [app])),
            "cues",
          ),
          cues,
        ])
        |> ignore
        @bridge.invoke(set, [
          app,
          @bridge.value("mode"),
          @bridge.value("offset"),
        ])
        |> ignore
        @bridge.invoke(set, [app, @bridge.value("offset"), @bridge.value(100)])
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview.val, [app])) |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-clock-cancel")])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(apply.val, [app])) |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.get(
            @bridge.wait(() => @bridge.invoke(draft.val, [app])),
            "cues",
          ),
          cues,
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "current editing and subsequent edits require a fresh track proposal",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [])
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
          @bridge.value("Changed"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.call(app, "get", [@bridge.value("caption-edit-text")]),
            "emit",
            [@bridge.value("input")],
          )
        })
        |> ignore
        @bridge.invoke(set, [app, @bridge.value("offset"), @bridge.value(100)])
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview.val, [app])) |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-clock-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("single-caption"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-edit-save")])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(preview.val, [app])) |> ignore
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("caption-edit-text")]),
          "value",
          @bridge.value("Later"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.call(app, "get", [@bridge.value("caption-edit-text")]),
            "emit",
            [@bridge.value("input")],
          )
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-edit-save")])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(apply.val, [app])) |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-clock-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Preview again"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        let saved : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(draft.val, [app])
        })
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(saved, "cues"),
              @bridge.text(@bridge.value(0)),
            ),
            "text",
          ),
          @bridge.value("Later"),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(saved, "cues"),
              @bridge.text(@bridge.value(0)),
            ),
            "start_ms",
          ),
          @bridge.value(500),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
}
