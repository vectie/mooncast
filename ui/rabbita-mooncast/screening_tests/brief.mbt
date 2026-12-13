///|
fn brief(harness : @bridge.V) -> Unit {
  let verify : Ref[@bridge.V] = Ref(@bridge.missing)
  let choose : Ref[@bridge.V] = Ref(@bridge.missing)
  let packet : Ref[@bridge.V] = Ref(@bridge.missing)
  let brief : Ref[@bridge.V] = Ref(@bridge.missing)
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
            let object_8724 = @bridge.object([])
            @bridge.put(object_8724, "id", @bridge.add(index, @bridge.value(1)))
            |> ignore
            @bridge.put(object_8724, "start_ms", @bridge.value(0)) |> ignore
            @bridge.put(object_8724, "end_ms", @bridge.null_value) |> ignore
            @bridge.put(object_8724, "text", @bridge.value("Issue")) |> ignore
            @bridge.put(object_8724, "resolved", @bridge.value(false)) |> ignore
            @bridge.call(@bridge.global("Object"), "assign", [object_8724, note])
            |> ignore
            object_8724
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
  brief.val = @bridge.value((app : @bridge.V) => {
    @bridge.promise(() => {
      let before : @bridge.V = @bridge.get(
        @bridge.get(app, "downloads"),
        "length",
      )
      @bridge.wait(() => {
        @bridge.call(app, "click", [@bridge.value("review-brief-download")])
      })
      |> ignore
      @bridge.call(verify.val, "equal", [
        @bridge.get(@bridge.get(app, "downloads"), "length"),
        @bridge.add(before, @bridge.value(1)),
      ])
      |> ignore
      let file : @bridge.V = @bridge.call(@bridge.get(app, "downloads"), "at", [
        @bridge.value(-@bridge.number(@bridge.value(1))),
      ])
      @bridge.call(verify.val, "equal", [
        @bridge.get(file, "download"),
        @bridge.value("screening-feedback.html"),
      ])
      |> ignore
      @bridge.call(verify.val, "equal", [
        @bridge.get(@bridge.get(file, "blob"), "type"),
        @bridge.value("text/html;charset=utf-8"),
      ])
      |> ignore
      return @bridge.call(@bridge.get(file, "blob"), "text", [])
    })
  })
  verify.val = @bridge.invoke(loader(), [@bridge.value("node:assert/strict")])
  let group_8335 : @bridge.V = @bridge.invoke(loader(), [
    @bridge.value("node:test"),
  ])
  let test_value : @bridge.V = @bridge.get(group_8335, "test")
  let fs : @bridge.V = @bridge.invoke(loader(), [@bridge.value("node:fs")])
  let os : @bridge.V = @bridge.invoke(loader(), [@bridge.value("node:os")])
  let path : @bridge.V = @bridge.invoke(loader(), [@bridge.value("node:path")])
  let group_8469 : @bridge.V = harness
  let setup : @bridge.V = @bridge.get(group_8469, "setup")
  let articles : @bridge.V = @bridge.value((html : @bridge.V) => {
    @bridge.call(
      @bridge.list(
        @bridge.spread([
          @bridge.call(@bridge.global("Array"), "from", [
            @bridge.call(html, "matchAll", [
              @bridge.construct(@bridge.global("RegExp"), [
                @bridge.value("<article>([\\s\\S]*?)<\\/article>"),
                @bridge.value("g"),
              ]),
            ]),
          ]),
        ]),
      ),
      "map",
      [
        @bridge.value((match_value : @bridge.V) => {
          @bridge.get(match_value, @bridge.text(@bridge.value(1)))
        }),
      ],
    )
  })
  let issue_ids : @bridge.V = @bridge.value((html : @bridge.V) => {
    @bridge.call(@bridge.invoke(articles, [html]), "map", [
      @bridge.value((article : @bridge.V) => {
        @bridge.invoke(@bridge.global("Number"), [
          @bridge.get(
            @bridge.call(article, "match", [
              @bridge.construct(@bridge.global("RegExp"), [
                @bridge.value("Issue #(\\d+)"),
                @bridge.value(""),
              ]),
            ]),
            @bridge.text(@bridge.value(1)),
          ),
        ])
      }),
    ])
  })
  @bridge.invoke(test_value, [
    @bridge.value(
      "merged feedback exports a clearly scoped readable brief and can be reopened from disk",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [
          @bridge.object([
            (
              "data",
              @bridge.object([
                ("title", @bridge.value("Episode seven")),
                (
                  "chapters",
                  @bridge.list([
                    @bridge.object([
                      ("start_ms", @bridge.value(0)),
                      ("title", @bridge.value("Setup")),
                    ]),
                    @bridge.object([
                      ("start_ms", @bridge.value(3000)),
                      ("title", @bridge.value("Payoff")),
                    ]),
                  ]),
                ),
              ]),
            ),
          ]),
        ])
        @bridge.wait(() => {
          @bridge.call(app, "add", [
            @bridge.value("Colour balance"),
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
              ("start_ms", @bridge.value(3500)),
              ("end_ms", @bridge.value(4500)),
              ("text", @bridge.value("Colour transition")),
              ("resolved", @bridge.value(false)),
            ]),
            @bridge.object([
              ("id", @bridge.value(2)),
              ("start_ms", @bridge.value(1000)),
              ("end_ms", @bridge.null_value),
              ("text", @bridge.value("Colour opening")),
              ("resolved", @bridge.value(false)),
            ]),
            @bridge.object([
              ("id", @bridge.value(3)),
              ("start_ms", @bridge.value(4000)),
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
            @bridge.value(" colour "),
            @bridge.value("input"),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(choose.val, [
            app,
            @bridge.value("review-chapter"),
            @bridge.value("2"),
          ])
        })
        |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-brief-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("2 of 4 saved notes.*2 omitted"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        let html : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(brief.val, [app])
        })
        @bridge.call(verify.val, "deepEqual", [
          @bridge.invoke(issue_ids, [html]),
          @bridge.list([@bridge.value(2), @bridge.value(1)]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          html,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Episode seven"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          html,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.call(@bridge.value("a"), "repeat", [@bridge.value(64)]),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          html,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("00:00:06\\.000"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          html,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value(
              "Current matches\\. Status: Open; chapter: 2\\. Payoff",
            ),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          html,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("note text contains: &quot;colour&quot;"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          html,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value(
              "2 of 4 saved notes included; 2 omitted\\. Included: 2 open, 0 resolved",
            ),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          html,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("00:00:03\\.500–00:00:04\\.500"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(html, "includes", [@bridge.value("Colour opening")]),
            ),
          ),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(html, "includes", [@bridge.value(">Sound<")]),
            ),
          ),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          html,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("IDs belong to this local notebook"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          html,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("@media print"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(
                @bridge.construct(@bridge.global("RegExp"), [
                  @bridge.value("<(?:script|video|iframe|img|link)\\b"),
                  @bridge.value("i"),
                ]),
                "test",
                [html],
              ),
            ),
          ),
        ])
        |> ignore
        let dir : @bridge.V = @bridge.call(fs, "mkdtempSync", [
          @bridge.call(path, "join", [
            @bridge.call(os, "tmpdir", []),
            @bridge.value("mooncast-brief-"),
          ]),
        ])
        {
          defer @bridge.call(fs, "rmSync", [
              dir,
              @bridge.object([
                ("recursive", @bridge.value(true)),
                ("force", @bridge.value(true)),
              ]),
            ])
            |> ignore
          match
            @bridge.attempt(() => {
              let file : @bridge.V = @bridge.call(path, "join", [
                dir,
                @bridge.value("screening-feedback.html"),
              ])
              @bridge.call(fs, "writeFileSync", [file, html]) |> ignore
              @bridge.call(verify.val, "equal", [
                @bridge.call(fs, "readFileSync", [file, @bridge.value("utf8")]),
                html,
              ])
              |> ignore
              None
            }) {
            Ok(Some(result)) => return result
            Ok(None) => ()
            Err(failure) => return @bridge.throw_error(failure)
          }
        }
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-brief-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("download requested.*check that your browser saved"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        let reopened : @bridge.V = @bridge.invoke(setup, [
          @bridge.object([("data", @bridge.get(app, "data"))]),
        ])
        @bridge.resolve(
          @bridge.call(reopened, "load", [
            @bridge.resolve(@bridge.call(app, "exported", [])),
          ]),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(reopened, "click", [@bridge.value("review-apply")])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.call(reopened, "rows", []), "length"),
          @bridge.value(4),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "all-saved scope ignores triage and sorts a copy by time then ID with exact statuses",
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
                ("resolved", @bridge.value(true)),
              ]),
              @bridge.object([
                ("id", @bridge.value(2)),
                ("start_ms", @bridge.value(2000)),
                ("text", @bridge.value("Two")),
              ]),
              @bridge.object([
                ("id", @bridge.value(3)),
                ("start_ms", @bridge.value(1000)),
                ("text", @bridge.value("Three")),
              ]),
            ]),
          ])
        })
        |> ignore
        let before : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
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
            @bridge.value("no matches"),
            @bridge.value("input"),
          ])
        })
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-brief-download")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(choose.val, [
            app,
            @bridge.value("review-brief-scope"),
            @bridge.value("all"),
          ])
        })
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.value(
            !@bridge.truth(
              @bridge.get(
                @bridge.call(app, "get", [
                  @bridge.value("review-brief-download"),
                ]),
                "disabled",
              ),
            ),
          ),
        ])
        |> ignore
        let html : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(brief.val, [app])
        })
        @bridge.call(verify.val, "deepEqual", [
          @bridge.invoke(issue_ids, [html]),
          @bridge.list([@bridge.value(3), @bridge.value(2), @bridge.value(9)]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          html,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("All saved notes\\. Triage filters ignored"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          html,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Included: 2 open, 1 resolved"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.invoke(articles, [html]),
            @bridge.text(@bridge.value(2)),
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Resolved · Point"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "deepEqual", [
          @bridge.wait(() => @bridge.call(app, "exported", [])),
          before,
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-search")]),
            "value",
          ),
          @bridge.value("no matches"),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "point context honors caption endpoints, chapter boundaries, prelude and terminal points",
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
                (
                  "cues",
                  @bridge.list([
                    @bridge.object([
                      ("start_ms", @bridge.value(1000)),
                      ("end_ms", @bridge.value(3000)),
                      ("text", @bridge.value("First caption")),
                    ]),
                    @bridge.object([
                      ("start_ms", @bridge.value(2500)),
                      ("end_ms", @bridge.value(4000)),
                      ("text", @bridge.value("Overlap caption")),
                    ]),
                    @bridge.object([
                      ("start_ms", @bridge.value(3000)),
                      ("end_ms", @bridge.value(6000)),
                      ("text", @bridge.value("Second caption")),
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
                ("start_ms", @bridge.value(3000)),
                ("text", @bridge.value("Boundary")),
              ]),
              @bridge.object([
                ("start_ms", @bridge.value(6000)),
                ("text", @bridge.value("Terminal")),
              ]),
            ]),
          ])
        })
        |> ignore
        let group_13118 : @bridge.V = @bridge.invoke(articles, [
          @bridge.wait(() => @bridge.invoke(brief.val, [app])),
        ])
        let prelude : @bridge.V = @bridge.get(group_13118, "0")
        let boundary : @bridge.V = @bridge.get(group_13118, "1")
        let terminal : @bridge.V = @bridge.get(group_13118, "2")
        @bridge.call(verify.val, "match", [
          prelude,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Before first chapter"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          prelude,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("No supplied caption overlaps this point"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          boundary,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("2\\. Second"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(boundary, "includes", [@bridge.value("1. First")]),
            ),
          ),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(boundary, "includes", [
                @bridge.value("First caption"),
              ]),
            ),
          ),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          boundary,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Overlap caption"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          boundary,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Second caption"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          terminal,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("2\\. Second"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          terminal,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("No supplied caption overlaps this point"),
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
      "range context includes all positive overlaps and excludes touching endpoints",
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
                (
                  "cues",
                  @bridge.list([
                    @bridge.object([
                      ("start_ms", @bridge.value(0)),
                      ("end_ms", @bridge.value(1000)),
                      ("text", @bridge.value("Touch start")),
                    ]),
                    @bridge.object([
                      ("start_ms", @bridge.value(500)),
                      ("end_ms", @bridge.value(1500)),
                      ("text", @bridge.value("Cross start")),
                    ]),
                    @bridge.object([
                      ("start_ms", @bridge.value(2000)),
                      ("end_ms", @bridge.value(3500)),
                      ("text", @bridge.value("Cross end")),
                    ]),
                    @bridge.object([
                      ("start_ms", @bridge.value(3000)),
                      ("end_ms", @bridge.value(4000)),
                      ("text", @bridge.value("Touch end")),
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
                ("end_ms", @bridge.value(3000)),
                ("text", @bridge.value("Inspect transition")),
              ]),
            ]),
          ])
        })
        |> ignore
        let group_14139 : @bridge.V = @bridge.invoke(articles, [
          @bridge.wait(() => @bridge.invoke(brief.val, [app])),
        ])
        let article : @bridge.V = @bridge.get(group_14139, "0")
        @bridge.call(verify.val, "match", [
          article,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("00:00:01\\.000–00:00:03\\.000"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          article,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("1\\. First"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(article, "includes", [
                @bridge.value("Before first chapter"),
              ]),
            ),
          ),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(article, "includes", [@bridge.value("2. Second")]),
            ),
          ),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          article,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Cross start"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          article,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Cross end"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(article, "includes", [@bridge.value("Touch start")]),
            ),
          ),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(article, "includes", [@bridge.value("Touch end")]),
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
      "missing sidecars and empty matching scope stay explicit without inventing context",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [
          @bridge.object([
            (
              "data",
              @bridge.object([
                ("chapters", @bridge.list([])),
                ("cues", @bridge.list([])),
              ]),
            ),
          ]),
        ])
        @bridge.invoke(verify.val, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-brief-download")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-brief-download")])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "downloads"), "length"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "add", [
            @bridge.value("No sidecars"),
            @bridge.value(2),
          ])
        })
        |> ignore
        let html : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(brief.val, [app])
        })
        @bridge.call(verify.val, "match", [
          html,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("No chapter draft supplied"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          html,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("No supplied caption overlaps this point"),
            @bridge.value(""),
          ]),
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
        @bridge.invoke(verify.val, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-brief-download")]),
            "disabled",
          ),
        ])
        |> ignore
        let before : @bridge.V = @bridge.get(
          @bridge.get(app, "downloads"),
          "length",
        )
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-brief-download")])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "downloads"), "length"),
          before,
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-brief-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("0 of 1 saved notes.*1 omitted"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(choose.val, [
            app,
            @bridge.value("review-search"),
            @bridge.value(""),
            @bridge.value("input"),
          ])
        })
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.value(
            !@bridge.truth(
              @bridge.get(
                @bridge.call(app, "get", [
                  @bridge.value("review-brief-download"),
                ]),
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
      "all supplied text is escaped while multiline Unicode note wording remains intact",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let title : @bridge.V = @bridge.value(
          "Cut </title><img src=x onerror=alert(1)> & \"title\"",
        )
        let chapter : @bridge.V = @bridge.value(
          "<script>alert(\"chapter\")</script>",
        )
        let note : @bridge.V = @bridge.value(
          "Café 🌱 & <img src=x onerror=alert(1)>\n\"quote\" and 'apostrophe'",
        )
        let app : @bridge.V = @bridge.invoke(setup, [
          @bridge.object([
            (
              "data",
              @bridge.object([
                ("title", title),
                (
                  "chapters",
                  @bridge.list([
                    @bridge.object([
                      ("start_ms", @bridge.value(0)),
                      ("title", chapter),
                    ]),
                  ]),
                ),
                (
                  "cues",
                  @bridge.list([
                    @bridge.object([
                      ("start_ms", @bridge.value(0)),
                      ("end_ms", @bridge.value(6000)),
                      (
                        "text",
                        @bridge.value("<svg onload=alert(1)> & \"caption\""),
                      ),
                    ]),
                  ]),
                ),
              ]),
            ),
          ]),
        ])
        @bridge.wait(() => @bridge.call(app, "add", [note, @bridge.value(1)]))
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(choose.val, [
            app,
            @bridge.value("review-search"),
            @bridge.value("<img"),
            @bridge.value("input"),
          ])
        })
        |> ignore
        let html : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(brief.val, [app])
        })
        @bridge.invoke(verify.val, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(
                @bridge.construct(@bridge.global("RegExp"), [
                  @bridge.value("<(?:img|svg|script)\\b"),
                  @bridge.value("i"),
                ]),
                "test",
                [html],
              ),
            ),
          ),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(html, "includes", [@bridge.value("</title><img")]),
            ),
          ),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          html,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value(
              "&lt;\\/title&gt;&lt;img src=x onerror=alert\\(1\\)&gt; &amp; &quot;title&quot;",
            ),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          html,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value(
              "Café 🌱 &amp; &lt;img src=x onerror=alert\\(1\\)&gt;\\n&quot;quote&quot; and &#39;apostrophe&#39;",
            ),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          html,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value(
              "&lt;script&gt;alert\\(&quot;chapter&quot;\\)&lt;\\/script&gt;",
            ),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          html,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value(
              "&lt;svg onload=alert\\(1\\)&gt; &amp; &quot;caption&quot;",
            ),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          html,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("note text contains: &quot;&lt;img&quot;"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          html,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Content-Security-Policy"),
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
      "long context is visibly bounded without shortening notes or splitting Unicode code points",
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
                  @bridge.call(@bridge.global("Array"), "from", [
                    @bridge.object([("length", @bridge.value(14))]),
                    @bridge.value((_ : @bridge.V, i : @bridge.V) => {
                      @bridge.object([
                        (
                          "start_ms",
                          @bridge.value(
                            @bridge.number(i) *
                            @bridge.number(@bridge.value(400)),
                          ),
                        ),
                        ("title", @bridge.add(@bridge.value("Scene "), i)),
                      ])
                    }),
                  ]),
                ),
                (
                  "cues",
                  @bridge.call(@bridge.global("Array"), "from", [
                    @bridge.object([("length", @bridge.value(10))]),
                    @bridge.value((_ : @bridge.V, i : @bridge.V) => {
                      @bridge.object([
                        (
                          "start_ms",
                          @bridge.value(
                            @bridge.number(i) *
                            @bridge.number(@bridge.value(500)),
                          ),
                        ),
                        (
                          "end_ms",
                          @bridge.add(
                            @bridge.value(
                              @bridge.number(i) *
                              @bridge.number(@bridge.value(500)),
                            ),
                            @bridge.value(500),
                          ),
                        ),
                        (
                          "text",
                          if @bridge.truth(
                              @bridge.value(@bridge.equal(i, @bridge.value(0))),
                            ) {
                            @bridge.call(@bridge.value("🌱"), "repeat", [
                              @bridge.value(601),
                            ])
                          } else {
                            @bridge.add(@bridge.value("Cue "), i)
                          },
                        ),
                      ])
                    }),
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
                ("end_ms", @bridge.value(6000)),
                (
                  "text",
                  @bridge.call(@bridge.value("X"), "repeat", [
                    @bridge.value(2000),
                  ]),
                ),
              ]),
            ]),
          ])
        })
        |> ignore
        let group_17081 : @bridge.V = @bridge.invoke(articles, [
          @bridge.wait(() => @bridge.invoke(brief.val, [app])),
        ])
        let article : @bridge.V = @bridge.get(group_17081, "0")
        @bridge.call(verify.val, "match", [
          article,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("2 more overlapping chapter labels omitted"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          article,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("2 more overlapping caption cues omitted"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.call(article, "includes", [
            @bridge.add(
              @bridge.call(@bridge.value("🌱"), "repeat", [@bridge.value(600)]),
              @bridge.value(" [excerpt shortened]"),
            ),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(article, "includes", [
                @bridge.call(@bridge.value("🌱"), "repeat", [
                  @bridge.value(601),
                ]),
              ]),
            ),
          ),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.call(article, "includes", [
            @bridge.call(@bridge.value("X"), "repeat", [@bridge.value(2000)]),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(article, "includes", [@bridge.value("Cue 8")]),
            ),
          ),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(article, "includes", [@bridge.value("Scene 12")]),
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
      "brief leaves unsaved edits, repeat, queue selection, merge preview and notebook-save warning intact",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => {
          @bridge.call(app, "add", [
            @bridge.value("Saved first"),
            @bridge.value(1),
          ])
        })
        |> ignore
        let incoming : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        @bridge.put(
          @bridge.get(
            @bridge.get(incoming, "notes"),
            @bridge.text(@bridge.value(0)),
          ),
          "text",
          @bridge.value("Incoming"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "add", [
            @bridge.value("Saved second"),
            @bridge.value(4),
          ])
        })
        |> ignore
        @bridge.wait(() => @bridge.call(app, "load", [incoming])) |> ignore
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
          @bridge.value("Uncommitted replacement"),
        )
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(2))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("range-start")])
        })
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(3))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("range-end")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("range-repeat")])
        })
        |> ignore
        let anchor : @bridge.V = @bridge.get(
          @bridge.call(app, "get", [@bridge.value("review-anchor")]),
          "textContent",
        )
        let note_status : @bridge.V = @bridge.get(
          @bridge.call(app, "get", [@bridge.value("review-status")]),
          "textContent",
        )
        let import_status : @bridge.V = @bridge.get(
          @bridge.call(app, "get", [@bridge.value("review-import-status")]),
          "textContent",
        )
        let html : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(brief.val, [app])
        })
        @bridge.invoke(verify.val, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(html, "includes", [
                @bridge.value("Uncommitted replacement"),
              ]),
            ),
          ),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.call(html, "includes", [@bridge.value("Saved first")]),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-text")]),
            "value",
          ),
          @bridge.value("Uncommitted replacement"),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-anchor")]),
            "textContent",
          ),
          anchor,
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-status")]),
            "textContent",
          ),
          note_status,
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          note_status,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Download a notebook to keep these notes"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-import-status")]),
            "textContent",
          ),
          import_status,
        ])
        |> ignore
        @bridge.invoke(verify.val, [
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
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "video"), "currentTime"),
          @bridge.value(2),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "video"), "plays"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-next")])
        })
        |> ignore
        let navigation : @bridge.V = @bridge.get(
          @bridge.call(app, "get", [@bridge.value("review-navigation")]),
          "textContent",
        )
        @bridge.wait(() => @bridge.invoke(brief.val, [app])) |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-navigation")]),
            "textContent",
          ),
          navigation,
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-merge")])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-text")]),
            "value",
          ),
          @bridge.value("Uncommitted replacement"),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "subsequent briefs reflect saved edits and status, revoke only prior brief URL, and failure preserves work",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => {
          @bridge.call(app, "add", [@bridge.value("Original"), @bridge.value(1)])
        })
        |> ignore
        @bridge.wait(() => @bridge.call(app, "exported", [])) |> ignore
        let notebook_url : @bridge.V = @bridge.get(
          @bridge.call(@bridge.get(app, "downloads"), "at", [
            @bridge.value(-@bridge.number(@bridge.value(1))),
          ]),
          "href",
        )
        let old_h_t_m_l : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(brief.val, [app])
        })
        let old_url : @bridge.V = @bridge.get(
          @bridge.call(@bridge.get(app, "downloads"), "at", [
            @bridge.value(-@bridge.number(@bridge.value(1))),
          ]),
          "href",
        )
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
          @bridge.value("Corrected"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("review-save")])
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
        let new_h_t_m_l : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(brief.val, [app])
        })
        @bridge.call(verify.val, "match", [
          old_h_t_m_l,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Original"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(old_h_t_m_l, "includes", [@bridge.value("Corrected")]),
            ),
          ),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          new_h_t_m_l,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Corrected"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          new_h_t_m_l,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Resolved · Point"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.call(@bridge.get(app, "revoked"), "includes", [old_url]),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(@bridge.get(app, "revoked"), "includes", [
                notebook_url,
              ]),
            ),
          ),
        ])
        |> ignore
        let failed : @bridge.V = @bridge.invoke(setup, [
          @bridge.object([("downloadError", @bridge.value(true))]),
        ])
        @bridge.wait(() => {
          @bridge.call(failed, "add", [
            @bridge.value("Keep me"),
            @bridge.value(2),
          ])
        })
        |> ignore
        @bridge.put(
          @bridge.call(failed, "get", [@bridge.value("review-text")]),
          "value",
          @bridge.value("Draft"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(failed, "click", [@bridge.value("review-brief-download")])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(failed, "downloads"), "length"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.call(failed, "rows", []), "length"),
          @bridge.value(1),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(failed, "get", [@bridge.value("review-text")]),
            "value",
          ),
          @bridge.value("Draft"),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.call(failed, "get", [@bridge.value("review-brief-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("could not download.*remain unchanged"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(@bridge.get(failed, "created"), "filter", [
              @bridge.value((node : @bridge.V) => {
                @bridge.and_then(
                  @bridge.value(
                    @bridge.equal(@bridge.get(node, "tag"), @bridge.value("a")),
                  ),
                  () => {
                    @bridge.call(
                      @bridge.get(@bridge.get(node, "parent"), "children"),
                      "includes",
                      [node],
                    )
                  },
                )
              }),
            ]),
            "length",
          ),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
}
