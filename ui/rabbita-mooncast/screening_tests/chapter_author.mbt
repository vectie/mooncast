///|
fn chapter_author(harness : @bridge.V) -> Unit {
  let get : Ref[@bridge.V] = Ref(@bridge.missing)
  let click : Ref[@bridge.V] = Ref(@bridge.missing)
  let download : Ref[@bridge.V] = Ref(@bridge.missing)
  let test_value : @bridge.V = @bridge.invoke(loader(), [
    @bridge.value("node:test"),
  ])
  let verify : @bridge.V = @bridge.invoke(loader(), [
    @bridge.value("node:assert/strict"),
  ])
  let fs : @bridge.V = @bridge.invoke(loader(), [@bridge.value("node:fs")])
  let path : @bridge.V = @bridge.invoke(loader(), [@bridge.value("node:path")])
  let group_70691 : @bridge.V = @bridge.invoke(loader(), [
    @bridge.value("node:child_process"),
  ])
  let spawn_sync : @bridge.V = @bridge.get(group_70691, "spawnSync")
  let group_70742 : @bridge.V = harness
  let setup : @bridge.V = @bridge.get(group_70742, "setup")
  get.val = @bridge.value((app : @bridge.V, name : @bridge.V) => {
    @bridge.call(app, "get", [
      @bridge.add(@bridge.value("chapter-author-"), name),
    ])
  })
  click.val = @bridge.value((app : @bridge.V, name : @bridge.V) => {
    @bridge.call(app, "click", [
      @bridge.add(@bridge.value("chapter-author-"), name),
    ])
  })
  let rows : @bridge.V = @bridge.value((app : @bridge.V) => {
    @bridge.get(
      @bridge.invoke(get.val, [app, @bridge.value("list")]),
      "children",
    )
  })
  let actions : @bridge.V = @bridge.value((app : @bridge.V, arg_1 : @bridge.V) => {
    let index : @bridge.V = @bridge.defaulted(arg_1, () => @bridge.value(0))
    @bridge.get(
      @bridge.get(
        @bridge.get(
          @bridge.get(@bridge.invoke(rows, [app]), @bridge.text(index)),
          "children",
        ),
        @bridge.text(@bridge.value(1)),
      ),
      "children",
    )
  })
  let input : @bridge.V = @bridge.value((
    app : @bridge.V,
    name : @bridge.V,
    value : @bridge.V,
  ) => {
    @bridge.promise(() => {
      @bridge.put(
        @bridge.invoke(get.val, [app, name]),
        "value",
        @bridge.invoke(@bridge.global("String"), [value]),
      )
      |> ignore
      @bridge.wait(() => {
        @bridge.call(@bridge.invoke(get.val, [app, name]), "emit", [
          @bridge.value("input"),
        ])
      })
      |> ignore
      @bridge.missing
    })
  })
  let begin : @bridge.V = @bridge.value((
    app : @bridge.V,
    time : @bridge.V,
    label : @bridge.V,
  ) => {
    @bridge.promise(() => {
      @bridge.put(@bridge.get(app, "video"), "currentTime", time) |> ignore
      @bridge.wait(() => {
        @bridge.invoke(click.val, [app, @bridge.value("capture")])
      })
      |> ignore
      if @bridge.truth(@bridge.value(!@bridge.equal(label, @bridge.missing))) {
        @bridge.wait(() => {
          @bridge.invoke(input, [app, @bridge.value("label"), label])
        })
        |> ignore
      }
      @bridge.missing
    })
  })
  let save : @bridge.V = @bridge.value((app : @bridge.V) => {
    @bridge.promise(() => {
      @bridge.wait(() => {
        @bridge.invoke(click.val, [app, @bridge.value("preview")])
      })
      |> ignore
      @bridge.invoke(verify, [
        @bridge.value(
          !@bridge.truth(
            @bridge.get(
              @bridge.invoke(get.val, [app, @bridge.value("apply")]),
              "disabled",
            ),
          ),
        ),
      ])
      |> ignore
      @bridge.wait(() => {
        @bridge.invoke(click.val, [app, @bridge.value("apply")])
      })
      |> ignore
      @bridge.missing
    })
  })
  let add : @bridge.V = @bridge.value((
    app : @bridge.V,
    time : @bridge.V,
    label : @bridge.V,
  ) => {
    @bridge.promise(() => {
      @bridge.wait(() => @bridge.invoke(begin, [app, time, label])) |> ignore
      @bridge.wait(() => @bridge.invoke(save, [app])) |> ignore
      @bridge.missing
    })
  })
  download.val = @bridge.value((app : @bridge.V) => {
    @bridge.promise(() => {
      let n : @bridge.V = @bridge.get(@bridge.get(app, "downloads"), "length")
      @bridge.wait(() => {
        @bridge.invoke(click.val, [app, @bridge.value("download")])
      })
      |> ignore
      @bridge.call(verify, "equal", [
        @bridge.get(@bridge.get(app, "downloads"), "length"),
        @bridge.add(n, @bridge.value(1)),
      ])
      |> ignore
      let file : @bridge.V = @bridge.call(@bridge.get(app, "downloads"), "at", [
        @bridge.value(-@bridge.number(@bridge.value(1))),
      ])
      @bridge.call(verify, "equal", [
        @bridge.get(file, "download"),
        @bridge.value("screening-authored-chapters.ffmetadata"),
      ])
      |> ignore
      @bridge.call(verify, "equal", [
        @bridge.get(@bridge.get(file, "blob"), "type"),
        @bridge.value("text/plain;charset=utf-8"),
      ])
      |> ignore
      return @bridge.call(@bridge.get(file, "blob"), "text", [])
    })
  })
  let status : @bridge.V = @bridge.value((app : @bridge.V) => {
    @bridge.get(
      @bridge.invoke(get.val, [app, @bridge.value("status")]),
      "textContent",
    )
  })
  let expected : @bridge.V = @bridge.value((markers : @bridge.V) => {
    @bridge.add(
      @bridge.value(";FFMETADATA1\n"),
      @bridge.call(
        @bridge.call(markers, "map", [
          @bridge.value((arg_0 : @bridge.V) => {
            let group_71891 : @bridge.V = arg_0
            let start : @bridge.V = @bridge.get(group_71891, "0")
            let end : @bridge.V = @bridge.get(group_71891, "1")
            let title : @bridge.V = @bridge.get(group_71891, "2")
            @bridge.add(
              @bridge.add(
                @bridge.add(
                  @bridge.add(
                    @bridge.add(
                      @bridge.add(
                        @bridge.value("[CHAPTER]\nTIMEBASE=1/1000\nSTART="),
                        start,
                      ),
                      @bridge.value("\nEND="),
                    ),
                    end,
                  ),
                  @bridge.value("\ntitle="),
                ),
                title,
              ),
              @bridge.value("\n"),
            )
          }),
        ]),
        "join",
        [@bridge.value("")],
      ),
    )
  })
  @bridge.invoke(test_value, [
    @bridge.value(
      "production HTML has accessible authoring controls and explicitly separate clock/context",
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
        item_72218 in @bridge.entries(
          @bridge.list([
            @bridge.value("capture"),
            @bridge.value("label"),
            @bridge.value("start"),
            @bridge.value("recapture"),
            @bridge.value("preview"),
            @bridge.value("apply"),
            @bridge.value("cancel"),
            @bridge.value("download"),
          ]),
        ) {
        let id : @bridge.V = item_72218
        @bridge.call(verify, "match", [
          source,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.add(
              @bridge.add(@bridge.value("id=\"chapter-author-"), id),
              @bridge.value("\"[^>]*disabled"),
            ),
          ]),
        ])
        |> ignore
      }
      for
        item_72390 in @bridge.entries(
          @bridge.list([@bridge.value("label"), @bridge.value("start")]),
        ) {
        let id : @bridge.V = item_72390
        @bridge.call(verify, "match", [
          source,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.add(
              @bridge.add(@bridge.value("<label for=\"chapter-author-"), id),
              @bridge.value("\">"),
            ),
          ]),
        ])
        |> ignore
      }
      @bridge.call(verify, "match", [
        source,
        @bridge.construct(@bridge.global("RegExp"), [
          @bridge.value("id=\"chapter-author-editor\" hidden"),
          @bridge.value(""),
        ]),
      ])
      |> ignore
      @bridge.call(verify, "match", [
        source,
        @bridge.construct(@bridge.global("RegExp"), [
          @bridge.value("id=\"chapter-author-status\" role=\"status\""),
          @bridge.value(""),
        ]),
      ])
      |> ignore
      @bridge.call(verify, "match", [
        source,
        @bridge.construct(@bridge.global("RegExp"), [
          @bridge.value(
            "id=\"chapter-author-preview-status\" role=\"status\" hidden",
          ),
          @bridge.value(""),
        ]),
      ])
      |> ignore
      @bridge.call(verify, "match", [
        source,
        @bridge.construct(@bridge.global("RegExp"), [
          @bridge.value("supplied native chapters keep their original clock"),
          @bridge.value(""),
        ]),
      ])
      |> ignore
      @bridge.missing
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "capture freezes rounded milliseconds, preview is unsaved, apply is explicit and repeat-safe",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.invoke(rows, [app]), "length"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.invoke(get.val, [app, @bridge.value("download")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.invoke(get.val, [app, @bridge.value("editor")]),
            "hidden",
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(begin, [
            app,
            @bridge.value(1.2346),
            @bridge.value("Café 🌱"),
          ])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.invoke(get.val, [app, @bridge.value("start")]),
            "value",
          ),
          @bridge.value("1235"),
        ])
        |> ignore
        @bridge.put(
          @bridge.get(app, "video"),
          "currentTime",
          @bridge.value(4.9),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(click.val, [app, @bridge.value("apply")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.invoke(rows, [app]), "length"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(status, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Preview the current marker"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(click.val, [app, @bridge.value("preview")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "video"), "currentTime"),
          @bridge.value(4.9),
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
              @bridge.text(@bridge.value(0)),
            ),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("00:00:01.235–00:00:06.000 · Café 🌱"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.value(
            !@bridge.truth(
              @bridge.get(
                @bridge.invoke(get.val, [app, @bridge.value("preview-status")]),
                "hidden",
              ),
            ),
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(click.val, [app, @bridge.value("download")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "downloads"), "length"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(click.val, [app, @bridge.value("apply")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(click.val, [app, @bridge.value("apply")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.invoke(rows, [app]), "length"),
          @bridge.value(1),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.invoke(get.val, [app, @bridge.value("editor")]),
            "hidden",
          ),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.wait(() => @bridge.invoke(download.val, [app])),
          @bridge.invoke(expected, [
            @bridge.list([
              @bridge.list([
                @bridge.value(1235),
                @bridge.value(6000),
                @bridge.value("Café 🌱"),
              ]),
            ]),
          ]),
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
      "author while playing, out-of-order capture sorts intervals, leading gap and 1ms final chapter survive",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.put(@bridge.get(app, "video"), "paused", @bridge.value(false))
        |> ignore
        @bridge.put(
          @bridge.get(app, "video"),
          "playbackRate",
          @bridge.value(1.5),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(add, [
            app,
            @bridge.value(5.999),
            @bridge.value("Final"),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(add, [
            app,
            @bridge.value(0.501),
            @bridge.value("First"),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(add, [
            app,
            @bridge.value(2.25),
            @bridge.value("Middle"),
          ])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.wait(() => @bridge.invoke(download.val, [app])),
          @bridge.invoke(expected, [
            @bridge.list([
              @bridge.list([
                @bridge.value(501),
                @bridge.value(2250),
                @bridge.value("First"),
              ]),
              @bridge.list([
                @bridge.value(2250),
                @bridge.value(5999),
                @bridge.value("Middle"),
              ]),
              @bridge.list([
                @bridge.value(5999),
                @bridge.value(6000),
                @bridge.value("Final"),
              ]),
            ]),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "video"), "paused"),
          @bridge.value(false),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "video"), "playbackRate"),
          @bridge.value(1.5),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "video"), "plays"),
          @bridge.value(0),
        ])
        |> ignore
        for
          item_74242 in @bridge.entries(
            @bridge.list([
              @bridge.list([
                @bridge.value(0.5),
                @bridge.value(-@bridge.number(@bridge.value(1))),
              ]),
              @bridge.list([@bridge.value(0.501), @bridge.value(0)]),
              @bridge.list([@bridge.value(2.25), @bridge.value(1)]),
              @bridge.list([@bridge.value(5.999), @bridge.value(2)]),
              @bridge.list([
                @bridge.value(6),
                @bridge.value(-@bridge.number(@bridge.value(1))),
              ]),
            ]),
          ) {
          let group_74252 : @bridge.V = item_74242
          let position : @bridge.V = @bridge.get(group_74252, "0")
          let index : @bridge.V = @bridge.get(group_74252, "1")
          @bridge.put(@bridge.get(app, "video"), "currentTime", position)
          |> ignore
          @bridge.wait(() => {
            @bridge.call(@bridge.get(app, "video"), "emit", [
              @bridge.value("timeupdate"),
            ])
          })
          |> ignore
          @bridge.call(@bridge.invoke(rows, [app]), "forEach", [
            @bridge.value((row : @bridge.V, i : @bridge.V) => {
              @bridge.call(verify, "equal", [
                @bridge.value(
                  @bridge.equal(
                    @bridge.get(
                      @bridge.get(row, "attrs"),
                      @bridge.text(@bridge.value("aria-current")),
                    ),
                    @bridge.value("true"),
                  ),
                ),
                @bridge.value(@bridge.equal(i, index)),
              ])
            }),
          ])
          |> ignore
        }
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.invoke(rows, [app]),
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
          @bridge.value(0.501),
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
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "single and adjacent chapter intervals use exact 1001 ms seeks and strictly half-open submillisecond boundaries",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        for
          item_74783 in @bridge.entries(
            @bridge.list([@bridge.value(false), @bridge.value(true)]),
          ) {
          let adjacent : @bridge.V = item_74783
          let app : @bridge.V = @bridge.invoke(setup, [
            @bridge.object([
              (
                "data",
                @bridge.object([
                  ("duration_ms", @bridge.value(2002)),
                  ("chapters", @bridge.list([])),
                  ("cues", @bridge.list([])),
                ]),
              ),
            ]),
          ])
          @bridge.put(
            @bridge.get(app, "video"),
            "duration",
            @bridge.value(2.002),
          )
          |> ignore
          if @bridge.truth(adjacent) {
            @bridge.wait(() => {
              @bridge.invoke(add, [
                app,
                @bridge.value(0),
                @bridge.value("Preceding"),
              ])
            })
            |> ignore
          }
          @bridge.wait(() => {
            @bridge.invoke(add, [
              app,
              @bridge.value(1.001),
              @bridge.value("Following"),
            ])
          })
          |> ignore
          let following : @bridge.V = if @bridge.truth(adjacent) {
            @bridge.value(1)
          } else {
            @bridge.value(0)
          }
          @bridge.wait(() => {
            @bridge.call(
              @bridge.get(
                @bridge.get(
                  @bridge.get(
                    @bridge.invoke(rows, [app]),
                    @bridge.text(following),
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
            @bridge.value(1.001),
          ])
          |> ignore
          @bridge.call(@bridge.invoke(rows, [app]), "forEach", [
            @bridge.value((row : @bridge.V, i : @bridge.V) => {
              @bridge.call(verify, "equal", [
                @bridge.value(
                  @bridge.equal(
                    @bridge.get(
                      @bridge.get(row, "attrs"),
                      @bridge.text(@bridge.value("aria-current")),
                    ),
                    @bridge.value("true"),
                  ),
                ),
                @bridge.value(@bridge.equal(i, following)),
              ])
            }),
          ])
          |> ignore
          for
            item_75226 in @bridge.entries(
              @bridge.list([
                @bridge.list([
                  @bridge.value(1.000999),
                  if @bridge.truth(adjacent) {
                    @bridge.value(0)
                  } else {
                    @bridge.value(-@bridge.number(@bridge.value(1)))
                  },
                ]),
                @bridge.list([@bridge.value(1.001), following]),
                @bridge.list([@bridge.value(1.001001), following]),
                @bridge.list([@bridge.value(2.001999), following]),
                @bridge.list([
                  @bridge.value(2.002),
                  @bridge.value(-@bridge.number(@bridge.value(1))),
                ]),
                @bridge.list([
                  @bridge.value(2.002001),
                  @bridge.value(-@bridge.number(@bridge.value(1))),
                ]),
              ]),
            ) {
            let group_75236 : @bridge.V = item_75226
            let position : @bridge.V = @bridge.get(group_75236, "0")
            let index : @bridge.V = @bridge.get(group_75236, "1")
            @bridge.put(@bridge.get(app, "video"), "currentTime", position)
            |> ignore
            @bridge.wait(() => {
              @bridge.call(@bridge.get(app, "video"), "emit", [
                @bridge.value("timeupdate"),
              ])
            })
            |> ignore
            @bridge.call(@bridge.invoke(rows, [app]), "forEach", [
              @bridge.value((row : @bridge.V, i : @bridge.V) => {
                @bridge.call(verify, "equal", [
                  @bridge.value(
                    @bridge.equal(
                      @bridge.get(
                        @bridge.get(row, "attrs"),
                        @bridge.text(@bridge.value("aria-current")),
                      ),
                      @bridge.value("true"),
                    ),
                  ),
                  @bridge.value(@bridge.equal(i, index)),
                  @bridge.value(
                    "" +
                    @bridge.text(adjacent) +
                    ": " +
                    @bridge.text(position) +
                    "",
                  ),
                ])
              }),
            ])
            |> ignore
            @bridge.wait(() => {
              @bridge.call(@bridge.get(app, "video"), "emit", [
                @bridge.value("seeked"),
              ])
            })
            |> ignore
            @bridge.call(@bridge.invoke(rows, [app]), "forEach", [
              @bridge.value((row : @bridge.V, i : @bridge.V) => {
                @bridge.call(verify, "equal", [
                  @bridge.value(
                    @bridge.equal(
                      @bridge.get(
                        @bridge.get(row, "attrs"),
                        @bridge.text(@bridge.value("aria-current")),
                      ),
                      @bridge.value("true"),
                    ),
                  ),
                  @bridge.value(@bridge.equal(i, index)),
                ])
              }),
            ])
            |> ignore
          }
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
      "edit title/start, cancel preview, stale input and recapture never change saved markers prematurely",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => {
          @bridge.invoke(add, [app, @bridge.value(1), @bridge.value("One")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(add, [app, @bridge.value(3), @bridge.value("Three")])
        })
        |> ignore
        let original : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(download.val, [app])
        })
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.invoke(actions, [app]),
              @bridge.text(@bridge.value(0)),
            ),
            "emit",
            [@bridge.value("click")],
          )
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(input, [
            app,
            @bridge.value("label"),
            @bridge.value("Unsaved"),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(input, [
            app,
            @bridge.value("start"),
            @bridge.value(4000),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(click.val, [app, @bridge.value("preview")])
        })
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
              @bridge.text(@bridge.value(0)),
            ),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Unsaved"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(click.val, [app, @bridge.value("cancel")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.wait(() => @bridge.invoke(download.val, [app])),
          original,
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.invoke(actions, [app]),
              @bridge.text(@bridge.value(0)),
            ),
            "emit",
            [@bridge.value("click")],
          )
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(input, [
            app,
            @bridge.value("label"),
            @bridge.value("Moved"),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(input, [
            app,
            @bridge.value("start"),
            @bridge.value(4000),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(click.val, [app, @bridge.value("preview")])
        })
        |> ignore
        @bridge.put(
          @bridge.invoke(get.val, [app, @bridge.value("start")]),
          "value",
          @bridge.value("4500"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(click.val, [app, @bridge.value("apply")])
        })
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(status, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Preview the current marker"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.invoke(rows, [app]), "length"),
          @bridge.value(2),
        ])
        |> ignore
        @bridge.put(
          @bridge.get(app, "video"),
          "currentTime",
          @bridge.value(4.4444),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(click.val, [app, @bridge.value("recapture")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.invoke(get.val, [app, @bridge.value("start")]),
            "value",
          ),
          @bridge.value("4444"),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.invoke(get.val, [app, @bridge.value("label")]),
            "value",
          ),
          @bridge.value("Moved"),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(save, [app])) |> ignore
        @bridge.call(verify, "equal", [
          @bridge.wait(() => @bridge.invoke(download.val, [app])),
          @bridge.invoke(expected, [
            @bridge.list([
              @bridge.list([
                @bridge.value(3000),
                @bridge.value(4444),
                @bridge.value("Three"),
              ]),
              @bridge.list([
                @bridge.value(4444),
                @bridge.value(6000),
                @bridge.value("Moved"),
              ]),
            ]),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(begin, [
            app,
            @bridge.value(0.125),
            @bridge.value("Cancel new"),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(click.val, [app, @bridge.value("preview")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(click.val, [app, @bridge.value("cancel")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.invoke(rows, [app]), "length"),
          @bridge.value(2),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(begin, [
            app,
            @bridge.value(0.125),
            @bridge.value("Keep draft"),
          ])
        })
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(2))
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(click.val, [app, @bridge.value("capture")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.invoke(get.val, [app, @bridge.value("start")]),
            "value",
          ),
          @bridge.value("125"),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.invoke(get.val, [app, @bridge.value("label")]),
            "value",
          ),
          @bridge.value("Keep draft"),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value, [
    @bridge.value(
      "remove recomputes neighboring ends, cannot erase during an edit, and empty exports stay blocked",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => {
          @bridge.invoke(add, [app, @bridge.value(0), @bridge.value("Opening")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(add, [app, @bridge.value(2), @bridge.value("Middle")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(add, [app, @bridge.value(4), @bridge.value("End")])
        })
        |> ignore
        let remove : @bridge.V = @bridge.get(
          @bridge.invoke(actions, [app, @bridge.value(1)]),
          @bridge.text(@bridge.value(1)),
        )
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.invoke(actions, [app]),
              @bridge.text(@bridge.value(0)),
            ),
            "emit",
            [@bridge.value("click")],
          )
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(remove, "emit", [@bridge.value("click")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.invoke(rows, [app]), "length"),
          @bridge.value(3),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(status, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Apply or cancel"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(click.val, [app, @bridge.value("cancel")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.invoke(actions, [app, @bridge.value(1)]),
              @bridge.text(@bridge.value(1)),
            ),
            "emit",
            [@bridge.value("click")],
          )
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.wait(() => @bridge.invoke(download.val, [app])),
          @bridge.invoke(expected, [
            @bridge.list([
              @bridge.list([
                @bridge.value(0),
                @bridge.value(4000),
                @bridge.value("Opening"),
              ]),
              @bridge.list([
                @bridge.value(4000),
                @bridge.value(6000),
                @bridge.value("End"),
              ]),
            ]),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.invoke(actions, [app]),
              @bridge.text(@bridge.value(1)),
            ),
            "emit",
            [@bridge.value("click")],
          )
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.invoke(actions, [app]),
              @bridge.text(@bridge.value(1)),
            ),
            "emit",
            [@bridge.value("click")],
          )
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.invoke(rows, [app]), "length"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.invoke(get.val, [app, @bridge.value("download")]),
            "disabled",
          ),
        ])
        |> ignore
        let n : @bridge.V = @bridge.get(@bridge.get(app, "downloads"), "length")
        @bridge.wait(() => {
          @bridge.invoke(click.val, [app, @bridge.value("download")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "downloads"), "length"),
          n,
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(status, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("1–1000"),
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
      "invalid millisecond inputs, duplicate starts and malformed labels retain original applied state and editor values",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => {
          @bridge.invoke(add, [app, @bridge.value(0), @bridge.value("Saved")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(begin, [
            app,
            @bridge.value(1),
            @bridge.value("Candidate"),
          ])
        })
        |> ignore
        for
          item_78097 in @bridge.entries(
            @bridge.list([
              @bridge.value(""),
              @bridge.value("-1"),
              @bridge.value("0.5"),
              @bridge.value("1e3"),
              @bridge.value(" 500"),
              @bridge.value("500 "),
              @bridge.value("NaN"),
              @bridge.value("Infinity"),
              @bridge.value("9007199254740993"),
              @bridge.value("6000"),
              @bridge.value("6001"),
              @bridge.value("0"),
            ]),
          ) {
          let value : @bridge.V = item_78097
          @bridge.wait(() => {
            @bridge.invoke(input, [app, @bridge.value("start"), value])
          })
          |> ignore
          @bridge.wait(() => {
            @bridge.invoke(click.val, [app, @bridge.value("preview")])
          })
          |> ignore
          @bridge.wait(() => {
            @bridge.invoke(click.val, [app, @bridge.value("apply")])
          })
          |> ignore
          @bridge.invoke(verify, [
            @bridge.get(
              @bridge.invoke(get.val, [app, @bridge.value("preview-status")]),
              "hidden",
            ),
            value,
          ])
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(@bridge.invoke(rows, [app]), "length"),
            @bridge.value(1),
            value,
          ])
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(
              @bridge.invoke(get.val, [app, @bridge.value("start")]),
              "value",
            ),
            value,
          ])
          |> ignore
          @bridge.invoke(verify, [
            @bridge.get(
              @bridge.invoke(get.val, [app, @bridge.value("apply")]),
              "disabled",
            ),
          ])
          |> ignore
        }
        @bridge.wait(() => {
          @bridge.invoke(input, [
            app,
            @bridge.value("start"),
            @bridge.value("1000"),
          ])
        })
        |> ignore
        for
          item_78505 in @bridge.entries(
            @bridge.list([
              @bridge.value(""),
              @bridge.value("  "),
              @bridge.call(@bridge.value("x"), "repeat", [@bridge.value(201)]),
              @bridge.value("a\nb"),
              @bridge.value("a\rb"),
              @bridge.value("a\tb"),
              @bridge.value("a\u0000b"),
              @bridge.value("ab"),
              @bridge.value("a\u{2028}b"),
              @bridge.value("a\u{2029}b"),
              @bridge.add(
                @bridge.value("bad"),
                @bridge.call(@bridge.global("String"), "fromCharCode", [
                  @bridge.value(55296),
                ]),
              ),
              @bridge.value("trailing\\"),
            ]),
          ) {
          let value : @bridge.V = item_78505
          @bridge.wait(() => {
            @bridge.invoke(input, [app, @bridge.value("label"), value])
          })
          |> ignore
          @bridge.wait(() => {
            @bridge.invoke(click.val, [app, @bridge.value("preview")])
          })
          |> ignore
          @bridge.invoke(verify, [
            @bridge.get(
              @bridge.invoke(get.val, [app, @bridge.value("preview-status")]),
              "hidden",
            ),
          ])
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(
              @bridge.invoke(get.val, [app, @bridge.value("label")]),
              "value",
            ),
            value,
          ])
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(@bridge.invoke(rows, [app]), "length"),
            @bridge.value(1),
          ])
          |> ignore
        }
        @bridge.wait(() => {
          @bridge.invoke(input, [
            app,
            @bridge.value("label"),
            @bridge.call(@bridge.value("🌱"), "repeat", [@bridge.value(100)]),
          ])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(save, [app])) |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.invoke(rows, [app]), "length"),
          @bridge.value(2),
        ])
        |> ignore
        @bridge.put(
          @bridge.get(app, "video"),
          "currentTime",
          @bridge.value(1.0004),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(click.val, [app, @bridge.value("capture")])
        })
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.invoke(get.val, [app, @bridge.value("editor")]),
            "hidden",
          ),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(status, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("already starts at 1000"),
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
      "capture refuses unloaded, seeking, missing/short duration, invalid, end-rounded and media-error positions",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : Ref[@bridge.V] = Ref(@bridge.missing)
        for
          item_79190 in @bridge.entries(
            @bridge.list([
              @bridge.object([("readyState", @bridge.value(0))]),
              @bridge.object([("seeking", @bridge.value(true))]),
              @bridge.object([("duration", @bridge.global("NaN"))]),
              @bridge.object([("duration", @bridge.global("Infinity"))]),
              @bridge.object([("duration", @bridge.value(0))]),
              @bridge.object([
                ("duration", @bridge.value(-@bridge.number(@bridge.value(1)))),
              ]),
              @bridge.object([("currentTime", @bridge.global("NaN"))]),
              @bridge.object([("currentTime", @bridge.global("Infinity"))]),
              @bridge.object([
                (
                  "currentTime",
                  @bridge.value(-@bridge.number(@bridge.value(0.01))),
                ),
              ]),
              @bridge.object([("currentTime", @bridge.value(6))]),
              @bridge.object([("currentTime", @bridge.value(6.1))]),
              @bridge.object([("currentTime", @bridge.value(5.9996))]),
              @bridge.object([
                ("duration", @bridge.value(2)),
                ("currentTime", @bridge.value(2)),
              ]),
              @bridge.object([
                ("error", @bridge.object([("code", @bridge.value(3))])),
              ]),
            ]),
          ) {
          let patch : @bridge.V = item_79190
          let app : @bridge.V = @bridge.invoke(setup, [])
          @bridge.call(@bridge.global("Object"), "assign", [
            @bridge.get(app, "video"),
            {
              let object_79511 = @bridge.object([])
              @bridge.put(object_79511, "currentTime", @bridge.value(1))
              |> ignore
              @bridge.call(@bridge.global("Object"), "assign", [
                object_79511, patch,
              ])
              |> ignore
              object_79511
            },
          ])
          |> ignore
          @bridge.wait(() => {
            @bridge.invoke(click.val, [app, @bridge.value("capture")])
          })
          |> ignore
          @bridge.invoke(verify, [
            @bridge.get(
              @bridge.invoke(get.val, [app, @bridge.value("editor")]),
              "hidden",
            ),
            @bridge.call(@bridge.global("JSON"), "stringify", [patch]),
          ])
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(@bridge.invoke(rows, [app]), "length"),
            @bridge.value(0),
          ])
          |> ignore
          @bridge.call(verify, "match", [
            @bridge.invoke(status, [app]),
            @bridge.construct(@bridge.global("RegExp"), [
              @bridge.value("Load the video"),
              @bridge.value(""),
            ]),
          ])
          |> ignore
        }
        app.val = @bridge.invoke(setup, [])
        @bridge.wait(() => {
          @bridge.invoke(begin, [
            app.val,
            @bridge.value(1.25),
            @bridge.value("Keep"),
          ])
        })
        |> ignore
        @bridge.put(
          @bridge.get(app.val, "video"),
          "currentTime",
          @bridge.value(2),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(@bridge.get(app.val, "video"), "emit", [
            @bridge.value("error"),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(click.val, [app.val, @bridge.value("recapture")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.invoke(get.val, [app.val, @bridge.value("start")]),
            "value",
          ),
          @bridge.value("1250"),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.invoke(get.val, [app.val, @bridge.value("label")]),
            "value",
          ),
          @bridge.value("Keep"),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(save, [app.val])) |> ignore
        @bridge.call(verify, "equal", [
          @bridge.wait(() => @bridge.invoke(download.val, [app.val])),
          @bridge.invoke(expected, [
            @bridge.list([
              @bridge.list([
                @bridge.value(1250),
                @bridge.value(6000),
                @bridge.value("Keep"),
              ]),
            ]),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.invoke(rows, [app.val]),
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
          @bridge.get(@bridge.get(app.val, "video"), "currentTime"),
          @bridge.value(2),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(status, [app.val]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Load a playable video"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(@bridge.get(app.val, "video"), "emit", [
            @bridge.value("loadedmetadata"),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.invoke(rows, [app.val]),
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
          @bridge.get(@bridge.get(app.val, "video"), "currentTime"),
          @bridge.value(1.25),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app.val, "video"), "plays"),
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
      "seek errors and shorter media preserve markers; preview is explicit and never auto-plays paused video",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => {
          @bridge.invoke(add, [app, @bridge.value(4), @bridge.value("Later")])
        })
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "duration", @bridge.value(3))
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(1))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.invoke(rows, [app]),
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
          @bridge.value(1),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(status, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Load a playable video"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "duration", @bridge.value(6))
        |> ignore
        @bridge.call(@bridge.global("Object"), "defineProperty", [
          @bridge.get(app, "video"),
          @bridge.value("currentTime"),
          @bridge.object([
            ("configurable", @bridge.value(true)),
            ("get", @bridge.value(() => @bridge.value(1))),
            (
              "set",
              @bridge.value(() => {
                return @bridge.throw_error(
                  @bridge.invoke(@bridge.global("Error"), [
                    @bridge.value("cannot seek"),
                  ]),
                )
              }),
            ),
          ]),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.invoke(rows, [app]),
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
        @bridge.call(verify, "match", [
          @bridge.invoke(status, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Could not reach"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "video"), "plays"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "video"), "paused"),
          @bridge.value(true),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.wait(() => @bridge.invoke(download.val, [app])),
          @bridge.invoke(expected, [
            @bridge.list([
              @bridge.list([
                @bridge.value(4000),
                @bridge.value(6000),
                @bridge.value("Later"),
              ]),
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
      "pending supplied seek cannot be captured, and chapter changes preserve captions, notebook source/context and repeat",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [
          @bridge.object([("nativeCaptions", @bridge.value(true))]),
        ])
        let source : @bridge.V = @bridge.get(
          @bridge.call(app, "get", [@bridge.value("screening-data")]),
          "textContent",
        )
        @bridge.wait(() => {
          @bridge.call(app, "add", [
            @bridge.value("Review original context"),
            @bridge.value(1.5),
          ])
        })
        |> ignore
        let before : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        @bridge.put(@bridge.get(app, "video"), "readyState", @bridge.value(0))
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
        @bridge.put(@bridge.get(app, "video"), "readyState", @bridge.value(1))
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(2))
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(click.val, [app, @bridge.value("capture")])
        })
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.invoke(get.val, [app, @bridge.value("editor")]),
            "hidden",
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(@bridge.get(app, "video"), "emit", [
            @bridge.value("loadedmetadata"),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(add, [
            app,
            @bridge.value(1.5),
            @bridge.value("New chapter"),
          ])
        })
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
        @bridge.call(verify, "match", [
          brief,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Opening"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(brief, "includes", [@bridge.value("New chapter")]),
            ),
          ),
        ])
        |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.wait(() => @bridge.call(app, "exported", [])),
          before,
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("screening-data")]),
            "textContent",
          ),
          source,
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(app, "chapterButtons"), "length"),
          @bridge.value(1),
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
          @bridge.value("Café 🌱"),
        ])
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(1))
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
        @bridge.wait(() => {
          @bridge.call(
            @bridge.get(
              @bridge.invoke(actions, [app]),
              @bridge.text(@bridge.value(0)),
            ),
            "emit",
            [@bridge.value("click")],
          )
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(input, [
            app,
            @bridge.value("label"),
            @bridge.value("Updated"),
          ])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(save, [app])) |> ignore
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
      "FFmetadata escapes Unicode, reserved characters and literal HTML; repeated downloads release prior URLs and failed download keeps work",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [])
        let title : @bridge.V = @bridge.value(
          "  Café 🌱 = # ; \\ path <img src=x>  ",
        )
        @bridge.wait(() => {
          @bridge.invoke(add, [app, @bridge.value(0.001), title])
        })
        |> ignore
        let text : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(download.val, [app])
        })
        @bridge.invoke(verify, [
          @bridge.call(text, "includes", [
            @bridge.value(
              "title=  Café 🌱 \\= \\# \\; \\\\ path <img src\\=x>  \n",
            ),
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
              @bridge.text(@bridge.value(0)),
            ),
            "textContent",
          ),
          @bridge.add(
            @bridge.value("Preview 00:00:00.001–00:00:06.000 · "),
            title,
          ),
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
        @bridge.wait(() => @bridge.invoke(download.val, [app])) |> ignore
        @bridge.call(verify, "deepEqual", [
          @bridge.get(app, "revoked"),
          @bridge.list([@bridge.value("blob:0")]),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(
                @bridge.call(@bridge.get(app, "created"), "filter", [
                  @bridge.value((node : @bridge.V) => {
                    @bridge.value(
                      @bridge.equal(
                        @bridge.get(node, "tag"),
                        @bridge.value("a"),
                      ),
                    )
                  }),
                ]),
                "some",
                [
                  @bridge.value((node : @bridge.V) => {
                    @bridge.method_if(
                      @bridge.get(@bridge.get(node, "parent"), "children"),
                      "includes",
                      [node],
                    )
                  }),
                ],
              ),
            ),
          ),
        ])
        |> ignore
        let failed : @bridge.V = @bridge.invoke(setup, [
          @bridge.object([("downloadError", @bridge.value(true))]),
        ])
        @bridge.wait(() => {
          @bridge.invoke(add, [failed, @bridge.value(0), @bridge.value("Saved")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(click.val, [failed, @bridge.value("download")])
        })
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.get(failed, "downloads"), "length"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(status, [failed]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Could not download chapters"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.invoke(rows, [failed]), "length"),
          @bridge.value(1),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.value(
            !@bridge.truth(
              @bridge.get(
                @bridge.invoke(get.val, [failed, @bridge.value("download")]),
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
      "unsupported screening duration blocks capture and never invents native project/timeline identities",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : Ref[@bridge.V] = Ref(@bridge.missing)
        for
          item_83385 in @bridge.entries(
            @bridge.list([
              @bridge.value(0),
              @bridge.value(-@bridge.number(@bridge.value(1))),
              @bridge.value(0.5),
              @bridge.value(7200001),
              @bridge.null_value,
            ]),
          ) {
          let duration_ms : @bridge.V = item_83385
          let app : @bridge.V = @bridge.invoke(setup, [
            @bridge.object([
              (
                "data",
                @bridge.object([
                  ("duration_ms", duration_ms),
                  ("chapters", @bridge.list([])),
                  ("cues", @bridge.list([])),
                ]),
              ),
            ]),
          ])
          @bridge.wait(() => {
            @bridge.invoke(click.val, [app, @bridge.value("capture")])
          })
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(@bridge.invoke(rows, [app]), "length"),
            @bridge.value(0),
          ])
          |> ignore
          @bridge.invoke(verify, [
            @bridge.get(
              @bridge.invoke(get.val, [app, @bridge.value("capture")]),
              "disabled",
            ),
          ])
          |> ignore
          @bridge.wait(() => {
            @bridge.invoke(click.val, [app, @bridge.value("download")])
          })
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(@bridge.get(app, "downloads"), "length"),
            @bridge.value(0),
          ])
          |> ignore
        }
        app.val = @bridge.invoke(setup, [
          @bridge.object([
            (
              "data",
              @bridge.object([
                ("duration_ms", @bridge.value(7200000)),
                ("chapters", @bridge.list([])),
                ("cues", @bridge.list([])),
              ]),
            ),
          ]),
        ])
        @bridge.put(
          @bridge.get(app.val, "video"),
          "duration",
          @bridge.value(7200),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(add, [
            app.val,
            @bridge.value(7199.999),
            @bridge.value("Last millisecond"),
          ])
        })
        |> ignore
        let text : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(download.val, [app.val])
        })
        @bridge.invoke(verify, [
          @bridge.call(text, "includes", [
            @bridge.value("START=7199999\nEND=7200000"),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(
                @bridge.construct(@bridge.global("RegExp"), [
                  @bridge.value(
                    "project_id|timeline_id|marker_id|ticks_per_second|chapter-draft",
                  ),
                  @bridge.value(""),
                ]),
                "test",
                [text],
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
      "actual production marker handlers cap the session at 1000 without truncation",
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
        let initial_created : @bridge.V = @bridge.get(
          @bridge.get(app, "created"),
          "length",
        )
        for i = @bridge.value(0)
            @bridge.truth(
             @bridge.value(
               @bridge.number(i) < @bridge.number(@bridge.value(1000)),
             ),
           )
            i = @bridge.add(i, @bridge.value(1)) {
          @bridge.wait(() => {
            @bridge.invoke(add, [
              app,
              @bridge.value(
                @bridge.number(i) / @bridge.number(@bridge.value(1000)),
              ),
              @bridge.add(@bridge.value("M"), i),
            ])
          })
          |> ignore
          @bridge.call(@bridge.get(app, "created"), "splice", [initial_created])
          |> ignore
        }
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.invoke(rows, [app]), "length"),
          @bridge.value(1000),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.invoke(get.val, [app, @bridge.value("capture")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(2))
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(click.val, [app, @bridge.value("capture")])
        })
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.invoke(get.val, [app, @bridge.value("editor")]),
            "hidden",
          ),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(@bridge.invoke(rows, [app]), "length"),
          @bridge.value(1000),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.invoke(status, [app]),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("already has 1000"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        let text : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(download.val, [app])
        })
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.alternative(
              @bridge.call(text, "match", [
                @bridge.construct(@bridge.global("RegExp"), [
                  @bridge.value("\\[CHAPTER\\]"),
                  @bridge.value("g"),
                ]),
              ]),
              () => @bridge.list([]),
            ),
            "length",
          ),
          @bridge.value(1000),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.call(text, "endsWith", [
            @bridge.value("START=999\nEND=6000\ntitle=M999\n"),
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
      "independent FFmpeg/FFprobe roundtrip uses the real downloaded FFmetadata bytes and tiny synthetic media",
    ),
    @bridge.value((t : @bridge.V) => {
      @bridge.promise(() => {
        if @bridge.truth(
            @bridge.value(
              !@bridge.truth(
                @bridge.get(
                  @bridge.get(@bridge.global("process"), "env"),
                  "R614_FORMAT_DIR",
                ),
              ),
            ),
          ) {
          @bridge.call(t, "skip", [
            @bridge.value(
              "Set R614_FORMAT_DIR to a private empty evidence directory for the real format roundtrip.",
            ),
          ])
          |> ignore
          return @bridge.missing
        }
        let dir : @bridge.V = @bridge.call(path, "resolve", [
          @bridge.get(
            @bridge.get(@bridge.global("process"), "env"),
            "R614_FORMAT_DIR",
          ),
        ])
        @bridge.call(fs, "mkdirSync", [
          dir,
          @bridge.object([("recursive", @bridge.value(true))]),
        ])
        |> ignore
        let app : @bridge.V = @bridge.invoke(setup, [])
        @bridge.wait(() => {
          @bridge.invoke(add, [
            app,
            @bridge.value(0.125),
            @bridge.value("Café 🌱 = ; # \\ path"),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(add, [
            app,
            @bridge.value(2.001),
            @bridge.value("<literal> chapter"),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(add, [
            app,
            @bridge.value(5.999),
            @bridge.value("Final"),
          ])
        })
        |> ignore
        let metadata : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(download.val, [app])
        })
        @bridge.call(fs, "writeFileSync", [
          @bridge.call(path, "join", [dir, @bridge.value("authored.ffmetadata")]),
          metadata,
          @bridge.object([("flag", @bridge.value("wx"))]),
        ])
        |> ignore
        let run : @bridge.V = @bridge.value((
          binary : @bridge.V,
          args : @bridge.V,
        ) => {
          let result : @bridge.V = @bridge.invoke(spawn_sync, [
            binary,
            args,
            @bridge.object([
              ("encoding", @bridge.value("utf8")),
              ("timeout", @bridge.value(30000)),
              ("maxBuffer", @bridge.value(65536)),
            ]),
          ])
          @bridge.call(verify, "equal", [
            @bridge.get(result, "status"),
            @bridge.value(0),
            @bridge.add(
              @bridge.add(binary, @bridge.value(": ")),
              @bridge.get(result, "stderr"),
            ),
          ])
          |> ignore
          return @bridge.get(result, "stdout")
        })
        let media : @bridge.V = @bridge.call(path, "join", [
          dir,
          @bridge.value("synthetic-six-seconds.mkv"),
        ])
        @bridge.invoke(run, [
          @bridge.value("ffmpeg"),
          @bridge.list([
            @bridge.value("-nostdin"),
            @bridge.value("-v"),
            @bridge.value("error"),
            @bridge.value("-f"),
            @bridge.value("lavfi"),
            @bridge.value("-i"),
            @bridge.value("color=c=black:s=16x16:r=1:d=6"),
            @bridge.value("-f"),
            @bridge.value("ffmetadata"),
            @bridge.value("-i"),
            @bridge.call(path, "join", [
              dir,
              @bridge.value("authored.ffmetadata"),
            ]),
            @bridge.value("-map"),
            @bridge.value("0:v:0"),
            @bridge.value("-map_metadata"),
            @bridge.value("1"),
            @bridge.value("-map_chapters"),
            @bridge.value("1"),
            @bridge.value("-c:v"),
            @bridge.value("ffv1"),
            @bridge.value("-n"),
            media,
          ]),
        ])
        |> ignore
        let raw : @bridge.V = @bridge.invoke(run, [
          @bridge.value("ffprobe"),
          @bridge.list([
            @bridge.value("-v"),
            @bridge.value("error"),
            @bridge.value("-show_chapters"),
            @bridge.value("-of"),
            @bridge.value("json"),
            media,
          ]),
        ])
        @bridge.call(fs, "writeFileSync", [
          @bridge.call(path, "join", [
            dir,
            @bridge.value("ffprobe-chapters.json"),
          ]),
          raw,
          @bridge.object([("flag", @bridge.value("wx"))]),
        ])
        |> ignore
        let actual : @bridge.V = @bridge.get(
          @bridge.call(@bridge.global("JSON"), "parse", [raw]),
          "chapters",
        )
        @bridge.call(verify, "equal", [
          @bridge.get(actual, "length"),
          @bridge.value(3),
        ])
        |> ignore
        let markers : @bridge.V = @bridge.list([
          @bridge.list([
            @bridge.value(125),
            @bridge.value(2001),
            @bridge.value("Café 🌱 = ; # \\ path"),
          ]),
          @bridge.list([
            @bridge.value(2001),
            @bridge.value(5999),
            @bridge.value("<literal> chapter"),
          ]),
          @bridge.list([
            @bridge.value(5999),
            @bridge.value(6000),
            @bridge.value("Final"),
          ]),
        ])
        @bridge.call(actual, "forEach", [
          @bridge.value((chapter : @bridge.V, i : @bridge.V) => {
            @bridge.call(verify, "equal", [
              @bridge.invoke(@bridge.global("Number"), [
                @bridge.get(chapter, "start_time"),
              ]),
              @bridge.value(
                @bridge.number(
                  @bridge.get(
                    @bridge.get(markers, @bridge.text(i)),
                    @bridge.text(@bridge.value(0)),
                  ),
                ) /
                @bridge.number(@bridge.value(1000)),
              ),
            ])
            |> ignore
            @bridge.call(verify, "equal", [
              @bridge.invoke(@bridge.global("Number"), [
                @bridge.get(chapter, "end_time"),
              ]),
              @bridge.value(
                @bridge.number(
                  @bridge.get(
                    @bridge.get(markers, @bridge.text(i)),
                    @bridge.text(@bridge.value(1)),
                  ),
                ) /
                @bridge.number(@bridge.value(1000)),
              ),
            ])
            |> ignore
            @bridge.call(verify, "equal", [
              @bridge.get(@bridge.get(chapter, "tags"), "title"),
              @bridge.get(
                @bridge.get(markers, @bridge.text(i)),
                @bridge.text(@bridge.value(2)),
              ),
            ])
            |> ignore
            @bridge.missing
          }),
        ])
        |> ignore
        @bridge.invoke(run, [
          @bridge.value("ffmpeg"),
          @bridge.list([
            @bridge.value("-nostdin"),
            @bridge.value("-v"),
            @bridge.value("error"),
            @bridge.value("-i"),
            media,
            @bridge.value("-f"),
            @bridge.value("ffmetadata"),
            @bridge.value("-n"),
            @bridge.call(path, "join", [
              dir,
              @bridge.value("extracted.ffmetadata"),
            ]),
          ]),
        ])
        |> ignore
        @bridge.call(fs, "writeFileSync", [
          @bridge.call(path, "join", [dir, @bridge.value("qualification.json")]),
          @bridge.add(
            @bridge.call(@bridge.global("JSON"), "stringify", [
              @bridge.object([
                ("passed", @bridge.value(true)),
                ("format_only", @bridge.value(true)),
                ("production_download", @bridge.value(true)),
                ("chapters", @bridge.value(3)),
                (
                  "synthetic_media_bytes",
                  @bridge.get(@bridge.call(fs, "statSync", [media]), "size"),
                ),
                ("native_chapter_importer_run", @bridge.value(false)),
                ("browser_run", @bridge.value(false)),
              ]),
              @bridge.null_value,
              @bridge.value(2),
            ]),
            @bridge.value("\n"),
          ),
          @bridge.object([("flag", @bridge.value("wx"))]),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
}
