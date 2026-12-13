///|
fn route(pathname : String) -> String {
  let path = if pathname.has_prefix("/apps/mooncast/") {
    pathname[14:].to_owned()
  } else {
    pathname
  }
  for name in ["editor", "client"] {
    if path == "/" + name || path.has_prefix("/" + name + "/") {
      return name
    }
  }
  "studio"
}

///|
fn asset(name : String, development : String) -> String {
  let selector = "meta[name=\"mooncast-" + name + "\"]"
  let meta = @bridge.call(@bridge.global("document"), "querySelector", [
    @bridge.value(selector),
  ])
  if @bridge.present(meta) {
    meta.get_with_string("content")
  } else {
    development
  }
}

///|
fn main {
  let doc = @bridge.global("document")
  let name = route(@bridge.global("location").get_with_string("pathname"))
  if name != "client" {
    let style = @bridge.call(doc, "createElement", [@bridge.value("link")])
    style.set_with_string("rel", "stylesheet")
    style.set_with_string(
      "href",
      asset(
        name + "-css",
        if name == "editor" {
          "/styles/editor.css"
        } else {
          "/studio/studio.css"
        },
      ),
    )
    @bridge.call(@bridge.get(doc, "head"), "appendChild", [style]) |> ignore
  }
  let script = @bridge.call(doc, "createElement", [@bridge.value("script")])
  script.set_with_string("type", "module")
  script.set_with_string(
    "src",
    asset(name, "/_build/js/release/build/" + name + "/" + name + ".js"),
  )
  @bridge.call(@bridge.get(doc, "body"), "appendChild", [script]) |> ignore
}
