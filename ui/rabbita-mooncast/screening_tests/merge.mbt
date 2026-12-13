///|
fn merge(harness : @bridge.V) -> Unit {
  let setup : Ref[@bridge.V] = Ref(@bridge.missing)
  let seed : Ref[@bridge.V] = Ref(@bridge.missing)
  seed.val = @bridge.value((arg_0 : @bridge.V) => {
    let text : @bridge.V = @bridge.defaulted(arg_0, () => {
      @bridge.value("Current issue")
    })
    @bridge.promise(() => {
      let app : @bridge.V = @bridge.invoke(setup.val, [])
      @bridge.wait(() => @bridge.call(app, "add", [text])) |> ignore
      return @bridge.object([
        ("app", app),
        ("base", @bridge.wait(() => @bridge.call(app, "exported", []))),
      ])
    })
  })
  let verify : @bridge.V = @bridge.invoke(loader(), [
    @bridge.value("node:assert/strict"),
  ])
  let group_95809 : @bridge.V = @bridge.invoke(loader(), [
    @bridge.value("node:test"),
  ])
  let test_value : @bridge.V = @bridge.get(group_95809, "test")
  let group_95846 : @bridge.V = harness
  setup.val = @bridge.get(group_95846, "setup")
  let preview : @bridge.V = @bridge.value((app : @bridge.V) => {
    @bridge.call(
      @bridge.call(
        @bridge.get(
          @bridge.call(app, "get", [@bridge.value("review-merge-preview")]),
          "children",
        ),
        "map",
        [@bridge.value((row : @bridge.V) => @bridge.get(row, "textContent"))],
      ),
      "join",
      [@bridge.value("\n")],
    )
  })
  let summary : @bridge.V = @bridge.value((app : @bridge.V) => {
    @bridge.get(
      @bridge.call(app, "get", [@bridge.value("review-import-status")]),
      "textContent",
    )
  })
  let note : @bridge.V = @bridge.value((
    id : @bridge.V,
    text : @bridge.V,
    arg_2 : @bridge.V,
  ) => {
    let extra : @bridge.V = @bridge.defaulted(arg_2, () => @bridge.object([]))
    let object_96077 = @bridge.object([])
    @bridge.put(object_96077, "id", id) |> ignore
    @bridge.put(object_96077, "start_ms", @bridge.value(1234)) |> ignore
    @bridge.put(object_96077, "end_ms", @bridge.null_value) |> ignore
    @bridge.put(object_96077, "text", text) |> ignore
    @bridge.put(object_96077, "resolved", @bridge.value(false)) |> ignore
    @bridge.call(@bridge.global("Object"), "assign", [object_96077, extra])
    |> ignore
    object_96077
  })
  let notebook : @bridge.V = @bridge.value((base : @bridge.V, notes : @bridge.V) => {
    let object_96179 = @bridge.object([])
    @bridge.call(@bridge.global("Object"), "assign", [
      object_96179,
      @bridge.invoke(@bridge.global("structuredClone"), [base]),
    ])
    |> ignore
    @bridge.put(object_96179, "notes", notes) |> ignore
    object_96179
  })
  @bridge.invoke(test_value, [
    @bridge.value(
      "merge two reviewer files into current notes, download and reopen combined notebook",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_96455 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seed.val, [])
        })
        let app : @bridge.V = @bridge.get(group_96455, "app")
        let base : @bridge.V = @bridge.get(group_96455, "base")
        let first : @bridge.V = @bridge.invoke(notebook, [
          base,
          @bridge.list([
            @bridge.invoke(note, [
              @bridge.value(1),
              @bridge.value("First reviewer"),
            ]),
            @bridge.invoke(note, [
              @bridge.value(2),
              @bridge.value("Shared suggestion"),
              @bridge.object([
                ("start_ms", @bridge.value(2000)),
                ("end_ms", @bridge.value(3000)),
              ]),
            ]),
          ]),
        ])
        let second : @bridge.V = @bridge.invoke(notebook, [
          base,
          @bridge.list([
            @bridge.invoke(note, [
              @bridge.value(1),
              @bridge.value("Second reviewer"),
            ]),
            @bridge.invoke(note, [
              @bridge.value(8),
              @bridge.value("Shared suggestion"),
              @bridge.object([
                ("start_ms", @bridge.value(2000)),
                ("end_ms", @bridge.value(3000)),
              ]),
            ]),
          ]),
        ])
        @bridge.wait(() => {
          @bridge.call(app, "loadMany", [@bridge.list([first, second])])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(1),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-apply")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.value(
            !@bridge.truth(
              @bridge.get(
                @bridge.call(app, "get", [@bridge.value("review-merge")]),
                "disabled",
              ),
            ),
          ),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(summary, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("3 additions, 1 exact duplicates skipped"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(preview, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value(
              "Add as #2 from Notebook 1 \\(Reviewer 1.json\\) \\(source #1\\)",
            ),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(preview, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Reviewer 2.json"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.call(app, "rows", []),
                  @bridge.text(@bridge.value(0)),
                ),
                "children",
              ),
              @bridge.text(@bridge.value(0)),
            ),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("#1 ·"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-apply")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(1),
          @bridge.value(
            "multi-file replacement is unavailable even through direct handler invocation",
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-merge")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-merge")])
        })
        |> ignore
        let combined : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        @bridge.call(verify, "deepEqual", [
          @bridge.call(@bridge.get(combined, "notes"), "map", [
            @bridge.value((n : @bridge.V) => @bridge.get(n, "text")),
          ]),
          @bridge.list([
            @bridge.value("Current issue"),
            @bridge.value("First reviewer"),
            @bridge.value("Shared suggestion"),
            @bridge.value("Second reviewer"),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.call(@bridge.get(combined, "notes"), "map", [
            @bridge.value((n : @bridge.V) => @bridge.get(n, "id")),
          ]),
          @bridge.list([
            @bridge.value(1),
            @bridge.value(2),
            @bridge.value(3),
            @bridge.value(4),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.get(combined, "source"),
          @bridge.get(base, "source"),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "video"), "plays"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-merge")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.invoke(preview, [app]),
          @bridge.value(""),
        ])
        |> ignore
        let reopened : @bridge.V = @bridge.invoke(setup.val, [])
        @bridge.wait(() => @bridge.call(reopened, "load", [combined])) |> ignore
        @bridge.wait(() => {
          @bridge.call(reopened, "click", [@bridge.value("review-apply")])
        })
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.get(
            @bridge.wait(() => @bridge.call(reopened, "exported", [])),
            "notes",
          ),
          @bridge.get(combined, "notes"),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "preview names same-ID divergent text, time and status conflicts and keeps both contents",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_98019 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seed.val, [@bridge.value("Same wording")])
        })
        let app : @bridge.V = @bridge.get(group_98019, "app")
        let base : @bridge.V = @bridge.get(group_98019, "base")
        let files : @bridge.V = @bridge.list([
          @bridge.invoke(notebook, [
            base,
            @bridge.list([
              @bridge.invoke(note, [
                @bridge.value(1),
                @bridge.value("Changed wording"),
              ]),
            ]),
          ]),
          @bridge.invoke(notebook, [
            base,
            @bridge.list([
              @bridge.invoke(note, [
                @bridge.value(1),
                @bridge.value("Same wording"),
                @bridge.object([("start_ms", @bridge.value(2000))]),
              ]),
            ]),
          ]),
          @bridge.invoke(notebook, [
            base,
            @bridge.list([
              @bridge.invoke(note, [
                @bridge.value(1),
                @bridge.value("Same wording"),
                @bridge.object([("resolved", @bridge.value(true))]),
              ]),
            ]),
          ]),
        ])
        @bridge.wait(() => @bridge.call(app, "loadMany", [files])) |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(summary, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("3 same-ID content conflicts"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(preview, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value(
              "ID conflict: Notebook 1 \\(Reviewer 1.json\\) #1 differs from Current notebook #1",
            ),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(preview, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value(
              "Keep both distinct contents; the incoming note receives a new local ID",
            ),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(summary, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("1 differing-status additions kept separately"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-merge")])
        })
        |> ignore
        let merged : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(merged, "notes"), "length"),
          @bridge.value(4),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(merged, "notes"),
              @bridge.text(@bridge.value(0)),
            ),
            "resolved",
          ),
          @bridge.value(false),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(merged, "notes"),
              @bridge.text(@bridge.value(3)),
            ),
            "resolved",
          ),
          @bridge.value(true),
        ])
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.call(@bridge.get(merged, "notes"), "map", [
            @bridge.value((n : @bridge.V) => @bridge.get(n, "id")),
          ]),
          @bridge.list([
            @bridge.value(1),
            @bridge.value(2),
            @bridge.value(3),
            @bridge.value(4),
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
      "exact duplicates use content and status rather than IDs; repeat import is a no-op",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_98982 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seed.val, [])
        })
        let app : @bridge.V = @bridge.get(group_98982, "app")
        let base : @bridge.V = @bridge.get(group_98982, "base")
        let file : @bridge.V = @bridge.invoke(notebook, [
          base,
          @bridge.list([
            @bridge.invoke(note, [
              @bridge.value(91),
              @bridge.value("Current issue"),
            ]),
            @bridge.invoke(note, [@bridge.value(3), @bridge.value("Fresh")]),
            @bridge.invoke(note, [@bridge.value(4), @bridge.value("Fresh")]),
          ]),
        ])
        @bridge.wait(() => @bridge.call(app, "load", [file])) |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(summary, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("1 additions, 2 exact duplicates skipped"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-merge")])
        })
        |> ignore
        let once : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        @bridge.wait(() => @bridge.call(app, "load", [file])) |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(summary, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("0 additions, 3 exact duplicates skipped"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-merge")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-merge")])
        })
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.get(
            @bridge.wait(() => @bridge.call(app, "exported", [])),
            "notes",
          ),
          @bridge.get(once, "notes"),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "an exact duplicate with a divergent reused ID exposes the conflict without creating a third note",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_99612 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seed.val, [])
        })
        let app : @bridge.V = @bridge.get(group_99612, "app")
        let base : @bridge.V = @bridge.get(group_99612, "base")
        @bridge.wait(() => {
          @bridge.call(app, "add", [
            @bridge.value("Already here"),
            @bridge.value(2),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "load", [
            @bridge.invoke(notebook, [
              base,
              @bridge.list([
                @bridge.invoke(note, [
                  @bridge.value(1),
                  @bridge.value("Already here"),
                  @bridge.object([("start_ms", @bridge.value(2000))]),
                ]),
              ]),
            ]),
          ])
        })
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(summary, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("0 additions, 1 exact duplicates skipped"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(summary, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("1 same-ID content conflicts"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(preview, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value(
              "exact content already exists and is coalesced; both distinct contents remain",
            ),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-merge")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(2),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "merge preserves an in-progress edit, its anchor and stable local ID",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_100154 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seed.val, [])
        })
        let app : @bridge.V = @bridge.get(group_100154, "app")
        let base : @bridge.V = @bridge.get(group_100154, "base")
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.call(app, "actions", [@bridge.value(0)]),
              @bridge.text(@bridge.value(0)),
            ),
            "emit",
            [@bridge.value("click")],
          )
        })
        |> ignore
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("review-text")]),
          "value",
          @bridge.value("Unsaved revision"),
        )
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(4))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-point")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "load", [
            @bridge.invoke(notebook, [
              base,
              @bridge.list([
                @bridge.invoke(note, [
                  @bridge.value(1),
                  @bridge.value("Incoming"),
                ]),
              ]),
            ]),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-merge")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-text")]),
            "value",
          ),
          @bridge.value("Unsaved revision"),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-anchor")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("00:00:04.000"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-save")]),
            "textContent",
          ),
          @bridge.value("Save note changes"),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-save")])
        })
        |> ignore
        let saved : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        @bridge.call(verify, "deepEqual", [
          @bridge.call(@bridge.get(saved, "notes"), "map", [
            @bridge.value((n : @bridge.V) => {
              @bridge.list([
                @bridge.get(n, "id"),
                @bridge.get(n, "text"),
                @bridge.get(n, "start_ms"),
              ])
            }),
          ]),
          @bridge.list([
            @bridge.list([
              @bridge.value(1),
              @bridge.value("Unsaved revision"),
              @bridge.value(4000),
            ]),
            @bridge.list([
              @bridge.value(2),
              @bridge.value("Incoming"),
              @bridge.value(1234),
            ]),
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
      "merge preserves a new note draft typed after preview and does not autoplay",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_100910 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seed.val, [])
        })
        let app : @bridge.V = @bridge.get(group_100910, "app")
        let base : @bridge.V = @bridge.get(group_100910, "base")
        @bridge.wait(() => {
          @bridge.call(app, "load", [
            @bridge.invoke(notebook, [
              base,
              @bridge.list([
                @bridge.invoke(note, [
                  @bridge.value(7),
                  @bridge.value("Incoming"),
                ]),
              ]),
            ]),
          ])
        })
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(5))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-point")])
        })
        |> ignore
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("review-text")]),
          "value",
          @bridge.value("Draft after preview"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-merge")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-text")]),
            "value",
          ),
          @bridge.value("Draft after preview"),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-save")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.wait(() => @bridge.call(app, "exported", [])),
                "notes",
              ),
              @bridge.text(@bridge.value(2)),
            ),
            "start_ms",
          ),
          @bridge.value(5000),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "video"), "plays"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "cancel preview or a pending read leaves current notes and draft untouched",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_101435 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seed.val, [])
        })
        let app : @bridge.V = @bridge.get(group_101435, "app")
        let base : @bridge.V = @bridge.get(group_101435, "base")
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(2))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-point")])
        })
        |> ignore
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("review-text")]),
          "value",
          @bridge.value("My draft"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "load", [
            @bridge.invoke(notebook, [
              base,
              @bridge.list([
                @bridge.invoke(note, [
                  @bridge.value(8),
                  @bridge.value("Incoming"),
                ]),
              ]),
            ]),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-discard-import")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-merge")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(1),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.invoke(preview, [app]),
          @bridge.value(""),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-text")]),
            "value",
          ),
          @bridge.value("My draft"),
        ])
        |> ignore
        let mut finish : @bridge.V = @bridge.missing
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("review-file")]),
          "files",
          @bridge.list([
            @bridge.object([
              ("size", @bridge.value(100)),
              (
                "text",
                @bridge.value(() => {
                  @bridge.construct(@bridge.global("Promise"), [
                    @bridge.value((resolve : @bridge.V) => {
                      finish = resolve
                      finish
                    }),
                  ])
                }),
              ),
            ]),
          ]),
        )
        |> ignore
        let reading : @bridge.V = @bridge.call(
          @bridge.call(app, "get", [@bridge.value("review-file")]),
          "emit",
          [@bridge.value("change")],
        )
        @bridge.invoke(verify, [
          @bridge.value(
            !@bridge.truth(
              @bridge.get(
                @bridge.call(app, "get", [
                  @bridge.value("review-discard-import"),
                ]),
                "disabled",
              ),
            ),
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-discard-import")])
        })
        |> ignore
        @bridge.invoke(finish, [
          @bridge.call(@bridge.global("JSON"), "stringify", [base]),
        ])
        |> ignore
        @bridge.wait(() => reading) |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-merge")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-apply")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-text")]),
            "value",
          ),
          @bridge.value("My draft"),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(summary, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("discarded"),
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
      "a wrong-cut, malformed or unreadable file rejects the whole selected batch",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_102401 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seed.val, [])
        })
        let app : @bridge.V = @bridge.get(group_102401, "app")
        let base : @bridge.V = @bridge.get(group_102401, "base")
        let good : @bridge.V = @bridge.invoke(notebook, [
          base,
          @bridge.list([
            @bridge.invoke(note, [@bridge.value(1), @bridge.value("Incoming")]),
          ]),
        ])
        let wrong : @bridge.V = @bridge.invoke(
          @bridge.global("structuredClone"),
          [good],
        )
        @bridge.put(
          @bridge.get(wrong, "source"),
          "media_sha256",
          @bridge.call(@bridge.value("b"), "repeat", [@bridge.value(64)]),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "loadMany", [@bridge.list([good, wrong])])
        })
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(summary, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Notebook 2.*different media"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-merge")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.invoke(preview, [app]),
          @bridge.value(""),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-merge")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(1),
        ])
        |> ignore
        for
          item_102792 in @bridge.entries(
            @bridge.list([
              @bridge.value(() => @bridge.promise(() => @bridge.value("{bad"))),
              @bridge.value(() => {
                @bridge.promise(() => {
                  return @bridge.throw_error(
                    @bridge.invoke(@bridge.global("Error"), [
                      @bridge.value("file no longer readable"),
                    ]),
                  )
                })
              }),
            ]),
          ) {
          let text : @bridge.V = item_102792
          @bridge.put(
            @bridge.call(app, "get", [@bridge.value("review-file")]),
            "files",
            @bridge.list([
              @bridge.object([
                ("name", @bridge.value("good.json")),
                ("size", @bridge.value(100)),
                (
                  "text",
                  @bridge.value(() => {
                    @bridge.promise(() => {
                      @bridge.call(@bridge.global("JSON"), "stringify", [good])
                    })
                  }),
                ),
              ]),
              @bridge.object([
                ("name", @bridge.value("broken.json")),
                ("size", @bridge.value(100)),
                ("text", text),
              ]),
            ]),
          )
          |> ignore
          @bridge.wait(() => {
            @bridge.call(
              @bridge.call(app, "get", [@bridge.value("review-file")]),
              "emit",
              [@bridge.value("change")],
            )
          })
          |> ignore
          @bridge.call(verify, "match", [
            @bridge.invoke(summary, [app]),
            @bridge.construct(@bridge.global("RegExp"), [
              @bridge.value("Notebook 2 \\(broken.json\\)"),
              @bridge.value(""),
            ]),
          ])
          |> ignore
          @bridge.call(verify, "match", [
            @bridge.invoke(summary, [app]),
            @bridge.construct(@bridge.global("RegExp"), [
              @bridge.value("no selected file was applied"),
              @bridge.value(""),
            ]),
          ])
          |> ignore
          @bridge.invoke(verify, [
            @bridge.get(
              @bridge.call(app, "get", [@bridge.value("review-merge")]),
              "disabled",
            ),
          ])
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(@bridge.call(app, "rows", []), "length"),
            @bridge.value(1),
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
      "batch bounds reject before reading; capacity blocks merge without partial additions",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_103382 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seed.val, [])
        })
        let app : @bridge.V = @bridge.get(group_103382, "app")
        let base : @bridge.V = @bridge.get(group_103382, "base")
        let mut reads : @bridge.V = @bridge.value(0)
        for
          item_103422 in @bridge.entries(
            @bridge.list([
              @bridge.call(@bridge.global("Array"), "from", [
                @bridge.object([("length", @bridge.value(11))]),
                @bridge.value(() => {
                  @bridge.object([
                    ("size", @bridge.value(1)),
                    (
                      "text",
                      @bridge.value(() => {
                        @bridge.promise(() => {
                          ({
                            let prior = reads
                            ({
                              reads = @bridge.add(reads, @bridge.value(1))
                              reads
                            })
                            |> ignore
                            prior
                          })
                          |> ignore
                          @bridge.missing
                        })
                      }),
                    ),
                  ])
                }),
              ]),
              @bridge.list([
                @bridge.object([
                  (
                    "size",
                    @bridge.value(
                      @bridge.number(
                        @bridge.value(
                          @bridge.number(@bridge.value(40)) *
                          @bridge.number(@bridge.value(1024)),
                        ),
                      ) *
                      @bridge.number(@bridge.value(1024)),
                    ),
                  ),
                  (
                    "text",
                    @bridge.value(() => {
                      @bridge.promise(() => {
                        ({
                          let prior = reads
                          ({
                            reads = @bridge.add(reads, @bridge.value(1))
                            reads
                          })
                          |> ignore
                          prior
                        })
                        |> ignore
                        @bridge.missing
                      })
                    }),
                  ),
                ]),
                @bridge.object([
                  (
                    "size",
                    @bridge.value(
                      @bridge.number(
                        @bridge.value(
                          @bridge.number(@bridge.value(30)) *
                          @bridge.number(@bridge.value(1024)),
                        ),
                      ) *
                      @bridge.number(@bridge.value(1024)),
                    ),
                  ),
                  (
                    "text",
                    @bridge.value(() => {
                      @bridge.promise(() => {
                        ({
                          let prior = reads
                          ({
                            reads = @bridge.add(reads, @bridge.value(1))
                            reads
                          })
                          |> ignore
                          prior
                        })
                        |> ignore
                        @bridge.missing
                      })
                    }),
                  ),
                ]),
              ]),
            ]),
          ) {
          let files : @bridge.V = item_103422
          @bridge.put(
            @bridge.call(app, "get", [@bridge.value("review-file")]),
            "files",
            files,
          )
          |> ignore
          @bridge.wait(() => {
            @bridge.call(
              @bridge.call(app, "get", [@bridge.value("review-file")]),
              "emit",
              [@bridge.value("change")],
            )
          })
          |> ignore
          @bridge.invoke(verify, [
            @bridge.get(
              @bridge.call(app, "get", [@bridge.value("review-merge")]),
              "disabled",
            ),
          ])
          |> ignore
          @bridge.invoke(verify, [
            @bridge.get(
              @bridge.call(app, "get", [@bridge.value("review-apply")]),
              "disabled",
            ),
          ])
          |> ignore
        }
        @bridge.call(verify, "equal", [reads, @bridge.value(0)]) |> ignore
        let full : @bridge.V = @bridge.invoke(notebook, [
          base,
          @bridge.call(@bridge.global("Array"), "from", [
            @bridge.object([("length", @bridge.value(500))]),
            @bridge.value((_ : @bridge.V, i : @bridge.V) => {
              @bridge.invoke(note, [
                @bridge.add(i, @bridge.value(1)),
                @bridge.add(@bridge.value("Incoming "), i),
              ])
            }),
          ]),
        ])
        @bridge.wait(() => @bridge.call(app, "load", [full])) |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(summary, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("501 total notes.*Merge blocked"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-merge")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.value(
            !@bridge.truth(
              @bridge.get(
                @bridge.call(app, "get", [@bridge.value("review-apply")]),
                "disabled",
              ),
            ),
          ),
          @bridge.value("single-file replacement remains an explicit option"),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-merge")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(1),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "capacity is based on distinct combined notes, including deduplication across ten files",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_104299 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seed.val, [])
        })
        let app : @bridge.V = @bridge.get(group_104299, "app")
        let base : @bridge.V = @bridge.get(group_104299, "base")
        let existing : @bridge.V = @bridge.invoke(notebook, [
          base,
          @bridge.call(@bridge.global("Array"), "from", [
            @bridge.object([("length", @bridge.value(499))]),
            @bridge.value((_ : @bridge.V, i : @bridge.V) => {
              @bridge.invoke(note, [
                @bridge.add(i, @bridge.value(1)),
                @bridge.add(@bridge.value("Issue "), i),
              ])
            }),
          ]),
        ])
        @bridge.wait(() => @bridge.call(app, "load", [existing])) |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-apply")])
        })
        |> ignore
        let file : @bridge.V = @bridge.invoke(notebook, [
          base,
          @bridge.list([
            @bridge.invoke(note, [@bridge.value(999), @bridge.value("Issue 0")]),
            @bridge.invoke(note, [
              @bridge.value(1000),
              @bridge.value("Final issue"),
            ]),
          ]),
        ])
        @bridge.wait(() => {
          @bridge.call(app, "loadMany", [
            @bridge.call(@bridge.global("Array"), "from", [
              @bridge.object([("length", @bridge.value(10))]),
              @bridge.value(() => file),
            ]),
          ])
        })
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(summary, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("1 additions, 19 exact duplicates skipped"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.value(
            !@bridge.truth(
              @bridge.get(
                @bridge.call(app, "get", [@bridge.value("review-merge")]),
                "disabled",
              ),
            ),
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-merge")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(500),
        ])
        |> ignore
        @bridge.wait(() => @bridge.call(app, "load", [file])) |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-merge")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(summary, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Nothing new to merge"),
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
      "saved local changes invalidate all merge previews and older asynchronous reads",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_105015 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seed.val, [])
        })
        let app : @bridge.V = @bridge.get(group_105015, "app")
        let base : @bridge.V = @bridge.get(group_105015, "base")
        let incoming : @bridge.V = @bridge.invoke(notebook, [
          base,
          @bridge.list([
            @bridge.invoke(note, [@bridge.value(1), @bridge.value("Incoming")]),
          ]),
        ])
        @bridge.wait(() => @bridge.call(app, "load", [incoming])) |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.call(app, "actions", [@bridge.value(0)]),
              @bridge.text(@bridge.value(1)),
            ),
            "emit",
            [@bridge.value("click")],
          )
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-merge")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(1),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-merge")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.invoke(preview, [app]),
          @bridge.value(""),
        ])
        |> ignore
        let mut finish : @bridge.V = @bridge.missing
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("review-file")]),
          "files",
          @bridge.list([
            @bridge.object([
              ("size", @bridge.value(100)),
              (
                "text",
                @bridge.value(() => {
                  @bridge.construct(@bridge.global("Promise"), [
                    @bridge.value((resolve : @bridge.V) => {
                      finish = resolve
                      finish
                    }),
                  ])
                }),
              ),
            ]),
          ]),
        )
        |> ignore
        let reading : @bridge.V = @bridge.call(
          @bridge.call(app, "get", [@bridge.value("review-file")]),
          "emit",
          [@bridge.value("change")],
        )
        @bridge.wait(() => {
          @bridge.call(app, "add", [@bridge.value("New local note")])
        })
        |> ignore
        @bridge.invoke(finish, [
          @bridge.call(@bridge.global("JSON"), "stringify", [incoming]),
        ])
        |> ignore
        @bridge.wait(() => reading) |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-merge")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(2),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-merge")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "new file selection supersedes a slow multi-file selection without stale preview",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_105766 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seed.val, [])
        })
        let app : @bridge.V = @bridge.get(group_105766, "app")
        let base : @bridge.V = @bridge.get(group_105766, "base")
        let mut finish : @bridge.V = @bridge.missing
        let mut entered : @bridge.V = @bridge.missing
        let second_started : @bridge.V = @bridge.construct(
          @bridge.global("Promise"),
          [
            @bridge.value((resolve : @bridge.V) => {
              entered = resolve
              entered
            }),
          ],
        )
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("review-file")]),
          "files",
          @bridge.list([
            @bridge.object([
              ("size", @bridge.value(100)),
              (
                "text",
                @bridge.value(() => {
                  @bridge.promise(() => {
                    @bridge.call(@bridge.global("JSON"), "stringify", [
                      @bridge.invoke(notebook, [
                        base,
                        @bridge.list([
                          @bridge.invoke(note, [
                            @bridge.value(1),
                            @bridge.value("Old first"),
                          ]),
                        ]),
                      ]),
                    ])
                  })
                }),
              ),
            ]),
            @bridge.object([
              ("size", @bridge.value(100)),
              (
                "text",
                @bridge.value(() => {
                  @bridge.invoke(entered, []) |> ignore
                  return @bridge.construct(@bridge.global("Promise"), [
                    @bridge.value((resolve : @bridge.V) => {
                      finish = resolve
                      finish
                    }),
                  ])
                }),
              ),
            ]),
          ]),
        )
        |> ignore
        let old : @bridge.V = @bridge.call(
          @bridge.call(app, "get", [@bridge.value("review-file")]),
          "emit",
          [@bridge.value("change")],
        )
        @bridge.wait(() => second_started) |> ignore
        @bridge.call(verify, "equal", [
          @bridge.value(@bridge.kind(finish)),
          @bridge.value("function"),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "load", [
            @bridge.invoke(notebook, [
              base,
              @bridge.list([
                @bridge.invoke(note, [@bridge.value(1), @bridge.value("Latest")]),
              ]),
            ]),
          ])
        })
        |> ignore
        @bridge.invoke(finish, [
          @bridge.call(@bridge.global("JSON"), "stringify", [
            @bridge.invoke(notebook, [
              base,
              @bridge.list([
                @bridge.invoke(note, [
                  @bridge.value(1),
                  @bridge.value("Old second"),
                ]),
              ]),
            ]),
          ]),
        ])
        |> ignore
        @bridge.wait(() => old) |> ignore
        @bridge.invoke(verify, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(@bridge.invoke(preview, [app]), "includes", [
                @bridge.value("Old first"),
              ]),
            ),
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-merge")])
        })
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.call(
            @bridge.get(
              @bridge.wait(() => @bridge.call(app, "exported", [])),
              "notes",
            ),
            "map",
            [@bridge.value((n : @bridge.V) => @bridge.get(n, "text"))],
          ),
          @bridge.list([@bridge.value("Current issue"), @bridge.value("Latest")]),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "merge preserves existing duplicate notes and pre-merge download restores via explicit replacement",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_106600 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seed.val, [])
        })
        let app : @bridge.V = @bridge.get(group_106600, "app")
        let base : @bridge.V = @bridge.get(group_106600, "base")
        @bridge.wait(() => {
          @bridge.call(app, "add", [@bridge.value("Current issue")])
        })
        |> ignore
        let before : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        @bridge.wait(() => {
          @bridge.call(app, "load", [
            @bridge.invoke(notebook, [
              base,
              @bridge.list([
                @bridge.invoke(note, [
                  @bridge.value(99),
                  @bridge.value("Current issue"),
                ]),
                @bridge.invoke(note, [
                  @bridge.value(100),
                  @bridge.value("Incoming"),
                ]),
              ]),
            ]),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-merge")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(3),
        ])
        |> ignore
        @bridge.wait(() => @bridge.call(app, "load", [before])) |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(3),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-apply")])
        })
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.get(
            @bridge.wait(() => @bridge.call(app, "exported", [])),
            "notes",
          ),
          @bridge.get(before, "notes"),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "empty notebook batches never erase current notes; one empty notebook can explicitly replace",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_107123 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seed.val, [])
        })
        let app : @bridge.V = @bridge.get(group_107123, "app")
        let base : @bridge.V = @bridge.get(group_107123, "base")
        let empty : @bridge.V = @bridge.invoke(notebook, [
          base,
          @bridge.list([]),
        ])
        @bridge.wait(() => {
          @bridge.call(app, "loadMany", [@bridge.list([empty, empty])])
        })
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-merge")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-apply")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-merge")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-apply")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(1),
        ])
        |> ignore
        @bridge.wait(() => @bridge.call(app, "load", [empty])) |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-merge")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.value(
            !@bridge.truth(
              @bridge.get(
                @bridge.call(app, "get", [@bridge.value("review-apply")]),
                "disabled",
              ),
            ),
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-apply")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "preview treats filename and Unicode feedback as inert exact text",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_107680 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seed.val, [])
        })
        let app : @bridge.V = @bridge.get(group_107680, "app")
        let base : @bridge.V = @bridge.get(group_107680, "base")
        let words : @bridge.V = @bridge.value(
          "Café 🌱\n</script><img src=x onerror=alert(1)>",
        )
        let incoming : @bridge.V = @bridge.invoke(notebook, [
          base,
          @bridge.list([
            @bridge.invoke(note, [@bridge.value(1), words]),
            @bridge.invoke(note, [
              @bridge.value(2),
              @bridge.add(words, @bridge.value(" ")),
            ]),
          ]),
        ])
        let raw : @bridge.V = @bridge.call(
          @bridge.global("JSON"),
          "stringify",
          [incoming],
        )
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("review-file")]),
          "files",
          @bridge.list([
            @bridge.object([
              ("name", @bridge.value("<img src=x>.json")),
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
            @bridge.call(app, "get", [@bridge.value("review-file")]),
            "emit",
            [@bridge.value("change")],
          )
        })
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(preview, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("<img src=x>.json"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.call(@bridge.invoke(preview, [app]), "includes", [words]),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(summary, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("2 additions, 0 exact duplicates skipped"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(@bridge.get(app, "created"), "some", [
                @bridge.value((n : @bridge.V) => {
                  @bridge.value(
                    @bridge.equal(@bridge.get(n, "tag"), @bridge.value("img")),
                  )
                }),
              ]),
            ),
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-merge")])
        })
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.call(
            @bridge.call(
              @bridge.get(
                @bridge.wait(() => @bridge.call(app, "exported", [])),
                "notes",
              ),
              "slice",
              [@bridge.value(1)],
            ),
            "map",
            [@bridge.value((n : @bridge.V) => @bridge.get(n, "text"))],
          ),
          @bridge.list([words, @bridge.add(words, @bridge.value(" "))]),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "a selected notebook cannot reuse IDs within itself even though cross-file conflicts are mergeable",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_108480 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seed.val, [])
        })
        let app : @bridge.V = @bridge.get(group_108480, "app")
        let base : @bridge.V = @bridge.get(group_108480, "base")
        @bridge.wait(() => {
          @bridge.call(app, "loadMany", [
            @bridge.list([
              @bridge.invoke(notebook, [
                base,
                @bridge.list([
                  @bridge.invoke(note, [
                    @bridge.value(1),
                    @bridge.value("Valid"),
                  ]),
                ]),
              ]),
              @bridge.invoke(notebook, [
                base,
                @bridge.list([
                  @bridge.invoke(note, [@bridge.value(1), @bridge.value("One")]),
                  @bridge.invoke(note, [@bridge.value(1), @bridge.value("Two")]),
                ]),
              ]),
            ]),
          ])
        })
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(summary, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Notebook 2.*invalid ID"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-merge")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(1),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
}
