///|
async fn Verification::decode(
  v : Verification,
  path : String,
  label : String,
) -> Bytes {
  let raw = v.raw(
    [
      "ffmpeg", "-v", "error", "-i", path, "-f", "rawvideo", "-pix_fmt", "rgb24",
      "-threads", "1", "pipe:1",
    ],
    label~,
  )
  assert_eq(raw.length(), 640 * 360 * 3)
  raw
}

///|
async fn Verification::inspect_sheet(
  v : Verification,
  folder : String,
  colors : Array[Int32],
  before : Map[String, String],
  media : String,
  checks : Array[Json],
) -> Json {
  let result = read(folder + "/result.json")
  assert_true(result is { "client_acceptance": false, .. })
  assert_eq(str(result, "source.source_sha256"), before[media])
  assert_eq(
    str(result, "source.caption_sha256"),
    before[v.out + "/captions.json"],
  )
  let index = folder + "/index.html"
  assert_eq(str(result, "index_sha256"), digest(index))
  let html = @fs.read_file(index).text()
  for forbidden in [v.out, "file://", "http://", "https://"] {
    assert_false(html.contains(forbidden))
  }
  let page = parse_page(html)
  assert_eq(page.scripts.length(), 0)
  assert_eq(page.articles, colors.length())
  assert_eq(page.images.length(), colors.length())
  page.references(folder)
  assert_eq(col(result, "frames", "image"), @json.to_json(page.images))
  let name = folder.split("/").to_array().last().unwrap().to_owned()
  for n, frame in rows(result, "frames") {
    let path = folder + "/" + str(frame, "image")
    assert_eq(digest(path), str(frame, "sha256"))
    assert_eq(size(path), num(frame, "bytes"))
    let raw = v.decode(path, name + "-decode-" + n.to_string())
    let pos = (180 * 640 + 320) * 3
    let color = colors[n]
    let selected = raw[pos + color].to_int()
    assert_true(
      selected > 80 &&
      selected > raw[pos + (color + 1) % 3].to_int() + 50 &&
      selected > raw[pos + (color + 2) % 3].to_int() + 50,
    )
  }
  checks.push({
    "folder": name,
    "cards": colors.length(),
    "all_frames_decoded": true,
    "dominant_colors_verified": colors,
    "html_references_resolve": true,
    "source_identity_verified": true,
  })
  result
}

