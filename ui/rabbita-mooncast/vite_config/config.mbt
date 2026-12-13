///|
using @bridge {type V, value, object, get, text, present}

///|
/// Rollup owns asset hashes. Publish the paths of the independent entry
/// chunks as metadata, so the browser loads only the requested application.
fn attach_assets(html : String, context : V) -> String {
  let bundle = get(context, "bundle")
  if !present(bundle) {
    return html
  }
  let items = @bridge.entries(
    @bridge.call(@bridge.global("Object"), "values", [bundle]),
  )
  let tags = StringBuilder()
  let mut count = 0
  for item in items {
    let path = text(get(item, "fileName"))
    let name = text(get(item, "name"))
    let route = if path.has_suffix(".css") {
      if name == "editor.css" || path.has_prefix("assets/editor-style-") {
        "editor-css"
      } else if name == "studio.css" || path.has_prefix("assets/studio-style-") {
        "studio-css"
      } else {
        continue
      }
    } else if ["editor", "studio", "client"].contains(name) &&
      @bridge.truth(get(item, "isEntry")) {
      name
    } else {
      continue
    }
    count += 1
    tags.write_string(
      "<meta name=\"mooncast-" + route + "\" content=\"/" + path + "\">\n",
    )
  }
  guard count == 5 else { abort("Incomplete MoonCast entry manifest") }
  html.replace_all(old="</head>", new=tags.to_string() + "</head>")
}

///|
#export_name("default")
pub fn config() -> V {
  let inputs = [
    ("index", value("index.html")),
    ("studio-style", value("studio/studio.css")),
    ("editor-style", value("styles/editor.css")),
  ]
  for entry in ["editor", "studio", "client"] {
    inputs.push(
      (entry, value("_build/js/release/build/" + entry + "/" + entry + ".js")),
    )
  }
  let plugin = object([
    ("name", value("mooncast-route-assets")),
    ("transformIndexHtml", value(attach_assets)),
  ])
  object([
    ("appType", value("spa")),
    ("plugins", @bridge.list([plugin])),
    (
      "server",
      object([
        ("port", value(4184)),
        ("proxy", object([("/api", value("http://127.0.0.1:8000"))])),
      ]),
    ),
    (
      "build",
      object([
        ("outDir", value("dist")),
        ("emptyOutDir", value(true)),
        ("rollupOptions", object([("input", object(inputs))])),
      ]),
    ),
  ])
}
