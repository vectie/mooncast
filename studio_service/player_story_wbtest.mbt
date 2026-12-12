///|
async test "storyboard local narration extends short cards and reuses identical scenes" {
  guard @fs.exists("/usr/bin/say") && @fs.exists(bundled_ffmpeg) else { return }
  let service = StudioService::new(
    "/tmp/mooncast-story-" + @async.now().to_string(),
  )
  let path = service.editor_render_files.prepare_owned_path("card.jpg")
  player_encode([
    "-f", "lavfi", "-i", "color=blue:s=640x360", "-frames:v", "1", path,
  ])
  let jpeg = @base64.encode(@fs.read_file(path).binary())
  let card : Json = {
    "jpeg": jpeg,
    "narration": "Today we will compare three different ways of editing a movie.",
    "minimum": 1000,
    "recording": "",
  }
  let body : Json = { "scenes": [card, card], "voice": "Samantha" }
  let result = service.render_story(@utf8.encode(body.stringify()))
  guard result
    is { "lengths": [Number(a, ..), Number(b, ..)], "url": String(url), .. } else {
    fail("Invalid story timings")
  }
  assert_true(a > 1000 && a == b)
  let probe = probe_utility_concat_input(service.player_path(url))
  assert_true(probe.audio is Some(_))
  assert_true((probe.duration_seconds * 1000 - a - b).abs() < 100)
}
