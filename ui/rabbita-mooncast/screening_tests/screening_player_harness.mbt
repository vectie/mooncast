///|
fn screening_player_harness() -> @bridge.V {
  let vm : Ref[@bridge.V] = Ref(@bridge.missing)
  let verify : Ref[@bridge.V] = Ref(@bridge.missing)
  let script : Ref[@bridge.V] = Ref(@bridge.missing)
  let ids : Ref[@bridge.V] = Ref(@bridge.missing)
  let setup : Ref[@bridge.V] = Ref(@bridge.missing)
  setup.val = @bridge.value((arg_0 : @bridge.V) => {
    let options : @bridge.V = @bridge.defaulted(arg_0, () => @bridge.object([]))
    let blobs : Ref[@bridge.V] = Ref(@bridge.missing)
    let downloads : Ref[@bridge.V] = Ref(@bridge.missing)
    let created : Ref[@bridge.V] = Ref(@bridge.missing)
    let node : Ref[@bridge.V] = Ref(@bridge.missing)
    let get : Ref[@bridge.V] = Ref(@bridge.missing)
    let click : Ref[@bridge.V] = Ref(@bridge.missing)
    let add : Ref[@bridge.V] = Ref(@bridge.missing)
    let load : Ref[@bridge.V] = Ref(@bridge.missing)
    node.val = @bridge.value((arg_0 : @bridge.V, arg_1 : @bridge.V) => {
      let tag : @bridge.V = @bridge.defaulted(arg_0, () => @bridge.value("div"))
      let attrs : @bridge.V = @bridge.defaulted(arg_1, () => @bridge.object([]))
      let listeners : @bridge.V = @bridge.object([])
      let classes : @bridge.V = @bridge.construct(@bridge.global("Set"), [])
      let el : @bridge.V = {
        let object_3233 = @bridge.object([])
        @bridge.put(object_3233, "tag", tag) |> ignore
        @bridge.put(object_3233, "attrs", attrs) |> ignore
        @bridge.put(object_3233, "children", @bridge.list([])) |> ignore
        @bridge.put(object_3233, "textContent", @bridge.value("")) |> ignore
        @bridge.put(object_3233, "value", @bridge.value("")) |> ignore
        @bridge.put(object_3233, "hidden", @bridge.value(false)) |> ignore
        @bridge.put(object_3233, "disabled", @bridge.value(false)) |> ignore
        @bridge.put(object_3233, "files", @bridge.list([])) |> ignore
        @bridge.put(object_3233, "dataset", @bridge.object([])) |> ignore
        @bridge.put(
          object_3233,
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
          object_3233,
          "setAttribute",
          @bridge.value((k : @bridge.V, v : @bridge.V) => {
            @bridge.put(attrs, @bridge.text(k), v) |> ignore
            @bridge.missing
          }),
        )
        |> ignore
        @bridge.put(
          object_3233,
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
          object_3233,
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
          object_3233,
          "emit",
          @bridge.value((k : @bridge.V) => {
            @bridge.promise(() => {
              for
                item_3606 in @bridge.entries(
                  @bridge.or_else(@bridge.get(listeners, @bridge.text(k)), () => {
                    @bridge.list([])
                  }),
                ) {
                let f : @bridge.V = item_3606
                @bridge.wait(() => {
                  @bridge.invoke(f, [@bridge.object([("target", object_3233)])])
                })
                |> ignore
              }
              @bridge.missing
            })
          }),
        )
        |> ignore
        @bridge.put(
          object_3233,
          "appendChild",
          @bridge.value((child : @bridge.V) => {
            @bridge.call(@bridge.get(object_3233, "children"), "push", [child])
            |> ignore
            @bridge.put(child, "parent", object_3233) |> ignore
            return child
          }),
        )
        |> ignore
        @bridge.put(
          object_3233,
          "replaceChildren",
          @bridge.invoke(@bridge.value(array_callback), [
            @bridge.value((children : @bridge.V) => {
              @bridge.put(object_3233, "children", children) |> ignore
              @bridge.missing
            }),
          ]),
        )
        |> ignore
        @bridge.put(
          object_3233,
          "focus",
          @bridge.value(() => {
            @bridge.put(object_3233, "focused", @bridge.value(true)) |> ignore
            @bridge.missing
          }),
        )
        |> ignore
        @bridge.put(
          object_3233,
          "querySelector",
          @bridge.value((selector : @bridge.V) => {
            let key : @bridge.V = if @bridge.truth(
                @bridge.call(selector, "startsWith", [@bridge.value(".")]),
              ) {
              @bridge.value("class")
            } else {
              @bridge.null_value
            }
            let value : @bridge.V = @bridge.call(selector, "slice", [
              @bridge.value(1),
            ])
            for
              item_3967 in @bridge.entries(@bridge.get(object_3233, "children")) {
              let child : @bridge.V = item_3967
              if @bridge.truth(
                  @bridge.alternative(
                    @bridge.and_then(key, () => {
                      @bridge.value(
                        @bridge.equal(
                          @bridge.get(
                            @bridge.get(child, "attrs"),
                            @bridge.text(key),
                          ),
                          value,
                        ),
                      )
                    }),
                    () => {
                      @bridge.and_then(
                        @bridge.call(selector, "startsWith", [
                          @bridge.value("["),
                        ]),
                        () => {
                          @bridge.call(@bridge.global("Reflect"), "has", [
                            @bridge.get(child, "attrs"),
                            @bridge.call(selector, "slice", [
                              @bridge.value(1),
                              @bridge.value(-@bridge.number(@bridge.value(1))),
                            ]),
                          ])
                        },
                      )
                    },
                  ),
                ) {
                return child
              }
              let found : @bridge.V = @bridge.call(child, "querySelector", [
                selector,
              ])
              if @bridge.truth(found) {
                return found
              }
            }
            return @bridge.null_value
          }),
        )
        |> ignore
        @bridge.put(
          object_3233,
          "remove",
          @bridge.value(() => {
            if @bridge.truth(@bridge.get(object_3233, "parent")) {
              @bridge.put(
                @bridge.get(object_3233, "parent"),
                "children",
                @bridge.call(
                  @bridge.get(@bridge.get(object_3233, "parent"), "children"),
                  "filter",
                  [
                    @bridge.value((child : @bridge.V) => {
                      @bridge.value(!@bridge.equal(child, object_3233))
                    }),
                  ],
                ),
              )
              |> ignore
            }
            @bridge.missing
          }),
        )
        |> ignore
        @bridge.put(
          object_3233,
          "click",
          @bridge.value(() => {
            if @bridge.truth(
                @bridge.value(@bridge.equal(tag, @bridge.value("a"))),
              ) {
              if @bridge.truth(@bridge.get(options, "downloadError")) {
                return @bridge.throw_error(
                  @bridge.invoke(@bridge.global("Error"), [
                    @bridge.value("download blocked"),
                  ]),
                )
              }
              @bridge.call(downloads.val, "push", [
                @bridge.object([
                  ("href", @bridge.get(object_3233, "href")),
                  ("download", @bridge.get(object_3233, "download")),
                  (
                    "blob",
                    @bridge.call(blobs.val, "get", [
                      @bridge.get(object_3233, "href"),
                    ]),
                  ),
                ]),
              ])
              |> ignore
            } else {
              return @bridge.call(object_3233, "emit", [@bridge.value("click")])
            }
            @bridge.missing
          }),
        )
        |> ignore
        object_3233
      }
      @bridge.call(created.val, "push", [el]) |> ignore
      return el
    })
    blobs.val = @bridge.construct(@bridge.global("Map"), [])
    let revoked : @bridge.V = @bridge.list([])
    downloads.val = @bridge.list([])
    created.val = @bridge.list([])
    let elements : @bridge.V = @bridge.call(ids.val, "map", [
      @bridge.value((id : @bridge.V) => {
        @bridge.invoke(node.val, [
          @bridge.value("div"),
          @bridge.object([("id", id)]),
        ])
      }),
    ])
    get.val = @bridge.value((id : @bridge.V) => {
      @bridge.call(elements, "find", [
        @bridge.value((el : @bridge.V) => {
          @bridge.value(
            @bridge.equal(@bridge.get(@bridge.get(el, "attrs"), "id"), id),
          )
        }),
      ])
    })
    let data : @bridge.V = {
      let object_4663 = @bridge.object([])
      @bridge.put(
        object_4663,
        "contract",
        @bridge.value("mooncast.screening-plan.v1"),
      )
      |> ignore
      @bridge.put(object_4663, "title", @bridge.value("Cut 7")) |> ignore
      @bridge.put(object_4663, "duration_ms", @bridge.value(6000)) |> ignore
      @bridge.put(
        object_4663,
        "cues",
        @bridge.list([
          @bridge.object([
            ("start_ms", @bridge.value(1000)),
            ("end_ms", @bridge.value(3000)),
            ("text", @bridge.value("Café 🌱")),
          ]),
        ]),
      )
      |> ignore
      @bridge.put(
        object_4663,
        "chapters",
        @bridge.list([
          @bridge.object([
            ("start_ms", @bridge.value(0)),
            ("title", @bridge.value("Opening")),
          ]),
        ]),
      )
      |> ignore
      @bridge.call(@bridge.global("Object"), "assign", [
        object_4663,
        @bridge.get(options, "data"),
      ])
      |> ignore
      object_4663
    }
    @bridge.put(
      @bridge.invoke(get.val, [@bridge.value("screening-data")]),
      "textContent",
      @bridge.call(@bridge.global("JSON"), "stringify", [data]),
    )
    |> ignore
    @bridge.put(
      @bridge.invoke(get.val, [@bridge.value("screening-source-sha256")]),
      "textContent",
      @bridge.alternative(@bridge.get(options, "sha"), () => {
        @bridge.call(@bridge.value("a"), "repeat", [@bridge.value(64)])
      }),
    )
    |> ignore
    @bridge.put(
      @bridge.invoke(get.val, [@bridge.value("review-filter")]),
      "value",
      @bridge.value("all"),
    )
    |> ignore
    let video : @bridge.V = @bridge.invoke(get.val, [@bridge.value("player")])
    @bridge.call(@bridge.global("Object"), "assign", [
      video,
      @bridge.object([
        ("currentTime", @bridge.value(0)),
        ("readyState", @bridge.value(1)),
        ("duration", @bridge.value(6)),
        ("paused", @bridge.value(true)),
        ("seeking", @bridge.value(false)),
        ("plays", @bridge.value(0)),
        ("load", @bridge.value(() => @bridge.missing)),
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
            return @bridge.call(@bridge.global("Promise"), "resolve", [])
          }),
        ),
      ]),
    ])
    |> ignore
    let cue_rows : @bridge.V = @bridge.call(@bridge.get(data, "cues"), "map", [
      @bridge.value((cue : @bridge.V, index : @bridge.V) => {
        let row : @bridge.V = @bridge.invoke(node.val, [
          @bridge.value("li"),
          @bridge.object([
            (
              "data-cue-index",
              @bridge.invoke(@bridge.global("String"), [index]),
            ),
          ]),
        ])
        let seek : @bridge.V = @bridge.invoke(node.val, [
          @bridge.value("button"),
          @bridge.object([
            (
              "data-seek-ms",
              @bridge.invoke(@bridge.global("String"), [
                @bridge.get(cue, "start_ms"),
              ]),
            ),
          ]),
        ])
        @bridge.put(
          @bridge.get(seek, "dataset"),
          "seekMs",
          @bridge.invoke(@bridge.global("String"), [
            @bridge.get(cue, "start_ms"),
          ]),
        )
        |> ignore
        let time : @bridge.V = @bridge.invoke(node.val, [
          @bridge.value("span"),
          @bridge.object([("class", @bridge.value("time"))]),
        ])
        @bridge.put(
          time,
          "textContent",
          @bridge.add(
            @bridge.add(@bridge.get(cue, "start_ms"), @bridge.value("–")),
            @bridge.get(cue, "end_ms"),
          ),
        )
        |> ignore
        @bridge.call(seek, "appendChild", [time]) |> ignore
        let words : @bridge.V = @bridge.invoke(node.val, [
          @bridge.value("span"),
          @bridge.object([("class", @bridge.value("words"))]),
        ])
        @bridge.put(words, "textContent", @bridge.get(cue, "text")) |> ignore
        @bridge.call(seek, "appendChild", [words]) |> ignore
        @bridge.call(row, "appendChild", [seek]) |> ignore
        let edit : @bridge.V = @bridge.invoke(node.val, [
          @bridge.value("button"),
          @bridge.object([
            (
              "data-caption-edit-index",
              @bridge.invoke(@bridge.global("String"), [index]),
            ),
          ]),
        ])
        @bridge.put(
          @bridge.get(edit, "dataset"),
          "captionEditIndex",
          @bridge.invoke(@bridge.global("String"), [index]),
        )
        |> ignore
        @bridge.put(
          edit,
          "textContent",
          @bridge.add(
            @bridge.value("Edit caption "),
            @bridge.add(index, @bridge.value(1)),
          ),
        )
        |> ignore
        @bridge.call(row, "appendChild", [edit]) |> ignore
        return row
      }),
    ])
    let edit_buttons : @bridge.V = @bridge.call(cue_rows, "map", [
      @bridge.value((row : @bridge.V) => {
        @bridge.get(
          @bridge.get(row, "children"),
          @bridge.text(@bridge.value(1)),
        )
      }),
    ])
    let chapter_buttons : @bridge.V = @bridge.call(
      @bridge.get(data, "chapters"),
      "map",
      [
        @bridge.value((chapter : @bridge.V, index : @bridge.V) => {
          let button : @bridge.V = @bridge.invoke(node.val, [
            @bridge.value("button"),
            @bridge.object([
              (
                "data-chapter-index",
                @bridge.invoke(@bridge.global("String"), [index]),
              ),
              (
                "data-seek-ms",
                @bridge.invoke(@bridge.global("String"), [
                  @bridge.get(chapter, "start_ms"),
                ]),
              ),
            ]),
          ])
          @bridge.put(
            @bridge.get(button, "dataset"),
            "seekMs",
            @bridge.invoke(@bridge.global("String"), [
              @bridge.get(chapter, "start_ms"),
            ]),
          )
          |> ignore
          return button
        }),
      ],
    )
    let query : @bridge.V = @bridge.value((selector : @bridge.V) => {
      @bridge.call(created.val, "filter", [
        @bridge.value((item : @bridge.V) => {
          @bridge.call(@bridge.global("Reflect"), "has", [
            @bridge.get(item, "attrs"),
            @bridge.call(selector, "slice", [
              @bridge.value(1),
              @bridge.value(-@bridge.number(@bridge.value(1))),
            ]),
          ])
        }),
      ])
    })
    @bridge.put(video, "tracks", @bridge.list([])) |> ignore
    if @bridge.truth(@bridge.get(options, "nativeCaptions")) {
      @bridge.put(
        video,
        "addTextTrack",
        @bridge.value(() => {
          let track : @bridge.V = {
            let object_6302 = @bridge.object([])
            @bridge.put(object_6302, "cues", @bridge.list([])) |> ignore
            @bridge.put(
              object_6302,
              "addCue",
              @bridge.value((cue : @bridge.V) => {
                @bridge.call(@bridge.get(object_6302, "cues"), "push", [cue])
                |> ignore
                @bridge.missing
              }),
            )
            |> ignore
            object_6302
          }
          @bridge.call(@bridge.get(video, "tracks"), "push", [track]) |> ignore
          return track
        }),
      )
      |> ignore
    }
    let cue : @bridge.V = @bridge.factory(arguments => {
      let instance_6389 = @bridge.call(@bridge.global("Object"), "create", [
        @bridge.get(@bridge.global("Object"), "prototype"),
      ])
      @bridge.call(@bridge.global("Object"), "defineProperty", [
        instance_6389,
        @bridge.value("startTime"),
        @bridge.object([
          (
            "get",
            @bridge.value(() => { return @bridge.get(instance_6389, "_start") }),
          ),
          (
            "set",
            @bridge.value((value : @bridge.V) => {
              if @bridge.truth(@bridge.get(video, "rejectStartUpdate")) {
                return @bridge.throw_error(
                  @bridge.invoke(@bridge.global("Error"), [
                    @bridge.value("caption start update unavailable"),
                  ]),
                )
              }
              @bridge.put(instance_6389, "_start", value) |> ignore
              @bridge.missing
            }),
          ),
        ]),
      ])
      |> ignore
      @bridge.call(@bridge.global("Object"), "defineProperty", [
        instance_6389,
        @bridge.value("endTime"),
        @bridge.object([
          (
            "get",
            @bridge.value(() => { return @bridge.get(instance_6389, "_end") }),
          ),
          (
            "set",
            @bridge.value((value : @bridge.V) => {
              if @bridge.truth(@bridge.get(video, "rejectEndUpdate")) {
                return @bridge.throw_error(
                  @bridge.invoke(@bridge.global("Error"), [
                    @bridge.value("caption end update unavailable"),
                  ]),
                )
              }
              @bridge.put(instance_6389, "_end", value) |> ignore
              @bridge.missing
            }),
          ),
        ]),
      ])
      |> ignore
      @bridge.call(@bridge.global("Object"), "defineProperty", [
        instance_6389,
        @bridge.value("text"),
        @bridge.object([
          (
            "get",
            @bridge.value(() => { return @bridge.get(instance_6389, "_text") }),
          ),
          (
            "set",
            @bridge.value((value : @bridge.V) => {
              if @bridge.truth(@bridge.get(video, "rejectTextUpdate")) {
                return @bridge.throw_error(
                  @bridge.invoke(@bridge.global("Error"), [
                    @bridge.value("caption update unavailable"),
                  ]),
                )
              }
              @bridge.put(instance_6389, "_text", value) |> ignore
              @bridge.missing
            }),
          ),
        ]),
      ])
      |> ignore
      @bridge.invoke(
        @bridge.value((start : @bridge.V, end : @bridge.V, text : @bridge.V) => {
          @bridge.put(instance_6389, "_start", start) |> ignore
          @bridge.put(instance_6389, "_end", end) |> ignore
          @bridge.put(instance_6389, "_text", text) |> ignore
          @bridge.missing
        }),
        arguments,
      )
      |> ignore
      instance_6389
    })
    let body : @bridge.V = @bridge.invoke(node.val, [@bridge.value("body")])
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
          @bridge.object([
            ("getElementById", get.val),
            ("querySelectorAll", query),
            (
              "createElement",
              @bridge.value((tag : @bridge.V) => @bridge.invoke(node.val, [tag])),
            ),
            ("body", body),
          ]),
        ),
        (
          "VTTCue",
          if @bridge.truth(@bridge.get(options, "nativeCaptions")) {
            cue
          } else {
            @bridge.missing
          },
        ),
        ("Blob", @bridge.global("Blob")),
        (
          "URL",
          @bridge.object([
            (
              "createObjectURL",
              @bridge.value((blob : @bridge.V) => {
                let url : @bridge.V = @bridge.add(
                  @bridge.value("blob:"),
                  @bridge.get(blobs.val, "size"),
                )
                @bridge.call(blobs.val, "set", [url, blob]) |> ignore
                return url
              }),
            ),
            (
              "revokeObjectURL",
              @bridge.value((url : @bridge.V) => {
                @bridge.call(revoked, "push", [url]) |> ignore
                @bridge.missing
              }),
            ),
          ]),
        ),
      ]),
      @bridge.object([("timeout", @bridge.value(1000))]),
    ])
    |> ignore
    click.val = @bridge.value((id : @bridge.V) => {
      @bridge.call(@bridge.invoke(get.val, [id]), "emit", [
        @bridge.value("click"),
      ])
    })
    let rows : @bridge.V = @bridge.value(() => {
      @bridge.get(
        @bridge.invoke(get.val, [@bridge.value("review-notes")]),
        "children",
      )
    })
    let actions : @bridge.V = @bridge.value((index : @bridge.V) => {
      @bridge.get(
        @bridge.get(
          @bridge.get(
            @bridge.get(@bridge.invoke(rows, []), @bridge.text(index)),
            "children",
          ),
          @bridge.text(@bridge.value(2)),
        ),
        "children",
      )
    })
    add.val = @bridge.value((text : @bridge.V, arg_1 : @bridge.V) => {
      let time : @bridge.V = @bridge.defaulted(arg_1, () => @bridge.value(1.234))
      @bridge.promise(() => {
        @bridge.put(video, "currentTime", time) |> ignore
        @bridge.wait(() => {
          @bridge.invoke(click.val, [@bridge.value("review-point")])
        })
        |> ignore
        @bridge.put(
          @bridge.invoke(get.val, [@bridge.value("review-text")]),
          "value",
          text,
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.invoke(click.val, [@bridge.value("review-save")])
        })
        |> ignore
        @bridge.missing
      })
    })
    let exported : @bridge.V = @bridge.value(() => {
      @bridge.promise(() => {
        @bridge.wait(() => {
          @bridge.invoke(click.val, [@bridge.value("review-download")])
        })
        |> ignore
        @bridge.invoke(verify.val, [@bridge.get(downloads.val, "length")])
        |> ignore
        return @bridge.call(@bridge.global("JSON"), "parse", [
          @bridge.wait(() => {
            @bridge.call(
              @bridge.get(
                @bridge.call(downloads.val, "at", [
                  @bridge.value(-@bridge.number(@bridge.value(1))),
                ]),
                "blob",
              ),
              "text",
              [],
            )
          }),
        ])
      })
    })
    let load_many : @bridge.V = @bridge.value((values : @bridge.V) => {
      @bridge.promise(() => {
        @bridge.put(
          @bridge.invoke(get.val, [@bridge.value("review-file")]),
          "files",
          @bridge.call(values, "map", [
            @bridge.value((value : @bridge.V, i : @bridge.V) => {
              let raw : @bridge.V = @bridge.call(
                @bridge.global("JSON"),
                "stringify",
                [value],
              )
              return @bridge.object([
                (
                  "name",
                  @bridge.add(
                    @bridge.add(
                      @bridge.value("Reviewer "),
                      @bridge.add(i, @bridge.value(1)),
                    ),
                    @bridge.value(".json"),
                  ),
                ),
                (
                  "size",
                  @bridge.call(@bridge.global("Buffer"), "byteLength", [raw]),
                ),
                ("text", @bridge.value(() => @bridge.promise(() => raw))),
              ])
            }),
          ]),
        )
        |> ignore
        @bridge.wait(() => {
          @bridge.call(
            @bridge.invoke(get.val, [@bridge.value("review-file")]),
            "emit",
            [@bridge.value("change")],
          )
        })
        |> ignore
        @bridge.missing
      })
    })
    load.val = @bridge.value((value : @bridge.V) => {
      @bridge.promise(() => @bridge.invoke(load_many, [@bridge.list([value])]))
    })
    return @bridge.object([
      ("get", get.val),
      ("video", video),
      ("rows", rows),
      ("actions", actions),
      ("click", click.val),
      ("add", add.val),
      ("exported", exported),
      ("load", load.val),
      ("loadMany", load_many),
      ("downloads", downloads.val),
      ("blobs", blobs.val),
      ("revoked", revoked),
      ("created", created.val),
      ("data", data),
      ("cueRows", cue_rows),
      ("editButtons", edit_buttons),
      ("chapterButtons", chapter_buttons),
    ])
  })
  let fs : @bridge.V = @bridge.invoke(loader(), [@bridge.value("node:fs")])
  let path : @bridge.V = @bridge.invoke(loader(), [@bridge.value("node:path")])
  vm.val = @bridge.invoke(loader(), [@bridge.value("node:vm")])
  verify.val = @bridge.invoke(loader(), [@bridge.value("node:assert/strict")])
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
  @bridge.invoke(verify.val, [
    @bridge.call(script.val, "startsWith", [
      @bridge.value("// Generated from ui/rabbita-mooncast/screening_player"),
    ]),
  ])
  |> ignore
  let html_source : @bridge.V = @bridge.call(source, "replace", [
    @bridge.construct(@bridge.global("RegExp"), [
      @bridge.value("\\\\\""),
      @bridge.value("g"),
    ]),
    @bridge.value("\""),
  ])
  ids.val = @bridge.call(
    @bridge.list(
      @bridge.spread([
        @bridge.call(@bridge.global("Array"), "from", [
          @bridge.call(html_source, "matchAll", [
            @bridge.construct(@bridge.global("RegExp"), [
              @bridge.value("id=\"([a-z0-9-]+)\""),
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
  @bridge.call(verify.val, "equal", [
    @bridge.get(ids.val, "length"),
    @bridge.get(@bridge.construct(@bridge.global("Set"), [ids.val]), "size"),
  ])
  |> ignore
  @bridge.invoke(verify.val, [
    @bridge.call(source, "includes", [
      @bridge.value("\"</script><script>\\n\" + player_script()"),
    ]),
  ])
  |> ignore
  let review_ids : @bridge.V = @bridge.list([
    @bridge.value("review-notes"),
    @bridge.value("review-status"),
    @bridge.value("review-text"),
    @bridge.value("review-anchor"),
    @bridge.value("review-save"),
    @bridge.value("review-filter"),
    @bridge.value("review-file"),
    @bridge.value("review-apply"),
    @bridge.value("review-import-status"),
    @bridge.value("review-merge"),
    @bridge.value("review-discard-import"),
    @bridge.value("review-merge-preview"),
    @bridge.value("review-point"),
    @bridge.value("review-range"),
    @bridge.value("review-cancel"),
    @bridge.value("review-download"),
    @bridge.value("screening-source-sha256"),
    @bridge.value("review-search"),
    @bridge.value("review-chapter"),
    @bridge.value("review-order"),
    @bridge.value("review-previous"),
    @bridge.value("review-next"),
    @bridge.value("review-navigation"),
    @bridge.value("review-brief-scope"),
    @bridge.value("review-brief-download"),
    @bridge.value("review-brief-status"),
    @bridge.value("review-revision-open"),
    @bridge.value("review-revision-panel"),
    @bridge.value("review-revision-title"),
    @bridge.value("review-revision-list"),
    @bridge.value("review-revision-status"),
    @bridge.value("review-revision-apply"),
    @bridge.value("review-revision-cancel"),
  ])
  for item_1539 in @bridge.entries(review_ids) {
    let id : @bridge.V = item_1539
    @bridge.invoke(verify.val, [
      @bridge.call(ids.val, "includes", [id]),
      @bridge.value("production HTML has " + @bridge.text(id) + ""),
    ])
    |> ignore
  }
  @bridge.call(verify.val, "match", [
    html_source,
    @bridge.construct(@bridge.global("RegExp"), [
      @bridge.value("<label for=\"review-text\">"),
      @bridge.value(""),
    ]),
  ])
  |> ignore
  for
    item_1677 in @bridge.entries(
      @bridge.list([
        @bridge.value("review-search"),
        @bridge.value("review-chapter"),
        @bridge.value("review-order"),
        @bridge.value("review-brief-scope"),
      ]),
    ) {
    let id : @bridge.V = item_1677
    @bridge.call(verify.val, "match", [
      html_source,
      @bridge.construct(@bridge.global("RegExp"), [
        @bridge.add(
          @bridge.add(@bridge.value("<label for=\""), id),
          @bridge.value("\">"),
        ),
      ]),
    ])
    |> ignore
  }
  for
    item_1835 in @bridge.entries(
      @bridge.list([
        @bridge.value("review-previous"),
        @bridge.value("review-next"),
      ]),
    ) {
    let id : @bridge.V = item_1835
    @bridge.call(verify.val, "match", [
      html_source,
      @bridge.construct(@bridge.global("RegExp"), [
        @bridge.add(
          @bridge.add(@bridge.value("id=\""), id),
          @bridge.value("\"[^>]*disabled"),
        ),
      ]),
    ])
    |> ignore
  }
  @bridge.call(verify.val, "match", [
    html_source,
    @bridge.construct(@bridge.global("RegExp"), [
      @bridge.value("id=\"review-navigation\" role=\"status\""),
      @bridge.value(""),
    ]),
  ])
  |> ignore
  @bridge.call(verify.val, "match", [
    html_source,
    @bridge.construct(@bridge.global("RegExp"), [
      @bridge.value("id=\"review-brief-status\" role=\"status\""),
      @bridge.value(""),
    ]),
  ])
  |> ignore
  @bridge.call(verify.val, "match", [
    html_source,
    @bridge.construct(@bridge.global("RegExp"), [
      @bridge.value("id=\"review-brief-download\"[^>]*disabled"),
      @bridge.value(""),
    ]),
  ])
  |> ignore
  @bridge.call(verify.val, "match", [
    html_source,
    @bridge.construct(@bridge.global("RegExp"), [
      @bridge.value("<textarea id=\"review-text\"[^>]*maxlength=\"2000\""),
      @bridge.value(""),
    ]),
  ])
  |> ignore
  @bridge.call(verify.val, "match", [
    html_source,
    @bridge.construct(@bridge.global("RegExp"), [
      @bridge.value("id=\"review-apply\"[^>]*disabled"),
      @bridge.value(""),
    ]),
  ])
  |> ignore
  @bridge.call(verify.val, "match", [
    html_source,
    @bridge.construct(@bridge.global("RegExp"), [
      @bridge.value("id=\"review-file\"[^>]*multiple"),
      @bridge.value(""),
    ]),
  ])
  |> ignore
  for
    item_2357 in @bridge.entries(
      @bridge.list([
        @bridge.value("review-merge"),
        @bridge.value("review-discard-import"),
      ]),
    ) {
    let id : @bridge.V = item_2357
    @bridge.call(verify.val, "match", [
      html_source,
      @bridge.construct(@bridge.global("RegExp"), [
        @bridge.add(
          @bridge.add(@bridge.value("id=\""), id),
          @bridge.value("\"[^>]*disabled"),
        ),
      ]),
    ])
    |> ignore
  }
  for
    item_2487 in @bridge.entries(
      @bridge.list([
        @bridge.value("review-revision-open"),
        @bridge.value("review-revision-apply"),
      ]),
    ) {
    let id : @bridge.V = item_2487
    @bridge.call(verify.val, "match", [
      html_source,
      @bridge.construct(@bridge.global("RegExp"), [
        @bridge.add(
          @bridge.add(@bridge.value("id=\""), id),
          @bridge.value("\"[^>]*disabled"),
        ),
      ]),
    ])
    |> ignore
  }
  @bridge.call(verify.val, "match", [
    html_source,
    @bridge.construct(@bridge.global("RegExp"), [
      @bridge.value("id=\"review-revision-panel\"[^>]*hidden"),
      @bridge.value(""),
    ]),
  ])
  |> ignore
  @bridge.call(verify.val, "match", [
    html_source,
    @bridge.construct(@bridge.global("RegExp"), [
      @bridge.value("id=\"review-revision-status\" role=\"status\""),
      @bridge.value(""),
    ]),
  ])
  |> ignore
  @bridge.call(verify.val, "match", [
    html_source,
    @bridge.construct(@bridge.global("RegExp"), [
      @bridge.value(
        "Matching local IDs propose a correspondence, not reviewer identity or common history",
      ),
      @bridge.value(""),
    ]),
  ])
  |> ignore
  @bridge.call(verify.val, "match", [
    html_source,
    @bridge.construct(@bridge.global("RegExp"), [
      @bridge.value("Source SHA-256: <span id=\"screening-source-sha256\">"),
      @bridge.value(""),
    ]),
  ])
  |> ignore
  @bridge.invoke(verify.val, [
    @bridge.value(
      !@bridge.truth(
        @bridge.call(
          @bridge.construct(@bridge.global("RegExp"), [
            @bridge.value("\\b(?:fetch|localStorage|XMLHttpRequest)\\b"),
            @bridge.value(""),
          ]),
          "test",
          [script.val],
        ),
      ),
    ),
  ])
  |> ignore
  return @bridge.object([("setup", setup.val), ("script", script.val)])
}
