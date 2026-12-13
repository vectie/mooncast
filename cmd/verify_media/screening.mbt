///|
async fn Verification::run_player(
  v : Verification,
  page : Page,
  filename : String,
  label : String,
) -> Unit {
  assert_eq(page.scripts.length(), 2)
  let expected = @fs.read_file(
    v.source + "/editor/screening/player.generated.js",
  ).text()
  assert_true(
    page.scripts[1].trim() == expected.trim(),
    msg="stale player in exporter",
  )
  let payload = v.out + "/" + filename
  save(payload, {
    "nodes": page.nodes,
    "script": page.scripts[1],
    "data": @json.parse(page.scripts[0]),
  })
  v.run(
    [
      "node",
      v.build +
      "/screening-tests/js/release/build/screening_tests/screening_tests.js",
      payload,
      v.source + "/editor/screening/player.generated.js",
    ],
    label~,
  )
}

///|
async fn screening(v : Verification) -> Unit {
  let o = v.out + "/"
  let exe = v.exe("screening")
  v.run(
    [
      "moon",
      "-C",
      v.source + "/ui/rabbita-mooncast",
      "build",
      "--frozen",
      "--release",
      "--target",
      "js",
      "--target-dir",
      v.build + "/screening-tests",
      "screening_tests",
    ],
    label="build-player-tests",
  )
  let media = o + "sample café.mp4"
  v.run(
    [
      "ffmpeg", "-hide_banner", "-v", "error", "-nostdin", "-n", "-f", "lavfi", "-i",
      "testsrc2=size=192x108:rate=10:duration=6", "-f", "lavfi", "-i", "sine=frequency=440:duration=6",
      "-c:v", "libx264", "-threads", "1", "-pix_fmt", "yuv420p", "-c:a", "aac", "-movflags",
      "+faststart", "-shortest", media,
    ],
    label="fixture",
  )
  let captions : Json = {
    "contract": "mooncast.caption-draft.v1",
    "source_file": "spoken café.srt",
    "duration_ms": 6000,
    "cues": [
      {
        "start_ms": 500,
        "end_ms": 2500,
        "text": "Café &amp; 🌱\nSecond line",
      },
      { "start_ms": 1500, "end_ms": 3000, "text": "Another speaker" },
      { "start_ms": 4000, "end_ms": 6000, "text": "Final words" },
    ],
  }
  let chapters : Json = {
    "contract": "mooncast.chapter-draft.v1",
    "project_id": "synthetic",
    "project_revision": 1,
    "timeline_id": "cut",
    "timeline_revision": 2,
    "ticks_per_second": 30000,
    "duration_ticks": 180000,
    "markers": [
      { "marker_id": "intro", "start_tick": 30000, "title": "First <chapter>" },
      { "marker_id": "outro", "start_tick": 90030, "title": "Next & café" },
    ],
  }
  let cp = o + "captions.json"
  let ch = o + "chapters.json"
  save(cp, captions)
  save(ch, chapters)
  let base = [media, cp, ch, "Review </script><script>bad()</script> & café"]
  let preview = v.probe([exe, "preview", ..base], label="preview")
  assert_eq(num(preview, "plan.chapters.1.start_ms"), 3001)
  assert_eq(at(preview, "plan.cues"), at(captions, "cues"))
  let bundle = o + "screening café"
  let result = v.probe([exe, "export", ..base, bundle], label="export")
  assert_eq(str(result, "source.source_sha256"), digest(media))
  assert_true(result is { "client_acceptance": false, .. })
  assert_eq(digest(bundle + "/media.mp4"), digest(media))
  assert_eq(digest(bundle + "/captions.json"), digest(cp))
  assert_eq(digest(bundle + "/chapters.json"), digest(ch))
  assert_true(
    @fs.read_file(bundle + "/captions.vtt")
    .text()
    .contains("Café &amp;amp; 🌱"),
  )
  v.run(
    [
      "ffmpeg",
      "-hide_banner",
      "-v",
      "error",
      "-nostdin",
      "-threads",
      "1",
      "-i",
      bundle + "/media.mp4",
      "-map",
      "0:v",
      "-map",
      "0:a",
      "-f",
      "null",
      "-",
    ],
    label="decode-output",
  )
  let html = @fs.read_file(bundle + "/index.html").text()
  assert_false(html.contains("<script>bad()"))
  let page = parse_page(html)
  assert_eq(page.scripts.length(), 2)
  assert_eq(@json.parse(page.scripts[0]), at(result, "plan"))
  verify_artifacts(bundle, result)
  let moved = o + "relocated folder"
  copy_all(bundle, moved)
  page.references(moved)
  assert_eq(digest(moved + "/media.mp4"), digest(media))
  v.run_player(page, "player-payload.json", "player-interactions")
  let bare = o + "media-only"
  v.run(
    [exe, "export", media, "-", "-", "Media only", bare],
    label="bare-export",
  )
  v.run_player(
    parse_page(@fs.read_file(bare + "/index.html").text()),
    "bare-payload.json",
    "bare-player",
  )
  put(captions, "duration_ms", 7000)
  save(o + "wrong.json", captions)
  v.reject(
    [
      exe,
      "export",
      media,
      o + "wrong.json",
      ch,
      "Wrong",
      o + "should-not-exist",
    ],
    label="wrong-duration",
  )
  absent(o + "should-not-exist")
  let before = tree(bundle)
  v.reject([exe, "export", ..base, bundle], label="existing-folder")
  assert_eq(before, tree(bundle))
  let mkv = o + "sample.mkv"
  v.run(
    [
      "ffmpeg", "-hide_banner", "-v", "error", "-nostdin", "-n", "-i", media, "-c",
      "copy", mkv,
    ],
    label="mkv-fixture",
  )
  v.reject(
    [exe, "preview", mkv, cp, ch, "Unsupported container"],
    label="reject-mkv",
  )
  let unsupported = o + "yuv444.mp4"
  v.run(
    [
      "ffmpeg", "-hide_banner", "-v", "error", "-nostdin", "-n", "-f", "lavfi", "-i",
      "color=red:s=64x64:r=10:d=1", "-c:v", "libx264", "-threads", "1", "-pix_fmt",
      "yuv444p", unsupported,
    ],
    label="yuv444-fixture",
  )
  v.reject(
    [exe, "preview", unsupported, "-", "-", "Unsupported pixels"],
    label="reject-pixels",
  )
  v.run([exe, "help"], label="help")
  v.summary("verification.json", {
    "contract": "mooncast.screening-workflow-check.v1",
    "native_cli": true,
    "real_media_decode": true,
    "relocated_resources_verified": true,
    "emitted_javascript_interactions": "Node DOM/API test double; not browser qualification",
    "commands": v.commands.length(),
    "artifacts": rows(result, "artifacts").length(),
    "source_sha256": digest(media),
  })
}
