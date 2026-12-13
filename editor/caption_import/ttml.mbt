///|
/// A bounded XML reader for the declared TTML subset. No resolver,
/// entity declarations, external resources, DTD or processing instructions.
priv struct Reader {
  text : String
  mut pos : Int32
  ids : Map[String, Bool]
  mut elements : Int32
  mut styling : Bool
}

///|
priv struct Element {
  tag : String
  attrs : Map[String, String]
  lang : String
  start : Int32
  mut end : Int32
  children : Array[Element]
  content : Array[String]
}

///|
fn xml_char(code : Int32) -> Bool {
  code == 9 ||
  code == 10 ||
  code == 13 ||
  (code >= 32 && code <= 0xd7ff) ||
  (code >= 0xe000 && code <= 0xfffd) ||
  (code >= 0x10000 && code <= 0x10ffff)
}

///|
fn decode_xml(text : StringView) -> String raise {
  let result = StringBuilder()
  let mut rest = text
  while rest.split_once("&") is Some((prefix, suffix)) {
    result.write_string(prefix.to_owned())
    guard suffix.split_once(";") is Some((entity, after)) else {
      fail("Unclosed entity")
    }
    let ch = match entity {
      "amp" => '&'
      "lt" => '<'
      "gt" => '>'
      "apos" => '\''
      "quot" => '"'
      _ => {
        let n = if entity.strip_prefix("#x") is Some(raw) &&
          !raw.is_empty() &&
          raw.iter().all(c => c.is_ascii_hexdigit()) {
          @string.parse_int(raw, radix=16)
        } else if entity.strip_prefix("#") is Some(raw) {
          decimal(raw)
        } else {
          fail("Only predefined and numeric XML entities are supported")
        }
        guard xml_char(n) else { fail("Invalid XML character reference") }
        n.to_char().unwrap()
      }
    }
    result.write_char(ch)
    rest = after
  }
  result.write_string(rest.to_owned())
  result.to_string()
}

///|
fn language(value : String) -> Bool {
  let parts = value.split("-").to_array()
  if parts.is_empty() || parts[0].length() < 2 {
    return false
  }
  for i, part in parts {
    if part.is_empty() ||
      part.length() > 8 ||
      !part
      .iter()
      .all(c => c.is_ascii_alphabetic() || (i > 0 && c.is_ascii_digit())) {
      return false
    }
  }
  true
}

///|
fn xml_name(value : StringView) -> Bool {
  value.get_char(0) is Some(first) &&
  (first == '_' || first.is_ascii_alphabetic()) &&
  value
  .iter()
  .all(c => {
    c.is_ascii_alphabetic() ||
    c.is_ascii_digit() ||
    c == '_' ||
    c == '-' ||
    c == '.' ||
    c == ':'
  })
}

///|
fn Reader::tail(self : Reader) -> StringView {
  self.text[self.pos:]
}

///|
fn Reader::consume(self : Reader, token : String) -> Bool {
  if !self.tail().has_prefix(token) {
    return false
  }
  self.pos += token.length()
  true
}

///|
fn Reader::spacing(self : Reader) -> Bool {
  let mut found = false
  while self.tail().get_char(0) is Some(ch) &&
        (ch == ' ' || ch == '\n' || ch == '\r' || ch == '\t') {
    found = true
    self.pos += 1
  }
  found
}

///|
fn Reader::name(self : Reader) -> String raise {
  let rest = self.tail()
  let length = rest
    .find_by(c => c <= ' ' || c == '=' || c == '/' || c == '>' || c == '?')
    .unwrap_or(rest.length())
  let raw = rest[:length]
  guard xml_name(raw) else { fail("Malformed or unsupported XML name") }
  self.pos += length
  raw.to_owned()
}

///|
fn Reader::attributes(self : Reader) -> Map[String, String] raise {
  let result = Map([])
  while self.spacing() {
    if self.tail().has_prefix(">") ||
      self.tail().has_prefix("/>") ||
      self.tail().has_prefix("?>") {
      break
    }
    let key = self.name()
    guard !result.contains(key) else { fail("Duplicate attribute " + key) }
    ignore(self.spacing())
    guard self.consume("=") else { fail("Expected XML attribute value") }
    ignore(self.spacing())
    let quote = if self.consume("'") {
      "'"
    } else if self.consume("\"") {
      "\""
    } else {
      fail("Expected quoted XML attribute")
    }
    guard self.tail().split_once(quote) is Some((body, _)) &&
      !body.contains("<") else {
      fail("Invalid XML attribute")
    }
    self.pos += body.length() + 1
    let normalized = body
      .to_owned()
      .replace_all(old="\r\n", new=" ")
      .replace_all(old="\n", new=" ")
      .replace_all(old="\r", new=" ")
      .replace_all(old="\t", new=" ")
    result[key] = decode_xml(normalized)
  }
  result
}

