///|
fn revisions(harness : @bridge.V) -> Unit {
  let setup : Ref[@bridge.V] = Ref(@bridge.missing)
  let seeded : Ref[@bridge.V] = Ref(@bridge.missing)
  seeded.val = @bridge.value(() => {
    @bridge.promise(() => {
      let app : @bridge.V = @bridge.invoke(setup.val, [])
      @bridge.wait(() => {
        @bridge.call(app, "add", [
          @bridge.value("Repair opening"),
          @bridge.value(1),
        ])
      })
      |> ignore
      @bridge.wait(() => {
        @bridge.call(app, "add", [
          @bridge.value("Keep this concern"),
          @bridge.value(2),
        ])
      })
      |> ignore
      @bridge.wait(() => {
        @bridge.call(app, "add", [
          @bridge.value("Only in my notebook"),
          @bridge.value(3),
        ])
      })
      |> ignore
      return @bridge.object([
        ("app", app),
        ("base", @bridge.wait(() => @bridge.call(app, "exported", []))),
      ])
    })
  })
  let verify : @bridge.V = @bridge.invoke(loader(), [
    @bridge.value("node:assert/strict"),
  ])
  let group_128181 : @bridge.V = @bridge.invoke(loader(), [
    @bridge.value("node:test"),
  ])
  let test_value : @bridge.V = @bridge.get(group_128181, "test")
  let fs : @bridge.V = @bridge.invoke(loader(), [@bridge.value("node:fs")])
  let os : @bridge.V = @bridge.invoke(loader(), [@bridge.value("node:os")])
  let path : @bridge.V = @bridge.invoke(loader(), [@bridge.value("node:path")])
  let group_128315 : @bridge.V = harness
  setup.val = @bridge.get(group_128315, "setup")
  let rows : @bridge.V = @bridge.value((app : @bridge.V) => {
    @bridge.get(
      @bridge.call(app, "get", [@bridge.value("review-revision-list")]),
      "children",
    )
  })
  let choice : @bridge.V = @bridge.value((app : @bridge.V, index : @bridge.V) => {
    @bridge.get(
      @bridge.get(
        @bridge.get(
          @bridge.get(
            @bridge.get(@bridge.invoke(rows, [app]), @bridge.text(index)),
            "children",
          ),
          @bridge.text(@bridge.value(0)),
        ),
        "children",
      ),
      @bridge.text(@bridge.value(0)),
    )
  })
  let summary : @bridge.V = @bridge.value((app : @bridge.V) => {
    @bridge.get(
      @bridge.call(app, "get", [@bridge.value("review-revision-status")]),
      "textContent",
    )
  })
  let choose : @bridge.V = @bridge.value((
    app : @bridge.V,
    index : @bridge.V,
    arg_2 : @bridge.V,
  ) => {
    let on : @bridge.V = @bridge.defaulted(arg_2, () => @bridge.value(true))
    @bridge.promise(() => {
      let input : @bridge.V = @bridge.invoke(choice, [app, index])
      @bridge.put(input, "checked", on) |> ignore
      @bridge.wait(() => @bridge.call(input, "emit", [@bridge.value("change")]))
      |> ignore
      @bridge.missing
    })
  })
  let open_value : @bridge.V = @bridge.value((app : @bridge.V, file : @bridge.V) => {
    @bridge.promise(() => {
      @bridge.wait(() => @bridge.call(app, "load", [file])) |> ignore
      @bridge.wait(() => {
        @bridge.call(app, "click", [@bridge.value("review-revision-open")])
      })
      |> ignore
      @bridge.missing
    })
  })
  let note : @bridge.V = @bridge.value((
    id : @bridge.V,
    text : @bridge.V,
    arg_2 : @bridge.V,
  ) => {
    let extra : @bridge.V = @bridge.defaulted(arg_2, () => @bridge.object([]))
    let object_128798 = @bridge.object([])
    @bridge.put(object_128798, "id", id) |> ignore
    @bridge.put(object_128798, "start_ms", @bridge.value(1000)) |> ignore
    @bridge.put(object_128798, "end_ms", @bridge.null_value) |> ignore
    @bridge.put(object_128798, "text", text) |> ignore
    @bridge.put(object_128798, "resolved", @bridge.value(false)) |> ignore
    @bridge.call(@bridge.global("Object"), "assign", [object_128798, extra])
    |> ignore
    object_128798
  })
  @bridge.invoke(test_value, [
    @bridge.value(
      "review returned edits, select replacements and additions, save a portable notebook and reopen it",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_129188 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seeded.val, [])
        })
        let app : @bridge.V = @bridge.get(group_129188, "app")
        let base : @bridge.V = @bridge.get(group_129188, "base")
        let incoming : @bridge.V = {
          let object_129232 = @bridge.object([])
          @bridge.call(@bridge.global("Object"), "assign", [
            object_129232,
            @bridge.invoke(@bridge.global("structuredClone"), [base]),
          ])
          |> ignore
          @bridge.put(
            object_129232,
            "notes",
            @bridge.list([
              @bridge.invoke(note, [
                @bridge.value(1),
                @bridge.value("Opening fixed after review"),
                @bridge.object([
                  ("start_ms", @bridge.value(1250)),
                  ("end_ms", @bridge.value(2500)),
                  ("resolved", @bridge.value(true)),
                ]),
              ]),
              @bridge.get(
                @bridge.get(base, "notes"),
                @bridge.text(@bridge.value(1)),
              ),
              @bridge.invoke(note, [
                @bridge.value(8),
                @bridge.value("New end-card issue"),
                @bridge.object([("start_ms", @bridge.value(5000))]),
              ]),
            ]),
          )
          |> ignore
          object_129232
        }
        @bridge.wait(() => @bridge.invoke(open_value, [app, incoming]))
        |> ignore
        @bridge.invoke(verify, [
          @bridge.value(
            !@bridge.truth(
              @bridge.get(
                @bridge.call(app, "get", [
                  @bridge.value("review-revision-panel"),
                ]),
                "hidden",
              ),
            ),
          ),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-revision-apply")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.call(@bridge.invoke(rows, [app]), "every", [
            @bridge.value((_ : @bridge.V, index : @bridge.V) => {
              @bridge.value(
                @bridge.equal(
                  @bridge.get(@bridge.invoke(choice, [app, index]), "checked"),
                  @bridge.value(false),
                ),
              )
            }),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(summary, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value(
              "2 proposed changes; 1 identical notes; 1 current-only notes kept",
            ),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.invoke(rows, [app]),
                  @bridge.text(@bridge.value(0)),
                ),
                "children",
              ),
              @bridge.text(@bridge.value(1)),
            ),
            "textContent",
          ),
          @bridge.value("Current #1 · 00:00:01.000 · Open\nRepair opening"),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.invoke(rows, [app]),
                  @bridge.text(@bridge.value(0)),
                ),
                "children",
              ),
              @bridge.text(@bridge.value(2)),
            ),
            "textContent",
          ),
          @bridge.value(
            "Incoming #1 · 00:00:01.250–00:00:02.500 · Resolved\nOpening fixed after review",
          ),
        ])
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.get(
            @bridge.wait(() => @bridge.call(app, "exported", [])),
            "notes",
          ),
          @bridge.get(base, "notes"),
          @bridge.value("preview and download do not apply proposals"),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(choose, [app, @bridge.value(0)]))
        |> ignore
        @bridge.wait(() => @bridge.invoke(choose, [app, @bridge.value(1)]))
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(summary, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Selected: 1 replacements, 1 additions"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-revision-apply")])
        })
        |> ignore
        let saved : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        @bridge.call(verify, "deepEqual", [
          @bridge.get(saved, "notes"),
          @bridge.list([
            @bridge.get(
              @bridge.get(incoming, "notes"),
              @bridge.text(@bridge.value(0)),
            ),
            @bridge.get(
              @bridge.get(base, "notes"),
              @bridge.text(@bridge.value(1)),
            ),
            @bridge.get(
              @bridge.get(base, "notes"),
              @bridge.text(@bridge.value(2)),
            ),
            @bridge.get(
              @bridge.get(incoming, "notes"),
              @bridge.text(@bridge.value(2)),
            ),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.get(saved, "source"),
          @bridge.get(base, "source"),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(saved, "contract"),
          @bridge.get(base, "contract"),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "video"), "plays"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-revision-panel")]),
            "hidden",
          ),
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
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-revision-open")]),
            "disabled",
          ),
        ])
        |> ignore
        let evidence_root : @bridge.V = @bridge.alternative(
          @bridge.get(
            @bridge.get(@bridge.global("process"), "env"),
            "MOONCAST_EVIDENCE_DIR",
          ),
          () => @bridge.call(os, "tmpdir", []),
        )
        let temp : @bridge.V = @bridge.call(fs, "mkdtempSync", [
          @bridge.call(path, "join", [
            evidence_root,
            @bridge.value("screening-revisions-"),
          ]),
        ])
        let filename : @bridge.V = @bridge.call(path, "join", [
          temp,
          @bridge.value("screening-notes.json"),
        ])
        @bridge.call(fs, "writeFileSync", [
          filename,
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
        |> ignore
        @bridge.call(@bridge.global("console"), "log", [
          @bridge.add(
            @bridge.value("Notebook roundtrip evidence retained: "),
            filename,
          ),
        ])
        |> ignore
        let reopened : @bridge.V = @bridge.invoke(setup.val, [])
        @bridge.wait(() => {
          @bridge.call(reopened, "load", [
            @bridge.call(@bridge.global("JSON"), "parse", [
              @bridge.call(fs, "readFileSync", [filename, @bridge.value("utf8")]),
            ]),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(reopened, "click", [@bridge.value("review-apply")])
        })
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.get(
            @bridge.wait(() => @bridge.call(reopened, "exported", [])),
            "notes",
          ),
          @bridge.get(saved, "notes"),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "choose only intended updates, uncheck choices and apply once without changing unrelated notes",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_131274 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seeded.val, [])
        })
        let app : @bridge.V = @bridge.get(group_131274, "app")
        let base : @bridge.V = @bridge.get(group_131274, "base")
        let incoming : @bridge.V = {
          let object_131316 = @bridge.object([])
          @bridge.call(@bridge.global("Object"), "assign", [object_131316, base])
          |> ignore
          @bridge.put(
            object_131316,
            "notes",
            @bridge.list([
              @bridge.invoke(note, [
                @bridge.value(1),
                @bridge.value("Take this"),
              ]),
              @bridge.invoke(note, [
                @bridge.value(2),
                @bridge.value("Leave this"),
              ]),
              @bridge.invoke(note, [
                @bridge.value(9),
                @bridge.value("Do not add"),
              ]),
            ]),
          )
          |> ignore
          object_131316
        }
        @bridge.wait(() => @bridge.invoke(open_value, [app, incoming]))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-revision-apply")])
        })
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.get(
            @bridge.wait(() => @bridge.call(app, "exported", [])),
            "notes",
          ),
          @bridge.get(base, "notes"),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(choose, [app, @bridge.value(0)]))
        |> ignore
        @bridge.wait(() => @bridge.invoke(choose, [app, @bridge.value(1)]))
        |> ignore
        @bridge.wait(() => @bridge.invoke(choose, [app, @bridge.value(2)]))
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(choose, [app, @bridge.value(1), @bridge.value(false)])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(choose, [app, @bridge.value(2), @bridge.value(false)])
        })
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(summary, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value(
              "1 replacements, 0 additions; 2 proposals not selected",
            ),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-revision-apply")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-revision-apply")])
        })
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.get(
            @bridge.wait(() => @bridge.call(app, "exported", [])),
            "notes",
          ),
          @bridge.list([
            @bridge.get(
              @bridge.get(incoming, "notes"),
              @bridge.text(@bridge.value(0)),
            ),
            @bridge.get(
              @bridge.get(base, "notes"),
              @bridge.text(@bridge.value(1)),
            ),
            @bridge.get(
              @bridge.get(base, "notes"),
              @bridge.text(@bridge.value(2)),
            ),
          ]),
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
      "resolution and reopening are deliberate reviewed replacements, including exact point and range changes",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_132148 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seeded.val, [])
        })
        let app : @bridge.V = @bridge.get(group_132148, "app")
        let base : @bridge.V = @bridge.get(group_132148, "base")
        let incoming : @bridge.V = {
          let object_132190 = @bridge.object([])
          @bridge.call(@bridge.global("Object"), "assign", [object_132190, base])
          |> ignore
          @bridge.put(
            object_132190,
            "notes",
            @bridge.list([
              @bridge.invoke(note, [
                @bridge.value(1),
                @bridge.value("Repair opening"),
                @bridge.object([("resolved", @bridge.value(true))]),
              ]),
              @bridge.invoke(note, [
                @bridge.value(2),
                @bridge.value("Keep this concern"),
                @bridge.object([
                  ("start_ms", @bridge.value(4000)),
                  ("end_ms", @bridge.value(6000)),
                ]),
              ]),
            ]),
          )
          |> ignore
          object_132190
        }
        @bridge.wait(() => @bridge.invoke(open_value, [app, incoming]))
        |> ignore
        @bridge.wait(() => @bridge.invoke(choose, [app, @bridge.value(0)]))
        |> ignore
        @bridge.wait(() => @bridge.invoke(choose, [app, @bridge.value(1)]))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-revision-apply")])
        })
        |> ignore
        let updated : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.get(
              @bridge.get(updated, "notes"),
              @bridge.text(@bridge.value(0)),
            ),
            "resolved",
          ),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(updated, "notes"),
              @bridge.text(@bridge.value(1)),
            ),
            "end_ms",
          ),
          @bridge.value(6000),
        ])
        |> ignore
        let reopened : @bridge.V = {
          let object_132552 = @bridge.object([])
          @bridge.call(@bridge.global("Object"), "assign", [
            object_132552, updated,
          ])
          |> ignore
          @bridge.put(
            object_132552,
            "notes",
            @bridge.list([
              {
                let object_132571 = @bridge.object([])
                @bridge.call(@bridge.global("Object"), "assign", [
                  object_132571,
                  @bridge.get(
                    @bridge.get(updated, "notes"),
                    @bridge.text(@bridge.value(0)),
                  ),
                ])
                |> ignore
                @bridge.put(object_132571, "resolved", @bridge.value(false))
                |> ignore
                @bridge.put(object_132571, "start_ms", @bridge.value(6000))
                |> ignore
                object_132571
              },
            ]),
          )
          |> ignore
          object_132552
        }
        @bridge.wait(() => @bridge.invoke(open_value, [app, reopened]))
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.invoke(rows, [app]),
                  @bridge.text(@bridge.value(0)),
                ),
                "children",
              ),
              @bridge.text(@bridge.value(1)),
            ),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Resolved"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.invoke(rows, [app]),
                  @bridge.text(@bridge.value(0)),
                ),
                "children",
              ),
              @bridge.text(@bridge.value(2)),
            ),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("00:00:06.000 · Open"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(choose, [app, @bridge.value(0)]))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-revision-apply")])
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
            "resolved",
          ),
          @bridge.value(false),
        ])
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
          @bridge.value(6000),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "unrelated editor draft, triage, queue anchor and media state survive selected revisions",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_133099 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seeded.val, [])
        })
        let app : @bridge.V = @bridge.get(group_133099, "app")
        let base : @bridge.V = @bridge.get(group_133099, "base")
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
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.call(app, "actions", [@bridge.value(1)]),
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
          @bridge.value("My unfinished local edit"),
        )
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(4))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-point")])
        })
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(1))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("range-start")])
        })
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(5))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("range-end")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("range-repeat")])
        })
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "paused", @bridge.value(false))
        |> ignore
        let playback : @bridge.V = @bridge.get(
          @bridge.get(app, "video"),
          "currentTime",
        )
        let range : @bridge.V = @bridge.get(
          @bridge.call(app, "get", [@bridge.value("range-status")]),
          "textContent",
        )
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("review-order")]),
          "value",
          @bridge.value("timeline"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.call(app, "get", [@bridge.value("review-order")]),
            "emit",
            [@bridge.value("change")],
          )
        })
        |> ignore
        let incoming : @bridge.V = {
          let object_133689 = @bridge.object([])
          @bridge.call(@bridge.global("Object"), "assign", [object_133689, base])
          |> ignore
          @bridge.put(
            object_133689,
            "notes",
            @bridge.list([
              @bridge.invoke(note, [
                @bridge.value(1),
                @bridge.value("Reanchored issue"),
                @bridge.object([("start_ms", @bridge.value(3500))]),
              ]),
            ]),
          )
          |> ignore
          object_133689
        }
        @bridge.wait(() => @bridge.invoke(open_value, [app, incoming]))
        |> ignore
        @bridge.wait(() => @bridge.invoke(choose, [app, @bridge.value(0)]))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-revision-apply")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-text")]),
            "value",
          ),
          @bridge.value("My unfinished local edit"),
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
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-order")]),
            "value",
          ),
          @bridge.value("timeline"),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-navigation")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Selected issue #1 at 00:00:03.500"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "video"), "currentTime"),
          playback,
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
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("range-status")]),
            "textContent",
          ),
          range,
        ])
        |> ignore
        @bridge.call(verify, "equal", [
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
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-save")])
        })
        |> ignore
        let saved : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(saved, "notes"),
              @bridge.text(@bridge.value(1)),
            ),
            "text",
          ),
          @bridge.value("My unfinished local edit"),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(saved, "notes"),
              @bridge.text(@bridge.value(1)),
            ),
            "start_ms",
          ),
          @bridge.value(4000),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "an active edit of a selected issue blocks all application until the editor deliberately cancels it",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_134754 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seeded.val, [])
        })
        let app : @bridge.V = @bridge.get(group_134754, "app")
        let base : @bridge.V = @bridge.get(group_134754, "base")
        @bridge.wait(() => {
          @bridge.invoke(open_value, [
            app,
            {
              let object_134796 = @bridge.object([])
              @bridge.call(@bridge.global("Object"), "assign", [
                object_134796, base,
              ])
              |> ignore
              @bridge.put(
                object_134796,
                "notes",
                @bridge.list([
                  @bridge.invoke(note, [
                    @bridge.value(1),
                    @bridge.value("Incoming"),
                  ]),
                  @bridge.invoke(note, [
                    @bridge.value(8),
                    @bridge.value("Addition"),
                  ]),
                ]),
              )
              |> ignore
              object_134796
            },
          ])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(choose, [app, @bridge.value(0)]))
        |> ignore
        @bridge.wait(() => @bridge.invoke(choose, [app, @bridge.value(1)]))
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
          @bridge.value("Unsaved current wording"),
        )
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-revision-apply")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(summary, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("selected issue is open in the note editor"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-revision-apply")])
        })
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.get(
            @bridge.wait(() => @bridge.call(app, "exported", [])),
            "notes",
          ),
          @bridge.get(base, "notes"),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-text")]),
            "value",
          ),
          @bridge.value("Unsaved current wording"),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-cancel")])
        })
        |> ignore
        @bridge.invoke(verify, [
          @bridge.value(
            !@bridge.truth(
              @bridge.get(
                @bridge.call(app, "get", [
                  @bridge.value("review-revision-apply"),
                ]),
                "disabled",
              ),
            ),
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-revision-apply")])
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
          @bridge.list([
            @bridge.value("Incoming"),
            @bridge.value("Keep this concern"),
            @bridge.value("Only in my notebook"),
            @bridge.value("Addition"),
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
      "saving local edits or changing issue status invalidates every selected revision without losing newer work",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_135691 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seeded.val, [])
        })
        let app : @bridge.V = @bridge.get(group_135691, "app")
        let base : @bridge.V = @bridge.get(group_135691, "base")
        let incoming : @bridge.V = {
          let object_135733 = @bridge.object([])
          @bridge.call(@bridge.global("Object"), "assign", [object_135733, base])
          |> ignore
          @bridge.put(
            object_135733,
            "notes",
            @bridge.list([
              @bridge.invoke(note, [
                @bridge.value(1),
                @bridge.value("Old incoming"),
              ]),
            ]),
          )
          |> ignore
          object_135733
        }
        @bridge.wait(() => @bridge.invoke(open_value, [app, incoming]))
        |> ignore
        @bridge.wait(() => @bridge.invoke(choose, [app, @bridge.value(0)]))
        |> ignore
        let old : @bridge.V = @bridge.invoke(choice, [app, @bridge.value(0)])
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
          @bridge.value("New local wording"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-save")])
        })
        |> ignore
        @bridge.put(old, "checked", @bridge.value(true)) |> ignore
        @bridge.wait(() => @bridge.call(old, "emit", [@bridge.value("change")]))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-revision-apply")])
        })
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-revision-panel")]),
            "hidden",
          ),
        ])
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
            "text",
          ),
          @bridge.value("New local wording"),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(open_value, [app, incoming]))
        |> ignore
        @bridge.wait(() => @bridge.invoke(choose, [app, @bridge.value(0)]))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.call(app, "actions", [@bridge.value(1)]),
              @bridge.text(@bridge.value(1)),
            ),
            "emit",
            [@bridge.value("click")],
          )
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-revision-apply")])
        })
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
            "text",
          ),
          @bridge.value("New local wording"),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.get(
              @bridge.get(saved, "notes"),
              @bridge.text(@bridge.value(1)),
            ),
            "resolved",
          ),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-revision-open")]),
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
      "cancel and restart review reset choices, while cancelling loaded files also prevents stale application",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_136621 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seeded.val, [])
        })
        let app : @bridge.V = @bridge.get(group_136621, "app")
        let base : @bridge.V = @bridge.get(group_136621, "base")
        let incoming : @bridge.V = {
          let object_136663 = @bridge.object([])
          @bridge.call(@bridge.global("Object"), "assign", [object_136663, base])
          |> ignore
          @bridge.put(
            object_136663,
            "notes",
            @bridge.list([
              @bridge.invoke(note, [@bridge.value(1), @bridge.value("Incoming")]),
            ]),
          )
          |> ignore
          object_136663
        }
        @bridge.wait(() => @bridge.invoke(open_value, [app, incoming]))
        |> ignore
        @bridge.wait(() => @bridge.invoke(choose, [app, @bridge.value(0)]))
        |> ignore
        let old : @bridge.V = @bridge.invoke(choice, [app, @bridge.value(0)])
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-revision-cancel")])
        })
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-revision-panel")]),
            "hidden",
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
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-revision-apply")])
        })
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.get(
            @bridge.wait(() => @bridge.call(app, "exported", [])),
            "notes",
          ),
          @bridge.get(base, "notes"),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-revision-open")])
        })
        |> ignore
        @bridge.put(old, "checked", @bridge.value(true)) |> ignore
        @bridge.wait(() => @bridge.call(old, "emit", [@bridge.value("change")]))
        |> ignore
        @bridge.invoke(verify, [
          @bridge.value(
            !@bridge.truth(
              @bridge.get(
                @bridge.invoke(choice, [app, @bridge.value(0)]),
                "checked",
              ),
            ),
          ),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-revision-apply")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(choose, [app, @bridge.value(0)]))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-discard-import")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-revision-open")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-revision-apply")])
        })
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-revision-panel")]),
            "hidden",
          ),
        ])
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.get(
            @bridge.wait(() => @bridge.call(app, "exported", [])),
            "notes",
          ),
          @bridge.get(base, "notes"),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "a newer file selection replaces the review and older asynchronous reads cannot revive it",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_137565 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seeded.val, [])
        })
        let app : @bridge.V = @bridge.get(group_137565, "app")
        let base : @bridge.V = @bridge.get(group_137565, "base")
        @bridge.wait(() => {
          @bridge.invoke(open_value, [
            app,
            {
              let object_137607 = @bridge.object([])
              @bridge.call(@bridge.global("Object"), "assign", [
                object_137607, base,
              ])
              |> ignore
              @bridge.put(
                object_137607,
                "notes",
                @bridge.list([
                  @bridge.invoke(note, [
                    @bridge.value(1),
                    @bridge.value("Earlier preview"),
                  ]),
                ]),
              )
              |> ignore
              object_137607
            },
          ])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(choose, [app, @bridge.value(0)]))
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
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-revision-panel")]),
            "hidden",
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(open_value, [
            app,
            {
              let object_137898 = @bridge.object([])
              @bridge.call(@bridge.global("Object"), "assign", [
                object_137898, base,
              ])
              |> ignore
              @bridge.put(
                object_137898,
                "notes",
                @bridge.list([
                  @bridge.invoke(note, [
                    @bridge.value(1),
                    @bridge.value("Latest incoming"),
                  ]),
                ]),
              )
              |> ignore
              object_137898
            },
          ])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(choose, [app, @bridge.value(0)]))
        |> ignore
        @bridge.invoke(finish, [
          @bridge.call(@bridge.global("JSON"), "stringify", [
            {
              let object_137989 = @bridge.object([])
              @bridge.call(@bridge.global("Object"), "assign", [
                object_137989, base,
              ])
              |> ignore
              @bridge.put(
                object_137989,
                "notes",
                @bridge.list([
                  @bridge.invoke(note, [
                    @bridge.value(1),
                    @bridge.value("Late old read"),
                  ]),
                ]),
              )
              |> ignore
              object_137989
            },
          ]),
        ])
        |> ignore
        @bridge.wait(() => reading) |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.invoke(rows, [app]),
                  @bridge.text(@bridge.value(0)),
                ),
                "children",
              ),
              @bridge.text(@bridge.value(2)),
            ),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Latest incoming"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-revision-apply")])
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
            "text",
          ),
          @bridge.value("Latest incoming"),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "multi-file or different-cut imports cannot open revision review, retaining the current notebook",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_138362 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seeded.val, [])
        })
        let app : @bridge.V = @bridge.get(group_138362, "app")
        let base : @bridge.V = @bridge.get(group_138362, "base")
        let incoming : @bridge.V = {
          let object_138404 = @bridge.object([])
          @bridge.call(@bridge.global("Object"), "assign", [object_138404, base])
          |> ignore
          @bridge.put(
            object_138404,
            "notes",
            @bridge.list([
              @bridge.invoke(note, [@bridge.value(1), @bridge.value("Incoming")]),
            ]),
          )
          |> ignore
          object_138404
        }
        @bridge.wait(() => {
          @bridge.call(app, "loadMany", [@bridge.list([incoming, incoming])])
        })
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-revision-open")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-revision-open")])
        })
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-revision-panel")]),
            "hidden",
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
          @bridge.value("ordinary multi-reviewer merge stays available"),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(open_value, [app, incoming]))
        |> ignore
        @bridge.wait(() => @bridge.invoke(choose, [app, @bridge.value(0)]))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "load", [
            {
              let object_138784 = @bridge.object([])
              @bridge.call(@bridge.global("Object"), "assign", [
                object_138784, incoming,
              ])
              |> ignore
              @bridge.put(
                object_138784,
                "source",
                {
                  let object_138804 = @bridge.object([])
                  @bridge.call(@bridge.global("Object"), "assign", [
                    object_138804,
                    @bridge.get(incoming, "source"),
                  ])
                  |> ignore
                  @bridge.put(
                    object_138804,
                    "media_sha256",
                    @bridge.call(@bridge.value("b"), "repeat", [
                      @bridge.value(64),
                    ]),
                  )
                  |> ignore
                  object_138804
                },
              )
              |> ignore
              object_138784
            },
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-revision-open")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-revision-apply")])
        })
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-revision-panel")]),
            "hidden",
          ),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-revision-open")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.get(
            @bridge.wait(() => @bridge.call(app, "exported", [])),
            "notes",
          ),
          @bridge.get(base, "notes"),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "capacity uses selected additions, so an editor can still revise a full notebook",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_139210 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seeded.val, [])
        })
        let app : @bridge.V = @bridge.get(group_139210, "app")
        let base : @bridge.V = @bridge.get(group_139210, "base")
        let full : @bridge.V = {
          let object_139248 = @bridge.object([])
          @bridge.call(@bridge.global("Object"), "assign", [object_139248, base])
          |> ignore
          @bridge.put(
            object_139248,
            "notes",
            @bridge.call(@bridge.global("Array"), "from", [
              @bridge.object([("length", @bridge.value(500))]),
              @bridge.value((_ : @bridge.V, i : @bridge.V) => {
                @bridge.invoke(note, [
                  @bridge.add(i, @bridge.value(1)),
                  @bridge.add(
                    @bridge.value("Issue "),
                    @bridge.add(i, @bridge.value(1)),
                  ),
                ])
              }),
            ]),
          )
          |> ignore
          object_139248
        }
        @bridge.wait(() => @bridge.call(app, "load", [full])) |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-apply")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(open_value, [
            app,
            {
              let object_139396 = @bridge.object([])
              @bridge.call(@bridge.global("Object"), "assign", [
                object_139396, base,
              ])
              |> ignore
              @bridge.put(
                object_139396,
                "notes",
                @bridge.list([
                  @bridge.invoke(note, [
                    @bridge.value(1),
                    @bridge.value("Corrected at capacity"),
                  ]),
                  @bridge.invoke(note, [
                    @bridge.value(501),
                    @bridge.value("Optional addition"),
                  ]),
                ]),
              )
              |> ignore
              object_139396
            },
          ])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(choose, [app, @bridge.value(0)]))
        |> ignore
        @bridge.wait(() => @bridge.invoke(choose, [app, @bridge.value(1)]))
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-revision-apply")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(summary, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Result: 501 notes.*exceeds 500 notes"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-revision-apply")])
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
            "text",
          ),
          @bridge.value("Issue 1"),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(choose, [app, @bridge.value(1), @bridge.value(false)])
        })
        |> ignore
        @bridge.invoke(verify, [
          @bridge.value(
            !@bridge.truth(
              @bridge.get(
                @bridge.call(app, "get", [
                  @bridge.value("review-revision-apply"),
                ]),
                "disabled",
              ),
            ),
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-revision-apply")])
        })
        |> ignore
        let saved : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(saved, "notes"), "length"),
          @bridge.value(500),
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
          @bridge.value("Corrected at capacity"),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "empty and identical returned copies make no proposals and never delete current-only notes",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_140123 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seeded.val, [])
        })
        let app : @bridge.V = @bridge.get(group_140123, "app")
        let base : @bridge.V = @bridge.get(group_140123, "base")
        @bridge.wait(() => @bridge.invoke(open_value, [app, base])) |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.invoke(rows, [app]), "length"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(summary, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("3 identical notes; 0 current-only"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-revision-apply")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-revision-apply")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(open_value, [
            app,
            {
              let object_140382 = @bridge.object([])
              @bridge.call(@bridge.global("Object"), "assign", [
                object_140382, base,
              ])
              |> ignore
              @bridge.put(object_140382, "notes", @bridge.list([])) |> ignore
              object_140382
            },
          ])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.invoke(rows, [app]), "length"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(summary, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("3 current-only notes kept"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-revision-apply")])
        })
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.get(
            @bridge.wait(() => @bridge.call(app, "exported", [])),
            "notes",
          ),
          @bridge.get(base, "notes"),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "exact Unicode, multiline text and markup stay readable inert text; IDs never imply authorship",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let group_140721 : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(seeded.val, [])
        })
        let app : @bridge.V = @bridge.get(group_140721, "app")
        let base : @bridge.V = @bridge.get(group_140721, "base")
        let text : @bridge.V = @bridge.value(
          "Café 🌱\n</script><img src=x onerror=alert(1)> & literal",
        )
        @bridge.wait(() => {
          @bridge.invoke(open_value, [
            app,
            {
              let object_140836 = @bridge.object([])
              @bridge.call(@bridge.global("Object"), "assign", [
                object_140836, base,
              ])
              |> ignore
              @bridge.put(
                object_140836,
                "notes",
                @bridge.list([
                  @bridge.invoke(note, [@bridge.value(1), text]),
                  @bridge.invoke(note, [
                    @bridge.value(100),
                    @bridge.value("Keep this concern"),
                    @bridge.object([("start_ms", @bridge.value(2000))]),
                  ]),
                ]),
              )
              |> ignore
              object_140836
            },
          ])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.invoke(rows, [app]),
                  @bridge.text(@bridge.value(0)),
                ),
                "children",
              ),
              @bridge.text(@bridge.value(2)),
            ),
            "textContent",
          ),
          @bridge.add(
            @bridge.value("Incoming #1 · 00:00:01.000 · Open\n"),
            text,
          ),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.invoke(rows, [app]),
                  @bridge.text(@bridge.value(1)),
                ),
                "children",
              ),
              @bridge.text(@bridge.value(1)),
            ),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("addition is not deduplicated by wording"),
            @bridge.value(""),
          ]),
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
        @bridge.wait(() => @bridge.invoke(choose, [app, @bridge.value(0)]))
        |> ignore
        @bridge.wait(() => @bridge.invoke(choose, [app, @bridge.value(1)]))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-revision-apply")])
        })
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
            "text",
          ),
          text,
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(saved, "notes"), "length"),
          @bridge.value(4),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(saved, "notes"),
              @bridge.text(@bridge.value(3)),
            ),
            "id",
          ),
          @bridge.value(100),
        ])
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.call(
            @bridge.call(@bridge.global("Object"), "keys", [saved]),
            "sort",
            [],
          ),
          @bridge.list([
            @bridge.value("contract"),
            @bridge.value("notes"),
            @bridge.value("source"),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(
                @bridge.call(@bridge.global("JSON"), "stringify", [saved]),
                "includes",
                [@bridge.value("reviewer_identity")],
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
}
