///|
async fn cues(file : String) -> Json {
  at(read(file), "cues")
}

///|
async fn ass_captions(v : Verification) -> Unit {
  let input = v.source + "/fixtures/plain-import.ass"
  let ssa = v.source + "/fixtures/plain-import.ssa"
  let before = hashes([input, ssa])
  let cli = v.exe("ass_captions")
  let edit = v.exe("caption_edit")
  let o = v.out + "/"
  let preview = v.probe([cli, "preview", input, "6000"])
  assert_true(
    preview
    is {
      "import": {
        "reordered": true,
        "comment_events": 1,
        "override_cues": 3,
        ..
      },
      ..
    },
  )
  assert_eq(rows(preview, "omissions").length(), 3)
  let original = at(preview, "import.draft.cues")
  assert_eq(original, [
    {
      "start_ms": 250,
      "end_ms": 1750,
      "text": "Hello, 世界 🌙\nWelcome back.",
    },
    {
      "start_ms": 2000,
      "end_ms": 3500,
      "text": "Plant\u{00a0}seeds then water.",
    },
    { "start_ms": 2000, "end_ms": 3000, "text": "Another voice." },
    { "start_ms": 4000, "end_ms": 5500, "text": "Goodbye, garden." },
  ])
  assert_eq(str(preview, "source_sha256"), before[input])
  let bundle = o + "ASS captions 世界"
  v.run([cli, "import", input, "6000", bundle])
  assert_eq(digest(bundle + "/original.ass"), before[input])
  assert_eq(read(bundle + "/import.json"), preview)
  let draft = bundle + "/captions.json"
  assert_eq(cues(draft), original)
  v.run([edit, "show", draft])
  for ext in ["srt", "vtt"] {
    let dest = o + ext + "-reopen.json"
    v.run([edit, "import", bundle + "/captions." + ext, "6000", dest])
    assert_eq(cues(dest), original)
  }
  let revised = "Hello, garden!\nWelcome back."
  v.run([edit, "set", draft, "1", "250", "1750", revised, o + "corrected.json"])
  v.run([
    edit,
    "merge",
    o + "corrected.json",
    "2",
    "3",
    "Plant seeds, then water. Another voice agrees.",
    o + "merged.json",
  ])
  v.run([edit, "export", o + "merged.json", o + "final"])
  assert_eq(str(read(o + "merged.json"), "cues.0.text"), revised)
  let probe = v.probe([
    "ffprobe", "-v", "error", "-show_packets", "-of", "json", input,
  ])
  let clock = []
  let intervals = []
  for packet in rows(probe, "packets") {
    let start = ms(packet, "pts_time")
    clock.push((start, start + ms(packet, "duration_time")))
  }
  for cue in rows(read(draft), "cues") {
    intervals.push((num(cue, "start_ms"), num(cue, "end_ms")))
  }
  clock.sort()
  intervals.sort()
  assert_eq(clock, intervals)
  v.run([
    "ffmpeg",
    "-v",
    "error",
    "-nostdin",
    "-n",
    "-threads",
    "1",
    "-f",
    "lavfi",
    "-i",
    "color=c=navy:s=160x90:r=10:d=6",
    "-i",
    o + "final.srt",
    "-map",
    "0:v",
    "-map",
    "1:0",
    "-c:v",
    "libx264",
    "-preset",
    "ultrafast",
    "-pix_fmt",
    "yuv420p",
    "-threads",
    "1",
    "-c:s",
    "mov_text",
    o + "captioned.mp4",
  ])
  v.run([
    "ffmpeg",
    "-v",
    "error",
    "-nostdin",
    "-i",
    o + "captioned.mp4",
    "-map",
    "0:v",
    "-f",
    "null",
    "-",
  ])
  v.run([
    "ffmpeg",
    "-v",
    "error",
    "-nostdin",
    "-n",
    "-i",
    o + "captioned.mp4",
    "-map",
    "0:s:0",
    "-c:s",
    "srt",
    o + "embedded.srt",
  ])
  v.run([edit, "import", o + "embedded.srt", "6000", o + "embedded.json"])
  assert_eq(cues(o + "embedded.json"), cues(o + "merged.json"))
  v.run([cli, "import", ssa, "6000", o + "SSA captions"])
  assert_eq(digest(o + "SSA captions/original.ssa"), before[ssa])
  assert_eq(cues(o + "SSA captions/captions.json"), [
    { "start_ms": 500, "end_ms": 2500, "text": "A legacy line, with a comma." },
    { "start_ms": 3000, "end_ms": 4250, "text": "Second line\nWith a break." },
  ])
  let contents = @fs.read_file(input).text()
  let bom = o + "BOM CRLF.ass"
  write(bom, "\u{feff}" + contents.replace_all(old="\n", new="\r\n"))
  v.run([cli, "import", bom, "6000", o + "BOM captions"])
  assert_eq(cues(o + "BOM captions/captions.json"), original)
  assert_eq(digest(o + "BOM captions/original.ass"), digest(bom))
  let retained = tree(bundle)
  v.reject([cli, "import", input, "6000", bundle])
  let link = o + "occupied-link"
  dangling(link)
  v.reject([cli, "import", input, "6000", link])
  assert_true(@fs.kind(link, follow_symlink=false) is SymLink)
  for
    item in [
      ("drawing", "Goodbye, garden.", "{\\p1}m 0 0 l 10 10{\\p0}"),
      ("timer", "Timer: 100.0000", "Timer: 99.0000"),
      ("broken", "Welcome back.", "Welcome back.{"),
      ("unknown", "[Events]", "[Graphics]"),
    ] {
    let bad = o + item.0 + ".ass"
    let dest = o + "rejected-" + item.0
    write(bad, contents.replace_all(old=item.1, new=item.2))
    v.reject([cli, "import", bad, "6000", dest])
    absent(dest)
  }
  v.reject([cli, "import", input, "1000", o + "rejected-duration"])
  absent(o + "rejected-duration")
  @fs.write_file(o + "invalid-utf8.ass", b"\xff\xfe\xff", create_mode=CreateNew)
  v.reject([
    cli,
    "import",
    o + "invalid-utf8.ass",
    "6000",
    o + "rejected-encoding",
  ])
  absent(o + "rejected-encoding")
  unchanged(before)
  assert_eq(retained, tree(bundle))
  v.summary("summary.json", {
    "passed": true,
    "commands": v.commands.length(),
    "source_hashes": before,
    "imported_cues": 4,
    "ssa_cues": 2,
    "embedded_cues": 3,
    "visual_equivalence_claim": false,
  })
}

