///|
async fn verify_artifacts(folder : String, result : Json) -> Unit {
  for item in rows(result, "artifacts") {
    let path = str(item, "path")
    assert_false(path.contains("..") || path.has_prefix("/"))
    assert_eq(digest(folder + "/" + path), str(item, "sha256"))
  }
}

///|
async fn scene_index(v : Verification) -> Unit {
  let o = v.out + "/"
  let cli = v.exe("scene_index")
  let media = o + "café ; four scenes.mp4"
  v.run([
    "ffmpeg", "-hide_banner", "-v", "error", "-nostdin", "-n", "-f", "lavfi", "-i",
    "color=black:size=160x90:rate=25:duration=2[b0];color=white:size=160x90:rate=25:duration=2[w0];color=black:size=160x90:rate=25:duration=2[b1];color=white:size=160x90:rate=25:duration=2[w1];[b0][w0][b1][w1]concat=n=4:v=1:a=0",
    "-f", "lavfi", "-i", "sine=frequency=440:sample_rate=48000:duration=8", "-map",
    "0:v:0", "-map", "1:a:0", "-c:v", "libx264", "-threads", "1", "-pix_fmt", "yuv420p",
    "-c:a", "aac", "-shortest", media,
  ])
  let source_hash = digest(media)
  let preview = v.probe([cli, "preview", media, "10", "500"])
  let index = at(preview, "index")
  assert_eq(col(index, "candidates", "start_ms"), [2000, 4000, 6000])
  assert_eq(col(index, "scenes", "start_ms"), [0, 2000, 4000, 6000])
  assert_eq(str(index, "source_sha256"), source_hash)
  let prefix = o + "detected"
  assert_eq(v.probe([cli, "export", media, "10", "500", prefix]), preview)
  assert_eq(read(prefix + ".scenes.json"), preview)
  let chapter = prefix + ".chapters.json"
  assert_eq(read(chapter), at(index, "chapters"))
  assert_true(
    @fs.read_file(prefix + ".chapters.vtt")
    .text()
    .contains("00:00:06.000 --> 00:00:08.000"),
  )
  assert_true(
    @fs.read_file(prefix + ".ffmetadata")
    .text()
    .contains("START=4000\nEND=6000"),
  )
  let edited = o + "edited.chapters.json"
  v.run([
    v.exe("chapters"),
    "set",
    chapter,
    "scene-2",
    "2100",
    "Café & seedlings",
    edited,
  ])
  assert_eq(num(read(chapter), "markers.1.start_tick"), 2000)
  assert_eq(str(read(edited), "markers.1.title"), "Café & seedlings")
  let screen = o + "scene screening"
  let player = v.probe([
    v.exe("screening"),
    "export",
    media,
    "-",
    edited,
    "Detected scene review",
    screen,
  ])
  assert_eq(col(player, "plan.chapters", "start_ms"), [0, 2100, 4000, 6000])
  assert_true(
    @fs.read_file(screen + "/index.html")
    .text()
    .contains("Café &amp; seedlings"),
  )
  assert_eq(digest(screen + "/media.mp4"), source_hash)
  verify_artifacts(screen, player)
  v.run([
    "ffmpeg",
    "-hide_banner",
    "-v",
    "error",
    "-nostdin",
    "-i",
    screen + "/media.mp4",
    "-map",
    "0:v:0",
    "-map",
    "0:a:0",
    "-f",
    "null",
    "/dev/null",
  ])
  let sparse = v.probe([cli, "preview", media, "10", "3000"])
  assert_eq(col(sparse, "index.scenes", "start_ms"), [0, 4000])
  assert_eq(col(sparse, "index.candidates", "included"), [false, true, false])
  let none = v.probe([cli, "preview", media, "100", "500"])
  assert_eq(rows(none, "index.scenes").length(), 1)
  assert_eq(rows(none, "index.candidates").length(), 0)
  let still = o + "static.mp4"
  v.run([
    "ffmpeg", "-hide_banner", "-v", "error", "-nostdin", "-n", "-f", "lavfi", "-i",
    "color=black:size=160x90:rate=25:duration=0.4", "-c:v", "libx264", "-threads",
    "1", "-pix_fmt", "yuv420p", still,
  ])
  let result = v.probe([cli, "preview", still, "10", "1000"])
  assert_eq(num(result, "index.duration_ms"), 400)
  assert_eq(rows(result, "index.scenes").length(), 1)
  assert_eq(rows(result, "index.candidates").length(), 0)
  let before = hashes([
    prefix + ".scenes.json",
    chapter,
    prefix + ".chapters.vtt",
    prefix + ".ffmetadata",
  ])
  v.reject([cli, "export", media, "10", "500", prefix])
  unchanged(before)
  v.reject([cli, "export", media, "0", "500", o + "invalid"])
  write(o + "broken.mp4", "not video")
  v.reject([cli, "export", o + "broken.mp4", "10", "500", o + "broken-output"])
  for file in @fs.readdir(v.out) {
    assert_false(
      file.has_prefix("invalid.") || file.has_prefix("broken-output."),
    )
  }
  assert_eq(digest(media), source_hash)
  v.summary("verification.json", {
    "contract": "mooncast.scene-index-workflow-check.v1",
    "commands": v.commands.length(),
    "real_video_boundaries_ms": [2000, 4000, 6000],
    "editable_chapter_handoff": true,
    "screening_handoff_and_real_av_decode": true,
    "source_bytes_unchanged": true,
    "sparse_scene_starts_ms": [0, 4000],
    "static_video_single_scene": true,
    "source_sha256": source_hash,
    "boundary": "synthetic local media; no browser, semantic detection accuracy, external client or provider qualification",
  })
}
