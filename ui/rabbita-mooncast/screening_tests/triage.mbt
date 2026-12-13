///|
fn triage(harness : @bridge.V) -> Unit {
  let choose : Ref[@bridge.V] = Ref(@bridge.missing)
  let packet : Ref[@bridge.V] = Ref(@bridge.missing)
  choose.val = @bridge.value((
    app : @bridge.V,
    id : @bridge.V,
    value : @bridge.V,
    arg_3 : @bridge.V,
  ) => {
    let event : @bridge.V = @bridge.defaulted(arg_3, () => {
      @bridge.value("change")
    })
    @bridge.promise(() => {
      @bridge.put(@bridge.call(app, "get", [id]), "value", value) |> ignore
      @bridge.wait(() => {
        @bridge.call(@bridge.call(app, "get", [id]), "emit", [event])
      })
      |> ignore
      @bridge.missing
    })
  })
  packet.val = @bridge.value((app : @bridge.V, notes : @bridge.V) => {
    @bridge.promise(() => {
      let value : @bridge.V = @bridge.wait(() => {
        @bridge.call(app, "exported", [])
      })
      @bridge.put(
        value,
        "notes",
        @bridge.call(notes, "map", [
          @bridge.value((note : @bridge.V, index : @bridge.V) => {
            let object_141969 = @bridge.object([])
            @bridge.put(
              object_141969,
              "id",
              @bridge.add(index, @bridge.value(1)),
            )
            |> ignore
            @bridge.put(object_141969, "start_ms", @bridge.value(0)) |> ignore
            @bridge.put(object_141969, "end_ms", @bridge.null_value) |> ignore
            @bridge.put(object_141969, "text", @bridge.value("Issue")) |> ignore
            @bridge.put(object_141969, "resolved", @bridge.value(false))
            |> ignore
            @bridge.call(@bridge.global("Object"), "assign", [
              object_141969, note,
            ])
            |> ignore
            object_141969
          }),
        ]),
      )
      |> ignore
      @bridge.wait(() => @bridge.call(app, "load", [value])) |> ignore
      @bridge.wait(() => {
        @bridge.call(app, "click", [@bridge.value("review-apply")])
      })
      |> ignore
      return value
    })
  })
  let verify : @bridge.V = @bridge.invoke(loader(), [
    @bridge.value("node:assert/strict"),
  ])
  let group_141619 : @bridge.V = @bridge.invoke(loader(), [
    @bridge.value("node:test"),
  ])
  let test_value : @bridge.V = @bridge.get(group_141619, "test")
  let group_141656 : @bridge.V = harness
  let setup : @bridge.V = @bridge.get(group_141656, "setup")
  let texts : @bridge.V = @bridge.value((app : @bridge.V) => {
    @bridge.call(@bridge.call(app, "rows", []), "map", [
      @bridge.value((row : @bridge.V) => {
        @bridge.get(
          @bridge.get(
            @bridge.get(row, "children"),
            @bridge.text(@bridge.value(1)),
          ),
          "textContent",
        )
      }),
    ])
  })
  @bridge.invoke(test_value, [
    @bridge.value(
      "merged feedback can be searched, ordered, traversed, resolved, downloaded and reopened",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => {
          @bridge.call(app, "add", [
            @bridge.value("Late colour"),
            @bridge.value(5),
          ])
        })
        |> ignore
        let incoming : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        @bridge.put(
          incoming,
          "notes",
          @bridge.list([
            @bridge.object([
              ("id", @bridge.value(1)),
              ("start_ms", @bridge.value(2000)),
              ("end_ms", @bridge.null_value),
              ("text", @bridge.value("Early colour")),
              ("resolved", @bridge.value(false)),
            ]),
            @bridge.object([
              ("id", @bridge.value(2)),
              ("start_ms", @bridge.value(3000)),
              ("end_ms", @bridge.null_value),
              ("text", @bridge.value("Sound")),
              ("resolved", @bridge.value(false)),
            ]),
          ]),
        )
        |> ignore
        @bridge.wait(() => @bridge.call(app, "load", [incoming])) |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-merge")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(choose.val, [
            app,
            @bridge.value("review-filter"),
            @bridge.value("open"),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(choose.val, [
            app,
            @bridge.value("review-search"),
            @bridge.value("colour"),
            @bridge.value("input"),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(choose.val, [
            app,
            @bridge.value("review-order"),
            @bridge.value("timeline"),
          ])
        })
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.invoke(texts, [app]),
          @bridge.list([
            @bridge.value("Early colour"),
            @bridge.value("Late colour"),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("2 shown \\/ 3 notes"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-next")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "video"), "currentTime"),
          @bridge.value(2),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.call(
            @bridge.get(
              @bridge.get(
                @bridge.call(app, "rows", []),
                @bridge.text(@bridge.value(0)),
              ),
              "classList",
            ),
            "contains",
            [@bridge.value("current")],
          ),
        ])
        |> ignore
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
        @bridge.call(verify, "deepEqual", [
          @bridge.invoke(texts, [app]),
          @bridge.list([@bridge.value("Late colour")]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-next")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "video"), "currentTime"),
          @bridge.value(5),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-next")]),
            "disabled",
          ),
        ])
        |> ignore
        let saved : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        @bridge.call(verify, "deepEqual", [
          @bridge.call(@bridge.get(saved, "notes"), "map", [
            @bridge.value((n : @bridge.V) => @bridge.get(n, "text")),
          ]),
          @bridge.list([
            @bridge.value("Late colour"),
            @bridge.value("Early colour"),
            @bridge.value("Sound"),
          ]),
        ])
        |> ignore
        let reopened : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => @bridge.call(reopened, "load", [saved])) |> ignore
        @bridge.wait(() => {
          @bridge.call(reopened, "click", [@bridge.value("review-apply")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.wait(() => @bridge.call(reopened, "exported", [])),
                "notes",
              ),
              @bridge.text(@bridge.value(1)),
            ),
            "resolved",
          ),
          @bridge.value(true),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(reopened, "rows", []), "length"),
          @bridge.value(3),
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
      "equal-time issues traverse by local ID, in both directions, without wrapping",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => {
          @bridge.invoke(packet.val, [
            app,
            @bridge.list([
              @bridge.object([
                ("id", @bridge.value(9)),
                ("start_ms", @bridge.value(2000)),
                ("text", @bridge.value("Nine")),
              ]),
              @bridge.object([
                ("id", @bridge.value(3)),
                ("start_ms", @bridge.value(2000)),
                ("text", @bridge.value("Three")),
              ]),
              @bridge.object([
                ("id", @bridge.value(1)),
                ("start_ms", @bridge.value(1000)),
                ("text", @bridge.value("First")),
              ]),
            ]),
          ])
        })
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-previous")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-previous")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "video"), "currentTime"),
          @bridge.value(0),
        ])
        |> ignore
        for
          item_143846 in @bridge.entries(
            @bridge.list([@bridge.value(1), @bridge.value(3), @bridge.value(9)]),
          ) {
          let id : @bridge.V = item_143846
          @bridge.wait(() => {
            @bridge.call(app, "click", [@bridge.value("review-next")])
          })
          |> ignore
          @bridge.call(verify, "match", [
            @bridge.get(
              @bridge.call(app, "get", [@bridge.value("review-navigation")]),
              "textContent",
            ),
            @bridge.construct(@bridge.global("RegExp"), [
              @bridge.add(
                @bridge.add(@bridge.value("Selected issue #"), id),
                @bridge.value(" "),
              ),
            ]),
          ])
          |> ignore
        }
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-next")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-next")])
        })
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-navigation")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("#9 "),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        for
          item_144136 in @bridge.entries(
            @bridge.list([@bridge.value(3), @bridge.value(1)]),
          ) {
          let id : @bridge.V = item_144136
          @bridge.wait(() => {
            @bridge.call(app, "click", [@bridge.value("review-previous")])
          })
          |> ignore
          @bridge.call(verify, "match", [
            @bridge.get(
              @bridge.call(app, "get", [@bridge.value("review-navigation")]),
              "textContent",
            ),
            @bridge.construct(@bridge.global("RegExp"), [
              @bridge.add(
                @bridge.add(@bridge.value("#"), id),
                @bridge.value(" "),
              ),
            ]),
          ])
          |> ignore
        }
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-previous")]),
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
      "chapter scoping uses interval intersection and includes terminal point in final chapter",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [
          @bridge.object([
            (
              "data",
              @bridge.object([
                (
                  "chapters",
                  @bridge.list([
                    @bridge.object([
                      ("start_ms", @bridge.value(1000)),
                      ("title", @bridge.value("First")),
                    ]),
                    @bridge.object([
                      ("start_ms", @bridge.value(3000)),
                      ("title", @bridge.value("Second")),
                    ]),
                  ]),
                ),
              ]),
            ),
          ]),
        ])
        @bridge.wait(() => {
          @bridge.invoke(packet.val, [
            app,
            @bridge.list([
              @bridge.object([
                ("start_ms", @bridge.value(0)),
                ("text", @bridge.value("Prelude")),
              ]),
              @bridge.object([
                ("start_ms", @bridge.value(500)),
                ("end_ms", @bridge.value(1000)),
                ("text", @bridge.value("Ends at first")),
              ]),
              @bridge.object([
                ("start_ms", @bridge.value(1000)),
                ("text", @bridge.value("First point")),
              ]),
              @bridge.object([
                ("start_ms", @bridge.value(2500)),
                ("end_ms", @bridge.value(3500)),
                ("text", @bridge.value("Crosses chapters")),
              ]),
              @bridge.object([
                ("start_ms", @bridge.value(3000)),
                ("text", @bridge.value("Second boundary")),
              ]),
              @bridge.object([
                ("start_ms", @bridge.value(6000)),
                ("text", @bridge.value("End")),
              ]),
            ]),
          ])
        })
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.call(
            @bridge.get(
              @bridge.call(app, "get", [@bridge.value("review-chapter")]),
              "children",
            ),
            "map",
            [@bridge.value((c : @bridge.V) => @bridge.get(c, "textContent"))],
          ),
          @bridge.list([
            @bridge.value("All chapters"),
            @bridge.value("Before first chapter"),
            @bridge.value("1. First"),
            @bridge.value("2. Second"),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(choose.val, [
            app,
            @bridge.value("review-chapter"),
            @bridge.value("1"),
          ])
        })
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.invoke(texts, [app]),
          @bridge.list([
            @bridge.value("Prelude"),
            @bridge.value("Ends at first"),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(choose.val, [
            app,
            @bridge.value("review-chapter"),
            @bridge.value("2"),
          ])
        })
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.invoke(texts, [app]),
          @bridge.list([
            @bridge.value("First point"),
            @bridge.value("Crosses chapters"),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(choose.val, [
            app,
            @bridge.value("review-chapter"),
            @bridge.value("3"),
          ])
        })
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.invoke(texts, [app]),
          @bridge.list([
            @bridge.value("Crosses chapters"),
            @bridge.value("Second boundary"),
            @bridge.value("End"),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-next")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "video"), "currentTime"),
          @bridge.value(2.5),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "chapterless cuts retain all issues and an inert all-chapters scope",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [
          @bridge.object([
            ("data", @bridge.object([("chapters", @bridge.list([]))])),
          ]),
        ])
        @bridge.wait(() => {
          @bridge.call(app, "add", [@bridge.value("At end"), @bridge.value(6)])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.call(app, "get", [@bridge.value("review-chapter")]),
              "children",
            ),
            "length",
          ),
          @bridge.value(1),
        ])
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.invoke(texts, [app]),
          @bridge.list([@bridge.value("At end")]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-next")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "video"), "currentTime"),
          @bridge.value(6),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "search composes with status and chapter filters using literal Unicode text",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [
          @bridge.object([
            (
              "data",
              @bridge.object([
                (
                  "chapters",
                  @bridge.list([
                    @bridge.object([
                      ("start_ms", @bridge.value(0)),
                      ("title", @bridge.value("<img>")),
                    ]),
                    @bridge.object([
                      ("start_ms", @bridge.value(3000)),
                      ("title", @bridge.value("🌱")),
                    ]),
                  ]),
                ),
              ]),
            ),
          ]),
        ])
        @bridge.wait(() => {
          @bridge.invoke(packet.val, [
            app,
            @bridge.list([
              @bridge.object([
                ("start_ms", @bridge.value(1000)),
                ("text", @bridge.value("CAFÉ 🌱 [fix]")),
              ]),
              @bridge.object([
                ("start_ms", @bridge.value(4000)),
                ("text", @bridge.value("Café 🌱 [fix]")),
                ("resolved", @bridge.value(true)),
              ]),
              @bridge.object([
                ("start_ms", @bridge.value(5000)),
                ("text", @bridge.value("Other")),
              ]),
            ]),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(choose.val, [
            app,
            @bridge.value("review-search"),
            @bridge.value("  café 🌱 [fix]  "),
            @bridge.value("input"),
          ])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(2),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(choose.val, [
            app,
            @bridge.value("review-filter"),
            @bridge.value("resolved"),
          ])
        })
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.invoke(texts, [app]),
          @bridge.list([@bridge.value("Café 🌱 [fix]")]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(choose.val, [
            app,
            @bridge.value("review-chapter"),
            @bridge.value("1"),
          ])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-next")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-previous")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(choose.val, [
            app,
            @bridge.value("review-chapter"),
            @bridge.value("2"),
          ])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(1),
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
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "triage and navigation retain a frozen new draft and a pending merge preview",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => {
          @bridge.call(app, "add", [@bridge.value("Late"), @bridge.value(5)])
        })
        |> ignore
        let value : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        @bridge.put(
          value,
          "notes",
          @bridge.list([
            @bridge.object([
              ("id", @bridge.value(1)),
              ("start_ms", @bridge.value(1000)),
              ("end_ms", @bridge.null_value),
              ("text", @bridge.value("Incoming")),
              ("resolved", @bridge.value(false)),
            ]),
          ]),
        )
        |> ignore
        @bridge.wait(() => @bridge.call(app, "load", [value])) |> ignore
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(2))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-point")])
        })
        |> ignore
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("review-text")]),
          "value",
          @bridge.value("Uncommitted"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(choose.val, [
            app,
            @bridge.value("review-order"),
            @bridge.value("timeline"),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(choose.val, [
            app,
            @bridge.value("review-search"),
            @bridge.value("Late"),
            @bridge.value("input"),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-next")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-text")]),
            "value",
          ),
          @bridge.value("Uncommitted"),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-anchor")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("00:00:02.000"),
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
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-text")]),
            "value",
          ),
          @bridge.value("Uncommitted"),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-save")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(
              @bridge.get(
                @bridge.wait(() => @bridge.call(app, "exported", [])),
                "notes",
              ),
              "find",
              [
                @bridge.value((n : @bridge.V) => {
                  @bridge.value(
                    @bridge.equal(
                      @bridge.get(n, "text"),
                      @bridge.value("Uncommitted"),
                    ),
                  )
                }),
              ],
            ),
            "start_ms",
          ),
          @bridge.value(2000),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "editing a saved issue survives filters and navigation and updates its selected anchor",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => {
          @bridge.call(app, "add", [@bridge.value("Early"), @bridge.value(1)])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "add", [@bridge.value("Late"), @bridge.value(5)])
        })
        |> ignore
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
          @bridge.value("Edited early"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-next")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-next")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(choose.val, [
            app,
            @bridge.value("review-search"),
            @bridge.value("Early"),
            @bridge.value("input"),
          ])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-text")]),
            "value",
          ),
          @bridge.value("Edited early"),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-next")])
        })
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(3))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-point")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-save")])
        })
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-navigation")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("00:00:03.000"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        let saved : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        @bridge.call(verify, "deepEqual", [
          @bridge.call(@bridge.get(saved, "notes"), "map", [
            @bridge.value((n : @bridge.V) => @bridge.get(n, "id")),
          ]),
          @bridge.list([@bridge.value(1), @bridge.value(2)]),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(saved, "notes"),
              @bridge.text(@bridge.value(0)),
            ),
            "text",
          ),
          @bridge.value("Edited early"),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(saved, "notes"),
              @bridge.text(@bridge.value(0)),
            ),
            "start_ms",
          ),
          @bridge.value(3000),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "list jumps select an issue, stop repeat, and preserve paused or playing state",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        for
          item_148347 in @bridge.entries(
            @bridge.list([@bridge.value(true), @bridge.value(false)]),
          ) {
          let paused : @bridge.V = item_148347
          let app : @bridge.V = @bridge.invoke(setup, [])
          @bridge.wait(() => {
            @bridge.call(app, "add", [@bridge.value("One"), @bridge.value(1)])
          })
          |> ignore
          @bridge.wait(() => {
            @bridge.call(app, "add", [@bridge.value("Two"), @bridge.value(4)])
          })
          |> ignore
          @bridge.put(
            @bridge.get(app, "video"),
            "currentTime",
            @bridge.value(2),
          )
          |> ignore
          @bridge.wait(() => {
            @bridge.call(app, "click", [@bridge.value("range-start")])
          })
          |> ignore
          @bridge.put(
            @bridge.get(app, "video"),
            "currentTime",
            @bridge.value(3),
          )
          |> ignore
          @bridge.wait(() => {
            @bridge.call(app, "click", [@bridge.value("range-end")])
          })
          |> ignore
          @bridge.wait(() => {
            @bridge.call(app, "click", [@bridge.value("range-repeat")])
          })
          |> ignore
          @bridge.put(@bridge.get(app, "video"), "paused", paused) |> ignore
          @bridge.wait(() => {
            @bridge.call(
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
              "emit",
              [@bridge.value("click")],
            )
          })
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(
              @bridge.get(
                @bridge.call(app, "get", [@bridge.value("range-repeat")]),
                "attrs",
              ),
              @bridge.text(@bridge.value("aria-pressed")),
            ),
            @bridge.value("false"),
          ])
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(@bridge.get(app, "video"), "paused"),
            paused,
          ])
          |> ignore
          @bridge.wait(() => {
            @bridge.call(app, "click", [@bridge.value("review-next")])
          })
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(@bridge.get(app, "video"), "currentTime"),
            @bridge.value(4),
          ])
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(@bridge.get(app, "video"), "plays"),
            @bridge.value(0),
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
      "filter changes restart navigation while order changes preserve selection and notebook bytes",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => {
          @bridge.call(app, "add", [@bridge.value("Late"), @bridge.value(5)])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "add", [@bridge.value("Early"), @bridge.value(1)])
        })
        |> ignore
        let before : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-next")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(choose.val, [
            app,
            @bridge.value("review-order"),
            @bridge.value("timeline"),
          ])
        })
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-navigation")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("#2 "),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.invoke(texts, [app]),
          @bridge.list([@bridge.value("Early"), @bridge.value("Late")]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(choose.val, [
            app,
            @bridge.value("review-filter"),
            @bridge.value("open"),
          ])
        })
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-previous")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-navigation")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("begin at the earliest"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-next")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "video"), "currentTime"),
          @bridge.value(1),
        ])
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.wait(() => @bridge.call(app, "exported", [])),
          before,
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("No changes since the last download request"),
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
      "replacement clears old selected ID and empty matches never seek",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => {
          @bridge.call(app, "add", [@bridge.value("Old"), @bridge.value(1)])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-next")])
        })
        |> ignore
        let value : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        @bridge.put(
          value,
          "notes",
          @bridge.list([
            {
              let object_149906 = @bridge.object([])
              @bridge.call(@bridge.global("Object"), "assign", [
                object_149906,
                @bridge.get(
                  @bridge.get(value, "notes"),
                  @bridge.text(@bridge.value(0)),
                ),
              ])
              |> ignore
              @bridge.put(object_149906, "start_ms", @bridge.value(5000))
              |> ignore
              @bridge.put(object_149906, "text", @bridge.value("Replacement"))
              |> ignore
              object_149906
            },
          ]),
        )
        |> ignore
        @bridge.wait(() => @bridge.call(app, "load", [value])) |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-apply")])
        })
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-navigation")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("begin at the earliest"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-next")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "video"), "currentTime"),
          @bridge.value(5),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(choose.val, [
            app,
            @bridge.value("review-search"),
            @bridge.value("absent"),
            @bridge.value("input"),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-next")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-previous")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "video"), "currentTime"),
          @bridge.value(5),
        ])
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
      "issue navigation waits for metadata through existing seek path without autoplay",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => {
          @bridge.call(app, "add", [@bridge.value("Inspect"), @bridge.value(4)])
        })
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "readyState", @bridge.value(0))
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(0))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-next")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "video"), "currentTime"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("playback-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Loading video"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "readyState", @bridge.value(1))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(@bridge.get(app, "video"), "emit", [
            @bridge.value("loadedmetadata"),
          ])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "video"), "currentTime"),
          @bridge.value(4),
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
}
