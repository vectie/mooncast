///|
fn verify_screening_player(
  payload_path : @bridge.V,
  bundle_path : @bridge.V,
) -> Unit {
  let vm : Ref[@bridge.V] = Ref(@bridge.missing)
  let input : Ref[@bridge.V] = Ref(@bridge.missing)
  let setup : Ref[@bridge.V] = Ref(@bridge.missing)
  setup.val = @bridge.value((native_captions : @bridge.V) => {
    let elements : @bridge.V = @bridge.call(
      @bridge.get(input.val, "nodes"),
      "map",
      [
        @bridge.value((node : @bridge.V) => {
          let attrs : @bridge.V = {
            let object_151291 = @bridge.object([])
            @bridge.call(@bridge.global("Object"), "assign", [
              object_151291,
              @bridge.get(node, "attrs"),
            ])
            |> ignore
            object_151291
          }
          let listeners : @bridge.V = @bridge.object([])
          let classes : @bridge.V = @bridge.construct(@bridge.global("Set"), [])
          return {
            let object_151356 = @bridge.object([])
            @bridge.put(object_151356, "tag", @bridge.get(node, "tag"))
            |> ignore
            @bridge.put(object_151356, "attrs", attrs) |> ignore
            @bridge.put(
              object_151356,
              "dataset",
              @bridge.call(@bridge.global("Object"), "fromEntries", [
                @bridge.call(
                  @bridge.call(
                    @bridge.call(@bridge.global("Object"), "entries", [attrs]),
                    "filter",
                    [
                      @bridge.value((arg_0 : @bridge.V) => {
                        let group_151437 : @bridge.V = arg_0
                        let key : @bridge.V = @bridge.get(group_151437, "0")
                        @bridge.call(key, "startsWith", [@bridge.value("data-")])
                      }),
                    ],
                  ),
                  "map",
                  [
                    @bridge.value((arg_0 : @bridge.V) => {
                      let group_151475 : @bridge.V = arg_0
                      let key : @bridge.V = @bridge.get(group_151475, "0")
                      let value : @bridge.V = @bridge.get(group_151475, "1")
                      @bridge.list([
                        @bridge.call(
                          @bridge.call(key, "slice", [@bridge.value(5)]),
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
                        value,
                      ])
                    }),
                  ],
                ),
              ]),
            )
            |> ignore
            @bridge.put(
              object_151356,
              "hidden",
              @bridge.call(@bridge.global("Reflect"), "has", [
                attrs,
                @bridge.value("hidden"),
              ]),
            )
            |> ignore
            @bridge.put(object_151356, "textContent", @bridge.value(""))
            |> ignore
            @bridge.put(object_151356, "value", @bridge.value("")) |> ignore
            @bridge.put(object_151356, "children", @bridge.list([])) |> ignore
            @bridge.put(
              object_151356,
              "replaceChildren",
              @bridge.invoke(@bridge.value(array_callback), [
                @bridge.value((children : @bridge.V) => {
                  @bridge.put(object_151356, "children", children) |> ignore
                  @bridge.missing
                }),
              ]),
            )
            |> ignore
            @bridge.put(
              object_151356,
              "appendChild",
              @bridge.value((child : @bridge.V) => {
                @bridge.call(@bridge.get(object_151356, "children"), "push", [
                  child,
                ])
                |> ignore
                return child
              }),
            )
            |> ignore
            @bridge.put(
              object_151356,
              "focus",
              @bridge.value(() => @bridge.missing),
            )
            |> ignore
            @bridge.put(
              object_151356,
              "classList",
              @bridge.object([
                (
                  "toggle",
                  @bridge.value((name : @bridge.V, on : @bridge.V) => {
                    if @bridge.truth(on) {
                      @bridge.call(classes, "add", [name]) |> ignore
                    } else {
                      @bridge.call(classes, "delete", [name]) |> ignore
                    }
                    @bridge.missing
                  }),
                ),
                (
                  "contains",
                  @bridge.value((name : @bridge.V) => {
                    @bridge.call(classes, "has", [name])
                  }),
                ),
              ]),
            )
            |> ignore
            @bridge.put(
              object_151356,
              "setAttribute",
              @bridge.value((key : @bridge.V, value : @bridge.V) => {
                @bridge.put(attrs, @bridge.text(key), value) |> ignore
                @bridge.missing
              }),
            )
            |> ignore
            @bridge.put(
              object_151356,
              "removeAttribute",
              @bridge.value((key : @bridge.V) => {
                @bridge.call(@bridge.global("Reflect"), "deleteProperty", [
                  attrs,
                  @bridge.value(@bridge.text(key)),
                ])
                |> ignore
                @bridge.missing
              }),
            )
            |> ignore
            @bridge.put(
              object_151356,
              "addEventListener",
              @bridge.value((event : @bridge.V, fn_value : @bridge.V) => {
                @bridge.call(
                  @bridge.put(
                    listeners,
                    @bridge.text(event),
                    @bridge.or_else(
                      @bridge.get(listeners, @bridge.text(event)),
                      () => @bridge.list([]),
                    ),
                  ),
                  "push",
                  [fn_value],
                )
                |> ignore
                @bridge.missing
              }),
            )
            |> ignore
            @bridge.put(
              object_151356,
              "emit",
              @bridge.value((event : @bridge.V) => {
                for
                  item_152056 in @bridge.entries(
                    @bridge.or_else(
                      @bridge.get(listeners, @bridge.text(event)),
                      () => @bridge.list([]),
                    ),
                  ) {
                  let fn_value : @bridge.V = item_152056
                  @bridge.invoke(fn_value, [
                    @bridge.object([("target", object_151356)]),
                  ])
                  |> ignore
                }
                @bridge.missing
              }),
            )
            |> ignore
            object_151356
          }
        }),
      ],
    )
    let get : @bridge.V = @bridge.value((id : @bridge.V) => {
      @bridge.call(elements, "find", [
        @bridge.value((el : @bridge.V) => {
          @bridge.value(
            @bridge.equal(@bridge.get(@bridge.get(el, "attrs"), "id"), id),
          )
        }),
      ])
    })
    let query : @bridge.V = @bridge.value((selector : @bridge.V) => {
      @bridge.call(elements, "filter", [
        @bridge.value((el : @bridge.V) => {
          @bridge.call(@bridge.global("Reflect"), "has", [
            @bridge.get(el, "attrs"),
            @bridge.call(selector, "slice", [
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
      @bridge.call(@bridge.global("JSON"), "stringify", [
        @bridge.get(input.val, "data"),
      ]),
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
        ("playbackRate", @bridge.value(1)),
        ("loads", @bridge.value(0)),
        ("plays", @bridge.value(0)),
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
            @bridge.missing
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
          let track : @bridge.V = {
            let object_152568 = @bridge.object([])
            @bridge.put(object_152568, "cues", @bridge.list([])) |> ignore
            @bridge.put(object_152568, "mode", @bridge.value("disabled"))
            |> ignore
            @bridge.put(
              object_152568,
              "addCue",
              @bridge.value((cue : @bridge.V) => {
                @bridge.call(@bridge.get(object_152568, "cues"), "push", [cue])
                |> ignore
                @bridge.missing
              }),
            )
            |> ignore
            object_152568
          }
          @bridge.call(@bridge.get(video, "tracks"), "push", [track]) |> ignore
          return track
        }),
      )
      |> ignore
    }
    let context : @bridge.V = @bridge.object([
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
        @bridge.object([
          ("getElementById", get),
          ("querySelectorAll", query),
          (
            "createElement",
            @bridge.value((tag : @bridge.V) => {
              let object_152877 = @bridge.object([])
              @bridge.put(object_152877, "tag", tag) |> ignore
              @bridge.put(object_152877, "children", @bridge.list([])) |> ignore
              @bridge.put(
                object_152877,
                "addEventListener",
                @bridge.value(() => @bridge.missing),
              )
              |> ignore
              @bridge.put(
                object_152877,
                "appendChild",
                @bridge.value((child : @bridge.V) => {
                  @bridge.call(@bridge.get(object_152877, "children"), "push", [
                    child,
                  ])
                  |> ignore
                  return child
                }),
              )
              |> ignore
              object_152877
            }),
          ),
        ]),
      ),
      (
        "VTTCue",
        if @bridge.truth(native_captions) {
          @bridge.factory(arguments => {
            let instance_153000 = @bridge.call(
              @bridge.global("Object"),
              "create",
              [@bridge.get(@bridge.global("Object"), "prototype")],
            )
            @bridge.invoke(
              @bridge.value((
                start_time : @bridge.V,
                end_time : @bridge.V,
                text : @bridge.V,
              ) => {
                @bridge.call(@bridge.global("Object"), "assign", [
                  instance_153000,
                  @bridge.object([
                    ("startTime", start_time),
                    ("endTime", end_time),
                    ("text", text),
                  ]),
                ])
                |> ignore
                @bridge.missing
              }),
              arguments,
            )
            |> ignore
            instance_153000
          })
        } else {
          @bridge.missing
        },
      ),
    ])
    @bridge.call(vm.val, "runInNewContext", [
      @bridge.get(input.val, "script"),
      context,
      @bridge.object([("timeout", @bridge.value(1000))]),
    ])
    |> ignore
    return @bridge.object([("get", get), ("query", query), ("video", video)])
  })
  let fs : @bridge.V = @bridge.invoke(loader(), [@bridge.value("node:fs")])
  vm.val = @bridge.invoke(loader(), [@bridge.value("node:vm")])
  let verify : @bridge.V = @bridge.invoke(loader(), [
    @bridge.value("node:assert/strict"),
  ])
  input.val = @bridge.call(@bridge.global("JSON"), "parse", [
    @bridge.call(fs, "readFileSync", [payload_path, @bridge.value("utf8")]),
  ])
  let embedded = @bridge.text(@bridge.get(input.val, "script"))
  let generated = @bridge.text(
    @bridge.call(fs, "readFileSync", [bundle_path, @bridge.value("utf8")]),
  )
  guard embedded.trim() == generated.trim() &&
    generated.has_prefix(
      "// Generated from ui/rabbita-mooncast/screening_player",
    ) else {
    abort("Expected compiled player bytes")
  }
  for
    item_153191 in @bridge.entries(
      @bridge.list([@bridge.value(true), @bridge.value(false)]),
    ) {
    let native_captions : @bridge.V = item_153191
    let group_153242 : @bridge.V = @bridge.invoke(setup.val, [native_captions])
    let get : @bridge.V = @bridge.get(group_153242, "get")
    let query : @bridge.V = @bridge.get(group_153242, "query")
    let video : @bridge.V = @bridge.get(group_153242, "video")
    let cues : @bridge.V = @bridge.invoke(query, [
      @bridge.value("[data-cue-index]"),
    ])
    let chapters : @bridge.V = @bridge.invoke(query, [
      @bridge.value("[data-chapter-index]"),
    ])
    let seeks : @bridge.V = @bridge.invoke(query, [
      @bridge.value("[data-seek-ms]"),
    ])
    let nudges : @bridge.V = @bridge.invoke(query, [
      @bridge.value("[data-nudge-ms]"),
    ])
    @bridge.call(verify, "equal", [
      @bridge.get(video, "plays"),
      @bridge.value(0),
    ])
    |> ignore
    if @bridge.truth(@bridge.get(cues, "length")) {
      @bridge.call(@bridge.get(seeks, @bridge.text(@bridge.value(0))), "emit", [
        @bridge.value("click"),
      ])
      |> ignore
      @bridge.call(verify, "equal", [
        @bridge.get(video, "currentTime"),
        @bridge.value(0),
      ])
      |> ignore
      @bridge.call(verify, "match", [
        @bridge.get(
          @bridge.invoke(get, [@bridge.value("playback-status")]),
          "textContent",
        ),
        @bridge.construct(@bridge.global("RegExp"), [
          @bridge.value("Loading video"),
          @bridge.value(""),
        ]),
      ])
      |> ignore
      @bridge.call(
        @bridge.call(seeks, "at", [
          @bridge.value(-@bridge.number(@bridge.value(1))),
        ]),
        "emit",
        [@bridge.value("click")],
      )
      |> ignore
      @bridge.put(video, "readyState", @bridge.value(1)) |> ignore
      @bridge.put(video, "duration", @bridge.value(6)) |> ignore
      @bridge.call(video, "emit", [@bridge.value("loadedmetadata")]) |> ignore
      @bridge.call(verify, "equal", [
        @bridge.get(video, "currentTime"),
        @bridge.value(4),
      ])
      |> ignore
      @bridge.call(verify, "equal", [
        @bridge.get(video, "plays"),
        @bridge.value(0),
      ])
      |> ignore
      @bridge.put(video, "currentTime", @bridge.value(1.6)) |> ignore
      @bridge.call(video, "emit", [@bridge.value("timeupdate")]) |> ignore
      @bridge.invoke(verify, [
        @bridge.call(
          @bridge.get(
            @bridge.get(cues, @bridge.text(@bridge.value(0))),
            "classList",
          ),
          "contains",
          [@bridge.value("current")],
        ),
      ])
      |> ignore
      @bridge.invoke(verify, [
        @bridge.call(
          @bridge.get(
            @bridge.get(cues, @bridge.text(@bridge.value(1))),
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
                @bridge.get(cues, @bridge.text(@bridge.value(2))),
                "classList",
              ),
              "contains",
              [@bridge.value("current")],
            ),
          ),
        ),
      ])
      |> ignore
      @bridge.call(verify, "equal", [
        @bridge.get(
          @bridge.get(
            @bridge.get(chapters, @bridge.text(@bridge.value(0))),
            "attrs",
          ),
          @bridge.text(@bridge.value("aria-current")),
        ),
        @bridge.value("true"),
      ])
      |> ignore
      @bridge.put(video, "currentTime", @bridge.value(2.5)) |> ignore
      @bridge.call(video, "emit", [@bridge.value("seeked")]) |> ignore
      @bridge.invoke(verify, [
        @bridge.value(
          !@bridge.truth(
            @bridge.call(
              @bridge.get(
                @bridge.get(cues, @bridge.text(@bridge.value(0))),
                "classList",
              ),
              "contains",
              [@bridge.value("current")],
            ),
          ),
        ),
      ])
      |> ignore
      @bridge.invoke(verify, [
        @bridge.call(
          @bridge.get(
            @bridge.get(cues, @bridge.text(@bridge.value(1))),
            "classList",
          ),
          "contains",
          [@bridge.value("current")],
        ),
      ])
      |> ignore
      let search : @bridge.V = @bridge.invoke(get, [@bridge.value("search")])
      @bridge.put(search, "value", @bridge.value("CAFÉ")) |> ignore
      @bridge.call(search, "emit", [@bridge.value("input")]) |> ignore
      @bridge.call(verify, "equal", [
        @bridge.get(
          @bridge.call(cues, "filter", [
            @bridge.value((c : @bridge.V) => {
              @bridge.value(!@bridge.truth(@bridge.get(c, "hidden")))
            }),
          ]),
          "length",
        ),
        @bridge.value(1),
      ])
      |> ignore
      @bridge.call(verify, "equal", [
        @bridge.get(
          @bridge.invoke(get, [@bridge.value("search-count")]),
          "textContent",
        ),
        @bridge.value("1 of 3 cues"),
      ])
      |> ignore
      @bridge.put(search, "value", @bridge.value("does not exist")) |> ignore
      @bridge.call(search, "emit", [@bridge.value("input")]) |> ignore
      @bridge.invoke(verify, [
        @bridge.call(cues, "every", [
          @bridge.value((c : @bridge.V) => @bridge.get(c, "hidden")),
        ]),
      ])
      |> ignore
      @bridge.put(search, "value", @bridge.value("")) |> ignore
      @bridge.call(search, "emit", [@bridge.value("input")]) |> ignore
      @bridge.invoke(verify, [
        @bridge.call(cues, "every", [
          @bridge.value((c : @bridge.V) => {
            @bridge.value(!@bridge.truth(@bridge.get(c, "hidden")))
          }),
        ]),
      ])
      |> ignore
      @bridge.call(
        @bridge.get(chapters, @bridge.text(@bridge.value(1))),
        "emit",
        [@bridge.value("click")],
      )
      |> ignore
      @bridge.call(verify, "equal", [
        @bridge.get(video, "currentTime"),
        @bridge.value(3.001),
      ])
      |> ignore
      @bridge.call(verify, "equal", [
        @bridge.get(
          @bridge.get(
            @bridge.get(chapters, @bridge.text(@bridge.value(1))),
            "attrs",
          ),
          @bridge.text(@bridge.value("aria-current")),
        ),
        @bridge.value("true"),
      ])
      |> ignore
      @bridge.invoke(verify, [
        @bridge.value(
          !@bridge.truth(
            @bridge.call(@bridge.global("Reflect"), "has", [
              @bridge.get(
                @bridge.get(chapters, @bridge.text(@bridge.value(0))),
                "attrs",
              ),
              @bridge.value("aria-current"),
            ]),
          ),
        ),
      ])
      |> ignore
      let toggle : @bridge.V = @bridge.invoke(get, [
        @bridge.value("captions-toggle"),
      ])
      @bridge.call(toggle, "emit", [@bridge.value("click")]) |> ignore
      @bridge.call(verify, "equal", [
        @bridge.get(
          @bridge.get(toggle, "attrs"),
          @bridge.text(@bridge.value("aria-pressed")),
        ),
        @bridge.value("false"),
      ])
      |> ignore
      @bridge.call(verify, "equal", [
        @bridge.get(toggle, "textContent"),
        @bridge.value("Captions off"),
      ])
      |> ignore
      @bridge.call(toggle, "emit", [@bridge.value("click")]) |> ignore
      @bridge.call(verify, "equal", [
        @bridge.get(
          @bridge.get(toggle, "attrs"),
          @bridge.text(@bridge.value("aria-pressed")),
        ),
        @bridge.value("true"),
      ])
      |> ignore
      @bridge.put(video, "currentTime", @bridge.value(1.6)) |> ignore
      @bridge.call(video, "emit", [@bridge.value("timeupdate")]) |> ignore
      if @bridge.truth(native_captions) {
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.get(video, "tracks"),
                @bridge.text(@bridge.value(0)),
              ),
              "cues",
            ),
            "length",
          ),
          @bridge.value(3),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(
                @bridge.get(
                  @bridge.get(video, "tracks"),
                  @bridge.text(@bridge.value(0)),
                ),
                "cues",
              ),
              @bridge.text(@bridge.value(0)),
            ),
            "text",
          ),
          @bridge.value("Café &amp;amp; 🌱\nSecond line"),
        ])
        |> ignore
        @bridge.call(verify, "equal", [
          @bridge.get(
            @bridge.get(
              @bridge.get(video, "tracks"),
              @bridge.text(@bridge.value(0)),
            ),
            "mode",
          ),
          @bridge.value("showing"),
        ])
        |> ignore
        @bridge.invoke(verify, [
          @bridge.get(
            @bridge.invoke(get, [@bridge.value("caption-fallback")]),
            "hidden",
          ),
        ])
        |> ignore
      } else {
        @bridge.invoke(verify, [
          @bridge.value(
            !@bridge.truth(
              @bridge.get(
                @bridge.invoke(get, [@bridge.value("caption-fallback")]),
                "hidden",
              ),
            ),
          ),
        ])
        |> ignore
        @bridge.call(verify, "match", [
          @bridge.get(
            @bridge.invoke(get, [@bridge.value("caption-fallback")]),
            "textContent",
          ),
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("Another speaker"),
            @bridge.value(""),
          ]),
        ])
        |> ignore
      }
      @bridge.put(video, "currentTime", @bridge.value(3.5)) |> ignore
      @bridge.call(video, "emit", [@bridge.value("timeupdate")]) |> ignore
      @bridge.invoke(verify, [
        @bridge.get(
          @bridge.invoke(get, [@bridge.value("caption-fallback")]),
          "hidden",
        ),
      ])
      |> ignore
    } else {
      @bridge.invoke(verify, [
        @bridge.get(
          @bridge.invoke(get, [@bridge.value("captions-toggle")]),
          "hidden",
        ),
      ])
      |> ignore
      @bridge.call(verify, "equal", [
        @bridge.get(@bridge.get(video, "tracks"), "length"),
        @bridge.value(0),
      ])
      |> ignore
      @bridge.put(video, "readyState", @bridge.value(1)) |> ignore
      @bridge.put(video, "duration", @bridge.value(6)) |> ignore
    }
    @bridge.put(video, "currentTime", @bridge.value(0)) |> ignore
    @bridge.call(@bridge.get(nudges, @bridge.text(@bridge.value(0))), "emit", [
      @bridge.value("click"),
    ])
    |> ignore
    @bridge.call(verify, "equal", [
      @bridge.get(video, "currentTime"),
      @bridge.value(0),
    ])
    |> ignore
    @bridge.put(video, "currentTime", @bridge.value(5)) |> ignore
    @bridge.call(@bridge.get(nudges, @bridge.text(@bridge.value(1))), "emit", [
      @bridge.value("click"),
    ])
    |> ignore
    @bridge.call(verify, "equal", [
      @bridge.get(video, "currentTime"),
      @bridge.value(6),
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
    @bridge.call(video, "emit", [@bridge.value("error")]) |> ignore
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
    @bridge.call(verify, "equal", [
      @bridge.get(video, "plays"),
      @bridge.value(0),
    ])
    |> ignore
  }
  @bridge.call(@bridge.global("console"), "log", [
    @bridge.call(@bridge.global("JSON"), "stringify", [
      @bridge.object([
        ("passed", @bridge.value(true)),
        ("native_and_fallback_captions", @bridge.value(true)),
        ("seek_latest_before_metadata", @bridge.value(true)),
        ("overlap_and_half_open_boundaries", @bridge.value(true)),
        ("unicode_search", @bridge.value(true)),
        ("search_clear_and_empty", @bridge.value(true)),
        ("chapter_navigation", @bridge.value(true)),
        ("speed_and_clamped_nudges", @bridge.value(true)),
        ("playback_error", @bridge.value(true)),
        ("no_autoplay", @bridge.value(true)),
      ]),
    ]),
  ])
  |> ignore
}
