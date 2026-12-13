///|
/// Keep original UTF-8 byte offsets independently of CR, LF and CRLF.
priv struct SbvLine {
  text : String
  num : Int32
  start : Int32
  end : Int32
}

///|
fn sbv_interval(value : String) -> (Int32, Int32) raise {
  guard value.split_once(",") is Some((left, right)) else {
    fail("Invalid timing")
  }
  (clock(left, strict_hours=false), clock(right, strict_hours=false))
}

///|
fn sbv(source : String) -> Projection raise {
  let cues = []
  let mappings : Array[Json] = []
  let mut pos = 0
  let mut row = 0
  let mut byte_offset = 0
  if source.has_prefix("\u{feff}") {
    pos = 1
    byte_offset = 3
  }
  fn next_line() -> SbvLine? {
    if pos >= source.length() {
      return None
    }
    row += 1
    let tail = source[pos:]
    let count = tail
      .find_by(c => c == '\n' || c == '\r')
      .unwrap_or(tail.length())
    let text = tail[:count].to_owned()
    let ending = tail[count:]
    let skip = if ending.has_prefix("\r\n") {
      2
    } else if ending.is_empty() {
      0
    } else {
      1
    }
    let start = byte_offset
    let end = start + @utf8.encode(text).length()
    pos += count + skip
    byte_offset = end + skip
    Some({ text, num: row, start, end, })
  }
  while next_line() is Some(header) {
    if header.text == "" {
      continue
    }
    let (start_ms, end_ms) = sbv_interval(header.text) catch {
      _ =>
        fail(
          "Line " +
          header.num.to_string() +
          ": expected H:MM:SS.mmm,H:MM:SS.mmm",
        )
    }
    let content = []
    let mut last = header
    while next_line() is Some(line) {
      if line.text == "" {
        break
      }
      if (Some(sbv_interval(line.text)) catch { _ => None }) is Some(_) {
        fail("Missing blank separator before timing line")
      }
      if line.text
        .iter()
        .any(c => (c >= '\u{7f}' && c <= '\u{9f}') || c == '\u{feff}') {
        fail("Controls and embedded BOM are unsupported")
      }
      content.push(line.text)
      last = line
    }
    let text = content.join("\n")
    plain(text)
    cues.push(@captions.Caption::{ start_ms, end_ms, text, })
    guard cues.length() <= 5000 else { fail("SBV supports 1–5000 cues") }
    mappings.push({
      "block": cues.length(),
      "cue": cues.length(),
      "first_line": header.num,
      "last_line": last.num,
      "source_byte_start": header.start,
      "source_byte_end": last.end,
      "timing": header.text,
      "start_ms": start_ms,
      "end_ms": end_ms,
    })
  }
  { cues, mappings, flattened: Json::null(), }
}
