///|
fn history(harness : @bridge.V) -> Unit {
  let notes : Ref[@bridge.V] = Ref(@bridge.missing)
  let test_value : @bridge.V = @bridge.invoke(loader(), [
    @bridge.value("node:test"),
  ])
  let verify : @bridge.V = @bridge.invoke(loader(), [
    @bridge.value("node:assert/strict"),
  ])
  let fs : @bridge.V = @bridge.invoke(loader(), [@bridge.value("node:fs")])
  let path : @bridge.V = @bridge.invoke(loader(), [@bridge.value("node:path")])
  let os : @bridge.V = @bridge.invoke(loader(), [@bridge.value("node:os")])
  let group_87032 : @bridge.V = harness
  let setup : @bridge.V = @bridge.get(group_87032, "setup")
  let html : @bridge.V = @bridge.call(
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
    item_87166 in @bridge.entries(
      @bridge.list([@bridge.value("review-undo"), @bridge.value("review-redo")]),
    ) {
    let id : @bridge.V = item_87166
    @bridge.call(verify, "match", [
      html,
      @bridge.construct(@bridge.global("RegExp"), [
        @bridge.add(
          @bridge.add(@bridge.value("id=\""), id),
          @bridge.value("\"[^>]*disabled"),
        ),
      ]),
    ])
    |> ignore
  }
  @bridge.call(verify, "match", [
    html,
    @bridge.construct(@bridge.global("RegExp"), [
      @bridge.value("id=\"review-history-status\" role=\"status\""),
      @bridge.value(""),
    ]),
  ])
  |> ignore
  let undo : @bridge.V = @bridge.value((h : @bridge.V) => {
    @bridge.call(h, "click", [@bridge.value("review-undo")])
  })
  let redo : @bridge.V = @bridge.value((h : @bridge.V) => {
    @bridge.call(h, "click", [@bridge.value("review-redo")])
  })
  notes.val = @bridge.value((h : @bridge.V) => {
    @bridge.promise(() => {
      @bridge.get(@bridge.wait(() => @bridge.call(h, "exported", [])), "notes")
    })
  })
  let clone : @bridge.V = @bridge.value((value : @bridge.V) => {
    @bridge.call(@bridge.global("JSON"), "parse", [
      @bridge.call(@bridge.global("JSON"), "stringify", [value]),
    ])
  })
  @bridge.invoke(test_value, [
    @bridge.value(
      "add, edit and status changes undo and redo as exact notebook snapshots",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let h : @bridge.V = @bridge.invoke(setup, [])
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(h, "get", [@bridge.value("review-undo")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(h, "get", [@bridge.value("review-redo")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(h, "add", [
            @bridge.value("Original 月"),
            @bridge.value(1.125),
          ])
        })
        |> ignore
        let initial : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(notes.val, [h])
        })
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.call(h, "actions", [@bridge.value(0)]),
              @bridge.text(@bridge.value(0)),
            ),
            "emit",
            [@bridge.value("click")],
          )
        })
        |> ignore
        @bridge.put(
          @bridge.call(h, "get", [@bridge.value("review-text")]),
          "value",
          @bridge.value("Revised\n<script>"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(h, "click", [@bridge.value("review-save")])
        })
        |> ignore
        let edited : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(notes.val, [h])
        })
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.call(h, "actions", [@bridge.value(0)]),
              @bridge.text(@bridge.value(1)),
            ),
            "emit",
            [@bridge.value("click")],
          )
        })
        |> ignore
        let resolved : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(notes.val, [h])
        })
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(resolved, @bridge.text(@bridge.value(0))),
            "resolved",
          ),
          @bridge.value(true),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(undo, [h])) |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.wait(() => @bridge.invoke(notes.val, [h])),
          edited,
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(undo, [h])) |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.wait(() => @bridge.invoke(notes.val, [h])),
          initial,
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(undo, [h])) |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.wait(() => @bridge.invoke(notes.val, [h])),
          @bridge.list([]),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(redo, [h])) |> ignore
        @bridge.wait(() => @bridge.invoke(redo, [h])) |> ignore
        @bridge.wait(() => @bridge.invoke(redo, [h])) |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.wait(() => @bridge.invoke(notes.val, [h])),
          resolved,
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(h, "get", [@bridge.value("review-redo")]),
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
      "a new saved change branches from undo and discards only the redo future",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let h : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => @bridge.call(h, "add", [@bridge.value("A")]))
        |> ignore
        @bridge.wait(() => @bridge.call(h, "add", [@bridge.value("B")]))
        |> ignore
        @bridge.wait(() => @bridge.invoke(undo, [h])) |> ignore
        @bridge.wait(() => @bridge.call(h, "add", [@bridge.value("C")]))
        |> ignore
        @bridge.wait(() => @bridge.invoke(redo, [h])) |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.call(
            @bridge.wait(() => @bridge.invoke(notes.val, [h])),
            "map",
            [@bridge.value((n : @bridge.V) => @bridge.get(n, "text"))],
          ),
          @bridge.list([@bridge.value("A"), @bridge.value("C")]),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(h, "get", [@bridge.value("review-redo")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(undo, [h])) |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.call(
            @bridge.wait(() => @bridge.invoke(notes.val, [h])),
            "map",
            [@bridge.value((n : @bridge.V) => @bridge.get(n, "text"))],
          ),
          @bridge.list([@bridge.value("A")]),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "same-ID merge conflict is one reversible step and keeps both distinct notes",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let h : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => @bridge.call(h, "add", [@bridge.value("Local")]))
        |> ignore
        let before : @bridge.V = @bridge.wait(() => {
          @bridge.call(h, "exported", [])
        })
        let incoming : @bridge.V = @bridge.invoke(clone, [before])
        @bridge.put(
          @bridge.get(
            @bridge.get(incoming, "notes"),
            @bridge.text(@bridge.value(0)),
          ),
          "text",
          @bridge.value("Reviewer different text"),
        )
        |> ignore
        @bridge.wait(() => @bridge.call(h, "load", [incoming])) |> ignore
        @bridge.wait(() => {
          @bridge.call(h, "click", [@bridge.value("review-merge")])
        })
        |> ignore
        let merged : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(notes.val, [h])
        })
        @bridge.call(verify, "equal", [
          @bridge.get(merged, "length"),
          @bridge.value(2),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(merged, @bridge.text(@bridge.value(0))), "id"),
          @bridge.value(1),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(merged, @bridge.text(@bridge.value(1))), "id"),
          @bridge.value(2),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(h, "get", [@bridge.value("review-undo")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Merge notebooks"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(undo, [h])) |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.wait(() => @bridge.invoke(notes.val, [h])),
          @bridge.get(before, "notes"),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(h, "get", [@bridge.value("review-merge")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(redo, [h])) |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.wait(() => @bridge.invoke(notes.val, [h])),
          merged,
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "explicit empty replacement can recover the entire previous notebook",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let h : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => @bridge.call(h, "add", [@bridge.value("Keep me")]))
        |> ignore
        let before : @bridge.V = @bridge.wait(() => {
          @bridge.call(h, "exported", [])
        })
        @bridge.wait(() => {
          @bridge.call(h, "load", [
            {
              let object_89640 = @bridge.object([])
              @bridge.call(@bridge.global("Object"), "assign", [
                object_89640, before,
              ])
              |> ignore
              @bridge.put(object_89640, "notes", @bridge.list([])) |> ignore
              object_89640
            },
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(h, "click", [@bridge.value("review-apply")])
        })
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.wait(() => @bridge.invoke(notes.val, [h])),
          @bridge.list([]),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(undo, [h])) |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.wait(() => @bridge.invoke(notes.val, [h])),
          @bridge.get(before, "notes"),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(redo, [h])) |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.wait(() => @bridge.invoke(notes.val, [h])),
          @bridge.list([]),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value("selected notebook revision application is atomic in history"),
    @bridge.value(() => {
      @bridge.promise(() => {
        let h : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => @bridge.call(h, "add", [@bridge.value("Current")]))
        |> ignore
        let before : @bridge.V = @bridge.wait(() => {
          @bridge.call(h, "exported", [])
        })
        let incoming : @bridge.V = @bridge.invoke(clone, [before])
        @bridge.put(
          @bridge.get(
            @bridge.get(incoming, "notes"),
            @bridge.text(@bridge.value(0)),
          ),
          "text",
          @bridge.value("Incoming"),
        )
        |> ignore
        @bridge.put(
          @bridge.get(
            @bridge.get(incoming, "notes"),
            @bridge.text(@bridge.value(0)),
          ),
          "start_ms",
          @bridge.value(2500),
        )
        |> ignore
        @bridge.wait(() => @bridge.call(h, "load", [incoming])) |> ignore
        @bridge.wait(() => {
          @bridge.call(h, "click", [@bridge.value("review-revision-open")])
        })
        |> ignore
        let choice : @bridge.V = @bridge.get(
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.get(
                    @bridge.call(h, "get", [
                      @bridge.value("review-revision-list"),
                    ]),
                    "children",
                  ),
                  @bridge.text(@bridge.value(0)),
                ),
                "children",
              ),
              @bridge.text(@bridge.value(0)),
            ),
            "children",
          ),
          @bridge.text(@bridge.value(0)),
        )
        @bridge.put(choice, "checked", @bridge.value(true)) |> ignore
        @bridge.wait(() => {
          @bridge.call(choice, "emit", [@bridge.value("change")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(h, "click", [@bridge.value("review-revision-apply")])
        })
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.wait(() => @bridge.invoke(notes.val, [h])),
          @bridge.get(incoming, "notes"),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(undo, [h])) |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.wait(() => @bridge.invoke(notes.val, [h])),
          @bridge.get(before, "notes"),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(h, "get", [@bridge.value("review-revision-panel")]),
            "hidden",
          ),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(redo, [h])) |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.wait(() => @bridge.invoke(notes.val, [h])),
          @bridge.get(incoming, "notes"),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "uncommitted new and existing-note drafts block history without discarding text or anchors",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let h : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => @bridge.call(h, "add", [@bridge.value("A")]))
        |> ignore
        @bridge.wait(() => @bridge.call(h, "add", [@bridge.value("B")]))
        |> ignore
        @bridge.put(@bridge.get(h, "video"), "currentTime", @bridge.value(4))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(h, "click", [@bridge.value("review-point")])
        })
        |> ignore
        @bridge.put(
          @bridge.call(h, "get", [@bridge.value("review-text")]),
          "value",
          @bridge.value("Uncommitted"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.call(h, "get", [@bridge.value("review-text")]),
            "emit",
            [@bridge.value("input")],
          )
        })
        |> ignore
        let anchor : @bridge.V = @bridge.get(
          @bridge.call(h, "get", [@bridge.value("review-anchor")]),
          "textContent",
        )
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(h, "get", [@bridge.value("review-undo")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(undo, [h])) |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.wait(() => @bridge.invoke(notes.val, [h])),
            "length",
          ),
          @bridge.value(2),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(h, "get", [@bridge.value("review-text")]),
            "value",
          ),
          @bridge.value("Uncommitted"),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(h, "get", [@bridge.value("review-anchor")]),
            "textContent",
          ),
          anchor,
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(h, "click", [@bridge.value("review-cancel")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.call(h, "actions", [@bridge.value(0)]),
              @bridge.text(@bridge.value(0)),
            ),
            "emit",
            [@bridge.value("click")],
          )
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(undo, [h])) |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.wait(() => @bridge.invoke(notes.val, [h])),
            "length",
          ),
          @bridge.value(2),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(h, "get", [@bridge.value("review-text")]),
            "value",
          ),
          @bridge.value("A"),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(h, "click", [@bridge.value("review-cancel")])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(undo, [h])) |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.wait(() => @bridge.invoke(notes.val, [h])),
            "length",
          ),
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
      "undo invalidates a pending asynchronous notebook read and visible revision selections",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let h : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => @bridge.call(h, "add", [@bridge.value("A")]))
        |> ignore
        @bridge.wait(() => @bridge.call(h, "add", [@bridge.value("B")]))
        |> ignore
        let incoming : @bridge.V = @bridge.wait(() => {
          @bridge.call(h, "exported", [])
        })
        let mut finish : @bridge.V = @bridge.missing
        @bridge.put(
          @bridge.call(h, "get", [@bridge.value("review-file")]),
          "files",
          @bridge.list([
            @bridge.object([
              ("name", @bridge.value("late.json")),
              ("size", @bridge.value(100)),
              (
                "text",
                @bridge.value(() => {
                  @bridge.construct(@bridge.global("Promise"), [
                    @bridge.value((r : @bridge.V) => {
                      finish = r
                      finish
                    }),
                  ])
                }),
              ),
            ]),
          ]),
        )
        |> ignore
        let read : @bridge.V = @bridge.call(
          @bridge.call(h, "get", [@bridge.value("review-file")]),
          "emit",
          [@bridge.value("change")],
        )
        @bridge.wait(() => @bridge.invoke(undo, [h])) |> ignore
        @bridge.invoke(finish, [
          @bridge.call(@bridge.global("JSON"), "stringify", [incoming]),
        ])
        |> ignore
        @bridge.wait(() => read) |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(h, "get", [@bridge.value("review-apply")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(h, "get", [@bridge.value("review-revision-open")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.call(
            @bridge.wait(() => @bridge.invoke(notes.val, [h])),
            "map",
            [@bridge.value((n : @bridge.V) => @bridge.get(n, "text"))],
          ),
          @bridge.list([@bridge.value("A")]),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "history preserves triage, playback and repeat range without seeking or autoplay",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let h : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => {
          @bridge.call(h, "add", [@bridge.value("A"), @bridge.value(1)])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(h, "add", [@bridge.value("B"), @bridge.value(2)])
        })
        |> ignore
        @bridge.put(@bridge.get(h, "video"), "currentTime", @bridge.value(1))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(h, "click", [@bridge.value("range-start")])
        })
        |> ignore
        @bridge.put(@bridge.get(h, "video"), "currentTime", @bridge.value(4))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(h, "click", [@bridge.value("range-end")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(h, "click", [@bridge.value("range-repeat")])
        })
        |> ignore
        @bridge.put(@bridge.get(h, "video"), "paused", @bridge.value(false))
        |> ignore
        @bridge.put(@bridge.get(h, "video"), "currentTime", @bridge.value(3))
        |> ignore
        @bridge.put(
          @bridge.call(h, "get", [@bridge.value("review-search")]),
          "value",
          @bridge.value("A"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.call(h, "get", [@bridge.value("review-search")]),
            "emit",
            [@bridge.value("input")],
          )
        })
        |> ignore
        let range : @bridge.V = @bridge.get(
          @bridge.call(h, "get", [@bridge.value("range-status")]),
          "textContent",
        )
        @bridge.wait(() => @bridge.invoke(undo, [h])) |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(h, "video"), "currentTime"),
          @bridge.value(3),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(h, "video"), "paused"),
          @bridge.value(false),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(h, "video"), "plays"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(h, "get", [@bridge.value("range-status")]),
            "textContent",
          ),
          range,
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(h, "get", [@bridge.value("review-search")]),
            "value",
          ),
          @bridge.value("A"),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "history retains at most twenty undo steps and no-op save does not create a step",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let h : @bridge.V = @bridge.invoke(setup, [])
        for i = @bridge.value(0)
            @bridge.truth(
             @bridge.value(
               @bridge.number(i) < @bridge.number(@bridge.value(25)),
             ),
           )
            i = @bridge.add(i, @bridge.value(1)) {
          @bridge.wait(() => {
            @bridge.call(h, "add", [@bridge.add(@bridge.value("Note "), i)])
          })
          |> ignore
        }
        for i = @bridge.value(0)
            @bridge.truth(
             @bridge.value(
               @bridge.number(i) < @bridge.number(@bridge.value(25)),
             ),
           )
            i = @bridge.add(i, @bridge.value(1)) {
          @bridge.wait(() => @bridge.invoke(undo, [h])) |> ignore
        }
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.wait(() => @bridge.invoke(notes.val, [h])),
            "length",
          ),
          @bridge.value(5),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(h, "get", [@bridge.value("review-undo")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(redo, [h])) |> ignore
        let status : @bridge.V = @bridge.get(
          @bridge.call(h, "get", [@bridge.value("review-history-status")]),
          "textContent",
        )
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.call(h, "actions", [@bridge.value(0)]),
              @bridge.text(@bridge.value(0)),
            ),
            "emit",
            [@bridge.value("click")],
          )
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(h, "click", [@bridge.value("review-save")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(h, "get", [@bridge.value("review-history-status")]),
            "textContent",
          ),
          status,
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.value(
            !@bridge.truth(
              @bridge.get(
                @bridge.call(h, "get", [@bridge.value("review-redo")]),
                "disabled",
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
      "restored state downloads and reopens, while earlier downloaded files stay unchanged",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let h : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => @bridge.call(h, "add", [@bridge.value("First")]))
        |> ignore
        @bridge.wait(() => @bridge.call(h, "add", [@bridge.value("Second")]))
        |> ignore
        let before : @bridge.V = @bridge.wait(() => {
          @bridge.call(h, "exported", [])
        })
        let old_blob : @bridge.V = @bridge.get(
          @bridge.call(@bridge.get(h, "downloads"), "at", [
            @bridge.value(-@bridge.number(@bridge.value(1))),
          ]),
          "blob",
        )
        @bridge.wait(() => @bridge.invoke(undo, [h])) |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(h, "get", [@bridge.value("review-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("existing downloaded files are unchanged"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        let restored : @bridge.V = @bridge.wait(() => {
          @bridge.call(h, "exported", [])
        })
        @bridge.call(verify, "deepEqual", [
          @bridge.call(@bridge.global("JSON"), "parse", [
            @bridge.wait(() => @bridge.call(old_blob, "text", [])),
          ]),
          before,
        ])
        |> ignore
        let folder : @bridge.V = @bridge.alternative(
          @bridge.get(
            @bridge.get(@bridge.global("process"), "env"),
            "MOONCAST_EVIDENCE_DIR",
          ),
          () => {
            @bridge.call(fs, "mkdtempSync", [
              @bridge.call(path, "join", [
                @bridge.call(os, "tmpdir", []),
                @bridge.value("screening-history-"),
              ]),
            ])
          },
        )
        let file : @bridge.V = @bridge.call(path, "join", [
          folder,
          @bridge.value("history-restored-notebook.json"),
        ])
        @bridge.call(fs, "writeFileSync", [
          file,
          @bridge.wait(() => {
            @bridge.call(
              @bridge.get(
                @bridge.call(@bridge.get(h, "downloads"), "at", [
                  @bridge.value(-@bridge.number(@bridge.value(1))),
                ]),
                "blob",
              ),
              "text",
              [],
            )
          }),
        ])
        |> ignore
        let next : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => {
          @bridge.call(next, "load", [
            @bridge.call(@bridge.global("JSON"), "parse", [
              @bridge.call(fs, "readFileSync", [file, @bridge.value("utf8")]),
            ]),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(next, "click", [@bridge.value("review-apply")])
        })
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.wait(() => @bridge.invoke(notes.val, [next])),
          @bridge.get(restored, "notes"),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(restored, "notes"), "length"),
          @bridge.value(1),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(
                @bridge.call(@bridge.global("JSON"), "stringify", [restored]),
                "includes",
                [@bridge.value("historyIndex")],
              ),
            ),
          ),
        ])
        |> ignore
        @bridge.call(@bridge.global("console"), "log", [
          @bridge.add(@bridge.value("Restored notebook evidence: "), file),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "large notebooks evict old snapshots at the serialized-history byte bound",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let h : @bridge.V = @bridge.invoke(setup, [])
        let base : @bridge.V = @bridge.wait(() => {
          @bridge.call(h, "exported", [])
        })
        @bridge.put(
          base,
          "notes",
          @bridge.call(@bridge.global("Array"), "from", [
            @bridge.object([("length", @bridge.value(500))]),
            @bridge.value((_ : @bridge.V, i : @bridge.V) => {
              @bridge.object([
                ("id", @bridge.add(i, @bridge.value(1))),
                ("start_ms", @bridge.value(1000)),
                ("end_ms", @bridge.null_value),
                (
                  "text",
                  @bridge.call(@bridge.value("x"), "repeat", [
                    @bridge.value(2000),
                  ]),
                ),
                ("resolved", @bridge.value(false)),
              ])
            }),
          ]),
        )
        |> ignore
        @bridge.wait(() => @bridge.call(h, "load", [base])) |> ignore
        @bridge.wait(() => {
          @bridge.call(h, "click", [@bridge.value("review-apply")])
        })
        |> ignore
        for i = @bridge.value(0)
            @bridge.truth(
             @bridge.value(@bridge.number(i) < @bridge.number(@bridge.value(8))),
           )
            i = @bridge.add(i, @bridge.value(1)) {
          @bridge.wait(() => {
            @bridge.call(
              @bridge.get(
                @bridge.call(h, "actions", [@bridge.value(0)]),
                @bridge.text(@bridge.value(1)),
              ),
              "emit",
              [@bridge.value("click")],
            )
          })
          |> ignore
        }
        let available : @bridge.V = @bridge.invoke(@bridge.global("Number"), [
          @bridge.get(
            @bridge.call(
              @bridge.get(
                @bridge.call(h, "get", [@bridge.value("review-history-status")]),
                "textContent",
              ),
              "split",
              [@bridge.value(" ")],
            ),
            @bridge.text(@bridge.value(0)),
          ),
        ])
        @bridge.invoke(verify, [
          @bridge.and_then(
            @bridge.value(
              @bridge.number(available) > @bridge.number(@bridge.value(0)),
            ),
            () => {
              @bridge.value(
                @bridge.number(available) < @bridge.number(@bridge.value(8)),
              )
            },
          ),
        ])
        |> ignore
        for i = @bridge.value(0)
            @bridge.truth(
             @bridge.value(
               @bridge.number(i) < @bridge.number(@bridge.value(20)),
             ),
           )
            i = @bridge.add(i, @bridge.value(1)) {
          @bridge.wait(() => @bridge.invoke(undo, [h])) |> ignore
        }
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(h, "get", [@bridge.value("review-undo")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.wait(() => @bridge.invoke(notes.val, [h])),
            "length",
          ),
          @bridge.value(500),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "history restores a selected issue anchor without jumping, or clears selection if removed",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let h : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => {
          @bridge.call(h, "add", [@bridge.value("A"), @bridge.value(1)])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(h, "add", [@bridge.value("B"), @bridge.value(2)])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(h, "click", [@bridge.value("review-next")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.call(h, "actions", [@bridge.value(0)]),
              @bridge.text(@bridge.value(0)),
            ),
            "emit",
            [@bridge.value("click")],
          )
        })
        |> ignore
        @bridge.put(@bridge.get(h, "video"), "currentTime", @bridge.value(3))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(h, "click", [@bridge.value("review-point")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(h, "click", [@bridge.value("review-save")])
        })
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(h, "get", [@bridge.value("review-navigation")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("00:00:03.000"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(undo, [h])) |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(h, "get", [@bridge.value("review-navigation")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("00:00:01.000"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(h, "video"), "currentTime"),
          @bridge.value(3),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(undo, [h])) |> ignore
        @bridge.wait(() => @bridge.invoke(undo, [h])) |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(h, "get", [@bridge.value("review-navigation")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Choose Next matching issue"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
}
