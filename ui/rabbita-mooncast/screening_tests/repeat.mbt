///|
fn repeat() -> Unit {
  let vm : Ref[@bridge.V] = Ref(@bridge.missing)
  let script : Ref[@bridge.V] = Ref(@bridge.missing)
  let ids : Ref[@bridge.V] = Ref(@bridge.missing)
  let setup : Ref[@bridge.V] = Ref(@bridge.missing)
  setup.val = @bridge.value((arg_0 : @bridge.V) => {
    let native_captions : @bridge.V = @bridge.defaulted(arg_0, () => {
      @bridge.value(false)
    })
    let node : @bridge.V = @bridge.value((arg_0 : @bridge.V) => {
      let attrs : @bridge.V = @bridge.defaulted(arg_0, () => @bridge.object([]))
      let listeners : @bridge.V = @bridge.object([])
      let classes : @bridge.V = @bridge.construct(@bridge.global("Set"), [])
      return {
        let object_119702 = @bridge.object([])
        @bridge.put(object_119702, "attrs", attrs) |> ignore
        @bridge.put(
          object_119702,
          "dataset",
          @bridge.call(@bridge.global("Object"), "fromEntries", [
            @bridge.call(
              @bridge.call(
                @bridge.call(@bridge.global("Object"), "entries", [attrs]),
                "filter",
                [
                  @bridge.value((arg_0 : @bridge.V) => {
                    let group_119768 : @bridge.V = arg_0
                    let k : @bridge.V = @bridge.get(group_119768, "0")
                    @bridge.call(k, "startsWith", [@bridge.value("data-")])
                  }),
                ],
              ),
              "map",
              [
                @bridge.value((arg_0 : @bridge.V) => {
                  let group_119802 : @bridge.V = arg_0
                  let k : @bridge.V = @bridge.get(group_119802, "0")
                  let v : @bridge.V = @bridge.get(group_119802, "1")
                  @bridge.list([
                    @bridge.call(
                      @bridge.call(k, "slice", [@bridge.value(5)]),
                      "replace",
                      [
                        @bridge.construct(@bridge.global("RegExp"), [
                          @bridge.value("-([a-z])"),
                          @bridge.value("g"),
                        ]),
                        @bridge.value((_ : @bridge.V, c : @bridge.V) => {
                          @bridge.call(c, "toUpperCase", [])
                        }),
                      ],
                    ),
                    v,
                  ])
                }),
              ],
            ),
          ]),
        )
        |> ignore
        @bridge.put(object_119702, "textContent", @bridge.value("")) |> ignore
        @bridge.put(object_119702, "value", @bridge.value("")) |> ignore
        @bridge.put(object_119702, "hidden", @bridge.value(false)) |> ignore
        @bridge.put(object_119702, "disabled", @bridge.value(false)) |> ignore
        @bridge.put(
          object_119702,
          "classList",
          @bridge.object([
            (
              "toggle",
              @bridge.value((k : @bridge.V, on : @bridge.V) => {
                if @bridge.truth(on) {
                  @bridge.call(classes, "add", [k]) |> ignore
                } else {
                  @bridge.call(classes, "delete", [k]) |> ignore
                }
                @bridge.missing
              }),
            ),
            (
              "contains",
              @bridge.value((k : @bridge.V) => @bridge.call(classes, "has", [k])),
            ),
          ]),
        )
        |> ignore
        @bridge.put(
          object_119702,
          "setAttribute",
          @bridge.value((k : @bridge.V, v : @bridge.V) => {
            @bridge.put(attrs, @bridge.text(k), v) |> ignore
            @bridge.missing
          }),
        )
        |> ignore
        @bridge.put(
          object_119702,
          "removeAttribute",
          @bridge.value((k : @bridge.V) => {
            @bridge.call(@bridge.global("Reflect"), "deleteProperty", [
              attrs,
              @bridge.value(@bridge.text(k)),
            ])
            |> ignore
            @bridge.missing
          }),
        )
        |> ignore
        @bridge.put(
          object_119702,
          "addEventListener",
          @bridge.value((k : @bridge.V, f : @bridge.V) => {
            @bridge.call(
              @bridge.put(
                listeners,
                @bridge.text(k),
                @bridge.or_else(@bridge.get(listeners, @bridge.text(k)), () => {
                  @bridge.list([])
                }),
              ),
              "push",
              [f],
            )
            |> ignore
            @bridge.missing
          }),
        )
        |> ignore
        @bridge.put(
          object_119702,
          "emit",
          @bridge.value((k : @bridge.V) => {
            for
              item_120174 in @bridge.entries(
                @bridge.or_else(@bridge.get(listeners, @bridge.text(k)), () => {
                  @bridge.list([])
                }),
              ) {
              let f : @bridge.V = item_120174
              @bridge.invoke(f, [@bridge.object([("target", object_119702)])])
              |> ignore
            }
            @bridge.missing
          }),
        )
        |> ignore
        object_119702
      }
    })
    let elements : @bridge.V = @bridge.call(ids.val, "map", [
      @bridge.value((id : @bridge.V) => {
        @bridge.invoke(node, [@bridge.object([("id", id)])])
      }),
    ])
    let cues : @bridge.V = @bridge.list([
      @bridge.object([
        ("start_ms", @bridge.value(1000)),
        ("end_ms", @bridge.value(2500)),
        ("text", @bridge.value("Café first")),
      ]),
      @bridge.object([
        ("start_ms", @bridge.value(1500)),
        ("end_ms", @bridge.value(3000)),
        ("text", @bridge.value("Second")),
      ]),
      @bridge.object([
        ("start_ms", @bridge.value(4000)),
        ("end_ms", @bridge.value(5500)),
        ("text", @bridge.value("Third")),
      ]),
    ])
    let chapters : @bridge.V = @bridge.list([
      @bridge.object([
        ("start_ms", @bridge.value(0)),
        ("title", @bridge.value("Intro")),
      ]),
      @bridge.object([
        ("start_ms", @bridge.value(3001)),
        ("title", @bridge.value("Later")),
      ]),
    ])
    let data : @bridge.V = @bridge.object([
      ("duration_ms", @bridge.value(6000)),
      ("cues", cues),
      ("chapters", chapters),
    ])
    let rows : @bridge.V = @bridge.call(cues, "map", [
      @bridge.value((_ : @bridge.V, i : @bridge.V) => {
        @bridge.invoke(node, [
          @bridge.object([
            ("data-cue-index", @bridge.invoke(@bridge.global("String"), [i])),
          ]),
        ])
      }),
    ])
    let chapter_nodes : @bridge.V = @bridge.call(chapters, "map", [
      @bridge.value((c : @bridge.V, i : @bridge.V) => {
        @bridge.invoke(node, [
          @bridge.object([
            (
              "data-chapter-index",
              @bridge.invoke(@bridge.global("String"), [i]),
            ),
            (
              "data-seek-ms",
              @bridge.invoke(@bridge.global("String"), [
                @bridge.get(c, "start_ms"),
              ]),
            ),
          ]),
        ])
      }),
    ])
    @bridge.call(
      elements,
      "push",
      @bridge.spread([
        @bridge.call(@bridge.global("Array"), "from", [rows]),
        @bridge.call(@bridge.global("Array"), "from", [chapter_nodes]),
        @bridge.call(@bridge.global("Array"), "from", [
          @bridge.call(cues, "map", [
            @bridge.value((c : @bridge.V) => {
              @bridge.invoke(node, [
                @bridge.object([
                  (
                    "data-seek-ms",
                    @bridge.invoke(@bridge.global("String"), [
                      @bridge.get(c, "start_ms"),
                    ]),
                  ),
                ]),
              ])
            }),
          ]),
        ]),
        @bridge.list([
          @bridge.invoke(node, [
            @bridge.object([("data-nudge-ms", @bridge.value("-5000"))]),
          ]),
        ]),
        @bridge.list([
          @bridge.invoke(node, [
            @bridge.object([("data-nudge-ms", @bridge.value("5000"))]),
          ]),
        ]),
      ]),
    )
    |> ignore
    let get : @bridge.V = @bridge.value((id : @bridge.V) => {
      @bridge.call(elements, "find", [
        @bridge.value((e : @bridge.V) => {
          @bridge.value(
            @bridge.equal(@bridge.get(@bridge.get(e, "attrs"), "id"), id),
          )
        }),
      ])
    })
    let query : @bridge.V = @bridge.value((s : @bridge.V) => {
      @bridge.call(elements, "filter", [
        @bridge.value((e : @bridge.V) => {
          @bridge.call(@bridge.global("Reflect"), "has", [
            @bridge.get(e, "attrs"),
            @bridge.call(s, "slice", [
              @bridge.value(1),
              @bridge.value(-@bridge.number(@bridge.value(1))),
            ]),
          ])
        }),
      ])
    })
    @bridge.put(
      @bridge.invoke(get, [@bridge.value("screening-data")]),
      "textContent",
      @bridge.call(@bridge.global("JSON"), "stringify", [data]),
    )
    |> ignore
    let video : @bridge.V = @bridge.invoke(get, [@bridge.value("player")])
    @bridge.call(@bridge.global("Object"), "assign", [
      video,
      @bridge.object([
        ("currentTime", @bridge.value(0)),
        ("readyState", @bridge.value(0)),
        ("duration", @bridge.global("NaN")),
        ("paused", @bridge.value(true)),
        ("seeking", @bridge.value(false)),
        ("playbackRate", @bridge.value(1)),
        ("plays", @bridge.value(0)),
        ("loads", @bridge.value(0)),
        (
          "load",
          @bridge.value(() => {
            ({
              let prior = @bridge.get(video, "loads")
              @bridge.put(
                video,
                "loads",
                @bridge.add(@bridge.get(video, "loads"), @bridge.value(1)),
              )
              |> ignore
              prior
            })
            |> ignore
            @bridge.missing
          }),
        ),
        (
          "play",
          @bridge.value(() => {
            ({
              let prior = @bridge.get(video, "plays")
              @bridge.put(
                video,
                "plays",
                @bridge.add(@bridge.get(video, "plays"), @bridge.value(1)),
              )
              |> ignore
              prior
            })
            |> ignore
            @bridge.put(video, "paused", @bridge.value(false)) |> ignore
            return @bridge.call(@bridge.global("Promise"), "resolve", [])
          }),
        ),
        ("tracks", @bridge.list([])),
      ]),
    ])
    |> ignore
    if @bridge.truth(native_captions) {
      @bridge.put(
        video,
        "addTextTrack",
        @bridge.value(() => {
          let t : @bridge.V = {
            let object_121378 = @bridge.object([])
            @bridge.put(object_121378, "cues", @bridge.list([])) |> ignore
            @bridge.put(
              object_121378,
              "addCue",
              @bridge.value((c : @bridge.V) => {
                @bridge.call(@bridge.get(object_121378, "cues"), "push", [c])
                |> ignore
                @bridge.missing
              }),
            )
            |> ignore
            object_121378
          }
          @bridge.call(@bridge.get(video, "tracks"), "push", [t]) |> ignore
          return t
        }),
      )
      |> ignore
    }
    @bridge.call(vm.val, "runInNewContext", [
      script.val,
      @bridge.object([
        ("AbortController", @bridge.global("AbortController")),
        ("AbortSignal", @bridge.global("AbortSignal")),
        ("TextEncoder", @bridge.global("TextEncoder")),
        ("TextDecoder", @bridge.global("TextDecoder")),
        ("setTimeout", @bridge.global("setTimeout")),
        ("clearTimeout", @bridge.global("clearTimeout")),
        ("setImmediate", @bridge.global("setImmediate")),
        ("queueMicrotask", @bridge.global("queueMicrotask")),
        ("console", @bridge.global("console")),
        (
          "document",
          @bridge.object([("getElementById", get), ("querySelectorAll", query)]),
        ),
        (
          "VTTCue",
          if @bridge.truth(native_captions) {
            @bridge.factory(arguments => {
              let instance_121675 = @bridge.call(
                @bridge.global("Object"),
                "create",
                [@bridge.get(@bridge.global("Object"), "prototype")],
              )
              @bridge.invoke(
                @bridge.value((
                  start : @bridge.V,
                  end : @bridge.V,
                  text : @bridge.V,
                ) => {
                  @bridge.call(@bridge.global("Object"), "assign", [
                    instance_121675,
                    @bridge.object([
                      ("start", start),
                      ("end", end),
                      ("text", text),
                    ]),
                  ])
                  |> ignore
                  @bridge.missing
                }),
                arguments,
              )
              |> ignore
              instance_121675
            })
          } else {
            @bridge.missing
          },
        ),
      ]),
      @bridge.object([("timeout", @bridge.value(1000))]),
    ])
    |> ignore
    let click : @bridge.V = @bridge.value((id : @bridge.V) => {
      @bridge.call(@bridge.invoke(get, [id]), "emit", [@bridge.value("click")])
    })
    let range : @bridge.V = @bridge.value((a : @bridge.V, b : @bridge.V) => {
      @bridge.put(video, "currentTime", a) |> ignore
      @bridge.invoke(click, [@bridge.value("range-start")]) |> ignore
      @bridge.put(video, "currentTime", b) |> ignore
      @bridge.invoke(click, [@bridge.value("range-end")]) |> ignore
      @bridge.missing
    })
    return @bridge.object([
      ("get", get),
      ("query", query),
      ("video", video),
      ("rows", rows),
      ("chapterNodes", chapter_nodes),
      ("click", click),
      ("range", range),
    ])
  })
  let fs : @bridge.V = @bridge.invoke(loader(), [@bridge.value("node:fs")])
  let path : @bridge.V = @bridge.invoke(loader(), [@bridge.value("node:path")])
  vm.val = @bridge.invoke(loader(), [@bridge.value("node:vm")])
  let verify : @bridge.V = @bridge.invoke(loader(), [
    @bridge.value("node:assert/strict"),
  ])
  let crypto : @bridge.V = @bridge.invoke(loader(), [
    @bridge.value("node:crypto"),
  ])
  let source : @bridge.V = @bridge.call(fs, "readFileSync", [
    @bridge.call(path, "join", [
      script_dir(),
      @bridge.value("../editor/screening/output.mbt"),
    ]),
    @bridge.value("utf8"),
  ])
  script.val = @bridge.call(fs, "readFileSync", [
    @bridge.call(path, "join", [
      script_dir(),
      @bridge.value("../editor/screening/player.generated.js"),
    ]),
    @bridge.value("utf8"),
  ])
  @bridge.invoke(verify, [
    @bridge.call(script.val, "startsWith", [
      @bridge.value("// Generated from ui/rabbita-mooncast/screening_player"),
    ]),
  ])
  |> ignore
  @bridge.invoke(verify, [
    @bridge.call(source, "includes", [
      @bridge.value("\"</script><script>\\n\" + player_script()"),
    ]),
    @bridge.value("HTML calls this exact function"),
  ])
  |> ignore
  let html_source : @bridge.V = @bridge.call(source, "replace", [
    @bridge.construct(@bridge.global("RegExp"), [
      @bridge.value("\\\\\""),
      @bridge.value("g"),
    ]),
    @bridge.value("\""),
  ])
  ids.val = @bridge.list([
    @bridge.value("player"),
    @bridge.value("screening-data"),
    @bridge.value("playback-status"),
    @bridge.value("search"),
    @bridge.value("search-count"),
    @bridge.value("captions-toggle"),
    @bridge.value("caption-fallback"),
    @bridge.value("speed"),
    @bridge.value("range-status"),
    @bridge.value("range-repeat"),
    @bridge.value("range-start"),
    @bridge.value("range-end"),
    @bridge.value("range-clear"),
  ])
  for item_119162 in @bridge.entries(ids.val) {
    let id : @bridge.V = item_119162
    @bridge.call(verify, "equal", [
      @bridge.get(
        @bridge.list(
          @bridge.spread([
            @bridge.call(@bridge.global("Array"), "from", [
              @bridge.call(html_source, "matchAll", [
                @bridge.construct(@bridge.global("RegExp"), [
                  @bridge.add(
                    @bridge.add(@bridge.value("id=\""), id),
                    @bridge.value("\""),
                  ),
                  @bridge.value("g"),
                ]),
              ]),
            ]),
          ]),
        ),
        "length",
      ),
      @bridge.value(1),
      @bridge.value("one production HTML " + @bridge.text(id) + ""),
    ])
    |> ignore
  }
  for
    item_119299 in @bridge.entries(
      @bridge.list([
        @bridge.value("range-start"),
        @bridge.value("range-end"),
        @bridge.value("range-repeat"),
        @bridge.value("range-clear"),
      ]),
    ) {
    let id : @bridge.V = item_119299
    @bridge.call(verify, "match", [
      html_source,
      @bridge.construct(@bridge.global("RegExp"), [
        @bridge.add(
          @bridge.add(@bridge.value("<button id=\""), id),
          @bridge.value("\" type=\"button\""),
        ),
      ]),
    ])
    |> ignore
  }
  @bridge.call(verify, "match", [
    html_source,
    @bridge.construct(@bridge.global("RegExp"), [
      @bridge.value("id=\"range-repeat\"[^>]*disabled"),
      @bridge.value(""),
    ]),
  ])
  |> ignore
  @bridge.call(verify, "match", [
    html_source,
    @bridge.construct(@bridge.global("RegExp"), [
      @bridge.value("id=\"range-status\" role=\"status\""),
      @bridge.value(""),
    ]),
  ])
  |> ignore
  let test_case = @bridge.invoke(loader(), [@bridge.value("node:test")])
  @bridge.invoke(test_case, [
    @bridge.value("repeat playback preserves range boundaries and media state"),
    @bridge.value(() => {
      @bridge.promise(() => {
        for
          item_121995 in @bridge.entries(
            @bridge.list([@bridge.value(false), @bridge.value(true)]),
          ) {
          let native : @bridge.V = item_121995
          let reject : Ref[@bridge.V] = Ref(@bridge.missing)
          let group_122039 : @bridge.V = @bridge.invoke(setup.val, [native])
          let get : @bridge.V = @bridge.get(group_122039, "get")
          let query : @bridge.V = @bridge.get(group_122039, "query")
          let video : @bridge.V = @bridge.get(group_122039, "video")
          let rows : @bridge.V = @bridge.get(group_122039, "rows")
          let chapter_nodes : @bridge.V = @bridge.get(
            group_122039, "chapterNodes",
          )
          let click : @bridge.V = @bridge.get(group_122039, "click")
          let range : @bridge.V = @bridge.get(group_122039, "range")
          @bridge.invoke(verify, [
            @bridge.get(
              @bridge.invoke(get, [@bridge.value("range-repeat")]),
              "disabled",
            ),
          ])
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(video, "plays"),
            @bridge.value(0),
          ])
          |> ignore
          @bridge.invoke(click, [@bridge.value("range-start")]) |> ignore
          @bridge.call(verify, "match", [
            @bridge.get(
              @bridge.invoke(get, [@bridge.value("range-status")]),
              "textContent",
            ),
            @bridge.construct(@bridge.global("RegExp"), [
              @bridge.value("Load the video"),
              @bridge.value(""),
            ]),
          ])
          |> ignore
          @bridge.put(video, "readyState", @bridge.value(1)) |> ignore
          @bridge.put(video, "duration", @bridge.value(6)) |> ignore
          @bridge.invoke(click, [@bridge.value("range-end")]) |> ignore
          @bridge.call(verify, "match", [
            @bridge.get(
              @bridge.invoke(get, [@bridge.value("range-status")]),
              "textContent",
            ),
            @bridge.construct(@bridge.global("RegExp"), [
              @bridge.value("Mark A first"),
              @bridge.value(""),
            ]),
          ])
          |> ignore
          @bridge.invoke(range, [@bridge.value(1), @bridge.value(3)]) |> ignore
          @bridge.invoke(verify, [
            @bridge.value(
              !@bridge.truth(
                @bridge.get(
                  @bridge.invoke(get, [@bridge.value("range-repeat")]),
                  "disabled",
                ),
              ),
            ),
          ])
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(video, "plays"),
            @bridge.value(0),
          ])
          |> ignore
          @bridge.invoke(click, [@bridge.value("range-repeat")]) |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(video, "currentTime"),
            @bridge.value(1),
          ])
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(
              @bridge.get(
                @bridge.invoke(get, [@bridge.value("range-repeat")]),
                "attrs",
              ),
              @bridge.text(@bridge.value("aria-pressed")),
            ),
            @bridge.value("true"),
          ])
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(video, "plays"),
            @bridge.value(0),
          ])
          |> ignore
          @bridge.put(video, "currentTime", @bridge.value(3.2)) |> ignore
          @bridge.call(video, "emit", [@bridge.value("timeupdate")]) |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(video, "currentTime"),
            @bridge.value(3.2),
            @bridge.value("paused never rewinds"),
          ])
          |> ignore
          @bridge.put(video, "paused", @bridge.value(false)) |> ignore
          @bridge.put(video, "currentTime", @bridge.value(2.999)) |> ignore
          @bridge.call(video, "emit", [@bridge.value("timeupdate")]) |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(video, "currentTime"),
            @bridge.value(2.999),
          ])
          |> ignore
          @bridge.put(video, "currentTime", @bridge.value(3)) |> ignore
          @bridge.call(video, "emit", [@bridge.value("timeupdate")]) |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(video, "currentTime"),
            @bridge.value(1),
            @bridge.value("exact B rewinds"),
          ])
          |> ignore
          @bridge.invoke(verify, [
            @bridge.call(
              @bridge.get(
                @bridge.get(rows, @bridge.text(@bridge.value(0))),
                "classList",
              ),
              "contains",
              [@bridge.value("current")],
            ),
          ])
          |> ignore
          @bridge.invoke(verify, [
            @bridge.value(
              !@bridge.truth(
                @bridge.call(
                  @bridge.get(
                    @bridge.get(rows, @bridge.text(@bridge.value(1))),
                    "classList",
                  ),
                  "contains",
                  [@bridge.value("current")],
                ),
              ),
            ),
          ])
          |> ignore
          @bridge.put(video, "currentTime", @bridge.value(3.8)) |> ignore
          @bridge.call(video, "emit", [@bridge.value("timeupdate")]) |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(video, "currentTime"),
            @bridge.value(1),
            @bridge.value("event overshoot rewinds"),
          ])
          |> ignore
          @bridge.put(video, "seeking", @bridge.value(true)) |> ignore
          @bridge.put(video, "currentTime", @bridge.value(4)) |> ignore
          @bridge.call(video, "emit", [@bridge.value("timeupdate")]) |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(video, "currentTime"),
            @bridge.value(4),
          ])
          |> ignore
          @bridge.call(video, "emit", [@bridge.value("seeking")]) |> ignore
          @bridge.put(video, "seeking", @bridge.value(false)) |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(
              @bridge.get(
                @bridge.invoke(get, [@bridge.value("range-repeat")]),
                "attrs",
              ),
              @bridge.text(@bridge.value("aria-pressed")),
            ),
            @bridge.value("false"),
          ])
          |> ignore
          @bridge.invoke(click, [@bridge.value("range-repeat")]) |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(video, "currentTime"),
            @bridge.value(1),
          ])
          |> ignore
          @bridge.invoke(click, [@bridge.value("range-repeat")]) |> ignore
          @bridge.put(video, "currentTime", @bridge.value(3.5)) |> ignore
          @bridge.call(video, "emit", [@bridge.value("timeupdate")]) |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(video, "currentTime"),
            @bridge.value(3.5),
          ])
          |> ignore
          @bridge.invoke(range, [@bridge.value(1), @bridge.value(3)]) |> ignore
          @bridge.put(video, "currentTime", @bridge.value(0.5)) |> ignore
          @bridge.invoke(click, [@bridge.value("range-end")]) |> ignore
          @bridge.call(verify, "match", [
            @bridge.get(
              @bridge.invoke(get, [@bridge.value("range-status")]),
              "textContent",
            ),
            @bridge.construct(@bridge.global("RegExp"), [
              @bridge.value("previous range is unchanged"),
              @bridge.value(""),
            ]),
          ])
          |> ignore
          @bridge.invoke(click, [@bridge.value("range-repeat")]) |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(video, "currentTime"),
            @bridge.value(1),
          ])
          |> ignore
          @bridge.put(video, "currentTime", @bridge.value(3)) |> ignore
          @bridge.call(video, "emit", [@bridge.value("timeupdate")]) |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(video, "currentTime"),
            @bridge.value(1),
          ])
          |> ignore
          @bridge.put(video, "currentTime", @bridge.value(4)) |> ignore
          @bridge.invoke(click, [@bridge.value("range-start")]) |> ignore
          @bridge.invoke(verify, [
            @bridge.get(
              @bridge.invoke(get, [@bridge.value("range-repeat")]),
              "disabled",
            ),
          ])
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(
              @bridge.get(
                @bridge.invoke(get, [@bridge.value("range-repeat")]),
                "attrs",
              ),
              @bridge.text(@bridge.value("aria-pressed")),
            ),
            @bridge.value("false"),
          ])
          |> ignore
          @bridge.invoke(range, [@bridge.value(1.125), @bridge.value(3.875)])
          |> ignore
          @bridge.call(verify, "match", [
            @bridge.get(
              @bridge.invoke(get, [@bridge.value("range-status")]),
              "textContent",
            ),
            @bridge.construct(@bridge.global("RegExp"), [
              @bridge.value("1.125 s.*3.875 s"),
              @bridge.value(""),
            ]),
          ])
          |> ignore
          @bridge.invoke(click, [@bridge.value("range-repeat")]) |> ignore
          @bridge.put(video, "duration", @bridge.value(2)) |> ignore
          @bridge.call(video, "emit", [@bridge.value("durationchange")])
          |> ignore
          @bridge.invoke(verify, [
            @bridge.get(
              @bridge.invoke(get, [@bridge.value("range-repeat")]),
              "disabled",
            ),
          ])
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(
              @bridge.get(
                @bridge.invoke(get, [@bridge.value("range-repeat")]),
                "attrs",
              ),
              @bridge.text(@bridge.value("aria-pressed")),
            ),
            @bridge.value("false"),
          ])
          |> ignore
          @bridge.put(video, "duration", @bridge.value(6)) |> ignore
          @bridge.call(video, "emit", [@bridge.value("durationchange")])
          |> ignore
          @bridge.invoke(range, [@bridge.value(1), @bridge.value(6)]) |> ignore
          @bridge.invoke(click, [@bridge.value("range-repeat")]) |> ignore
          @bridge.put(video, "currentTime", @bridge.value(6)) |> ignore
          @bridge.put(video, "paused", @bridge.value(true)) |> ignore
          @bridge.call(video, "emit", [@bridge.value("ended")]) |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(video, "currentTime"),
            @bridge.value(1),
          ])
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(video, "plays"),
            @bridge.value(1),
            @bridge.value("explicit enabled repeat continues at media end"),
          ])
          |> ignore
          @bridge.invoke(click, [@bridge.value("range-clear")]) |> ignore
          @bridge.invoke(verify, [
            @bridge.get(
              @bridge.invoke(get, [@bridge.value("range-repeat")]),
              "disabled",
            ),
          ])
          |> ignore
          @bridge.put(video, "currentTime", @bridge.value(6)) |> ignore
          @bridge.call(video, "emit", [@bridge.value("ended")]) |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(video, "plays"),
            @bridge.value(1),
          ])
          |> ignore
          @bridge.invoke(range, [@bridge.value(1), @bridge.value(3)]) |> ignore
          @bridge.invoke(click, [@bridge.value("range-repeat")]) |> ignore
          @bridge.call(video, "emit", [@bridge.value("error")]) |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(
              @bridge.get(
                @bridge.invoke(get, [@bridge.value("range-repeat")]),
                "attrs",
              ),
              @bridge.text(@bridge.value("aria-pressed")),
            ),
            @bridge.value("false"),
          ])
          |> ignore
          @bridge.call(verify, "match", [
            @bridge.get(
              @bridge.invoke(get, [@bridge.value("playback-status")]),
              "textContent",
            ),
            @bridge.construct(@bridge.global("RegExp"), [
              @bridge.value("could not play"),
              @bridge.value(""),
            ]),
          ])
          |> ignore
          @bridge.put(
            @bridge.invoke(get, [@bridge.value("search")]),
            "value",
            @bridge.value("CAFÉ"),
          )
          |> ignore
          @bridge.call(@bridge.invoke(get, [@bridge.value("search")]), "emit", [
            @bridge.value("input"),
          ])
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(
              @bridge.call(rows, "filter", [
                @bridge.value((r : @bridge.V) => {
                  @bridge.value(!@bridge.truth(@bridge.get(r, "hidden")))
                }),
              ]),
              "length",
            ),
            @bridge.value(1),
          ])
          |> ignore
          @bridge.put(
            @bridge.invoke(get, [@bridge.value("search")]),
            "value",
            @bridge.value(""),
          )
          |> ignore
          @bridge.call(@bridge.invoke(get, [@bridge.value("search")]), "emit", [
            @bridge.value("input"),
          ])
          |> ignore
          @bridge.invoke(verify, [
            @bridge.call(rows, "every", [
              @bridge.value((r : @bridge.V) => {
                @bridge.value(!@bridge.truth(@bridge.get(r, "hidden")))
              }),
            ]),
          ])
          |> ignore
          @bridge.call(
            @bridge.get(chapter_nodes, @bridge.text(@bridge.value(1))),
            "emit",
            [@bridge.value("click")],
          )
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(video, "currentTime"),
            @bridge.value(3.001),
          ])
          |> ignore
          @bridge.put(
            @bridge.invoke(get, [@bridge.value("speed")]),
            "value",
            @bridge.value("1.5"),
          )
          |> ignore
          @bridge.call(@bridge.invoke(get, [@bridge.value("speed")]), "emit", [
            @bridge.value("change"),
          ])
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(video, "playbackRate"),
            @bridge.value(1.5),
          ])
          |> ignore
          @bridge.put(video, "currentTime", @bridge.value(1.6)) |> ignore
          @bridge.call(video, "emit", [@bridge.value("timeupdate")]) |> ignore
          @bridge.invoke(verify, [
            @bridge.and_then(
              @bridge.call(
                @bridge.get(
                  @bridge.get(rows, @bridge.text(@bridge.value(0))),
                  "classList",
                ),
                "contains",
                [@bridge.value("current")],
              ),
              () => {
                @bridge.call(
                  @bridge.get(
                    @bridge.get(rows, @bridge.text(@bridge.value(1))),
                    "classList",
                  ),
                  "contains",
                  [@bridge.value("current")],
                )
              },
            ),
          ])
          |> ignore
          @bridge.invoke(click, [@bridge.value("captions-toggle")]) |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(
              @bridge.get(
                @bridge.invoke(get, [@bridge.value("captions-toggle")]),
                "attrs",
              ),
              @bridge.text(@bridge.value("aria-pressed")),
            ),
            @bridge.value("false"),
          ])
          |> ignore
          @bridge.invoke(click, [@bridge.value("captions-toggle")]) |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(
              @bridge.get(
                @bridge.invoke(get, [@bridge.value("captions-toggle")]),
                "attrs",
              ),
              @bridge.text(@bridge.value("aria-pressed")),
            ),
            @bridge.value("true"),
          ])
          |> ignore
          @bridge.put(video, "currentTime", @bridge.value(0)) |> ignore
          @bridge.call(
            @bridge.get(
              @bridge.invoke(query, [@bridge.value("[data-nudge-ms]")]),
              @bridge.text(@bridge.value(0)),
            ),
            "emit",
            [@bridge.value("click")],
          )
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(video, "currentTime"),
            @bridge.value(0),
          ])
          |> ignore
          @bridge.invoke(range, [@bridge.value(1), @bridge.value(6)]) |> ignore
          @bridge.invoke(click, [@bridge.value("range-repeat")]) |> ignore
          @bridge.put(
            video,
            "play",
            @bridge.value(() => {
              @bridge.call(@bridge.global("Promise"), "reject", [
                @bridge.invoke(@bridge.global("Error"), [
                  @bridge.value("blocked"),
                ]),
              ])
            }),
          )
          |> ignore
          @bridge.put(video, "currentTime", @bridge.value(6)) |> ignore
          @bridge.call(video, "emit", [@bridge.value("ended")]) |> ignore
          @bridge.wait(() => {
            @bridge.call(@bridge.global("Promise"), "resolve", [])
          })
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(
              @bridge.get(
                @bridge.invoke(get, [@bridge.value("range-repeat")]),
                "attrs",
              ),
              @bridge.text(@bridge.value("aria-pressed")),
            ),
            @bridge.value("false"),
          ])
          |> ignore
          @bridge.call(verify, "match", [
            @bridge.get(
              @bridge.invoke(get, [@bridge.value("range-status")]),
              "textContent",
            ),
            @bridge.construct(@bridge.global("RegExp"), [
              @bridge.value("could not resume"),
              @bridge.value(""),
            ]),
          ])
          |> ignore
          reject.val = @bridge.missing
          @bridge.put(
            video,
            "play",
            @bridge.value(() => {
              @bridge.construct(@bridge.global("Promise"), [
                @bridge.value((_ : @bridge.V, r : @bridge.V) => {
                  reject.val = r
                  reject.val
                }),
              ])
            }),
          )
          |> ignore
          @bridge.invoke(range, [@bridge.value(1), @bridge.value(6)]) |> ignore
          @bridge.invoke(click, [@bridge.value("range-repeat")]) |> ignore
          @bridge.put(video, "currentTime", @bridge.value(6)) |> ignore
          @bridge.call(video, "emit", [@bridge.value("ended")]) |> ignore
          @bridge.invoke(click, [@bridge.value("range-clear")]) |> ignore
          @bridge.invoke(range, [@bridge.value(2), @bridge.value(4)]) |> ignore
          @bridge.invoke(click, [@bridge.value("range-repeat")]) |> ignore
          @bridge.invoke(reject.val, [
            @bridge.invoke(@bridge.global("Error"), [@bridge.value("old")]),
          ])
          |> ignore
          @bridge.wait(() => {
            @bridge.call(@bridge.global("Promise"), "resolve", [])
          })
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(
              @bridge.get(
                @bridge.invoke(get, [@bridge.value("range-repeat")]),
                "attrs",
              ),
              @bridge.text(@bridge.value("aria-pressed")),
            ),
            @bridge.value("true"),
          ])
          |> ignore
        }
        for
          item_126390 in @bridge.entries(
            @bridge.list([@bridge.value(false), @bridge.value(true)]),
          ) {
          let outside_seek : @bridge.V = item_126390
          let group_126440 : @bridge.V = @bridge.invoke(setup.val, [])
          let get : @bridge.V = @bridge.get(group_126440, "get")
          let video : @bridge.V = @bridge.get(group_126440, "video")
          let click : @bridge.V = @bridge.get(group_126440, "click")
          let range : @bridge.V = @bridge.get(group_126440, "range")
          @bridge.put(video, "readyState", @bridge.value(1)) |> ignore
          @bridge.put(video, "duration", @bridge.value(6)) |> ignore
          @bridge.invoke(range, [@bridge.value(1), @bridge.value(5.9)])
          |> ignore
          @bridge.invoke(click, [@bridge.value("range-repeat")]) |> ignore
          @bridge.put(video, "paused", @bridge.value(false)) |> ignore
          @bridge.put(video, "currentTime", @bridge.value(6)) |> ignore
          if @bridge.truth(outside_seek) {
            @bridge.call(video, "emit", [@bridge.value("seeking")]) |> ignore
          }
          @bridge.put(video, "paused", @bridge.value(true)) |> ignore
          @bridge.call(video, "emit", [@bridge.value("timeupdate")]) |> ignore
          @bridge.call(video, "emit", [@bridge.value("ended")]) |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(video, "currentTime"),
            if @bridge.truth(outside_seek) {
              @bridge.value(6)
            } else {
              @bridge.value(1)
            },
          ])
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(video, "plays"),
            if @bridge.truth(outside_seek) {
              @bridge.value(0)
            } else {
              @bridge.value(1)
            },
          ])
          |> ignore
          @bridge.call(verify, "equal", [
            @bridge.get(
              @bridge.get(
                @bridge.invoke(get, [@bridge.value("range-repeat")]),
                "attrs",
              ),
              @bridge.text(@bridge.value("aria-pressed")),
            ),
            @bridge.invoke(@bridge.global("String"), [
              @bridge.value(!@bridge.truth(outside_seek)),
            ]),
          ])
          |> ignore
        }
        let group_126954 : @bridge.V = @bridge.invoke(setup.val, [])
        let get : @bridge.V = @bridge.get(group_126954, "get")
        let video : @bridge.V = @bridge.get(group_126954, "video")
        let click : @bridge.V = @bridge.get(group_126954, "click")
        let range : @bridge.V = @bridge.get(group_126954, "range")
        @bridge.put(video, "readyState", @bridge.value(1)) |> ignore
        @bridge.put(video, "duration", @bridge.value(6)) |> ignore
        @bridge.invoke(range, [@bridge.value(1), @bridge.value(6)]) |> ignore
        @bridge.invoke(click, [@bridge.value("range-repeat")]) |> ignore
        @bridge.call(@bridge.global("Object"), "defineProperty", [
          video,
          @bridge.value("currentTime"),
          @bridge.object([
            ("configurable", @bridge.value(true)),
            ("get", @bridge.value(() => @bridge.value(6))),
            (
              "set",
              @bridge.value(() => {
                return @bridge.throw_error(
                  @bridge.invoke(@bridge.global("Error"), [
                    @bridge.value("not seekable"),
                  ]),
                )
              }),
            ),
          ]),
        ])
        |> ignore
        @bridge.call(video, "emit", [@bridge.value("ended")]) |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(video, "plays"),
          @bridge.value(0),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.invoke(get, [@bridge.value("range-repeat")]),
              "attrs",
            ),
            @bridge.text(@bridge.value("aria-pressed")),
          ),
          @bridge.value("false"),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.invoke(get, [@bridge.value("playback-status")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Unable to seek"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
        @bridge.call(@bridge.global("console"), "log", [
          @bridge.call(@bridge.global("JSON"), "stringify", [
            @bridge.object([
              ("passed", @bridge.value(true)),
              (
                "production_script_sha256",
                @bridge.call(
                  @bridge.call(
                    @bridge.call(crypto, "createHash", [@bridge.value("sha256")]),
                    "update",
                    [script.val],
                  ),
                  "digest",
                  [@bridge.value("hex")],
                ),
              ),
              ("profiles", @bridge.value(2)),
              ("range_marking", @bridge.value(true)),
              ("paused_no_autoplay", @bridge.value(true)),
              ("boundary_and_overshoot", @bridge.value(true)),
              ("explicit_repeat_end", @bridge.value(true)),
              ("manual_seek_exit", @bridge.value(true)),
              ("invalid_marks_preserve_range", @bridge.value(true)),
              ("clear_and_reselection", @bridge.value(true)),
              ("duration_change", @bridge.value(true)),
              ("play_rejection_and_stale_result", @bridge.value(true)),
              ("existing_controls", @bridge.value(true)),
              (
                "qualification",
                @bridge.value(
                  "compiled MoonBit player with DOM/media doubles. Native export and browser checks are separate.",
                ),
              ),
            ]),
            @bridge.null_value,
            @bridge.value(2),
          ]),
        ])
        |> ignore
        @bridge.missing
      })
    }),
  ])
  |> ignore
}
