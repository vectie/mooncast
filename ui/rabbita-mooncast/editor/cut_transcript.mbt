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
extern "js" fn save_text(name : String, text : String) -> Unit =
  #|(name,text)=>{const a=document.createElement("a");a.download=name;a.href=URL.createObjectURL(new Blob([text],{type:"text/plain;charset=utf-8"}));a.click();setTimeout(()=>URL.revokeObjectURL(a.href),2000)}

///|
extern "js" fn show_track(raw : String) -> Unit =
  #|raw=>{if(!globalThis.document)return;requestAnimationFrame(()=>{
  #| const v=document.getElementById("standalone-video");if(!v||!globalThis.VTTCue)return;
  #| const track=v._transcript??=v.addTextTrack("subtitles","Transcript");
  #| track.mode="hidden";for(const old of Array.from(track.cues))track.removeCue(old);
  #| v._cueById=new Map();
  #| for(const c of JSON.parse(raw)){
  #|   const cue=new VTTCue(c.start/1000,c.end/1000,(c.text+(c.translation?"\n"+c.translation:"")).replaceAll("<","&lt;"));
  #|   v._cueById.set(String(c.id),cue);track.addCue(cue);
  #| }
  #| track.mode="showing";
  #|})}
