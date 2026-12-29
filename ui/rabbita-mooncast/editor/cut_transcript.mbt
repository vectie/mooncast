///|
#derive(ToJson, FromJson, Eq, Debug)
struct LineCue {
  id : Int32
  start : Int32
  end : Int32
  text : String
  translation : String
}

///|
fn cue_ms(clock : StringView) -> Int32 raise {
  let t = clock.trim().replace_all(old=",", new=".").split(":").to_array()
  guard t.length() == 2 || t.length() == 3 else {
    fail("Expected minutes and seconds.")
  }
  let h = if t.length() == 3 { @string.parse_int(t[0]) } else { 0 }
  let m = @string.parse_int(t[t.length() - 2])
  let s = @string.parse_double(t.last().unwrap())
  guard h >= 0 && h <= 24 && m >= 0 && m < 60 && s >= 0 && s < 60 else {
    fail("Invalid time.")
  }
  h * 3600000 + m * 60000 + (s * 1000 + 0.5).to_int()
}

///|
fn parse_lines(raw : String, duration : Int32) -> Array[LineCue] raise {
  let source = raw
    .replace_all(old="\r", new="")
    .trim(chars="\u{feff}\n ")
    .to_owned()
  let cues : Array[LineCue] = []
  fn add(start : Int32, end : Int32, text : String) -> Unit raise {
    guard start >= 0 &&
      end > start &&
      (duration <= 0 || end <= duration + 50) &&
      !text.is_blank() &&
      start >= cues.last().map(c => c.start).unwrap_or(0) else {
      fail(
        "Check cue order, duration and text at row " +
        (cues.length() + 1).to_string(),
      )
    }
    cues.push({
      id: cues.length() + 1,
      start,
      end,
      text: text.trim().to_owned(),
      translation: "",
    })
  }
  if source.has_prefix("{") {
    guard @json.parse(source) is { "segments": Array(rows), .. } else {
      fail("Missing segments.")
    }
    for row in rows {
      guard row
        is {
          "start": Number(s, ..),
          "end": Number(e, ..),
          "text": String(text),
          ..
        } else {
        fail("Invalid segment.")
      }
      add((s * 1000 + 0.5).to_int(), (e * 1000 + 0.5).to_int(), text)
    }
  } else if source.contains("-->") {
    for block in source.split("\n\n") {
      let rows = block.trim().split("\n").to_array()
      if block.is_blank() ||
        block.trim().has_prefix("WEBVTT") ||
        block.trim().has_prefix("NOTE ") {
        continue
      }
      let i = if rows[0].contains("-->") { 0 } else { 1 }
      guard rows.length() > i + 1 && rows[i].split("-->").to_array() is [a, b] else {
        fail("Invalid SRT or VTT cue.")
      }
      add(
        cue_ms(a),
        cue_ms(b.trim().split(" ").to_array()[0]),
        rows[i + 1:].iter().join("\n"),
      )
    }
  } else {
    let header = "start\tend\ttext"
    let factor = if source.has_prefix(header) { 1.0 } else { 1000.0 }
    for row in source.split("\n") {
      if row == header[:] {
        continue
      }
      guard row.split("\t").to_array() is [a, b, c] else {
        fail("Choose SRT, VTT, Whisper JSON/TSV or region labels.")
      }
      add(
        (@string.parse_double(a) * factor + 0.5).to_int(),
        (@string.parse_double(b) * factor + 0.5).to_int(),
        c.to_owned(),
      )
    }
  }
  guard !cues.is_empty() else { fail("No timed speech found.") }
  cues
}

///|
// Project intersections, not cue indexes: a source line can occur twice.
fn Assembly::conform(self : Assembly) -> Array[LineCue] {
  let output = []
  let mut position = 0
  for p in self.parts {
    for c in self.cues {
      if c.start >= p.end {
        break
      }
      if c.end <= p.start {
        continue
      }
      let specific = p.overrides.get(c.id.to_string())
      output.push(LineCue::{
        ..c,
        start: position + c.start.max(p.start) - p.start,
        end: position + c.end.min(p.end) - p.start,
        text: specific.unwrap_or(c.text),
        translation: if specific is Some(_) {
          ""
        } else {
          c.translation
        },
      })
    }
    position += p.end - p.start
  }
  output
}

