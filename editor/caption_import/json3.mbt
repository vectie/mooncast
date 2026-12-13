///|
fn fields(value : Json, allowed : Array[String]) -> Map[String, Json] raise {
  guard value is Object(obj) else { fail("Expected JSON3 object") }
  for key, _ in obj {
    if !allowed.contains(key) {
      fail("Unsupported field " + key)
    }
  }
  obj
}

///|
/// Test the source token as well as its decoded value. Floating-point
/// conversion alone can silently round fractional source times to integers.
fn timing(
  obj : Map[String, Json],
  key : String,
  min : Int32,
  max : Int32,
) -> Int32 raise {
  guard obj.get(key) is Some(Number(value, repr~)) &&
    repr is Some(token) &&
    digits(token) &&
    value >= min.to_double() &&
    value <= max.to_double() else {
    fail(key + " requires a nonnegative integer token in range")
  }
  value.to_int()
}

///|
fn count_table(obj : Map[String, Json], key : String) -> Int32 raise {
  match obj.get(key) {
    None => 0
    Some(Array(table)) => table.length()
    _ => fail(key + " must be an array")
  }
}

///|
fn json3(source : String) -> Projection raise {
  let text = source.strip_prefix("\u{feff}").unwrap_or(source[:])
  let json = @json.parse(
    text,
    reject_duplicate_keys=true,
    preserve_number_repr=true,
  )
  let obj = fields(json, [
    "wireMagic", "events", "pens", "wsWinStyles", "wpWinPositions",
  ])
  guard obj.get("wireMagic") == Some("pb3") else {
    fail("Expected JSON3 wireMagic pb3")
  }
  guard obj.get("events") is Some(Array(events)) &&
    !events.is_empty() &&
    events.length() <= 5000 else {
    fail("JSON3 needs 1–5000 independent caption events")
  }
  let cues = []
  let mappings : Array[Json] = []
  let mut timed = 0
  let mut confidence = 0
  let mut styled = 0
  for index, event in events {
    if event is Object(object) &&
      ["aAppend", "wWinId", "id", "wpWinPosId", "wsWinStyleId"].any(key => {
        object.contains(key)
      }) {
      fail(
        "Rolling/append/window-control events require complete independent captions",
      )
    }
    let attrs = fields(event, ["tStartMs", "dDurationMs", "segs"])
    let start_ms = timing(attrs, "tStartMs", 0, 7200000)
    let duration = timing(attrs, "dDurationMs", 1, 7200000)
    let end_ms = start_ms + duration
    guard attrs.get("segs") is Some(Array(segments)) &&
      !segments.is_empty() &&
      segments.length() <= 2000 else {
      fail("Expected 1–2000 text segments")
    }
    let mut previous = -1
    let buffer = StringBuilder()
    for segment in segments {
      let item = fields(segment, ["utf8", "tOffsetMs", "acAsrConf", "pPenId"])
      guard item.get("utf8") is Some(String(text)) else {
        fail("Segment needs utf8 text")
      }
      if item.contains("tOffsetMs") {
        let offset = timing(item, "tOffsetMs", 0, duration)
        guard offset >= previous else { fail("Decreasing segment offsets") }
        previous = offset
        timed += 1
      }
      if item.get("acAsrConf") is Some(number) {
        guard number is Number(value, ..) && value.is_finite() else {
          fail("acAsrConf must be finite")
        }
        confidence += 1
      }
      if item.get("pPenId") is Some(number) {
        guard number is Number(id, ..) &&
          id >= 0.0 &&
          id <= 9007199254740991.0 &&
          id.floor() == id else {
          fail("Invalid pPenId")
        }
        styled += 1
      }
      buffer.write_string(text)
    }
    let text = buffer.to_string()
    plain(text)
    cues.push(@captions.Caption::{ start_ms, end_ms, text, })
    mappings.push({
      "cue": cues.length(),
      "event": index + 1,
      "segment_count": segments.length(),
      "start_ms": start_ms,
      "end_ms": end_ms,
    })
  }
  let flattened : Json = {
    "timed_segments": timed,
    "confidence_segments": confidence,
    "styled_segments": styled,
    "pens": count_table(obj, "pens"),
    "window_styles": count_table(obj, "wsWinStyles"),
    "window_positions": count_table(obj, "wpWinPositions"),
  }
  { cues, mappings, flattened, }
}
