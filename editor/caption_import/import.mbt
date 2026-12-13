///|
/// Independent, bounded plain caption profiles.
pub(all) enum Profile {
  Sbv
  Json3
  Ttml
}

///|
priv struct Projection {
  cues : Array[@captions.Caption]
  mappings : Array[Json]
  flattened : Json
}

///|
fn Profile::extension(profile : Profile) -> String {
  match profile {
    Sbv => "sbv"
    Json3 => "json3"
    Ttml => "ttml"
  }
}

///|
fn hash(bytes : Bytes) -> String {
  @crypto.bytes_to_hex_string(@crypto.sha256(bytes))
}

///|
fn digits(value : StringView) -> Bool {
  !value.is_empty() && value.iter().all(c => c.is_ascii_digit())
}

///|
fn decimal(value : StringView) -> Int32 raise {
  guard digits(value) else { fail("Expected decimal digits") }
  @string.parse_int(value, radix=10)
}

///|
fn clock(value : StringView, strict_hours~ : Bool) -> Int32 raise {
  guard value.split(":").to_array() is [hours, minutes, tail] &&
    hours.length() >= (if strict_hours { 2 } else { 1 }) &&
    hours.length() <= 2 &&
    minutes.length() == 2 else {
    fail("Expected H:MM:SS.mmm")
  }
  let (seconds, part) = seconds_fraction(tail, require_three=!strict_hours)
  guard tail.split(".").to_array()[0].length() == 2 &&
    decimal(minutes) < 60 &&
    seconds < 60 else {
    fail("Invalid media clock")
  }
  decimal(hours) * 3600000 + decimal(minutes) * 60000 + seconds * 1000 + part
}

///|
fn seconds_fraction(
  value : StringView,
  require_three~ : Bool,
) -> (Int32, Int32) raise {
  match value.split_once(".") {
    Some((sec, fraction)) => {
      guard fraction.length() >= 1 &&
        fraction.length() <= 3 &&
        (!require_three || fraction.length() == 3) else {
        fail("Timing needs exact milliseconds")
      }
      let scale = match fraction.length() {
        1 => 100
        2 => 10
        _ => 1
      }
      (decimal(sec), decimal(fraction) * scale)
    }
    None if !require_three => (decimal(value), 0)
    _ => fail("Missing millisecond fraction")
  }
}

///|
fn plain(content : String) -> Unit raise {
  guard content.length() <= 2000 &&
    !content.is_blank() &&
    content.split("\n").all(line => !line.is_blank()) &&
    content.iter().all(c => c == '\n' || (c >= ' ' && c != '<' && c != '>')) else {
    fail(
      "Use 1–2000 UTF-16 units of plain text without blank lines or markup",
    )
  }
}

///|
fn convert(
  profile : Profile,
  bytes : Bytes,
  name : String,
  duration : Int32,
  language : String,
) -> (Json, String, Array[@captions.Caption]) raise {
  guard bytes.length() >= 1 && bytes.length() <= 2097152 else {
    fail("Input must contain 1–2097152 bytes")
  }
  guard duration > 0 && duration <= 7200000 else {
    fail("Media duration must be 1–7200000 ms")
  }
  guard !name.is_blank() else { fail("A source filename is required") }
  let text = @utf8.decode(bytes) catch {
    _ => fail("Caption source must be valid UTF-8")
  }
  let parsed = match profile {
    Sbv => sbv(text)
    Json3 => json3(text)
    Ttml => ttml(text, language, duration)
  }
  let draft : @captions.CaptionDraft = {
    contract: "mooncast.caption-draft.v1",
    source_file: name,
    duration_ms: duration,
    cues: parsed.cues,
  }
  draft.validate()
  let draft_text = @json.to_json(draft).stringify(indent=2, escape_slash=false) +
    "\n"
  let draft_bytes = @utf8.encode(draft_text)
  let mut export_size = 7
  for i, cue in parsed.cues {
    export_size += (i + 1).to_string().length() +
      33 +
      @utf8.encode(cue.text.replace_all(old="&", new="&amp;")).length()
  }
  guard draft_bytes.length() <= 16777216 && export_size <= 2097152 else {
    fail(
      "Derived draft/export exceeds native byte bounds. Split the source explicitly.",
    )
  }
  let report : Map[String, Json] = {
    "contract": Json::string(
      "mooncast." + profile.extension() + "-caption-import.v1",
    ),
    "source_file": Json::string(name),
    "source_sha256": Json::string(hash(bytes)),
    "source_bytes": @json.to_json(bytes.length()),
    "draft_sha256": Json::string(hash(draft_bytes)),
    "duration_ms": @json.to_json(duration),
  }
  if profile is Ttml {
    report["selected_language"] = Json::string(language)
  }
  report["cue_count"] = @json.to_json(parsed.cues.length())
  if profile is Ttml {
    report["paragraph_count"] = @json.to_json(parsed.mappings.length())
    report["unselected_paragraph_count"] = @json.to_json(
      parsed.mappings.length() - parsed.cues.length(),
    )
  }
  report["mappings"] = Json::array(parsed.mappings)
  match profile {
    Sbv => {
      report["timing"] = "Explicit media-relative integer milliseconds. Source order, equal starts and overlaps preserved; no clipping or rounding."
      report["losses"] = [
        "Optional initial UTF-8 BOM and empty separator lines are omitted from the draft. CRLF/CR become LF inside captions; all other caption text is preserved literally, including ampersands and entity-looking strings.",
        "The inherited native SRT reimport trims leading/trailing whitespace from each caption line. The SBV draft and native SRT/WebVTT exports preserve those spaces, but an SRT-reimported draft may not. Keep and reopen the JSON draft when exact text preservation matters.",
        "No language, speaker, style, translation or alignment inference. Original bytes remain in source.sbv.",
        "Duration is operator supplied. Playback, rights, accessibility and client delivery acceptance require separate review.",
      ]
      report["qualification"] = "Offline bounded plain-text SBV subset; not general caption interchange or production approval."
    }
    Json3 => {
      report["flattened"] = parsed.flattened
      report["losses"] = [
        "Segment text is concatenated exactly, without inserted spaces or HTML-entity decoding. Each entire caption uses its explicit event interval.",
        "Word offsets, confidence, pens, window styling and positioning remain in source.json3; they are not editable styling or word timing in the plain caption draft.",
        "Known media duration is operator supplied, not probed. Timing alignment, transcription quality, rights and delivery require separate review.",
      ]
      report["qualification"] = "Offline JSON3 subset intake to an ordinary editable caption draft; no download, provider request, live Studio mutation or production approval."
    }
    Ttml => {
      report["timing"] = "Media-relative explicit paragraph begin plus exactly one end/dur; exact integer milliseconds, no inherited timing. Overlaps retained."
      report["whitespace"] = "XML CRLF/CR normalization, predefined/numeric entity decoding, default XML whitespace collapsed across untimed spans; br becomes newline; trim each resulting line."
      report["losses"] = [
        "Selected language paragraphs only; every other paragraph is explicitly mapped as unselected. No translation or language inference.",
        "Allowed inline visual styling is recorded but not rendered: color, backgroundColor, fontFamily, fontSize, fontStyle, fontWeight, textAlign, textDecoration. Regions, position, style references and other semantics reject.",
        "Untimed span boundaries and XML whitespace layout are flattened to plain text. Original bytes remain in source.ttml.",
        "Duration is operator supplied. Timing alignment, playback, rights, accessibility and delivery acceptance require separate review.",
      ]
      report["qualification"] = "Offline bounded TTML plain-caption subset, not general TTML/IMSC compatibility, rendering or production approval."
    }
  }
  (Json::object(report), draft_text, parsed.cues)
}