///|
fn subtitles(cues : Array[LineCue], vtt : Bool) -> String {
  fn clock(t : Int32) {
    let stamp = film_time(t)
    if vtt {
      stamp
    } else {
      stamp.replace_all(old=".", new=",")
    }
  }
  let out = StringBuilder()
  if vtt {
    out.write_string("WEBVTT\n\n")
  }
  for i, c in cues {
    out.write_string(
      "\{i+1}\n\{clock(c.start)} --> \{clock(c.end)}\n\{c.text}\n",
    )
    if c.translation != "" {
      out.write_string(c.translation + "\n")
    }
    out.write_string("\n")
  }
  out.to_string()
}

///|
fn save_text(name : String, text : String) -> Unit {
let name = @bridge.value(name)
let text = @bridge.value(text)
({
let a : @bridge.V = @bridge.call(@bridge.global("document"),"createElement",[@bridge.value("a")])
@bridge.put(a,"download",name) |> ignore
@bridge.put(a,"href",@bridge.call(@bridge.global("URL"),"createObjectURL",[@bridge.construct(@bridge.global("Blob"),[@bridge.list([text]),@bridge.object([("type",@bridge.value("text/plain;charset=utf-8"))])])])) |> ignore
@bridge.call(a,"click",[]) |> ignore
@bridge.invoke(@bridge.global("setTimeout"),[@bridge.value(()=>{
@bridge.call(@bridge.global("URL"),"revokeObjectURL",[@bridge.get(a,"href")])
}),@bridge.value(2000)]) |> ignore
@bridge.missing

}) |> ignore
}

///|
fn show_track(raw : String, top : Bool) -> Unit {
let raw = @bridge.value(raw)
({fn perform() -> @bridge.V {
if @bridge.truth(@bridge.value(!@bridge.truth(@bridge.get(@bridge.global("globalThis"),"document")))) {
return @bridge.missing
}
@bridge.invoke(@bridge.global("requestAnimationFrame"),[@bridge.value(()=>{
let v : @bridge.V = @bridge.call(@bridge.global("document"),"getElementById",[@bridge.value("standalone-video")])
if @bridge.truth(@bridge.alternative(@bridge.value(!@bridge.truth(v)),()=>@bridge.value(!@bridge.truth(@bridge.get(@bridge.global("globalThis"),"VTTCue"))))) {
return @bridge.missing
}
let track : @bridge.V = @bridge.put(v,"_transcript",@bridge.or_else(@bridge.get(v,"_transcript"),()=>@bridge.call(v,"addTextTrack",[@bridge.value("subtitles"),@bridge.value("Transcript")])))
@bridge.put(track,"mode",@bridge.value("hidden")) |> ignore
for item_453 in @bridge.entries(@bridge.call(@bridge.global("Array"),"from",[@bridge.get(track,"cues")])) {
let old : @bridge.V = item_453
@bridge.call(track,"removeCue",[old]) |> ignore
}
@bridge.put(v,"_cueById",@bridge.construct(@bridge.global("Map"),[])) |> ignore
for item_539 in @bridge.entries(@bridge.call(@bridge.global("JSON"),"parse",[raw])) {
let c : @bridge.V = item_539
let cue : @bridge.V = @bridge.construct(@bridge.global("VTTCue"),[@bridge.value(@bridge.number(@bridge.get(c,"start")) / @bridge.number(@bridge.value(1000))),@bridge.value(@bridge.number(@bridge.get(c,"end")) / @bridge.number(@bridge.value(1000))),@bridge.call(@bridge.add(@bridge.get(c,"text"),(if @bridge.truth(@bridge.get(c,"translation")) { @bridge.add(@bridge.value("\n"),@bridge.get(c,"translation")) } else { @bridge.value("") })),"replaceAll",[@bridge.value("<"),@bridge.value("&lt;")])])
@bridge.call(@bridge.get(v,"_cueById"),"set",[@bridge.invoke(@bridge.global("String"),[@bridge.get(c,"id")]),cue]) |> ignore
if top {@bridge.put(cue,"line",@bridge.value(1)) |> ignore}
@bridge.call(track,"addCue",[cue]) |> ignore
}
@bridge.put(track,"mode",@bridge.value("showing")) |> ignore
@bridge.missing

})]) |> ignore
@bridge.missing

}
perform()}) |> ignore
}
