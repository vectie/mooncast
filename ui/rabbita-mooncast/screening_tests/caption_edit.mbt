///|
fn caption_edit(harness : @bridge.V) -> Unit {
  let test_value : Ref[@bridge.V] = Ref(@bridge.missing)
  let verify : Ref[@bridge.V] = Ref(@bridge.missing)
  let cues : Ref[@bridge.V] = Ref(@bridge.missing)
  let validate_draft : Ref[@bridge.V] = Ref(@bridge.missing)
  let decode_vtt : Ref[@bridge.V] = Ref(@bridge.missing)
  validate_draft.val = @bridge.value((
    draft : @bridge.V,
    expected_cues : @bridge.V,
  ) => {
    @bridge.call(verify.val, "deepEqual", [
      @bridge.call(
        @bridge.call(@bridge.global("Object"), "keys", [draft]),
        "sort",
        [],
      ),
      @bridge.list([
        @bridge.value("contract"),
        @bridge.value("cues"),
        @bridge.value("duration_ms"),
        @bridge.value("source_file"),
      ]),
    ])
    |> ignore
    @bridge.call(verify.val, "equal", [
      @bridge.get(draft, "contract"),
      @bridge.value("mooncast.caption-draft.v1"),
    ])
    |> ignore
    @bridge.call(verify.val, "equal", [
      @bridge.get(draft, "duration_ms"),
      @bridge.value(6000),
    ])
    |> ignore
    @bridge.call(verify.val, "match", [
      @bridge.get(draft, "source_file"),
      @bridge.construct(@bridge.global("RegExp"), [
        @bridge.value("^screening media\\.mp4; recorded SHA-256: [a-f0-9]{64}$"),
        @bridge.value(""),
      ]),
    ])
    |> ignore
    @bridge.call(verify.val, "equal", [
      @bridge.get(@bridge.get(draft, "cues"), "length"),
      @bridge.get(expected_cues, "length"),
    ])
    |> ignore
    @bridge.call(@bridge.get(draft, "cues"), "forEach", [
      @bridge.value((cue : @bridge.V, index : @bridge.V) => {
        @bridge.call(verify.val, "deepEqual", [
          @bridge.call(
            @bridge.call(@bridge.global("Object"), "keys", [cue]),
            "sort",
            [],
          ),
          @bridge.list([
            @bridge.value("end_ms"),
            @bridge.value("start_ms"),
            @bridge.value("text"),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "deepEqual", [
          cue,
          @bridge.get(expected_cues, @bridge.text(index)),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.and_then(
            @bridge.call(@bridge.global("Number"), "isInteger", [
              @bridge.get(cue, "start_ms"),
            ]),
            () => {
              @bridge.call(@bridge.global("Number"), "isInteger", [
                @bridge.get(cue, "end_ms"),
              ])
            },
          ),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.and_then(
            @bridge.and_then(
              @bridge.value(
                @bridge.number(@bridge.get(cue, "start_ms")) >=
                @bridge.number(@bridge.value(0)),
              ),
              () => {
                @bridge.value(
                  @bridge.number(@bridge.get(cue, "start_ms")) <
                  @bridge.number(@bridge.get(cue, "end_ms")),
                )
              },
            ),
            () => {
              @bridge.value(
                @bridge.number(@bridge.get(cue, "end_ms")) <=
                @bridge.number(@bridge.get(draft, "duration_ms")),
              )
            },
          ),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.alternative(
            @bridge.value(@bridge.equal(index, @bridge.value(0))),
            () => {
              @bridge.value(
                @bridge.number(@bridge.get(cue, "start_ms")) >=
                @bridge.number(
                  @bridge.get(
                    @bridge.get(
                      @bridge.get(draft, "cues"),
                      @bridge.text(
                        @bridge.value(
                          @bridge.number(index) -
                          @bridge.number(@bridge.value(1)),
                        ),
                      ),
                    ),
                    "start_ms",
                  ),
                ),
              )
            },
          ),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.and_then(
            @bridge.and_then(
              @bridge.call(@bridge.get(cue, "text"), "trim", []),
              () => {
                @bridge.value(
                  @bridge.number(
                    @bridge.get(@bridge.get(cue, "text"), "length"),
                  ) <=
                  @bridge.number(@bridge.value(2000)),
                )
              },
            ),
            () => {
              @bridge.value(
                !@bridge.truth(
                  @bridge.call(
                    @bridge.construct(@bridge.global("RegExp"), [
                      @bridge.value("[<>\\x00-\\x09\\x0b-\\x1f]"),
                      @bridge.value(""),
                    ]),
                    "test",
                    [@bridge.get(cue, "text")],
                  ),
                ),
              )
            },
          ),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.call(
            @bridge.call(@bridge.get(cue, "text"), "split", [
              @bridge.value("\n"),
            ]),
            "every",
            [
              @bridge.value((line : @bridge.V) => @bridge.call(line, "trim", [])),
            ],
          ),
        ])
        |> ignore
        @bridge.missing
      }),
    ])
    |> ignore
    @bridge.missing
  })
  decode_vtt.val = @bridge.value((raw : @bridge.V) => {
    @bridge.invoke(verify.val, [
      @bridge.call(raw, "startsWith", [@bridge.value("WEBVTT\n\n")]),
    ])
    |> ignore
    return @bridge.call(
      @bridge.call(
        @bridge.call(
          @bridge.call(raw, "slice", [@bridge.value(8)]),
          "trimEnd",
          [],
        ),
        "split",
        [@bridge.value("\n\n")],
      ),
      "map",
      [
        @bridge.value((block : @bridge.V, index : @bridge.V) => {
          let group_23008 : @bridge.V = @bridge.call(block, "split", [
            @bridge.value("\n"),
          ])
          let number : @bridge.V = @bridge.get(group_23008, "0")
          let range : @bridge.V = @bridge.get(group_23008, "1")
          let lines : @bridge.V = @bridge.call(group_23008, "slice", [
            @bridge.value(2),
          ])
          @bridge.call(verify.val, "equal", [
            @bridge.invoke(@bridge.global("Number"), [number]),
            @bridge.add(index, @bridge.value(1)),
          ])
          |> ignore
          let clock : @bridge.V = @bridge.value((value : @bridge.V) => {
            @bridge.call(verify.val, "match", [
              value,
              @bridge.construct(@bridge.global("RegExp"), [
                @bridge.value("^\\d{2}:\\d{2}:\\d{2}\\.\\d{3}$"),
                @bridge.value(""),
              ]),
            ])
            |> ignore
            let group_23167 : @bridge.V = @bridge.call(value, "split", [
              @bridge.value(":"),
            ])
            let h : @bridge.V = @bridge.get(group_23167, "0")
            let m : @bridge.V = @bridge.get(group_23167, "1")
            let rest : @bridge.V = @bridge.get(group_23167, "2")
            return @bridge.add(
              @bridge.add(
                @bridge.value(
                  @bridge.number(@bridge.invoke(@bridge.global("Number"), [h])) *
                  @bridge.number(@bridge.value(3600000)),
                ),
                @bridge.value(
                  @bridge.number(@bridge.invoke(@bridge.global("Number"), [m])) *
                  @bridge.number(@bridge.value(60000)),
                ),
              ),
              @bridge.call(@bridge.global("Math"), "round", [
                @bridge.value(
                  @bridge.number(
                    @bridge.invoke(@bridge.global("Number"), [rest]),
                  ) *
                  @bridge.number(@bridge.value(1000)),
                ),
              ]),
            )
          })
          let group_23279 : @bridge.V = @bridge.call(range, "split", [
            @bridge.value(" --> "),
          ])
          let start : @bridge.V = @bridge.get(group_23279, "0")
          let end : @bridge.V = @bridge.get(group_23279, "1")
          return @bridge.object([
            ("start_ms", @bridge.invoke(clock, [start])),
            ("end_ms", @bridge.invoke(clock, [end])),
            (
              "text",
              @bridge.call(
                @bridge.call(lines, "join", [@bridge.value("\n")]),
                "replace",
                [
                  @bridge.construct(@bridge.global("RegExp"), [
                    @bridge.value("&amp;"),
                    @bridge.value("g"),
                  ]),
                  @bridge.value("&"),
                ],
              ),
            ),
          ])
        }),
      ],
    )
  })
  test_value.val = @bridge.invoke(loader(), [@bridge.value("node:test")])
  verify.val = @bridge.invoke(loader(), [@bridge.value("node:assert/strict")])
  let fs : @bridge.V = @bridge.invoke(loader(), [@bridge.value("node:fs")])
  let path : @bridge.V = @bridge.invoke(loader(), [@bridge.value("node:path")])
  let os : @bridge.V = @bridge.invoke(loader(), [@bridge.value("node:os")])
  let crypto : @bridge.V = @bridge.invoke(loader(), [
    @bridge.value("node:crypto"),
  ])
  let group_20926 : @bridge.V = harness
  let setup : @bridge.V = @bridge.get(group_20926, "setup")
  let script : @bridge.V = @bridge.get(group_20926, "script")
  cues.val = @bridge.list([
    @bridge.object([
      ("start_ms", @bridge.value(125)),
      ("end_ms", @bridge.value(2400)),
      ("text", @bridge.value("Original first line")),
    ]),
    @bridge.object([
      ("start_ms", @bridge.value(1800)),
      ("end_ms", @bridge.value(3200)),
      ("text", @bridge.value("Overlapping speaker")),
    ]),
    @bridge.object([
      ("start_ms", @bridge.value(4250)),
      ("end_ms", @bridge.value(5875)),
      ("text", @bridge.value("Closing line")),
    ]),
  ])
  let fixture : @bridge.V = @bridge.value((options : @bridge.V) => {
    @bridge.invoke(setup, [
      {
        let object_21169 = @bridge.object([])
        @bridge.put(object_21169, "data", @bridge.object([("cues", cues.val)]))
        |> ignore
        @bridge.call(@bridge.global("Object"), "assign", [object_21169, options])
        |> ignore
        object_21169
      },
    ])
  })
  let edit : @bridge.V = @bridge.value((app : @bridge.V, index : @bridge.V) => {
    @bridge.call(
      @bridge.get(@bridge.get(app, "editButtons"), @bridge.text(index)),
      "emit",
      [@bridge.value("click")],
    )
  })
  let type_value : @bridge.V = @bridge.value((app : @bridge.V, text : @bridge.V) => {
    @bridge.promise(() => {
      @bridge.put(
        @bridge.call(app, "get", [@bridge.value("caption-edit-text")]),
        "value",
        text,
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
      @bridge.missing
    })
  })
  let save : @bridge.V = @bridge.value((
    app : @bridge.V,
    index : @bridge.V,
    text : @bridge.V,
  ) => {
    @bridge.promise(() => {
      @bridge.wait(() => @bridge.invoke(edit, [app, index])) |> ignore
      @bridge.wait(() => @bridge.invoke(type_value, [app, text])) |> ignore
      @bridge.wait(() => {
        @bridge.call(app, "click", [@bridge.value("caption-edit-save")])
      })
      |> ignore
      @bridge.missing
    })
  })
  let download : @bridge.V = @bridge.value((app : @bridge.V, format : @bridge.V) => {
    @bridge.promise(() => {
      let before : @bridge.V = @bridge.get(
        @bridge.get(app, "downloads"),
        "length",
      )
      @bridge.wait(() => {
        @bridge.call(app, "click", [
          @bridge.add(@bridge.value("caption-download-"), format),
        ])
      })
      |> ignore
      @bridge.call(verify.val, "equal", [
        @bridge.get(@bridge.get(app, "downloads"), "length"),
        @bridge.add(before, @bridge.value(1)),
      ])
      |> ignore
      return @bridge.call(@bridge.get(app, "downloads"), "at", [
        @bridge.value(-@bridge.number(@bridge.value(1))),
      ])
    })
  })
  let text_at : @bridge.V = @bridge.value((app : @bridge.V, index : @bridge.V) => {
    @bridge.get(
      @bridge.call(
        @bridge.get(@bridge.get(app, "cueRows"), @bridge.text(index)),
        "querySelector",
        [@bridge.value(".words")],
      ),
      "textContent",
    )
  })
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "production HTML exposes cue-specific editing, labels, disabled startup and unchanged native draft contract",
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
        item_23651 in @bridge.entries(
          @bridge.list([
            @bridge.value("caption-edit-title"),
            @bridge.value("caption-edit-anchor"),
            @bridge.value("caption-edit-text"),
            @bridge.value("caption-edit-save"),
            @bridge.value("caption-edit-cancel"),
            @bridge.value("caption-edit-restore"),
            @bridge.value("caption-edit-status"),
            @bridge.value("caption-download-json"),
            @bridge.value("caption-download-vtt"),
          ]),
        ) {
        let id : @bridge.V = item_23651
        @bridge.invoke(verify.val, [
          @bridge.call(source, "includes", [
            @bridge.add(
              @bridge.add(@bridge.value("id=\""), id),
              @bridge.value("\""),
            ),
          ]),
        ])
        |> ignore
      }
      @bridge.call(verify.val, "match", [
        source,
        @bridge.construct(@bridge.global("RegExp"), [
          @bridge.value("<label for=\"caption-edit-text\">"),
          @bridge.value(""),
        ]),
      ])
      |> ignore
      @bridge.call(verify.val, "match", [
        source,
        @bridge.construct(@bridge.global("RegExp"), [
          @bridge.value("id=\"caption-edit-status\" role=\"status\""),
          @bridge.value(""),
        ]),
      ])
      |> ignore
      @bridge.call(verify.val, "match", [
        source,
        @bridge.construct(@bridge.global("RegExp"), [
          @bridge.value("data-caption-edit-index="),
          @bridge.value(""),
        ]),
      ])
      |> ignore
      @bridge.call(verify.val, "match", [
        source,
        @bridge.construct(@bridge.global("RegExp"), [
          @bridge.value(
            "id=\"caption-edit-text\"[^>]*maxlength=\"2000\"[^>]*disabled",
          ),
          @bridge.value(""),
        ]),
      ])
      |> ignore
      for
        item_24159 in @bridge.entries(
          @bridge.list([
            @bridge.value("caption-edit-save"),
            @bridge.value("caption-download-json"),
            @bridge.value("caption-download-vtt"),
          ]),
        ) {
        let id : @bridge.V = item_24159
        @bridge.call(verify.val, "match", [
          source,
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.add(
              @bridge.add(@bridge.value("id=\""), id),
              @bridge.value("\"[^>]*disabled"),
            ),
          ]),
        ])
        |> ignore
      }
      let consumer : @bridge.V = @bridge.call(fs, "readFileSync", [
        @bridge.call(path, "join", [
          script_dir(),
          @bridge.value("../editor/captions/draft.mbt"),
        ]),
        @bridge.value("utf8"),
      ])
      @bridge.call(verify.val, "match", [
        consumer,
        @bridge.construct(@bridge.global("RegExp"), [
          @bridge.value(
            "contract : String\\s+source_file : String\\s+duration_ms : Int32\\s+cues : Array\\[Caption\\]",
          ),
          @bridge.value(""),
        ]),
      ])
      |> ignore
      @bridge.call(verify.val, "match", [
        consumer,
        @bridge.construct(@bridge.global("RegExp"), [
          @bridge.value("pub fn read_draft\\(text : String\\)"),
          @bridge.value(""),
        ]),
      ])
      |> ignore
      @bridge.call(verify.val, "match", [
        consumer,
        @bridge.construct(@bridge.global("RegExp"), [
          @bridge.value("mooncast\\.caption-draft\\.v1"),
          @bridge.value(""),
        ]),
      ])
      |> ignore
      @bridge.invoke(verify.val, [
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
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "edit stays on the selected overlapping cue while playback changes; saved fallback previews exact wording",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [])
        @bridge.put(@bridge.get(app, "video"), "paused", @bridge.value(false))
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(1))
        |> ignore
        @bridge.wait(() => @bridge.invoke(edit, [app, @bridge.value(1)]))
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(type_value, [
            app,
            @bridge.value("Speaker two: Café 🌱\nKeep this second line."),
          ])
        })
        |> ignore
        @bridge.put(
          @bridge.get(app, "video"),
          "currentTime",
          @bridge.value(4.5),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(@bridge.get(app, "video"), "emit", [
            @bridge.value("timeupdate"),
          ])
        })
        |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-anchor")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("caption 2 of 3: 00:00:01.800–00:00:03.200"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-text")]),
            "value",
          ),
          @bridge.value("Speaker two: Café 🌱\nKeep this second line."),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-edit-save")])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "video"), "currentTime"),
          @bridge.value(4.5),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "video"), "paused"),
          @bridge.value(false),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "video"), "plays"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.invoke(text_at, [app, @bridge.value(0)]),
          @bridge.get(
            @bridge.get(cues.val, @bridge.text(@bridge.value(0))),
            "text",
          ),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.invoke(text_at, [app, @bridge.value(1)]),
          @bridge.value("Speaker two: Café 🌱\nKeep this second line."),
        ])
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(2))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(@bridge.get(app, "video"), "emit", [
            @bridge.value("timeupdate"),
          ])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-fallback")]),
            "textContent",
          ),
          @bridge.value(
            "Original first line\nSpeaker two: Café 🌱\nKeep this second line.",
          ),
        ])
        |> ignore
        @bridge.put(
          @bridge.get(app, "video"),
          "currentTime",
          @bridge.value(3.2),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(@bridge.get(app, "video"), "emit", [
            @bridge.value("timeupdate"),
          ])
        })
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-fallback")]),
            "hidden",
          ),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "native caption text changes preserve cue clocks, toggle mode and paused playback",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [
          @bridge.object([("nativeCaptions", @bridge.value(true))]),
        ])
        let track : @bridge.V = @bridge.get(
          @bridge.get(@bridge.get(app, "video"), "tracks"),
          @bridge.text(@bridge.value(0)),
        )
        let clocks : @bridge.V = @bridge.call(
          @bridge.get(track, "cues"),
          "map",
          [
            @bridge.value((cue : @bridge.V) => {
              @bridge.list([
                @bridge.get(cue, "startTime"),
                @bridge.get(cue, "endTime"),
              ])
            }),
          ],
        )
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("captions-toggle")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(save, [
            app,
            @bridge.value(0),
            @bridge.value("Fish & chips &lt; literal"),
          ])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(track, "cues"),
              @bridge.text(@bridge.value(0)),
            ),
            "text",
          ),
          @bridge.value("Fish &amp; chips &amp;lt; literal"),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(track, "mode"),
          @bridge.value("disabled"),
        ])
        |> ignore
        @bridge.call(verify.val, "deepEqual", [
          @bridge.call(@bridge.get(track, "cues"), "map", [
            @bridge.value((cue : @bridge.V) => {
              @bridge.list([
                @bridge.get(cue, "startTime"),
                @bridge.get(cue, "endTime"),
              ])
            }),
          ]),
          clocks,
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "video"), "currentTime"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "video"), "paused"),
          @bridge.value(true),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "video"), "plays"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("captions-toggle")])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(track, "mode"),
          @bridge.value("showing"),
        ])
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(1))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(@bridge.get(app, "video"), "emit", [
            @bridge.value("timeupdate"),
          ])
        })
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-fallback")]),
            "hidden",
          ),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "caption text update failure uses corrected fallback and keeps downloadable saved wording",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [
          @bridge.object([("nativeCaptions", @bridge.value(true))]),
        ])
        @bridge.put(
          @bridge.get(app, "video"),
          "rejectTextUpdate",
          @bridge.value(true),
        )
        |> ignore
        @bridge.put(@bridge.get(app, "video"), "currentTime", @bridge.value(1))
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(save, [
            app,
            @bridge.value(0),
            @bridge.value("Corrected fallback"),
          ])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(@bridge.get(app, "video"), "tracks"),
              @bridge.text(@bridge.value(0)),
            ),
            "mode",
          ),
          @bridge.value("disabled"),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-fallback")]),
            "textContent",
          ),
          @bridge.value("Corrected fallback"),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-fallback")]),
            "hidden",
          ),
          @bridge.value(false),
        ])
        |> ignore
        let draft : @bridge.V = @bridge.call(@bridge.global("JSON"), "parse", [
          @bridge.resolve(
            @bridge.call(
              @bridge.get(
                @bridge.resolve(
                  @bridge.invoke(download, [app, @bridge.value("json")]),
                ),
                "blob",
              ),
              "text",
              [],
            ),
          ),
        ])
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(draft, "cues"),
              @bridge.text(@bridge.value(0)),
            ),
            "text",
          ),
          @bridge.value("Corrected fallback"),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "saved corrections participate in transcript search without changing cue selection or timing",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [])
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("search")]),
          "value",
          @bridge.value("Original"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.call(app, "get", [@bridge.value("search")]),
            "emit",
            [@bridge.value("input")],
          )
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(@bridge.get(app, "cueRows"), "filter", [
              @bridge.value((row : @bridge.V) => {
                @bridge.value(!@bridge.truth(@bridge.get(row, "hidden")))
              }),
            ]),
            "length",
          ),
          @bridge.value(1),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(save, [
            app,
            @bridge.value(0),
            @bridge.value("Corrected orchard"),
          ])
        })
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.call(@bridge.get(app, "cueRows"), "every", [
            @bridge.value((row : @bridge.V) => @bridge.get(row, "hidden")),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-anchor")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("caption 1 of 3"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("search")]),
          "value",
          @bridge.value("ORCHARD"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.call(app, "get", [@bridge.value("search")]),
            "emit",
            [@bridge.value("input")],
          )
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(@bridge.get(app, "cueRows"), "filter", [
              @bridge.value((row : @bridge.V) => {
                @bridge.value(!@bridge.truth(@bridge.get(row, "hidden")))
              }),
            ]),
            "length",
          ),
          @bridge.value(1),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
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
            "emit",
            [@bridge.value("click")],
          )
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "video"), "currentTime"),
          @bridge.value(0.125),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.get(
              @bridge.get(app, "editButtons"),
              @bridge.text(@bridge.value(0)),
            ),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("corrected"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "switch and downloads protect unfinished wording; cancel and supplied-wording reset are explicit",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [])
        @bridge.wait(() => {
          @bridge.invoke(save, [
            app,
            @bridge.value(0),
            @bridge.value("Saved correction"),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(type_value, [app, @bridge.value("Unfinished revision")])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(edit, [app, @bridge.value(1)]))
        |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-anchor")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("caption 1 of 3"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-text")]),
            "value",
          ),
          @bridge.value("Unfinished revision"),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-download-json")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-download-json")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-download-vtt")])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "downloads"), "length"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-edit-cancel")])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.invoke(text_at, [app, @bridge.value(0)]),
          @bridge.value("Saved correction"),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-text")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.wait(() => @bridge.invoke(edit, [app, @bridge.value(0)]))
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-edit-restore")])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-text")]),
            "value",
          ),
          @bridge.get(
            @bridge.get(cues.val, @bridge.text(@bridge.value(0))),
            "text",
          ),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.invoke(text_at, [app, @bridge.value(0)]),
          @bridge.value("Saved correction"),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-edit-cancel")])
        })
        |> ignore
        @bridge.wait(() => @bridge.invoke(edit, [app, @bridge.value(0)]))
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-text")]),
            "value",
          ),
          @bridge.value("Saved correction"),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-edit-restore")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-edit-save")])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.invoke(text_at, [app, @bridge.value(0)]),
          @bridge.get(
            @bridge.get(cues.val, @bridge.text(@bridge.value(0))),
            "text",
          ),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("0 of 3 captions corrected"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "plain-text caption validation blocks unsupported markup, empty lines and controls without changing saved text",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [])
        @bridge.wait(() => @bridge.invoke(edit, [app, @bridge.value(0)]))
        |> ignore
        for
          item_29243 in @bridge.entries(
            @bridge.list([
              @bridge.value(""),
              @bridge.value("  "),
              @bridge.value("One\n \nTwo"),
              @bridge.value("<b>text</b>"),
              @bridge.value("Tab\ttext"),
              @bridge.value("Carriage\rreturn"),
              @bridge.call(@bridge.value("x"), "repeat", [@bridge.value(2001)]),
            ]),
          ) {
          let bad : @bridge.V = item_29243
          @bridge.wait(() => @bridge.invoke(type_value, [app, bad])) |> ignore
          @bridge.wait(() => {
            @bridge.call(app, "click", [@bridge.value("caption-edit-save")])
          })
          |> ignore
          @bridge.call(verify.val, "equal", [
            @bridge.invoke(text_at, [app, @bridge.value(0)]),
            @bridge.get(
              @bridge.get(cues.val, @bridge.text(@bridge.value(0))),
              "text",
            ),
          ])
          |> ignore
          @bridge.call(verify.val, "equal", [
            @bridge.get(
              @bridge.call(app, "get", [@bridge.value("caption-edit-text")]),
              "value",
            ),
            bad,
          ])
          |> ignore
          @bridge.invoke(verify.val, [
            @bridge.get(
              @bridge.call(app, "get", [@bridge.value("caption-download-json")]),
              "disabled",
            ),
          ])
          |> ignore
        }
        @bridge.wait(() => {
          @bridge.invoke(type_value, [
            app,
            @bridge.add(
              @bridge.call(@bridge.value("é"), "repeat", [@bridge.value(1998)]),
              @bridge.value("🌱"),
            ),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-edit-save")])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.invoke(text_at, [app, @bridge.value(0)]),
            "length",
          ),
          @bridge.value(2000),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-download-json")]),
            "disabled",
          ),
          @bridge.value(false),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "real Blob JSON and VTT downloads reopen as exact ordinary caption drafts with unchanged cue order and clocks",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [])
        let plan_before : @bridge.V = @bridge.get(
          @bridge.call(app, "get", [@bridge.value("screening-data")]),
          "textContent",
        )
        @bridge.wait(() => {
          @bridge.invoke(save, [
            app,
            @bridge.value(0),
            @bridge.value("  Café & 🌱\nSecond line with \"quotes\".  "),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(save, [
            app,
            @bridge.value(2),
            @bridge.value("Final correction."),
          ])
        })
        |> ignore
        let expected : @bridge.V = @bridge.call(cues.val, "map", [
          @bridge.value((cue : @bridge.V) => {
            let object_30086 = @bridge.object([])
            @bridge.call(@bridge.global("Object"), "assign", [object_30086, cue])
            |> ignore
            object_30086
          }),
        ])
        @bridge.put(
          @bridge.get(expected, @bridge.text(@bridge.value(0))),
          "text",
          @bridge.value("  Café & 🌱\nSecond line with \"quotes\".  "),
        )
        |> ignore
        @bridge.put(
          @bridge.get(expected, @bridge.text(@bridge.value(2))),
          "text",
          @bridge.value("Final correction."),
        )
        |> ignore
        let json : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(download, [app, @bridge.value("json")])
        })
        let vtt : @bridge.V = @bridge.wait(() => {
          @bridge.invoke(download, [app, @bridge.value("vtt")])
        })
        @bridge.call(verify.val, "equal", [
          @bridge.get(json, "download"),
          @bridge.value("screening-corrected-captions.json"),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(vtt, "download"),
          @bridge.value("screening-corrected-captions.vtt"),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(json, "blob"), "type"),
          @bridge.value("application/json;charset=utf-8"),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(vtt, "blob"), "type"),
          @bridge.value("text/vtt;charset=utf-8"),
        ])
        |> ignore
        let destination : @bridge.V = @bridge.alternative(
          @bridge.get(
            @bridge.get(@bridge.global("process"), "env"),
            "MOONCAST_EVIDENCE_DIR",
          ),
          () => {
            @bridge.call(fs, "mkdtempSync", [
              @bridge.call(path, "join", [
                @bridge.call(os, "tmpdir", []),
                @bridge.value("mooncast-caption-edit-"),
              ]),
            ])
          },
        )
        @bridge.call(fs, "mkdirSync", [
          destination,
          @bridge.object([("recursive", @bridge.value(true))]),
        ])
        |> ignore
        let json_path : @bridge.V = @bridge.call(path, "join", [
          destination,
          @bridge.get(json, "download"),
        ])
        let vtt_path : @bridge.V = @bridge.call(path, "join", [
          destination,
          @bridge.get(vtt, "download"),
        ])
        @bridge.call(fs, "writeFileSync", [
          json_path,
          @bridge.call(@bridge.global("Buffer"), "from", [
            @bridge.wait(() => {
              @bridge.call(@bridge.get(json, "blob"), "arrayBuffer", [])
            }),
          ]),
          @bridge.object([("flag", @bridge.value("wx"))]),
        ])
        |> ignore
        @bridge.call(fs, "writeFileSync", [
          vtt_path,
          @bridge.call(@bridge.global("Buffer"), "from", [
            @bridge.wait(() => {
              @bridge.call(@bridge.get(vtt, "blob"), "arrayBuffer", [])
            }),
          ]),
          @bridge.object([("flag", @bridge.value("wx"))]),
        ])
        |> ignore
        let draft : @bridge.V = @bridge.call(@bridge.global("JSON"), "parse", [
          @bridge.call(fs, "readFileSync", [json_path, @bridge.value("utf8")]),
        ])
        @bridge.invoke(validate_draft.val, [draft, expected]) |> ignore
        @bridge.call(verify.val, "deepEqual", [
          @bridge.invoke(decode_vtt.val, [
            @bridge.call(fs, "readFileSync", [vtt_path, @bridge.value("utf8")]),
          ]),
          expected,
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("screening-data")]),
            "textContent",
          ),
          plan_before,
        ])
        |> ignore
        @bridge.call(verify.val, "deepEqual", [
          @bridge.get(@bridge.get(app, "data"), "cues"),
          cues.val,
        ])
        |> ignore
        let reopened : @bridge.V = @bridge.invoke(setup, [
          @bridge.object([
            (
              "data",
              @bridge.object([
                ("cues", @bridge.get(draft, "cues")),
                ("duration_ms", @bridge.get(draft, "duration_ms")),
              ]),
            ),
          ]),
        ])
        @bridge.call(verify.val, "equal", [
          @bridge.invoke(text_at, [reopened, @bridge.value(0)]),
          @bridge.get(
            @bridge.get(expected, @bridge.text(@bridge.value(0))),
            "text",
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(save, [
            reopened,
            @bridge.value(1),
            @bridge.value("A later edit"),
          ])
        })
        |> ignore
        let next : @bridge.V = @bridge.call(@bridge.global("JSON"), "parse", [
          @bridge.resolve(
            @bridge.call(
              @bridge.get(
                @bridge.resolve(
                  @bridge.invoke(download, [reopened, @bridge.value("json")]),
                ),
                "blob",
              ),
              "text",
              [],
            ),
          ),
        ])
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(next, "cues"),
              @bridge.text(@bridge.value(0)),
            ),
            "text",
          ),
          @bridge.get(
            @bridge.get(expected, @bridge.text(@bridge.value(0))),
            "text",
          ),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(next, "cues"),
              @bridge.text(@bridge.value(1)),
            ),
            "text",
          ),
          @bridge.value("A later edit"),
        ])
        |> ignore
        @bridge.call(@bridge.global("console"), "log", [
          @bridge.call(@bridge.global("JSON"), "stringify", [
            @bridge.object([
              ("caption_roundtrip", destination),
              (
                "sha256",
                @bridge.object([
                  (
                    "json",
                    @bridge.call(
                      @bridge.call(
                        @bridge.call(crypto, "createHash", [
                          @bridge.value("sha256"),
                        ]),
                        "update",
                        [@bridge.call(fs, "readFileSync", [json_path])],
                      ),
                      "digest",
                      [@bridge.value("hex")],
                    ),
                  ),
                  (
                    "vtt",
                    @bridge.call(
                      @bridge.call(
                        @bridge.call(crypto, "createHash", [
                          @bridge.value("sha256"),
                        ]),
                        "update",
                        [@bridge.call(fs, "readFileSync", [vtt_path])],
                      ),
                      "digest",
                      [@bridge.value("hex")],
                    ),
                  ),
                ]),
              ),
              (
                "qualification",
                @bridge.value(
                  "Exact production JS and real output bytes; independent schema/clock checks, no native consumer execution.",
                ),
              ),
            ]),
          ]),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "caption correction preserves notebook source, pending note draft, saved notes and original brief context",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [])
        @bridge.wait(() => {
          @bridge.call(app, "add", [
            @bridge.value("Fix this line"),
            @bridge.value(1),
          ])
        })
        |> ignore
        let before : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        @bridge.put(
          @bridge.call(app, "get", [@bridge.value("review-text")]),
          "value",
          @bridge.value("Unfinished note"),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.call(app, "get", [@bridge.value("review-text")]),
            "emit",
            [@bridge.value("input")],
          )
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(save, [
            app,
            @bridge.value(0),
            @bridge.value("New caption wording"),
          ])
        })
        |> ignore
        let after : @bridge.V = @bridge.wait(() => {
          @bridge.call(app, "exported", [])
        })
        @bridge.call(verify.val, "deepEqual", [after, before]) |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-text")]),
            "value",
          ),
          @bridge.value("Unfinished note"),
        ])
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
        @bridge.invoke(verify.val, [
          @bridge.call(brief, "includes", [@bridge.value("Original first line")]),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(brief, "includes", [
                @bridge.value("New caption wording"),
              ]),
            ),
          ),
        ])
        |> ignore
        @bridge.wait(() => @bridge.call(app, "load", [before])) |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("review-import-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("matching notebook"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "screening without captions does not create a false caption draft or editor selection",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(setup, [
          @bridge.object([
            ("data", @bridge.object([("cues", @bridge.list([]))])),
          ]),
        ])
        @bridge.invoke(verify.val, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-text")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-download-json")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-download-vtt")]),
            "disabled",
          ),
        ])
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-edit-save")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-edit-restore")])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-download-json")])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "downloads"), "length"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("no supported caption draft"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "download failure retains saved captions and reports failure rather than a completed save",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let app : @bridge.V = @bridge.invoke(fixture, [
          @bridge.object([("downloadError", @bridge.value(true))]),
        ])
        @bridge.wait(() => {
          @bridge.invoke(save, [
            app,
            @bridge.value(0),
            @bridge.value("Keep this correction"),
          ])
        })
        |> ignore
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-download-json")])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "downloads"), "length"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.invoke(text_at, [app, @bridge.value(0)]),
          @bridge.value("Keep this correction"),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-text")]),
            "value",
          ),
          @bridge.value("Keep this correction"),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Could not download corrected captions"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.invoke(verify.val, [
          @bridge.value(
            !@bridge.truth(
              @bridge.call(@bridge.get(app, "created"), "some", [
                @bridge.value((node : @bridge.V) => {
                  @bridge.and_then(
                    @bridge.value(
                      @bridge.equal(
                        @bridge.get(node, "tag"),
                        @bridge.value("a"),
                      ),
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
            ),
          ),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
  @bridge.invoke(test_value.val, [
    @bridge.value(
      "WebVTT respects the existing two-MiB export bound while a supported JSON draft remains available",
    ),
    @bridge.value(() => {
      @bridge.promise(() => {
        let many : @bridge.V = @bridge.call(@bridge.global("Array"), "from", [
          @bridge.object([("length", @bridge.value(1100))]),
          @bridge.value((_ : @bridge.V, index : @bridge.V) => {
            @bridge.object([
              ("start_ms", index),
              ("end_ms", @bridge.add(index, @bridge.value(1))),
              (
                "text",
                @bridge.call(@bridge.value("x"), "repeat", [@bridge.value(2000)]),
              ),
            ])
          }),
        ])
        let app : @bridge.V = @bridge.invoke(setup, [
          @bridge.object([("data", @bridge.object([("cues", many)]))]),
        ])
        @bridge.wait(() => {
          @bridge.call(app, "click", [@bridge.value("caption-download-vtt")])
        })
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(app, "downloads"), "length"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.call(verify.val, "match", [
          @bridge.get(
            @bridge.call(app, "get", [@bridge.value("caption-edit-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("2 MiB limit"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        let json : @bridge.V = @bridge.call(@bridge.global("JSON"), "parse", [
          @bridge.resolve(
            @bridge.call(
              @bridge.get(
                @bridge.resolve(
                  @bridge.invoke(download, [app, @bridge.value("json")]),
                ),
                "blob",
              ),
              "text",
              [],
            ),
          ),
        ])
        @bridge.call(verify.val, "equal", [
          @bridge.get(@bridge.get(json, "cues"), "length"),
          @bridge.value(1100),
        ])
        |> ignore
        @bridge.call(verify.val, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(json, "cues"),
              @bridge.text(@bridge.value(1099)),
            ),
            "end_ms",
          ),
          @bridge.value(1100),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
}