///|
fn Reader::misc(self : Reader) -> Unit raise {
  while true {
    ignore(self.spacing())
    if !self.consume("<!--") {
      break
    }
    guard self.tail().split_once("-->") is Some((comment, _)) &&
      !comment.contains("--") else {
      fail("Malformed XML comment")
    }
    self.pos += comment.length() + 3
  }
}

///|
let style_fields : ReadOnlyArray[String] = [
  "tts:color", "tts:backgroundColor", "tts:fontFamily", "tts:fontSize", "tts:fontStyle",
  "tts:fontWeight", "tts:textAlign", "tts:textDecoration",
]

///|
fn Reader::element(
  self : Reader,
  parent : String,
  inherited : String,
  depth : Int32,
) -> Element raise {
  let start = self.pos
  guard self.consume("<") else { fail("Expected TTML element") }
  let tag = self.name()
  self.elements += 1
  guard depth <= 16 && self.elements <= 20000 else {
    fail("TTML exceeds 20000 elements or 16 nesting levels")
  }
  let allowed = match parent {
    "" => tag == "tt"
    "tt" => tag == "body"
    "body" => tag == "div"
    "div" => tag == "p"
    "p" | "span" => tag == "span" || tag == "br"
    _ => false
  }
  guard allowed else { fail("Unsupported TTML structure at " + tag) }
  let attrs = self.attributes()
  if tag == "tt" {
    let ns = "http://www.w3.org/ns/ttml"
    guard attrs.get("xmlns") == Some(ns) &&
      attrs.get("xmlns:tts").unwrap_or(ns + "#styling") == ns + "#styling" &&
      attrs.get("xmlns:ttp").unwrap_or(ns + "#parameter") == ns + "#parameter" else {
      fail("Use canonical TTML and declared tts/ttp namespaces")
    }
    self.styling = attrs.contains("xmlns:tts")
    if attrs.get("ttp:timeBase") is Some(base) {
      guard base == "media" && attrs.contains("xmlns:ttp") else {
        fail("Only declared media timeBase is supported")
      }
    }
    guard attrs.get("xml:space").unwrap_or("default") == "default" else {
      fail("Only default XML whitespace is supported")
    }
  }
  for key, _ in attrs {
    if key == "xml:lang" || key == "xml:id" {
      continue
    }
    if tag == "tt" &&
      ["xmlns", "xmlns:tts", "xmlns:ttp", "ttp:timeBase", "xml:space"].contains(
        key,
      ) {
      continue
    }
    if tag == "p" && ["begin", "end", "dur"].contains(key) {
      continue
    }
    if (tag == "p" || tag == "span") &&
      self.styling &&
      style_fields.contains(key) {
      continue
    }
    fail("Unsupported " + key + " on " + tag)
  }
  let lang = attrs.get("xml:lang").unwrap_or(inherited)
  if attrs.contains("xml:lang") && !language(lang) {
    fail("Invalid language tag")
  }
  if (tag == "span" || tag == "br") && lang != inherited {
    fail("Mixed-language spans are unsupported")
  }
  if attrs.get("xml:id") is Some(id) {
    guard xml_name(id) && !id.contains(":") && !self.ids.contains(id) else {
      fail("Invalid or duplicate xml:id")
    }
    self.ids[id] = true
  }
  let node : Element = {
    tag,
    attrs,
    lang,
    start,
    end: 0,
    children: [],
    content: [],
  }
  if !self.consume("/>") {
    guard self.consume(">") else { fail("Expected TTML opening tag") }
    while !self.consume("</") {
      if self.tail().has_prefix("<!--") {
        self.pos += 4
        guard self.tail().split_once("-->") is Some((comment, _)) &&
          !comment.contains("--") else {
          fail("Malformed XML comment")
        }
        self.pos += comment.length() + 3
      } else if self.tail().has_prefix("<") {
        let child = self.element(tag, lang, depth + 1)
        node.children.push(child)
        if child.tag == "br" {
          node.content.push("\n")
        }
        if child.tag == "span" {
          node.content.push(child.content.join(""))
        }
      } else {
        guard self.tail().split_once("<") is Some((part, _)) &&
          !part.contains("]]>") else {
          fail("Unclosed element or invalid character data")
        }
        self.pos += part.length()
        if tag == "p" || tag == "span" {
          let text = decode_xml(part)
            .replace_all(old="\n", new=" ")
            .replace_all(old="\t", new=" ")
            .replace_all(old="\r", new=" ")
          node.content.push(text)
        } else if !part.trim().is_empty() {
          fail("Text outside p/span")
        }
      }
    }
    guard self.name() == tag else { fail("XML elements must close in order") }
    ignore(self.spacing())
    guard self.consume(">") else { fail("Invalid closing tag") }
  }
  node.end = self.pos
  node
}

///|
fn nullable_text(value : String?) -> Json {
  match value {
    Some(text) => Json::string(text)
    None => Json::null()
  }
}

