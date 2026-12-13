///|
fn caption_replace(harness : @bridge.V) -> Unit {
  let preview : Ref[@bridge.V] = Ref(@bridge.missing)
  preview.val = @bridge.value((
    app : @bridge.V,
    find : @bridge.V,
    value : @bridge.V,
  ) => {
    @bridge.promise(() => {
      @bridge.put(
        @bridge.call(app, "get", [@bridge.value("caption-replace-find")]),
        "value",
        find,
      )
      |> ignore
      @bridge.put(
        @bridge.call(app, "get", [@bridge.value("caption-replace-with")]),
        "value",
        value,
      )
      |> ignore
      @bridge.wait(() => {
        @bridge.call(app, "click", [@bridge.value("caption-replace-preview")])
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
  let group_34572 : @bridge.V = harness
  let setup : @bridge.V = @bridge.get(group_34572, "setup")
  let fixture : @bridge.V = @bridge.value(() => {
    @bridge.invoke(setup, [
      @bridge.object([
        (
          "data",
          @bridge.object([
            (
              "cues",
              @bridge.list([
                @bridge.object([
                  ("start_ms", @bridge.value(0)),
                  ("end_ms", @bridge.value(1000)),
                  ("text", @bridge.value("Moon Moonlight $&")),
                ]),
                @bridge.object([
                  ("start_ms", @bridge.value(1200)),
                  ("end_ms", @bridge.value(2500)),
                  ("text", @bridge.value("moon Moon")),
                ]),
                @bridge.object([
                  ("start_ms", @bridge.value(3000)),
                  ("end_ms", @bridge.value(5000)),
                  ("text", @bridge.value("Unchanged 🌙")),
                ]),
              ]),
            ),
          ]),
        ),
      ]),
    ])
  })
  let wording : @bridge.V = @bridge.value((app : @bridge.V) => {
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
      "preview is nonmutating, all applied cues change literally, timings and supplied data stay intact",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [])
        @bridge.wait(() => {
          @bridge.invoke(preview.val, [
            app,
            @bridge.value("Moon"),
            @bridge.value("$&"),
          ])
        })
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.invoke(wording, [app]),
          @bridge.call(@bridge.get(@bridge.get(app, "data"), "cues"), "map", [
            @bridge.value((c : @bridge.V) => @bridge.get(c, "text")),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.call(app, "get", [@bridge.value("caption-replace-list")]),
              "children",
            ),
            "length",
          ),
          @bridge.value(2),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-replace-apply")])
        })
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.invoke(wording, [app]),
          @bridge.list([
            @bridge.value("$& $&light $&"),
            @bridge.value("moon $&"),
            @bridge.value("Unchanged 🌙"),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-download-json")])
        })
        |> ignore
        let draft : @bridge.V = @bridge.call(@bridge.global("JSON"), "parse", [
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
        @bridge.call(verify, "equal", [
          @bridge.get(draft, "contract"),
          @bridge.value("mooncast.caption-draft.v1"),
        ])
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.call(@bridge.get(draft, "cues"), "map", [
            @bridge.value((c : @bridge.V) => {
              @bridge.list([
                @bridge.get(c, "start_ms"),
                @bridge.get(c, "end_ms"),
              ])
            }),
          ]),
          @bridge.call(@bridge.get(@bridge.get(app, "data"), "cues"), "map", [
            @bridge.value((c : @bridge.V) => {
              @bridge.list([
                @bridge.get(c, "start_ms"),
                @bridge.get(c, "end_ms"),
              ])
            }),
          ]),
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
          @bridge.value("Moon Moonlight $&"),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-download-vtt")])
        })
        |> ignore
        @bridge.call(verify, "match", [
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
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("\\$&amp; \\$&amp;light"),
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
      "hidden matches included; no-match and empty search never apply",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let a : @bridge.V = @bridge.invoke(fixture, [])
        @bridge.put(
          @bridge.call(a, "get", [@bridge.value("search")]),
          "value",
          @bridge.value("Unchanged"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.call(a, "get", [@bridge.value("search")]),
            "emit",
            [@bridge.value("input")],
          )
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(preview.val, [
            a,
            @bridge.value("Moon"),
            @bridge.value("Star"),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(a, "click", [@bridge.value("caption-replace-apply")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.invoke(wording, [a]),
            @bridge.text(@bridge.value(0)),
          ),
          @bridge.value("Star Starlight $&"),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(preview.val, [
            a,
            @bridge.value("absent"),
            @bridge.value("x"),
          ])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(a, "get", [@bridge.value("caption-replace-apply")]),
            "disabled",
          ),
          @bridge.value(true),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(preview.val, [a, @bridge.value(""), @bridge.value("x")])
        })
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(a, "get", [@bridge.value("caption-replace-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("nonempty"),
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
      "invalid resulting captions abort whole preview; delete literal and Unicode work",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let a : @bridge.V = @bridge.invoke(fixture, [])
        @bridge.wait(() => {
          @bridge.invoke(preview.val, [
            a,
            @bridge.value("Moon"),
            @bridge.value("<x>"),
          ])
        })
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(a, "get", [@bridge.value("caption-replace-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Nothing changed"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(a, "get", [@bridge.value("caption-replace-apply")]),
            "disabled",
          ),
          @bridge.value(true),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(preview.val, [
            a,
            @bridge.value("🌙"),
            @bridge.value("🌱"),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(a, "click", [@bridge.value("caption-replace-apply")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.invoke(wording, [a]),
            @bridge.text(@bridge.value(2)),
          ),
          @bridge.value("Unchanged 🌱"),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(preview.val, [
            a,
            @bridge.value(" $&"),
            @bridge.value(""),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(a, "click", [@bridge.value("caption-replace-apply")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.invoke(wording, [a]),
            @bridge.text(@bridge.value(0)),
          ),
          @bridge.value("Moon Moonlight"),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "changed inputs and intervening single-caption changes reject stale preview",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let a : @bridge.V = @bridge.invoke(fixture, [])
        @bridge.wait(() => {
          @bridge.invoke(preview.val, [
            a,
            @bridge.value("Moon"),
            @bridge.value("Star"),
          ])
        })
        |> ignore
        @bridge.put(
          @bridge.call(a, "get", [@bridge.value("caption-replace-with")]),
          "value",
          @bridge.value("Other"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(a, "click", [@bridge.value("caption-replace-apply")])
        })
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(a, "get", [@bridge.value("caption-replace-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Preview again"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(preview.val, [
            a,
            @bridge.value("Moon"),
            @bridge.value("Star"),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.get(a, "editButtons"),
              @bridge.text(@bridge.value(0)),
            ),
            "emit",
            [@bridge.value("click")],
          )
        })
        |> ignore
        @bridge.put(
          @bridge.call(a, "get", [@bridge.value("caption-edit-text")]),
          "value",
          @bridge.value("Changed"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.call(a, "get", [@bridge.value("caption-edit-text")]),
            "emit",
            [@bridge.value("input")],
          )
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(a, "click", [@bridge.value("caption-edit-save")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(a, "click", [@bridge.value("caption-replace-apply")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.invoke(wording, [a]),
            @bridge.text(@bridge.value(0)),
          ),
          @bridge.value("Changed"),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.invoke(wording, [a]),
            @bridge.text(@bridge.value(1)),
          ),
          @bridge.value("moon Moon"),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "unsaved single-caption draft blocks replacement and selected editor refreshes after apply",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let a : @bridge.V = @bridge.invoke(fixture, [])
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.get(a, "editButtons"),
              @bridge.text(@bridge.value(0)),
            ),
            "emit",
            [@bridge.value("click")],
          )
        })
        |> ignore
        @bridge.put(
          @bridge.call(a, "get", [@bridge.value("caption-edit-text")]),
          "value",
          @bridge.value("Draft"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(preview.val, [
            a,
            @bridge.value("Moon"),
            @bridge.value("Star"),
          ])
        })
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(a, "get", [@bridge.value("caption-replace-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Apply or cancel"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(a, "click", [@bridge.value("caption-edit-cancel")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.get(a, "editButtons"),
              @bridge.text(@bridge.value(0)),
            ),
            "emit",
            [@bridge.value("click")],
          )
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(preview.val, [
            a,
            @bridge.value("Moon"),
            @bridge.value("Star"),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(a, "click", [@bridge.value("caption-replace-apply")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(a, "get", [@bridge.value("caption-edit-text")]),
            "value",
          ),
          @bridge.value("Star Starlight $&"),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(a, "get", [@bridge.value("caption-edit-save")]),
            "disabled",
          ),
          @bridge.value(true),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
}
