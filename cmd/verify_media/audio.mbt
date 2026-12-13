///|
fn le16(bytes : Bytes, index : Int32) -> Int32 {
  bytes[index].to_int() + bytes[index + 1].to_int() * 256
}

///|
fn le32(bytes : Bytes, index : Int32) -> Int32 {
  le16(bytes, index) + le16(bytes, index + 2) * 65536
}

///|
/// Count positive-going zero crossings in one second of interleaved PCM,
/// past the AAC priming interval. Never infer the chosen track from its tags.
fn frequency_of(
  bytes : Bytes,
  channels : Int32,
  duration : Double,
) -> Int32 raise {
  assert_true(
    bytes.length() >= 44 && bytes[:4] == b"RIFF" && bytes[8:12] == b"WAVE",
  )
  let mut format_ok = false
  let mut pos = 12
  while pos + 8 <= bytes.length() {
    let length = le32(bytes, pos + 4)
    let kind = bytes[pos:pos + 4]
    pos += 8
    assert_true(length >= 0 && length <= bytes.length() - pos)
    if kind == b"fmt " {
      assert_true(
        length >= 16 &&
        le16(bytes, pos) == 1 &&
        le16(bytes, pos + 2) == channels &&
        le32(bytes, pos + 4) == 48000 &&
        le16(bytes, pos + 14) == 16,
      )
      format_ok = true
    } else if kind == b"data" {
      let stride = 2 * channels
      assert_true(format_ok && length >= stride * 96000)
      assert_true(
        ((length / stride).to_double() - duration * 48000.0).abs() <= 1024.0,
      )
      let mut previous = 0
      let mut crossings = 0
      let mut peak = 0
      for i in 48000..<96000 {
        let code = le16(bytes, pos + i * stride)
        let sample = if code >= 32768 { code - 65536 } else { code }
        if i > 48000 && previous <= 0 && sample > 0 {
          crossings += 1
        }
        if sample.abs() > peak {
          peak = sample.abs()
        }
        previous = sample
      }
      assert_true(peak > 100)
      return crossings
    }
    pos += length + length % 2
  }
  fail("Missing PCM data")
}

///|
async fn Verification::ff(v : Verification, args : Array[String]) -> Unit {
  v.run(
    [
      "ffmpeg", "-hide_banner", "-v", "error", "-nostdin", "-n", "-threads", "1",
      ..args,
    ],
  )
}

///|
async fn Verification::edition(
  v : Verification,
  results : Array[Json],
  input : String,
  index : String,
  chapters : String,
  name : String,
  frequency : Int32,
  channels : Int32,
  language : String,
) -> Unit {
  let folder = v.out + "/" + name
  let receipt = v.probe([
    v.exe("audio_edition"),
    "export",
    input,
    index,
    chapters,
    folder,
  ])
  assert_true(@fs.kind(folder + "/result.json") is Regular)
  let audio = folder + "/audio.m4a"
  let actual = v.probe([
    "ffprobe", "-v", "error", "-show_streams", "-show_chapters", "-show_format",
    "-of", "json", audio,
  ])
  let streams = rows(actual, "streams")
  for stream in streams {
    assert_true(
      stream is { "codec_type": "audio", .. } ||
      stream is { "codec_type": "data", "codec_tag_string": "text", .. },
    )
  }
  let tracks = streams.filter(s => s is { "codec_type": "audio", .. })
  assert_eq(tracks.length(), 1)
  let track = tracks[0]
  assert_true(track is { "codec_name": "aac", "sample_rate": "48000", .. })
  assert_eq(num(track, "channels"), channels)
  let lang = match track {
    { "tags": { "language": String(lang), .. }, .. } => lang
    _ => "und"
  }
  assert_eq(lang, language)
  let expected = read(chapters)
  assert_eq(
    col(actual, "chapters", "tags.title"),
    col(expected, "markers", "title"),
  )
  let times = rows(actual, "chapters")
  for i, item in times {
    assert_eq(
      ms(item, "start_time"),
      num(rows(expected, "markers")[i], "start_tick"),
    )
  }
  assert_eq(ms(times[times.length() - 1], "end_time"), 5000)
  assert_eq(read(folder + "/chapters.json"), expected)
  assert_true(@fs.read_file(folder + "/chapters.vtt").text().contains("WEBVTT"))
  assert_eq(str(receipt, "result.sha256"), digest(audio))
  assert_eq(str(receipt, "source.source_sha256"), digest(input))
  assert_true(
    receipt
    is { "publication_authority": false, "client_acceptance": false, .. },
  )
  let wav = folder + ".decoded.wav"
  v.ff(["-i", audio, "-map", "0:a:0", "-c:a", "pcm_s16le", "-threads", "1", wav])
  let observed = frequency_of(
    @fs.read_file(wav).binary(),
    channels,
    @string.parse_double(str(track, "duration")),
  )
  assert_true((frequency - observed).abs() <= 2)
  results.push({
    "folder": folder,
    "selected_frequency_hz": observed,
    "media_sha256": digest(audio),
  })
}