///|
fn Element::omissions(self : Element, records : Array[Json]) -> Unit {
  let attrs = Map([])
  for k, v in self.attrs {
    if style_fields.contains(k) {
      attrs[k] = v
    }
  }
  if !attrs.is_empty() {
    records.push({
      "tag": self.tag,
      "xml_id": nullable_text(self.attrs.get("xml:id")),
      "attributes": attrs,
    })
  }
  for child in self.children {
    child.omissions(records)
  }
}

///|
fn ttml_time(value : String) -> Int32 raise {
  let ms = if value.strip_suffix("ms") is Some(raw) {
    guard raw == "0" || !raw.has_prefix("0") else {
      fail("Noncanonical millisecond time")
    }
    decimal(raw)
  } else if value.strip_suffix("s") is Some(raw) {
    guard raw == "0" || !raw.has_prefix("0") || raw.has_prefix("0.") else {
      fail("Noncanonical second time")
    }
    let (sec, part) = seconds_fraction(raw, require_three=false)
    guard sec <= 7200 else { fail("Time exceeds two hours") }
    sec * 1000 + part
  } else {
    clock(value, strict_hours=true)
  }
  guard ms <= 7200000 else { fail("Time exceeds two hours") }
  ms
}

///|
fn ttml(
  text : String,
  selected_language : String,
  duration : Int32,
) -> Projection raise {
  guard language(selected_language) else {
    fail("Select an explicit language tag")
  }
  guard text.iter().all(c => xml_char(c.to_int())) else {
    fail("Invalid XML character")
  }
  let reader : Reader = {
    text,
    pos: 0,
    ids: Map([]),
    elements: 0,
    styling: false,
  }
  ignore(reader.consume("\u{feff}"))
  if reader.consume("<?xml") {
    let attrs = reader.attributes()
    let keys = attrs.keys().to_array()
    guard reader.consume("?>") &&
      attrs.get("version") == Some("1.0") &&
      attrs.get("encoding").unwrap_or("UTF-8").to_upper() == "UTF-8" &&
      ["yes", "no"].contains(attrs.get("standalone").unwrap_or("yes")) &&
      (
        keys == ["version"] ||
        keys == ["version", "encoding"] ||
        keys == ["version", "standalone"] ||
        keys == ["version", "encoding", "standalone"]
      ) else {
      fail("Invalid XML declaration")
    }
  }
  reader.misc()
  let root = reader.element("", "", 1)
  reader.misc()
  guard reader.tail().is_empty() &&
    root.children.length() == 1 &&
    !root.children[0].children.is_empty() else {
    fail("A complete tt/body/div document is required")
  }
  let cues = []
  let mappings : Array[Json] = []
  let mut cursor = 0
  let mut offset = 0
  for div in root.children[0].children {
    for para in div.children {
      guard language(para.lang) else {
        fail("Each paragraph needs an explicit or inherited language")
      }
      let attrs = para.attrs
      guard attrs.get("begin") is Some(begin) &&
        attrs.contains("end") != attrs.contains("dur") else {
        fail("Expected paragraph begin and exactly one end or dur")
      }
      let start_ms = ttml_time(begin)
      let end_ms = if attrs.get("end") is Some(end) {
        ttml_time(end)
      } else {
        start_ms + ttml_time(attrs["dur"])
      }
      guard end_ms > start_ms && end_ms <= duration else {
        fail("Paragraph interval must be positive and inside media duration")
      }
      let content = para.content
        .join("")
        .split("\n")
        .map(line => {
          line
          .trim()
          .split(" ")
          .filter(s => !s.is_empty())
          .map(s => s.to_owned())
          .to_array()
          .join(" ")
        })
        .to_array()
        .join("\n")
      plain(content)
      let selected = para.lang.to_lower() == selected_language.to_lower()
      if selected {
        cues.push(@captions.Caption::{ start_ms, end_ms, text: content, })
      }
      offset += @utf8.encode(text[cursor:para.start]).length()
      let byte_start = offset
      offset += @utf8.encode(text[para.start:para.end]).length()
      cursor = para.end
      let omissions = []
      para.omissions(omissions)
      mappings.push({
        "paragraph": mappings.length() + 1,
        "xml_id": nullable_text(attrs.get("xml:id")),
        "language": para.lang,
        "selected": selected,
        "cue": if selected {
          @json.to_json(cues.length())
        } else {
          Json::null()
        },
        "source_byte_start": byte_start,
        "source_byte_end": offset,
        "begin": begin,
        "end": nullable_text(attrs.get("end")),
        "dur": nullable_text(attrs.get("dur")),
        "start_ms": start_ms,
        "end_ms": end_ms,
        "omitted_styling": omissions,
      })
      guard mappings.length() <= 5000 else {
        fail("TTML needs 1–5000 timed paragraphs")
      }
    }
  }
  guard !cues.is_empty() else {
    fail("No paragraphs match the selected language")
  }
  { cues, mappings, flattened: Json::null(), }
}