///|
async fn bilingual_captions(v : Verification) -> Unit {
  let primary = v.source + "/fixtures/bilingual-primary.json"
  let secondary = v.source + "/fixtures/bilingual-secondary.json"
  let before = hashes([primary, secondary])
  let cli = v.exe("bilingual_captions")
  let edit = v.exe("caption_edit")
  let media = v.exe("caption_media")
  let o = v.out + "/"
  let preview = v.probe([cli, "preview", primary, secondary])
  let c = at(preview, "composition")
  assert_eq(at(c, "coverage"), {
    "shared_ms": 2500,
    "primary_only_ms": 1000,
    "secondary_only_ms": 1000,
    "uncaptioned_ms": 1500,
  })
  let sources = [("primary", primary), ("secondary", secondary)]
  for item in sources {
    assert_eq(str(preview, item.0 + "_sha256"), before[item.1])
    assert_eq(str(c, item.0 + "_source_file"), str(read(item.1), "source_file"))
  }
  let segments = rows(c, "segments")
  let draft = rows(c, "draft.cues")
  let intervals = [
    (500, 1000),
    (1000, 2000),
    (2000, 2500),
    (2500, 3000),
    (3500, 4000),
    (4000, 5000),
    (5000, 5500),
  ]
  assert_eq(segments.length(), 7)
  assert_eq(draft.length(), 7)
  for i, cue in draft {
    let start = num(cue, "start_ms")
    let end = num(cue, "end_ms")
    assert_eq((start, end), intervals[i])
    let texts = []
    for item in sources {
      let mut active = Json::null()
      for j, source in rows(read(item.1), "cues") {
        if num(source, "start_ms") <= start && start < num(source, "end_ms") {
          assert_true(active is Null)
          active = @json.to_json(j + 1)
          assert_true(end <= num(source, "end_ms"))
          texts.push(str(source, "text"))
        }
      }
      guard segments[i] is Object(obj) else { fail("Missing segment") }
      assert_eq(obj.get(item.0 + "_cue").unwrap_or(Json::null()), active)
    }
    assert_eq(str(cue, "text"), texts.join("\n"))
  }
  let bundle = o + "Bilingual review 世界"
  v.run([cli, "export", primary, secondary, bundle])
  for item in sources {
    assert_eq(digest(bundle + "/" + item.0 + ".json"), before[item.1])
  }
  assert_eq(read(bundle + "/composition.json"), preview)
  let captions = bundle + "/captions.json"
  assert_eq(read(captions), at(c, "draft"))
  v.run([edit, "show", captions])
  for ext in ["srt", "vtt"] {
    let dest = o + "reopened-" + ext + ".json"
    v.run([edit, "import", bundle + "/captions." + ext, "6000", dest])
    assert_eq(cues(dest), Json::array(draft))
  }
  let revised = o + "corrected.json"
  v.run([
    edit, "set", captions, "1", "500", "1000", "Hello, revised garden!", revised,
  ])
  assert_eq(str(read(revised), "cues.0.text"), "Hello, revised garden!")
  assert_eq(str(read(captions), "cues.0.text"), "Hello, garden!")
  let video = o + "original.mp4"
  v.run([
    "ffmpeg", "-v", "error", "-nostdin", "-n", "-threads", "1", "-f", "lavfi", "-i",
    "color=c=navy:s=160x90:r=10:d=6", "-c:v", "libx264", "-preset", "ultrafast",
    "-pix_fmt", "yuv420p", "-threads", "1", video,
  ])
  let video_before = digest(video)
  let receipt = v.probe([
    media,
    "attach",
    revised,
    video,
    "mul",
    "English + Chinese",
    o + "Captioned video",
  ])
  assert_eq(num(receipt, "verified_cues"), draft.length())
  let output_media = o + "Captioned video/media.mp4"
  v.run([
    "ffmpeg", "-v", "error", "-nostdin", "-threads", "1", "-i", output_media, "-map",
    "0:v:0", "-f", "null", "-",
  ])
  v.run([
    media,
    "extract",
    output_media,
    num(receipt, "added_track.index").to_string(),
    o + "Extracted captions",
  ])
  assert_eq(cues(o + "Extracted captions/captions.json"), cues(revised))
  let overlap = read(primary)
  put(at(overlap, "cues.1"), "start_ms", 2000)
  save(o + "overlap.json", overlap)
  let unequal = read(secondary)
  put(unequal, "duration_ms", 6500)
  save(o + "unequal.json", unequal)
  for
    item in [
      ("overlap", o + "overlap.json", secondary),
      ("duration", primary, o + "unequal.json"),
    ] {
    let dest = o + "rejected-" + item.0
    v.reject([cli, "export", item.1, item.2, dest])
    absent(dest)
  }
  let retained = tree(bundle)
  v.reject([cli, "export", primary, secondary, bundle])
  assert_eq(retained, tree(bundle))
  let link = o + "occupied-link"
  dangling(link)
  v.reject([cli, "export", primary, secondary, link])
  assert_true(@fs.kind(link, follow_symlink=false) is SymLink)
  absent(link)
  unchanged(before)
  assert_eq(digest(video), video_before)
  v.summary("summary.json", {
    "passed": true,
    "commands": v.commands.length(),
    "input_sha256": before,
    "composed_cues": draft.length(),
    "coverage": at(c, "coverage"),
    "actual_product_subtitle_roundtrip": true,
    "pixel_rendering_claim": false,
  })
}