///|
/// Preview never creates files. Validate every byte and derived bound before
/// creating an exclusive destination. Retain partial output on write failure.
pub async fn run(profile : Profile) -> Unit {
  let args = @env.args()
  let extra = if profile is Ttml { 1 } else { 0 }
  let usage = "Usage: " +
    profile.extension() +
    "_captions preview|import INPUT DURATION_MS" +
    (if profile is Ttml { " LANGUAGE" } else { "" }) +
    " [NEW_DIRECTORY for import]"
  guard (args.length() == 4 + extra && args[1] == "preview") ||
    (args.length() == 5 + extra && args[1] == "import") else {
    fail(usage)
  }
  let input = args[2]
  guard !input.contains("://") && !args[args.length() - 1].contains("://") else {
    fail("Use explicit local paths")
  }
  guard digits(args[3]) && !args[3].has_prefix("0") else {
    fail("Known duration must be an integer in milliseconds")
  }
  let duration = decimal(args[3])
  let language = if profile is Ttml { args[4] } else { "" }
  guard @fs.kind(input) is Regular else { fail("Expected a regular file") }
  let file = @fs.open(input, mode=ReadOnly)
  defer file.close()
  let size = file.size()
  guard file.kind() is Regular && size > 0L && size <= 2097152L else {
    fail("Input must be a regular file of 1–2097152 bytes")
  }
  let bytes = file.read_exactly_at(size.to_int(), position=0)
  guard file.size() == size else { fail("Source changed during import") }
  let name = input.split("/").to_array().last().unwrap().to_owned()
  let (report, draft, cues) = convert(profile, bytes, name, duration, language)
  guard report is Object(fields) else { fail("Invalid import report") }
  if args[1] == "preview" {
    fields["cues"] = @json.to_json(cues)
    println(report.stringify(indent=2, escape_slash=false))
    return
  }
  let dest = args[4 + extra]
  let original = "source." + profile.extension()
  fields["files"] = {
    "original": original,
    "draft": "captions.json",
    "report": "import.json",
  }
  let receipt = report.stringify(indent=2, escape_slash=false) + "\n"
  @fs.mkdir(dest, recursive=false, allow_exist=false)
  try {
    @fs.write_file(dest + "/" + original, bytes, create_mode=CreateNew)
    @fs.write_file(dest + "/captions.json", draft, create_mode=CreateNew)
    @fs.write_file(dest + "/import.json", receipt, create_mode=CreateNew)
  } catch {
    reason =>
      fail(
        "New bundle may be partial. Retain it and retry at a fresh path after resolving " +
        reason.to_string(),
      )
  }
  let result : Json = {
    "directory": dest,
    "cue_count": cues.length(),
    "source_sha256": hash(bytes),
  }
  println(result.stringify(indent=2, escape_slash=false))
}
