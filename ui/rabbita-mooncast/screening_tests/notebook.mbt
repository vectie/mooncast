///|
fn notebook(harness : @bridge.V) -> Unit {
  let verify : @bridge.V = @bridge.invoke(loader(), [
    @bridge.value("node:assert/strict"),
  ])
  let group_108822 : @bridge.V = @bridge.invoke(loader(), [
    @bridge.value("node:test"),
  ])
  let test_value : @bridge.V = @bridge.get(group_108822, "test")
  let group_108859 : @bridge.V = harness
  let setup : @bridge.V = @bridge.get(group_108859, "setup")
  let script : @bridge.V = @bridge.get(group_108859, "script")
  @bridge.invoke(test_value, [
    @bridge.value(
      "capture a frozen point, edit and cancel text, jump without playback",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => {
          @bridge.call(app, "add", [
            @bridge.value("Check Café 🌱\nA second line."),
          ])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(1),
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
            @bridge.value("00:00:01.234"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(5))
        |> ignore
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
          @bridge.get(@bridge.get(app, "video"), "currentTime"),
          @bridge.value(1.234),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "video"), "plays"),
          @bridge.value(0),
        ])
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
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-text")]),
            "focused",
          ),
        ])
        |> ignore
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("review-text")]),
          "value",
          @bridge.value("Replacement"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-cancel")])
        })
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
              @bridge.text(@bridge.value(1)),
            ),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Café"),
            @bridge.value(""),
          ]),
        ])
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
          @bridge.value("Revised wording"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-save")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(1),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.call(app, "rows", []),
                  @bridge.text(@bridge.value(0)),
                ),
                "children",
              ),
              @bridge.text(@bridge.value(1)),
            ),
            "textContent",
          ),
          @bridge.value("Revised wording"),
        ])
        |> ignore
        let saved : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(saved, "notes"),
              @bridge.text(@bridge.value(0)),
            ),
            "start_ms",
          ),
          @bridge.value(1234),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(saved, "notes"),
              @bridge.text(@bridge.value(0)),
            ),
            "resolved",
          ),
          @bridge.value(false),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "capture marked A–B range, freeze it, resolve/reopen and filter issues",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.put(
          @bridge.get(app, "video"),
          "currentTime",
          @bridge.value(1.25),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("range-start")])
        })
        |> ignore
        @bridge.put(
          @bridge.get(app, "video"),
          "currentTime",
          @bridge.value(3.75),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("range-end")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-range")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("range-clear")])
        })
        |> ignore
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("review-text")]),
          "value",
          @bridge.value("Repair transition"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-save")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "add", [
            @bridge.value("Another issue"),
            @bridge.value(4),
          ])
        })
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
            @bridge.value("Resolved"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("review-filter")]),
          "value",
          @bridge.value("open"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.call(app, "get", [@bridge.value("review-filter")]),
            "emit",
            [@bridge.value("change")],
          )
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(1),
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
              @bridge.text(@bridge.value(1)),
            ),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Another"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("review-filter")]),
          "value",
          @bridge.value("resolved"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.call(app, "get", [@bridge.value("review-filter")]),
            "emit",
            [@bridge.value("change")],
          )
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(1),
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
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(0),
        ])
        |> ignore
        let saved : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(saved, "notes"),
              @bridge.text(@bridge.value(0)),
            ),
            "start_ms",
          ),
          @bridge.value(1250),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(saved, "notes"),
              @bridge.text(@bridge.value(0)),
            ),
            "end_ms",
          ),
          @bridge.value(3750),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(saved, "notes"),
              @bridge.text(@bridge.value(0)),
            ),
            "resolved",
          ),
          @bridge.value(false),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "download, reopen exact notebook and explicitly replace current notes",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let first : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => {
          @bridge.call(first, "add", [@bridge.value("Source note")])
        })
        |> ignore
        let saved : @bridge.V = @bridge.wait(() => {
          @bridge.call(first, "exported", [])
        })
        @bridge.call(verify, "equal", [
          @bridge.get(saved, "contract"),
          @bridge.value("mooncast.screening-notebook.v1"),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(saved, "source"), "media_sha256"),
          @bridge.call(@bridge.value("a"), "repeat", [@bridge.value(64)]),
        ])
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.call(@bridge.global("JSON"), "parse", [
            @bridge.get(@bridge.get(saved, "source"), "plan_json"),
          ]),
          @bridge.get(first, "data"),
        ])
        |> ignore
        let reopened : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => {
          @bridge.call(reopened, "add", [
            @bridge.value("Keep until explicit replace"),
          ])
        })
        |> ignore
        @bridge.wait(() => @bridge.call(reopened, "load", [saved])) |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.call(reopened, "rows", []),
                  @bridge.text(@bridge.value(0)),
                ),
                "children",
              ),
              @bridge.text(@bridge.value(1)),
            ),
            "textContent",
          ),
          @bridge.value("Keep until explicit replace"),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(reopened, "get", [@bridge.value("review-apply")]),
            "disabled",
          ),
          @bridge.value(false),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(reopened, "get", [
              @bridge.value("review-import-status"),
            ]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("replace 1 current notes"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(reopened, "click", [@bridge.value("review-apply")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.call(reopened, "rows", []),
                  @bridge.text(@bridge.value(0)),
                ),
                "children",
              ),
              @bridge.text(@bridge.value(1)),
            ),
            "textContent",
          ),
          @bridge.value("Source note"),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(reopened, "get", [@bridge.value("review-apply")]),
            "disabled",
          ),
          @bridge.value(true),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(reopened, "add", [
            @bridge.value("New note"),
            @bridge.value(2),
          ])
        })
        |> ignore
        let next : @bridge.V = @bridge.wait(() => {
          @bridge.call(reopened, "exported", [])
        })
        @bridge.call(verify, "deepEqual", [
          @bridge.call(@bridge.get(next, "notes"), "map", [
            @bridge.value((note : @bridge.V) => @bridge.get(note, "id")),
          ]),
          @bridge.list([@bridge.value(1), @bridge.value(2)]),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(reopened, "video"), "plays"),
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
      "mismatched media or changed captions/chapter/title cannot replace current notes",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => {
          @bridge.call(app, "add", [@bridge.value("Keep this")])
        })
        |> ignore
        let saved : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        for
          item_112132 in @bridge.entries(
            @bridge.list([
              @bridge.value((value : @bridge.V) => {
                @bridge.put(
                  @bridge.get(value, "source"),
                  "media_sha256",
                  @bridge.call(@bridge.value("b"), "repeat", [@bridge.value(64)]),
                )
              }),
              @bridge.value((value : @bridge.V) => {
                let plan : @bridge.V = @bridge.call(
                  @bridge.global("JSON"),
                  "parse",
                  [@bridge.get(@bridge.get(value, "source"), "plan_json")],
                )
                @bridge.put(plan, "title", @bridge.value("Different cut"))
                |> ignore
                @bridge.put(
                  @bridge.get(value, "source"),
                  "plan_json",
                  @bridge.call(@bridge.global("JSON"), "stringify", [plan]),
                )
                |> ignore
                @bridge.missing
              }),
              @bridge.value((value : @bridge.V) => {
                let plan : @bridge.V = @bridge.call(
                  @bridge.global("JSON"),
                  "parse",
                  [@bridge.get(@bridge.get(value, "source"), "plan_json")],
                )
                @bridge.put(
                  @bridge.get(
                    @bridge.get(plan, "cues"),
                    @bridge.text(@bridge.value(0)),
                  ),
                  "text",
                  @bridge.value("Changed"),
                )
                |> ignore
                @bridge.put(
                  @bridge.get(value, "source"),
                  "plan_json",
                  @bridge.call(@bridge.global("JSON"), "stringify", [plan]),
                )
                |> ignore
                @bridge.missing
              }),
            ]),
          ) {
          let change : @bridge.V = item_112132
          let wrong : @bridge.V = @bridge.invoke(
            @bridge.global("structuredClone"),
            [saved],
          )
          @bridge.invoke(change, [wrong]) |> ignore
          @bridge.wait(() => @bridge.call(app, "load", [wrong])) |> ignore
          @bridge.invoke(verify, [
            @bridge.get(
              @bridge.call(app, "get", [@bridge.value("review-apply")]),
              "disabled",
            ),
          ])
          |> ignore
          @bridge.call(verify, "match", [
            @bridge.get(
              @bridge.call(app, "get", [@bridge.value("review-import-status")]),
              "textContent",
            ),
            @bridge.construct(@bridge.global("RegExp"), [
              @bridge.value("different media or a different screening plan"),
              @bridge.value(""),
            ]),
          ])
          |> ignore
          @bridge.wait(() => {
            @bridge.call(app, "click", [@bridge.value("review-apply")])
          })
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.get(
                    @bridge.call(app, "rows", []),
                    @bridge.text(@bridge.value(0)),
                  ),
                  "children",
                ),
                @bridge.text(@bridge.value(1)),
              ),
              "textContent",
            ),
            @bridge.value("Keep this"),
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
      "late file reads and changes during import never erase newer notes",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => @bridge.call(app, "add", [@bridge.value("Original")]))
        |> ignore
        let saved : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        let mut resolve : @bridge.V = @bridge.missing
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
                    @bridge.value((done : @bridge.V) => {
                      resolve = done
                      resolve
                    }),
                  ])
                }),
              ),
            ]),
          ]),
        )
        |> ignore
        let read : @bridge.V = @bridge.call(
          @bridge.call(app, "get", [@bridge.value("review-file")]),
          "emit",
          [@bridge.value("change")],
        )
        @bridge.wait(() => @bridge.call(app, "add", [@bridge.value("Newer")]))
        |> ignore
        @bridge.invoke(resolve, [
          @bridge.call(@bridge.global("JSON"), "stringify", [saved]),
        ])
        |> ignore
        @bridge.wait(() => read) |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-apply")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(2),
        ])
        |> ignore
        @bridge.wait(() => @bridge.call(app, "load", [saved])) |> ignore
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
          @bridge.call(app, "click", [@bridge.value("review-apply")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(2),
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
            @bridge.value("Resolved"),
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
      "latest file selection wins even when older read finishes last",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => @bridge.call(app, "add", [@bridge.value("Current")]))
        |> ignore
        let saved : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        let mut resolve : @bridge.V = @bridge.missing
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
                    @bridge.value((done : @bridge.V) => {
                      resolve = done
                      resolve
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
        let next : @bridge.V = @bridge.invoke(
          @bridge.global("structuredClone"),
          [saved],
        )
        @bridge.put(
          @bridge.get(
            @bridge.get(next, "notes"),
            @bridge.text(@bridge.value(0)),
          ),
          "text",
          @bridge.value("Latest selected"),
        )
        |> ignore
        @bridge.wait(() => @bridge.call(app, "load", [next])) |> ignore
        @bridge.invoke(resolve, [
          @bridge.call(@bridge.global("JSON"), "stringify", [saved]),
        ])
        |> ignore
        @bridge.wait(() => old) |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-apply")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.call(app, "rows", []),
                  @bridge.text(@bridge.value(0)),
                ),
                "children",
              ),
              @bridge.text(@bridge.value(1)),
            ),
            "textContent",
          ),
          @bridge.value("Latest selected"),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "invalid note data and malformed/oversized files retain current session",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => @bridge.call(app, "add", [@bridge.value("Keep")]))
        |> ignore
        let saved : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        for
          item_114151 in @bridge.entries(
            @bridge.list([
              @bridge.value((n : @bridge.V) => {
                @bridge.put(
                  n,
                  "start_ms",
                  @bridge.value(-@bridge.number(@bridge.value(1))),
                )
              }),
              @bridge.value((n : @bridge.V) => {
                @bridge.put(n, "end_ms", @bridge.value(100))
              }),
              @bridge.value((n : @bridge.V) => {
                @bridge.put(n, "start_ms", @bridge.value(6001))
              }),
              @bridge.value((n : @bridge.V) => {
                @bridge.put(n, "text", @bridge.value(" "))
              }),
              @bridge.value((n : @bridge.V) => {
                @bridge.put(
                  n,
                  "text",
                  @bridge.call(@bridge.value("a"), "repeat", [
                    @bridge.value(2001),
                  ]),
                )
              }),
              @bridge.value((n : @bridge.V) => {
                @bridge.put(n, "resolved", @bridge.value("yes"))
              }),
              @bridge.value((n : @bridge.V) => {
                @bridge.put(n, "id", @bridge.value(0))
              }),
            ]),
          ) {
          let mutate : @bridge.V = item_114151
          let bad : @bridge.V = @bridge.invoke(
            @bridge.global("structuredClone"),
            [saved],
          )
          @bridge.invoke(mutate, [
            @bridge.get(
              @bridge.get(bad, "notes"),
              @bridge.text(@bridge.value(0)),
            ),
          ])
          |> ignore
          @bridge.wait(() => @bridge.call(app, "load", [bad])) |> ignore
          @bridge.invoke(verify, [
            @bridge.get(
              @bridge.call(app, "get", [@bridge.value("review-apply")]),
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
        let duplicate : @bridge.V = @bridge.invoke(
          @bridge.global("structuredClone"),
          [saved],
        )
        @bridge.call(@bridge.get(duplicate, "notes"), "push", [
          {
            let object_114519 = @bridge.object([])
            @bridge.call(@bridge.global("Object"), "assign", [
              object_114519,
              @bridge.get(
                @bridge.get(duplicate, "notes"),
                @bridge.text(@bridge.value(0)),
              ),
            ])
            |> ignore
            object_114519
          },
        ])
        |> ignore
        @bridge.wait(() => @bridge.call(app, "load", [duplicate])) |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-apply")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("review-file")]),
          "files",
          @bridge.list([
            @bridge.object([
              ("size", @bridge.value(10)),
              (
                "text",
                @bridge.value(() => {
                  @bridge.promise(() => @bridge.value("{nope"))
                }),
              ),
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
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-import-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Cannot load notebook"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        let mut read : @bridge.V = @bridge.value(false)
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("review-file")]),
          "files",
          @bridge.list([
            @bridge.object([
              (
                "size",
                @bridge.add(
                  @bridge.value(
                    @bridge.number(
                      @bridge.value(
                        @bridge.number(@bridge.value(64)) *
                        @bridge.number(@bridge.value(1024)),
                      ),
                    ) *
                    @bridge.number(@bridge.value(1024)),
                  ),
                  @bridge.value(1),
                ),
              ),
              (
                "text",
                @bridge.value(() => {
                  @bridge.promise(() => {
                    ({
                      read = @bridge.value(true)
                      read
                    })
                    |> ignore
                    @bridge.missing
                  })
                }),
              ),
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
        @bridge.invoke(verify, [@bridge.value(!@bridge.truth(read))]) |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-import-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("exceeds 64 MiB"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.call(app, "rows", []),
                  @bridge.text(@bridge.value(0)),
                ),
                "children",
              ),
              @bridge.text(@bridge.value(1)),
            ),
            "textContent",
          ),
          @bridge.value("Keep"),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "point needs loaded media and valid text; invalid marks preserve editor",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.put(@bridge.get(app, "video"), "readyState", @bridge.value(0))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-point")])
        })
        |> ignore
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("review-text")]),
          "value",
          @bridge.value("Not anchored"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-save")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "readyState", @bridge.value(1))
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(2))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-point")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-range")])
        })
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("unchanged"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        for
          item_115551 in @bridge.entries(
            @bridge.list([
              @bridge.value(" "),
              @bridge.call(@bridge.value("a"), "repeat", [@bridge.value(2001)]),
              @bridge.value("bad\u0000text"),
            ]),
          ) {
          let text : @bridge.V = item_115551
          @bridge.put(
            @bridge.call(app, "get", [@bridge.value("review-text")]),
            "value",
            text,
          )
          |> ignore
          @bridge.wait(() => {
            @bridge.call(app, "click", [@bridge.value("review-save")])
          })
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(@bridge.call(app, "rows", []), "length"),
            @bridge.value(0),
          ])
          |> ignore
        }
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("review-text")]),
          "value",
          @bridge.value("Valid"),
        )
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(5))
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
              @bridge.text(@bridge.value(0)),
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
      "notebook text is inert DOM text and IDs remain unique after external import",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => {
          @bridge.call(app, "add", [
            @bridge.value("</script><img src=x onerror=alert(1)> & 🌱"),
          ])
        })
        |> ignore
        let mut saved : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        @bridge.put(
          @bridge.get(
            @bridge.get(saved, "notes"),
            @bridge.text(@bridge.value(0)),
          ),
          "id",
          @bridge.value(
            @bridge.number(
              @bridge.get(@bridge.global("Number"), "MAX_SAFE_INTEGER"),
            ) -
            @bridge.number(@bridge.value(1)),
          ),
        )
        |> ignore
        @bridge.wait(() => @bridge.call(app, "load", [saved])) |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-apply")])
        })
        |> ignore
        @bridge.wait(() => @bridge.call(app, "add", [@bridge.value("Second")]))
        |> ignore
        ({
          saved = @bridge.wait(() => @bridge.call(app, "exported", []))
          saved
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(saved, "notes"),
              @bridge.text(@bridge.value(1)),
            ),
            "id",
          ),
          @bridge.value(1),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.call(app, "rows", []),
                  @bridge.text(@bridge.value(0)),
                ),
                "children",
              ),
              @bridge.text(@bridge.value(1)),
            ),
            "textContent",
          ),
          @bridge.value("</script><img src=x onerror=alert(1)> & 🌱"),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(@bridge.get(app, "created"), "some", [
                @bridge.value((node : @bridge.V) => {
                  @bridge.value(
                    @bridge.equal(
                      @bridge.get(node, "tag"),
                      @bridge.value("img"),
                    ),
                  )
                }),
              ]),
            ),
          ),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(
                @bridge.construct(@bridge.global("RegExp"), [
                  @bridge.value("\\.innerHTML\\s*="),
                  @bridge.value(""),
                ]),
                "test",
                [script],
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
  @bridge.invoke(test_value, [
    @bridge.value(
      "download failures keep notes and subsequent downloads revoke older URLs",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => @bridge.call(app, "add", [@bridge.value("Keep")]))
        |> ignore
        @bridge.wait(() => @bridge.call(app, "exported", [])) |> ignore
        @bridge.wait(() => @bridge.call(app, "exported", [])) |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "revoked"), "length"),
          @bridge.value(1),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(app, "downloads"),
              @bridge.text(@bridge.value(0)),
            ),
            "download",
          ),
          @bridge.value("screening-notes.json"),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("check that your browser saved"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        let blocked : @bridge.V = @bridge.invoke(setup, [
          @bridge.object([("downloadError", @bridge.value(true))]),
        ])
        @bridge.wait(() => {
          @bridge.call(blocked, "add", [@bridge.value("Keep on failed save")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(blocked, "click", [@bridge.value("review-download")])
        })
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(blocked, "get", [@bridge.value("review-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("could not download"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(blocked, "rows", []), "length"),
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
      "empty notebook is an explicit reversible-by-file replacement, not acceptance",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => @bridge.call(app, "add", [@bridge.value("Keep")]))
        |> ignore
        let saved : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        @bridge.wait(() => {
          @bridge.call(app, "load", [
            {
              let object_117235 = @bridge.object([])
              @bridge.call(@bridge.global("Object"), "assign", [
                object_117235, saved,
              ])
              |> ignore
              @bridge.put(object_117235, "notes", @bridge.list([])) |> ignore
              object_117235
            },
          ])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(1),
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
        @bridge.wait(() => @bridge.call(app, "load", [saved])) |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-apply")])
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
              @bridge.call(@bridge.global("Reflect"), "has", [
                @bridge.wait(() => @bridge.call(app, "exported", [])),
                @bridge.value("client_acceptance"),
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
      "500-note bound keeps existing feedback and allows editing at capacity",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => @bridge.call(app, "add", [@bridge.value("Seed")]))
        |> ignore
        let saved : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        @bridge.put(
          saved,
          "notes",
          @bridge.call(@bridge.global("Array"), "from", [
            @bridge.object([("length", @bridge.value(500))]),
            @bridge.value((_ : @bridge.V, i : @bridge.V) => {
              let object_117714 = @bridge.object([])
              @bridge.call(@bridge.global("Object"), "assign", [
                object_117714,
                @bridge.get(
                  @bridge.get(saved, "notes"),
                  @bridge.text(@bridge.value(0)),
                ),
              ])
              |> ignore
              @bridge.put(object_117714, "id", @bridge.add(i, @bridge.value(1)))
              |> ignore
              @bridge.put(
                object_117714,
                "text",
                @bridge.add(@bridge.value("Issue "), i),
              )
              |> ignore
              object_117714
            }),
          ]),
        )
        |> ignore
        @bridge.wait(() => @bridge.call(app, "load", [saved])) |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-apply")])
        })
        |> ignore
        @bridge.wait(() => @bridge.call(app, "add", [@bridge.value("Too many")]))
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(500),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("limited to 500"),
            @bridge.value(""),
          ]),
        ])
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
          @bridge.value("Fixed"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-save")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.call(app, "rows", []), "length"),
          @bridge.value(500),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.call(app, "rows", []),
                  @bridge.text(@bridge.value(0)),
                ),
                "children",
              ),
              @bridge.text(@bridge.value(1)),
            ),
            "textContent",
          ),
          @bridge.value("Fixed"),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
}
