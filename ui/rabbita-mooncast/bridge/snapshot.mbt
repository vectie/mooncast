///|
/// Serialize actual mounted DOM nodes. Reflect live input state before
/// serializing, and omit only the framework's own boundary comments.
fn escape_html(text : String) -> String {
  text
  .replace_all(old="&", new="&amp;")
  .replace_all(old="<", new="&lt;")
  .replace_all(old=">", new="&gt;")
}

///|
fn attribute(node : V, key : String) -> Bool {
  truth(call(node, "hasAttribute", [value(key)]))
}

///|
fn serialize(node : V, markers : V) -> String {
  if truth(call(markers, "has", [node])) {
    return ""
  }
  let kind : Int32 = node.get_with_string("nodeType")
  if kind == 3 {
    let parent = get(node, "parentElement")
    let data = text(get(node, "data"))
    if text(get(parent, "namespaceURI")) == "http://www.w3.org/1999/xhtml" &&
      ["script", "style"].contains(text(get(parent, "localName"))) {
      return data
    }
    return escape_html(data)
  }
  if kind == 8 {
    return "<!--" + text(get(node, "data")) + "-->"
  }
  if kind != 1 {
    return entries(get(node, "childNodes"))
      .map(child => serialize(child, markers))
      .join("")
  }
  let name = text(get(node, "localName"))
  let ns = text(get(node, "namespaceURI"))
  let boolean_attrs = [
    "open", "checked", "disabled", "selected", "required", "multiple", "autofocus",
    "readonly", "hidden", "controls", "loop", "muted", "autoplay", "async", "defer",
    "novalidate", "formnovalidate", "reversed", "ismap", "nomodule", "allowfullscreen",
    "playsinline",
  ]
  let void_elements = [
    "area", "base", "br", "col", "embed", "hr", "img", "input", "link", "meta", "param",
    "source", "track", "wbr",
  ]
  let mut result = "<" + name
  if ns == "http://www.w3.org/2000/svg" &&
    name == "svg" &&
    !attribute(node, "xmlns") {
    result += " xmlns=\"" + ns + "\""
  }
  let attrs = entries(get(node, "attributes"))
  let mut has_value = false
  let mut reflected = false
  for attr in attrs {
    let key = text(get(attr, "name"))
    let mut content = text(get(attr, "value"))
    if name == "input" && key == "value" {
      content = text(get(node, "value"))
      has_value = true
    }
    if (name == "input" && key == "checked") ||
      (name == "option" && key == "selected") {
      reflected = true
      if !truth(get(node, key)) {
        continue
      }
      content = ""
    }
    result += " " + key
    if content != "" || !boolean_attrs.contains(key) {
      result += "=\"" + escape_attr(content) + "\""
    }
  }
  if name == "input" && !has_value && text(get(node, "value")) != "" {
    result += " value=\"" + escape_attr(text(get(node, "value"))) + "\""
  }
  if !reflected {
    if name == "input" && truth(get(node, "checked")) {
      result += " checked"
    }
    if name == "option" && truth(get(node, "selected")) {
      result += " selected"
    }
  }
  result += ">"
  if ns == "http://www.w3.org/1999/xhtml" && void_elements.contains(name) {
    return result
  }
  if name == "textarea" {
    result += escape_html(text(get(node, "value")))
  } else {
    let root = if name == "template" && present(get(node, "content")) {
      get(node, "content")
    } else {
      node
    }
    for child in entries(get(root, "childNodes")) {
      result += serialize(child, markers)
    }
  }
  result + "</" + name + ">"
}

///|
fn escape_attr(content : String) -> String {
  escape_html(content)
  .replace_all(old="\"", new="&quot;")
  .replace_all(old="'", new="&#39;")
}

///|
/// Mount with a private JSDOM window, preserving host descriptors and never
/// enabling resources or inline scripts. Capture the live nodes synchronously.
pub fn snapshot(load : V, mount : (String) -> Unit) -> String {
  let dom = construct(get(invoke(load, [value("jsdom")]), "JSDOM"), [
    value(
      "<!doctype html><html><body><div id=\"rabbita-test-root\"></div></body></html>",
    ),
    object([
      ("url", value("http://localhost.test/")),
      ("pretendToBeVisual", value(true)),
    ]),
  ])
  let win = get(dom, "window")
  let doc = get(win, "document")
  let root = call(doc, "getElementById", [value("rabbita-test-root")])
  let markers = construct(global("WeakSet"), [])
  let original = call(get(doc, "createComment"), "bind", [doc])
  doc.set_with_string("createComment", (content : String) => {
    let node = invoke(original, [value(content)])
    if content == "[" || content == "]" {
      call(markers, "add", [node]) |> ignore
    }
    node
  })
  win.set_with_string("queueMicrotask", () => ())
  let names = [
    "window", "document", "navigator", "location", "history", "Node", "Element",
    "HTMLElement", "SVGElement", "Event", "MouseEvent", "KeyboardEvent", "CustomEvent",
    "Text", "DocumentFragment", "MutationObserver", "requestAnimationFrame", "cancelAnimationFrame",
    "fetch",
  ]
  for item in entries(call(global("Object"), "getOwnPropertyNames", [win])) {
    let name = text(item)
    if (name.has_prefix("HTML") || name.has_prefix("SVG")) &&
      name.has_suffix("Element") &&
      !names.contains(name) {
      names.push(name)
    }
  }
  let saved = Map([])
  for name in names {
    saved[name] = call(global("Object"), "getOwnPropertyDescriptor", [
      @js.globalThis,
      value(name),
    ])
  }
  defer {
    call(win, "close", []) |> ignore
    for name, descriptor in saved {
      if present(descriptor) {
        call(global("Object"), "defineProperty", [
          @js.globalThis,
          value(name),
          descriptor,
        ])
        |> ignore
      } else {
        call(global("Reflect"), "deleteProperty", [@js.globalThis, value(name)])
        |> ignore
      }
    }
  }
  for name in names {
    let item = match name {
      "window" => win
      "fetch" =>
        value(() => {
          throw_error(
            construct(global("Error"), [
              value("DOM projection must not make network requests"),
            ]),
          )
        })
      "requestAnimationFrame" | "cancelAnimationFrame" =>
        call(get(win, name), "bind", [win])
      _ => get(win, name)
    }
    call(global("Object"), "defineProperty", [
      @js.globalThis,
      value(name),
      object([
        ("configurable", value(true)),
        ("writable", value(true)),
        ("value", item),
      ]),
    ])
    |> ignore
  }
  mount("rabbita-test-root")
  entries(get(root, "childNodes"))
  .map(child => serialize(child, markers))
  .join("")
}