///|
async fn review_sheet(v : Verification) -> Unit {
  let o = v.out + "/"
  let exe = v.exe("review_sheet")
  let media = o + "cut café & colors.mp4"
  v.run(
    [
      "ffmpeg", "-v", "error", "-nostdin", "-n", "-f", "lavfi", "-i", "color=c=red:s=320x180:r=25:d=2",
      "-f", "lavfi", "-i", "color=c=green:s=320x180:r=25:d=2", "-f", "lavfi", "-i",
      "color=c=blue:s=320x180:r=25:d=2", "-filter_complex", "[0:v][1:v][2:v]concat=n=3:v=1:a=0[v]",
      "-map", "[v]", "-c:v", "libx264", "-threads", "1", "-pix_fmt", "yuv420p", "-movflags",
      "+faststart", media,
    ],
    label="make-video",
  )
  let captions : Json = {
    "contract": "mooncast.caption-draft.v1",
    "source_file": "selected draft",
    "duration_ms": 6000,
    "cues": [
      { "start_ms": 0, "end_ms": 500, "text": "Opening." },
      { "start_ms": 500, "end_ms": 1800, "text": "Red & café.\n第二行" },
      { "start_ms": 1800, "end_ms": 2600, "text": "Crossing the cut." },
      { "start_ms": 2500, "end_ms": 3500, "text": "Another speaker." },
      { "start_ms": 4500, "end_ms": 5900, "text": "Blue ending." },
    ],
  }
  let chapters : Json = {
    "contract": "mooncast.chapter-draft.v1",
    "project_id": "local.synthetic",
    "project_revision": 3,
    "timeline_id": "main",
    "timeline_revision": 2,
    "ticks_per_second": 1000,
    "duration_ticks": 6000,
    "markers": [
      {
        "marker_id": "red",
        "start_tick": 500,
        "title": "Red <script>alert(1)</script>",
      },
      { "marker_id": "green", "start_tick": 2500, "title": "Green & \"café\"" },
      { "marker_id": "blue", "start_tick": 4500, "title": "Blue ending" },
    ],
  }
  let cp = o + "captions.json"
  let ch = o + "chapters.json"
  save(cp, captions)
  save(ch, chapters)
  let originals = hashes([media, cp, ch])
  let preview = v.probe(
    [exe, "preview", media, "uniform", "3", cp, "Episode review"],
    label="preview-uniform",
  )
  assert_eq(col(preview, "plan.cards", "requested_ms"), [1000, 3000, 5000])
  let uniform = o + "uniform"
  absent(uniform)
  v.run(
    [exe, "export", media, "uniform", "3", cp, "Episode review", uniform],
    label="export-uniform",
  )
  let chapter = o + "chapter sheet café"
  v.run(
    [exe, "export", media, "chapters", ch, cp, "Cut <review> & notes", chapter],
    label="export-chapters",
  )
  let plain = o + "without-captions"
  v.run(
    [exe, "export", media, "uniform", "1", "-", "One frame", plain],
    label="export-no-captions",
  )
  assert_true(
    @fs.read_file(plain + "/index.html")
    .text()
    .contains("No caption draft supplied."),
  )
  assert_true(at(read(plain + "/result.json"), "source.caption_sha256") is Null)
  let checks = []
  ignore(v.inspect_sheet(uniform, [0, 1, 2], originals, media, checks))
  let c = v.inspect_sheet(chapter, [0, 0, 1, 2], originals, media, checks)
  assert_eq(col(c, "plan.cards", "requested_ms"), [250, 1500, 3500, 5250])
  assert_eq(str(c, "plan.cards.0.title"), "Before first chapter")
  assert_eq(str(c, "source.chapter_sha256"), originals[ch])
  assert_eq(col(c, "plan.cards.1.excerpts", "cue_number"), [2, 3])
  assert_eq(col(c, "plan.cards.2.excerpts", "cue_number"), [3, 4])
  let body = @fs.read_file(chapter + "/index.html").text()
  assert_true(body.contains("&lt;script&gt;") && body.contains("第二行"))
  assert_eq(digest(chapter + "/captions.json"), originals[cp])
  assert_eq(digest(chapter + "/chapters.json"), originals[ch])
  let portable = o + "relocated"
  copy_all(chapter, portable)
  ignore(v.inspect_sheet(portable, [0, 0, 1, 2], originals, media, checks))
  let mkv = o + "same-cut.mkv"
  v.run(
    ["ffmpeg", "-v", "error", "-nostdin", "-n", "-i", media, "-c", "copy", mkv],
    label="make-mkv",
  )
  v.run(
    [exe, "export", mkv, "uniform", "2", "-", "Matroska", o + "mkv-sheet"],
    label="export-mkv",
  )
  let portrait = o + "portrait.mp4"
  v.run(
    [
      "ffmpeg", "-v", "error", "-nostdin", "-n", "-f", "lavfi", "-i", "color=c=red:s=180x320:r=10:d=1",
      "-c:v", "libx264", "-threads", "1", portrait,
    ],
    label="make-portrait",
  )
  v.run(
    [
      exe,
      "export",
      portrait,
      "uniform",
      "1",
      "-",
      "Portrait review",
      o + "portrait-sheet",
    ],
    label="export-portrait",
  )
  let raw = v.decode(o + "portrait-sheet/frames/frame-1.png", "decode-portrait")
  for x in [10, 630] {
    for i in 0..<3 {
      assert_true(raw[(180 * 640 + x) * 3 + i].to_int() < 8)
    }
  }
  assert_true(raw[(180 * 640 + 320) * 3].to_int() > 200)
  checks.push({
    "folder": "portrait-sheet",
    "letterboxing_verified": true,
    "all_frames_decoded": true,
  })
  v.reject(
    [exe, "export", media, "uniform", "3", cp, "Review", uniform],
    label="reject-existing",
  )
  dangling(o + "existing-link")
  v.reject(
    [exe, "export", media, "uniform", "1", "-", "Review", o + "existing-link"],
    label="reject-dangling-output",
  )
  put(captions, "duration_ms", 7000)
  save(o + "wrong-duration.json", captions)
  v.reject(
    [
      exe,
      "export",
      media,
      "uniform",
      "3",
      o + "wrong-duration.json",
      "Review",
      o + "wrong-duration-sheet",
    ],
    label="reject-duration",
  )
  absent(o + "wrong-duration-sheet")
  v.reject(
    [exe, "export", media, "uniform", "121", "-", "Review", o + "too-many"],
    label="reject-count",
  )
  absent(o + "too-many")
  v.reject(
    [exe, "preview", media, "uniform", "0", "-", "Review"],
    label="reject-zero",
  )
  write(o + "not-video.mp4", "not a media file")
  @fs.symlink(target=media, o + "source-link.mp4")
  for name in ["missing", "not-video", "source-link"] {
    v.reject(
      [exe, "preview", o + name + ".mp4", "uniform", "3", "-", "Review"],
      label="reject-" + name,
    )
  }
  put(chapters, "ticks_per_second", 24000)
  put(chapters, "duration_ticks", 144000)
  put(chapters, "markers", [
    { "marker_id": "fractional", "start_tick": 1, "title": "Fractional" },
  ])
  save(o + "fractional-chapters.json", chapters)
  v.reject(
    [
      exe,
      "export",
      media,
      "chapters",
      o + "fractional-chapters.json",
      "-",
      "Review",
      o + "fractional",
    ],
    label="reject-fractional",
  )
  absent(o + "fractional")
  let anamorphic = o + "anamorphic.mp4"
  v.run(
    [
      "ffmpeg", "-v", "error", "-nostdin", "-n", "-f", "lavfi", "-i", "color=c=red:s=160x90:r=10:d=1",
      "-vf", "setsar=2/1", "-c:v", "libx264", "-threads", "1", anamorphic,
    ],
    label="make-anamorphic",
  )
  v.reject(
    [exe, "preview", anamorphic, "uniform", "1", "-", "Review"],
    label="reject-anamorphic",
  )
  let tail = o + "short-video-long-audio.mp4"
  v.run(
    [
      "ffmpeg", "-v", "error", "-nostdin", "-n", "-f", "lavfi", "-i", "color=c=red:s=160x90:r=10:d=1",
      "-f", "lavfi", "-i", "anullsrc=r=48000:cl=mono", "-t", "4", "-c:v", "libx264",
      "-threads", "1", "-c:a", "aac", tail,
    ],
    label="make-short-video",
  )
  let partial = o + "partial-sheet"
  v.reject(
    [exe, "export", tail, "uniform", "4", "-", "Review", partial],
    label="reject-empty-frame",
  )
  assert_true(
    @fs.kind(partial) is Directory && @fs.exists(partial + "/plan.json"),
  )
  absent(partial + "/index.html")
  absent(partial + "/result.json")
  v.reject(
    [exe, "export", media, "uniform", "1", "-", "Review", partial],
    label="reject-partial-reuse",
  )
  unchanged(originals)
  v.summary("SUMMARY.json", {
    "result": "PASS",
    "checks": checks,
    "source_files_unchanged": true,
    "intentional_failures": v.failures,
    "portable_relative_resources": true,
    "actual_media_encodes": true,
    "browser_or_print_engine_tested": false,
    "partial_decode_retained_without_success_receipt": true,
  })
}