///|
async fn audio_edition(v : Verification) -> Unit {
  let cli = v.exe("audio_edition")
  let o = v.out + "/"
  let draft : Json = {
    "contract": "mooncast.chapter-draft.v1",
    "project_id": "listening-test",
    "project_revision": 7,
    "timeline_id": "cut",
    "timeline_revision": 3,
    "ticks_per_second": 1000,
    "duration_ticks": 5000,
    "markers": [
      { "marker_id": "intro", "start_tick": 0, "title": "Opening 标题" },
      { "marker_id": "detail", "start_tick": 1750, "title": "A=B; #\\ detail" },
      { "marker_id": "close", "start_tick": 3500, "title": "Close & listen" },
    ],
  }
  let draft_path = o + "chapters.json"
  save(draft_path, draft)
  let media = o + "two languages source.mp4"
  v.ff([
    "-f", "lavfi", "-i", "color=c=blue:s=160x90:r=25:d=5", "-f", "lavfi", "-i", "sine=frequency=440:sample_rate=48000:duration=5",
    "-f", "lavfi", "-i", "sine=frequency=880:sample_rate=44100:duration=5", "-map",
    "0:v", "-map", "1:a", "-map", "2:a", "-c:v", "libx264", "-preset", "ultrafast",
    "-pix_fmt", "yuv420p", "-c:a", "aac", "-ac:a:1", "2", "-metadata:s:a:0", "language=eng",
    "-metadata:s:a:1", "language=fra", "-threads", "1", media,
  ])
  let before = hashes([media, draft_path])
  let inspection = v.probe([cli, "inspect", media])
  assert_eq(col(inspection, "source.audio_tracks", "index"), [1, 2])
  assert_eq(col(inspection, "source.audio_tracks", "language"), ["eng", "fra"])
  let preview = v.probe([cli, "preview", media, "2", draft_path])
  assert_eq(at(preview, "plan.omitted_stream_indices"), [0, 1])
  assert_eq(num(preview, "plan.track.channels"), 2)
  let results = []
  v.edition(
    results, media, "2", draft_path, "French listening édition", 880, 2, "fra",
  )
  v.edition(results, media, "1", draft_path, "English listening", 440, 1, "eng")
  let edited = o + "edited-chapters.json"
  v.run([
    v.exe("chapters"),
    "set",
    o + "French listening édition/chapters.json",
    "detail",
    "2000",
    "Revised listening title",
    edited,
  ])
  v.edition(
    results,
    o + "French listening édition/audio.m4a",
    "0",
    edited,
    "Revised audio-only",
    880,
    2,
    "fra",
  )
  for item in [("wav", 330, "pcm_s16le"), ("flac", 220, "flac")] {
    let recording = o + "recording." + item.0
    v.ff([
      "-f",
      "lavfi",
      "-i",
      "sine=frequency=" + item.1.to_string() + ":sample_rate=44100:duration=5",
      "-c:a",
      item.2,
      "-threads",
      "1",
      recording,
    ])
    before[recording] = digest(recording)
    v.edition(
      results,
      recording,
      "0",
      draft_path,
      item.0 + " listening",
      item.1,
      1,
      "und",
    )
  }
  let mkv = o + "source.mkv"
  v.ff(["-i", media, "-map", "0", "-c", "copy", mkv])
  before[mkv] = digest(mkv)
  v.edition(results, mkv, "2", draft_path, "Matroska listening", 880, 2, "fra")
  let short = o + "short-track.mkv"
  v.ff([
    "-f", "lavfi", "-i", "color=c=red:s=160x90:r=25:d=5", "-f", "lavfi", "-i", "sine=frequency=550:sample_rate=48000:duration=1",
    "-map", "0:v", "-map", "1:a", "-c:v", "libx264", "-preset", "ultrafast", "-c:a",
    "pcm_s16le", "-threads", "1", short,
  ])
  before[short] = digest(short)
  v.reject([cli, "export", short, "1", draft_path, o + "short-audio-output"])
  absent(o + "short-audio-output/result.json")
  assert_true(@fs.kind(o + "short-audio-output/audio.m4a") is Regular)
  for item in [("0", "wrong-track"), ("999", "missing-track")] {
    v.reject([cli, "export", media, item.0, draft_path, o + item.1])
    absent(o + item.1)
  }
  v.reject([cli, "export", media, "1", draft_path, o + "English listening"])
  let link = o + "dangling-destination"
  dangling(link)
  v.reject([cli, "export", media, "1", draft_path, link])
  assert_true(@fs.kind(link, follow_symlink=false) is SymLink)
  put(draft, "duration_ticks", 6000)
  save(o + "wrong-duration.json", draft)
  v.reject([
    cli,
    "export",
    media,
    "1",
    o + "wrong-duration.json",
    o + "wrong-duration",
  ])
  absent(o + "wrong-duration")
  write(o + "broken.mp4", "not media\n")
  v.reject([
    cli,
    "export",
    o + "broken.mp4",
    "0",
    draft_path,
    o + "broken-output",
  ])
  absent(o + "broken-output")
  unchanged(before)
  v.summary("summary.json", {
    "status": "passed",
    "outputs": results,
    "commands": v.commands.length(),
    "source_hashes_unchanged": before,
    "boundary": "Synthetic local codec/selection/chapter checks, no browser/device or listening-quality certification",
  })
}
