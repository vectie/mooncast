///|
pub fn fixture_command_dom_begin(
  loader : @js.Value,
  mount : (String) -> Unit,
  on_frame : () -> Unit,
) -> () -> Unit {
  let load = value(loader)
  let mount = value(mount)
  let on_frame = value(on_frame)
  ({
    fn perform() -> V {
      let close : Ref[V] = Ref(missing)
      let group_32684 : V = invoke(load, [value("jsdom")])
      let jsdom : V = get(group_32684, "JSDOM")
      let dom : V = construct(jsdom, [
        value("<!doctype html><div id=\"command-fixture\"></div>"),
        object([
          ("url", value("http://localhost.test/")),
          ("pretendToBeVisual", value(true)),
        ]),
      ])
      let win : V = get(dom, "window")
      let old_window : V = get(global("globalThis"), "window")
      let old_document : V = get(global("globalThis"), "document")
      if truth(get(old_window, "EventSource")) {
        put(win, "EventSource", get(old_window, "EventSource")) |> ignore
      }
      let lookup : V = call(
        get(get(win, "document"), "getElementById"),
        "bind",
        [get(win, "document")],
      )
      put(
        get(win, "document"),
        "getElementById",
        value((id : V) => {
          alternative(
            alternative(invoke(lookup, [id]), () => {
              method_if(old_document, "getElementById", [id])
            }),
            () => null_value,
          )
        }),
      )
      |> ignore
      let names : V = list(
        spread([
          call(global("Array"), "from", [
            construct(global("Set"), [
              list(
                spread([
                  list([value("window")]),
                  list([value("document")]),
                  list([value("navigator")]),
                  list([value("location")]),
                  list([value("history")]),
                  list([value("Node")]),
                  list([value("Element")]),
                  list([value("HTMLElement")]),
                  list([value("SVGElement")]),
                  list([value("Event")]),
                  list([value("MouseEvent")]),
                  list([value("KeyboardEvent")]),
                  list([value("CustomEvent")]),
                  list([value("Text")]),
                  list([value("DocumentFragment")]),
                  list([value("MutationObserver")]),
                  list([value("requestAnimationFrame")]),
                  list([value("cancelAnimationFrame")]),
                  call(global("Array"), "from", [
                    call(
                      call(global("Object"), "getOwnPropertyNames", [win]),
                      "filter",
                      [
                        value((n : V) => {
                          call(
                            construct(global("RegExp"), [
                              value("^(HTML|SVG).+Element$"),
                              value(""),
                            ]),
                            "test",
                            [n],
                          )
                        }),
                      ],
                    ),
                  ]),
                ]),
              ),
            ]),
          ]),
        ]),
      )
      let previous : V = construct(global("Map"), [
        call(names, "map", [
          value((n : V) => {
            list([
              n,
              call(global("Object"), "getOwnPropertyDescriptor", [
                global("globalThis"),
                n,
              ]),
            ])
          }),
        ]),
      ])
      let old_flush : V = get(global("globalThis"), "__commandFixtureFlush")
      let queue : V = list([])
      let frames : V = list([])
      let mut draining : V = value(false)
      put(win, "queueMicrotask", value((f : V) => call(queue, "push", [f])))
      |> ignore
      put(
        win,
        "requestAnimationFrame",
        value((f : V) => {
          call(frames, "push", [f]) |> ignore
          return get(frames, "length")
        }),
      )
      |> ignore
      put(win, "cancelAnimationFrame", value(() => missing)) |> ignore
      for item_33886 in entries(names) {
        let n : V = item_33886
        call(global("Object"), "defineProperty", [
          global("globalThis"),
          n,
          object([
            ("configurable", value(true)),
            ("writable", value(true)),
            (
              "value",
              if truth(value(equal(n, value("window")))) {
                win
              } else if truth(
                  alternative(value(equal(n, value("requestAnimationFrame"))), () => {
                    value(equal(n, value("cancelAnimationFrame")))
                  }),
                ) {
                call(get(win, text(n)), "bind", [win])
              } else {
                get(win, text(n))
              },
            ),
          ]),
        ])
        |> ignore
      }
      close.val = value(() => {
        call(get(dom, "window"), "close", []) |> ignore
        for item_34125 in entries(previous) {
          let group_34134 : V = item_34125
          let n : V = get(group_34134, "0")
          let d : V = get(group_34134, "1")
          if truth(d) {
            call(global("Object"), "defineProperty", [
              global("globalThis"),
              n,
              d,
            ])
            |> ignore
          } else {
            call(global("Reflect"), "deleteProperty", [
              global("globalThis"),
              value(text(n)),
            ])
            |> ignore
          }
        }
        if truth(old_flush) {
          put(global("globalThis"), "__commandFixtureFlush", old_flush)
          |> ignore
        } else {
          call(global("Reflect"), "deleteProperty", [
            global("globalThis"),
            value("__commandFixtureFlush"),
          ])
          |> ignore
        }
        missing
      })
      put(
        global("globalThis"),
        "__commandFixtureFlush",
        value(() => {
          if truth(draining) {
            return missing
          }
          ({
            draining = value(true)
            draining
          })
          |> ignore
          let mut steps : V = value(0)
          {
            defer ({
                draining = value(false)
                draining
              })
              |> ignore
            match
              attempt(() => {
                while truth(
                        alternative(get(queue, "length"), () => {
                          get(frames, "length")
                        }),
                      ) {
                  if truth(
                      value(
                        number(
                          {
                            steps = add(steps, value(1))
                            steps
                          },
                        ) >
                        number(value(1000)),
                      ),
                    ) {
                    return Some(
                      throw_error(
                        construct(global("Error"), [
                          value("Unbounded fixture command loop"),
                        ]),
                      ),
                    )
                  }
                  while truth(get(queue, "length")) {
                    invoke(call(queue, "shift", []), []) |> ignore
                  }
                  if truth(get(frames, "length")) {
                    invoke(on_frame, []) |> ignore
                    invoke(call(frames, "shift", []), [value(0)]) |> ignore
                  }
                }
                None
              }) {
              Ok(Some(result)) => return result
              Ok(None) => ()
              Err(failure) => return throw_error(failure)
            }
          }
          missing
        }),
      )
      |> ignore
      match
        attempt(() => {
          invoke(mount, [value("command-fixture")]) |> ignore
          call(global("globalThis"), "__commandFixtureFlush", []) |> ignore
          return Some(close.val)
        }) {
        Ok(Some(result)) => return result
        Ok(None) => ()
        Err(failure) => {
          let e : V = failure
          invoke(close.val, []) |> ignore
          return throw_error(e)
        }
      }
      missing
    }
    perform()
  }).cast()
}

///|
pub fn fixture_command_flush() -> Unit {
  call(global("globalThis"), "__commandFixtureFlush", []) |> ignore
}
