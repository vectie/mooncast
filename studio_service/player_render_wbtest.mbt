///|
async test "Player public routes stage, reuse, export B-A-B and seek a captioned MP4" {
  let service = StudioService::new(
    "/tmp/mooncast-player-render-" + @async.now().to_string(),
  )
  let path = service.editor_render_files.prepare_owned_path("source.mp4")
  player_encode([
    "-f", "lavfi", "-i", "testsrc2=s=320x240:r=25:d=4", "-f", "lavfi", "-i", "sine=frequency=660:duration=4",
    "-c:v", "libx264", "-c:a", "aac", path,
  ])
  let bytes = @fs.read_file(path).binary()
  let id = sha256_text(@crypto.bytes_to_hex_string(@crypto.sha256(bytes)))
  async fn post(s : String, body : Bytes) -> Json {
    let response = service.dispatch_http({
      request_method: Post,
      path: "/api/player/" + s,
      query: None,
      headers: {},
      body,
    })
    assert_eq(response.status, 200)
    @json.parse(@utf8.decode(response.body))
  }
  let upload = "source/" + id + "/" + bytes.length().to_string() + "/0"
  assert_eq(post(upload, b""), ({ "offset": 0 } : Json))
  assert_eq(post(upload, bytes), ({ "offset": bytes.length() } : Json))
  assert_eq(post(upload, b""), ({ "offset": bytes.length() } : Json))
  let b : Json = { "start": 2000, "end": 3000 }
  let request : Json = {
    "source": id,
    "parts": [b, { "start": 0, "end": 1000 }, b],
    "shape": "portrait",
    "srt": "1\n00:00:02,000 --> 00:00:03,000\nLast B\n\n",
  }
  let result = post("render", @utf8.encode(request.stringify()))
  guard result is { "url": String(url), .. } else { fail(result.stringify()) }
  let media = service.dispatch_http({
    request_method: Get,
    path: url,
    query: None,
    headers: { "range": "bytes=0-39" },
    body: b"",
  })
  assert_eq(media.status, 206)
  assert_eq(media.body.length(), 40)
  let output = service.player_path(url)
  let info = probe_utility_concat_input(output)
  assert_eq(info.video.height, 1280)
  assert_true(info.audio is Some(_))
  let subs = service.editor_render_files.prepare_owned_path("readback.srt")
  player_encode(["-i", output, "-map", "0:s:0", subs])
  let text = @utf8.decode(@fs.read_file(subs).binary())
  assert_true(text.contains("00:00:02,000") && text.contains("Last B"))
  let odd : Json = { "start": 250, "end": 1500 }
  let intervals : Json = {
    "source": id,
    "parts": [odd, odd, odd, odd, odd, odd],
    "srt": "",
    "shape": "source",
  }
  let replay = post("render", @utf8.encode(intervals.stringify()))
  guard replay is { "url": String(other), .. } else { fail(replay.stringify()) }
  assert_true(
    (probe_utility_concat_input(service.player_path(other)).duration_seconds -
    7.5).abs() <
    0.04,
  )
}

///|
async test "multi-chunk transfer resumes after first block and preserves its bytes" {
  let service = StudioService::new(
    "/tmp/mooncast-player-stage-" + @async.now().to_string(),
  )
  let first = @utf8.encode("a".repeat(4194304))
  let tail = b"tail"
  let id = sha256_text(
    @crypto.bytes_to_hex_string(@crypto.sha256(first)) +
    @crypto.bytes_to_hex_string(@crypto.sha256(tail)),
  )
  ignore(service.stage_player_source(id, 4194308, 0, first))
  assert_eq(
    service.stage_player_source(id, 4194308, 0, b""),
    ({ "offset": 4194304 } : Json),
  )
  ignore(service.stage_player_source(id, 4194308, 4194304, tail))
  let file = @fs.open(service.player_path(id), mode=ReadOnly)
  defer file.close()
  assert_eq(file.read_exactly_at(5, position=4194303L), b"atail")
}

///|
async test "Player reel mixes silent sources, keeps timed text, and only copies full compatible streams" {
  let service = StudioService::new(
    "/tmp/mooncast-reel-" + @async.now().to_string(),
  )
  let files = service.editor_render_files
  let a = sha256_text("a")
  let b = sha256_text("b")
  player_encode([
    "-f",
    "lavfi",
    "-i",
    "testsrc2=s=320x240:r=25:d=2",
    "-f",
    "lavfi",
    "-i",
    "sine=frequency=500:duration=2",
    "-c:v",
    "libx264",
    "-c:a",
    "aac",
    "-f",
    "mp4",
    files.prepare_owned_path("player-" + a + ".media"),
  ])
  player_encode([
    "-f",
    "lavfi",
    "-i",
    "testsrc2=s=640x360:r=30:d=1",
    "-c:v",
    "libx264",
    "-f",
    "mp4",
    files.prepare_owned_path("player-" + b + ".media"),
  ])
  let first : Json = { "source": a, "start": 0, "end": 2000 }
  let second : Json = { "source": b, "start": 0, "end": 1000 }
  async fn render(mode : String, p : Json) -> String {
    let body : Json = {
      "mode": mode,
      "parts": [first, p],
      "source": a,
      "shape": "wide",
      "srt": "1\n00:00:02,000 --> 00:00:02,900\nSecond\n\n",
    }
    let result = service.render_player_cut(@utf8.encode(body.stringify()))
    guard result is { "url": String(url), .. } else { fail(result.stringify()) }
    service.player_path(url)
  }
  let precise = probe_utility_concat_input(render("precise", second))
  assert_eq(precise.video.width, 1280)
  assert_true(precise.audio is Some(_))
  assert_true((precise.duration_seconds - 3).abs() < 0.1)
  let copied = probe_utility_concat_input(render("copy", first))
  assert_eq(copied.video.width, 320)
  assert_true((copied.duration_seconds - 4).abs() < 0.1)
  let rejected = try {
    ignore(render("copy", { "source": a, "start": 250, "end": 1750 }))
    false
  } catch {
    e => e.to_string().contains("Fast copy")
  }
  assert_true(rejected)
}
