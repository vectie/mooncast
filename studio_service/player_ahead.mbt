///|
#derive(FromJson)
priv struct ListenRequest {
  source : String
  start : Int32
  end : Int32
  engine : String
  target : String
  refresh : Bool?
}

///|
#derive(ToJson, FromJson)
priv struct HeardPhrase {
  start : Int32
  end : Int32
  text : String
  translation : String
  pitch : Int32
}

///|
fn voice_sample(pcm : Bytes, i : Int32) -> Int32 {
  let x = pcm[2 * i].to_int() + (pcm[2 * i + 1].to_int() << 8)
  if x >= 32768 {
    x - 65536
  } else {
    x
  }
}

///|
// Keep original-clock onset and last voiced frame, not decoder-window edges.
fn voice_spans(pcm : Bytes) -> Array[(Int32, Int32)] {
  let result = []
  let mut start = -1
  let mut last = 0
  let count = pcm.length() / 640
  for f in 0..<=count {
    let mut power = 0.0
    if f < count {
      for i in 0..<80 {
        let x = voice_sample(pcm, f * 320 + i * 4).to_double()
        power += x * x
      }
    }
    if power > 80.0 * 145.0 * 145.0 {
      if start < 0 {
        start = f
      }
      last = f + 1
    }
    if start >= 0 && (f == count || f - last >= 6 || last - start >= 340) {
      if last - start >= 5 {
        result.push((start * 20, last * 20))
      }
      start = -1
    }
  }
  result
}

///|
async fn listen_pcm(path : String, start : Int32, end : Int32) -> Bytes {
  let r = @process.run_capture({
    executable: bundled_ffmpeg,
    arguments: [
      "-nostdin",
      "-v",
      "error",
      "-ss",
      seconds_text(start),
      "-protocol_whitelist",
      "file",
      "-i",
      path,
      "-t",
      seconds_text(end - start),
      "-map",
      "0:a:0",
      "-ac",
      "1",
      "-ar",
      "16000",
      "-f",
      "s16le",
      "-",
    ],
    timeout_ms: 30000,
    max_output_bytes: 1048576,
    working_directory: None,
  })
  guard r.exit_code == Some(0) && !r.output_truncated else {
    fail("No readable audio on this track.")
  }
  r.stdout
}

///|
async fn StudioService::listen_line(
  self : StudioService,
  w : ListenRequest,
  a : Int32,
  b : Int32,
) -> String {
  let input : Json = {
    "source": w.source,
    "start": a,
    "end": b,
    "engine": w.engine,
    "target": "off",
  }
  guard self.player_window(@utf8.encode(input.stringify()))
    is { "text": String(line), .. } else {
    fail("No transcript returned.")
  }
  line
}

///|
async fn StudioService::cached_translation(
  self : StudioService,
  text : String,
  engine : String,
  target : String,
) -> String {
  guard player_translation_language(target) is Some(language) else {
    fail("Unknown translation language.")
  }
  if language == "" || text.is_blank() {
    return ""
  }
  let offline = engine == "whisper-local"
  let key = "translated-" +
    sha256_text("\{offline}:\{target}:" + text) +
    ".json"
  if self.editor_render_files.get_json(key)
    is Some({ "line": String(line), .. }) {
    return line
  }
  let line = if offline {
    local_player_translation(text, language)
  } else {
    translate_player_text(text, language)
  }
  if !line.is_blank() {
    ignore(self.editor_render_files.put_json(key, { "line": line }))
  }
  line
}

///|
async fn StudioService::listen_ahead(
  self : StudioService,
  body : Bytes,
) -> Json {
  let w : ListenRequest = @json.from_json(@json.parse(@utf8.decode(body)))
  guard w.start >= 0 &&
    w.end > w.start &&
    w.end <= 86400000 &&
    w.end - w.start <= 12000 &&
    player_translation_language(w.target) is Some(_) else {
    fail("Choose up to twelve seconds.")
  }
  let path = self.player_path(w.source)
  let key = "heard-" +
    sha256_text("v2:\{w.source}:\{w.start}:\{w.end}:\{w.engine}") +
    ".json"
  let files = self.editor_render_files
  let saved = if w.refresh == Some(true) { None } else { files.get_json(key) }
  let raw : Array[HeardPhrase] = if saved is Some(value) {
    @json.from_json(value)
  } else {
    let pcm = listen_pcm(path, w.start, w.end)
    let lines : Array[HeardPhrase] = []
    for (a, b) in voice_spans(pcm) {
      let text = self.listen_line(
        w,
        w.start + (a - 60).max(0),
        w.end.min(w.start + b + 80),
      )
      if !text.is_blank() {
        lines.push({
          start: w.start + a,
          end: w.start + b,
          text,
          translation: "",
          pitch: pitch_hint(pcm, a, b),
        })
      }
    }
    ignore(files.put_json(key, Json(lines)))
    lines
  }
  let lines = []
  for line in raw {
    let translation = self.cached_translation(line.text, w.engine, w.target)
    lines.push({ ..line, translation, })
  }
  {
    "start": w.start,
    "end": w.end,
    "lines": Json(lines),
    "cached": saved is Some(_),
  }
}

///|
// Normalized autocorrelation on voiced frames. Pitch bands are suggestions,
// never persistent speaker identities.
fn pitch_hint(pcm : Bytes, a : Int32, b : Int32) -> Int32 {
  let pitches : Array[Int32] = []
  for pos = a * 16; pos + 720 <= b * 16; pos = pos + 3200 {
    let mut score = 0.64
    let mut period = 0
    for lag = 50; lag <= 212; lag = lag + 2 {
      let mut xy = 0.0
      let mut power = 0.0
      for i = pos; i < pos + 480; i = i + 4 {
        let x = voice_sample(pcm, i).to_double()
        let y = voice_sample(pcm, i + lag).to_double()
        xy += x * y
        power += x * x + y * y
      }
      if power > 5000000.0 && 2.0 * xy / power > score + 0.015 {
        score = 2.0 * xy / power
        period = lag
      }
    }
    if period > 0 {
      pitches.push(16000 / period)
    }
  }
  if pitches.is_empty() {
    return 0
  }
  pitches.sort()
  pitches[pitches.length() / 2]
}
