///|
async fn Verification::packets(
  v : Verification,
  path : String,
  selector : String,
) -> Json {
  col(
    v.probe([
      "ffprobe", "-v", "error", "-select_streams", selector, "-show_packets", "-show_data_hash",
      "sha256", "-show_entries", "packet=data_hash", "-of", "json", path,
    ]),
    "packets",
    "data_hash",
  )
}

///|
async fn Verification::verify_streams(
  v : Verification,
  src : String,
  bundle : String,
) -> Unit {
  if src.has_suffix(".mp4") {
    for stream in ["v:0", "a:0", "a:1", "s:0"] {
      assert_eq(
        v.packets(src, stream),
        v.packets(bundle + "/media.mp4", stream),
        msg=stream,
      )
    }
    v.run([
      "ffmpeg",
      "-v",
      "error",
      "-i",
      bundle + "/media.mp4",
      "-map",
      "0:v",
      "-map",
      "0:a",
      "-f",
      "null",
      "-",
    ])
  } else {
    for stream in ["v:0", "s:0"] {
      assert_eq(
        v.packets(src, stream),
        v.packets(bundle + "/media.mkv", stream),
        msg=stream,
      )
    }
  }
}

///|
async fn chapter_media(v : Verification) -> Unit {
  let o = v.out + "/"
  let exe = v.exe("chapter_media")
  let draft : Json = {
    "contract": "mooncast.chapter-draft.v1",
    "project_id": "synthetic",
    "project_revision": 9,
    "timeline_id": "edit",
    "timeline_revision": 4,
    "ticks_per_second": 1000,
    "duration_ticks": 6000,
    "markers": [
      { "marker_id": "opening", "start_tick": 0, "title": "Opening & <标题>" },
      { "marker_id": "detail", "start_tick": 2250, "title": "A=B; #\\ cats" },
      { "marker_id": "end", "start_tick": 5000, "title": "Conclusion" },
    ],
  }
  let draft_path = o + "draft.json"
  save(draft_path, draft)
  let srt = o + "source.srt"
  write(
    srt, "1\n00:00:00,250 --> 00:00:01,500\n字幕 & captions\n\n2\n00:00:03,000 --> 00:00:05,500\nSecond cue\n",
  )
  let mp4 = o + "source with spaces.mp4"
  v.run([
    "ffmpeg", "-v", "error", "-nostdin", "-n", "-f", "lavfi", "-i", "testsrc2=size=160x90:rate=24:duration=6",
    "-f", "lavfi", "-i", "sine=frequency=440:sample_rate=48000:duration=6", "-f",
    "lavfi", "-i", "sine=frequency=880:sample_rate=48000:duration=6", "-i", srt,
    "-map", "0:v", "-map", "1:a", "-map", "2:a", "-map", "3:s", "-c:v", "libx264",
    "-threads", "1", "-preset", "ultrafast", "-c:a", "aac", "-c:s", "mov_text", "-metadata:s:a:0",
    "language=eng", "-metadata:s:a:1", "language=fra", "-metadata:s:s:0", "language=zho",
    "-t", "6", mp4,
  ])
  let originals = hashes([mp4, srt, draft_path])
  let preview = v.probe([exe, "preview", draft_path, mp4])
  assert_eq(rows(preview, "plan.stream_indices").length(), 4)
  assert_eq(num(preview, "plan.replaced_chapters"), 0)
  let bundle = o + "chaptered MP4"
  v.run([exe, "embed", draft_path, mp4, bundle])
  assert_true(@fs.exists(bundle + "/result.json"))
  v.verify_streams(mp4, bundle)
  let extracted = o + "extracted"
  v.run([exe, "extract", draft_path, bundle + "/media.mp4", extracted])
  let reopened = read(extracted + "/chapters.json")
  for key in ["start_tick", "title"] {
    assert_eq(col(reopened, "markers", key), col(draft, "markers", key))
  }
  assert_eq(num(reopened, "project_revision"), 9)
  assert_eq(num(reopened, "timeline_revision"), 4)
  let edited = o + "edited.json"
  v.run([
    v.exe("chapters"),
    "set",
    extracted + "/chapters.json",
    "imported.2",
    "3000",
    "Revised detail",
    edited,
  ])
  let revised = o + "revised MP4"
  v.run([exe, "embed", edited, bundle + "/media.mp4", revised])
  let receipt = read(revised + "/result.json")
  assert_eq(num(receipt, "source.plan.replaced_chapters"), 3)
  assert_eq(num(receipt, "source.plan.replaced_chapter_data_streams"), 1)
  assert_eq(
    str(receipt, "result.probe.chapters.1.tags.title"),
    "Revised detail",
  )
  assert_eq(str(receipt, "result.probe.chapters.1.start_time"), "3.000000")
  assert_eq(
    str(read(bundle + "/result.json"), "result.probe.chapters.1.tags.title"),
    str(draft, "markers.1.title"),
  )
  let mkv = o + "source.mkv"
  v.run([
    "ffmpeg", "-v", "error", "-nostdin", "-n", "-f", "lavfi", "-i", "testsrc2=size=160x90:rate=2:duration=6",
    "-i", srt, "-map", "0:v", "-map", "1:s", "-c:v", "ffv1", "-threads", "1", "-c:s",
    "srt", "-t", "6", mkv,
  ])
  let mkv_bundle = o + "chaptered MKV"
  v.run([exe, "embed", draft_path, mkv, mkv_bundle])
  v.run([
    exe,
    "extract",
    draft_path,
    mkv_bundle + "/media.mkv",
    o + "extracted MKV",
  ])
  v.verify_streams(mkv, mkv_bundle)
  let kept = digest(bundle + "/media.mp4")
  v.reject([exe, "embed", draft_path, mp4, bundle])
  assert_eq(digest(bundle + "/media.mp4"), kept)
  dangling(o + "dangling")
  v.reject([exe, "embed", draft_path, mp4, o + "dangling"])
  v.reject([exe, "extract", draft_path, mp4, o + "no chapters"])
  absent(o + "no chapters")
  put(draft, "duration_ticks", 7000)
  save(o + "wrong.json", draft)
  v.reject([exe, "embed", o + "wrong.json", mp4, o + "wrong duration"])
  absent(o + "wrong duration")
  unchanged(originals)
  v.summary("RESULT.json", {
    "status": "passed",
    "checks": [
      "MP4 preview, embed, exact chapter extraction, existing chapter authoring, replacement and reopening",
      "Two audio tracks and Unicode subtitle track retained with exact compressed packet SHA-256 sequences",
      "MP4 video/audio decode passes; source bytes unchanged", "Matroska nanosecond chapter round trip; FFV1/subrip payload sequences unchanged",
      "Existing/dangling destination, absent chapters, duration mismatch refused without overwrite",
    ],
    "commands": v.commands.length(),
    "source_files_sha256": originals,
  })
}

///|
async fn caption_media(v : Verification) -> Unit {
  let o = v.out + "/"
  let exe = v.exe("caption_media")
  let edit = v.exe("caption_edit")
  let srt = o + "source 中文.srt"
  write(
    srt, "1\n00:00:00,250 --> 00:00:01,500\n字幕 & captions\n\n2\n00:00:03,000 --> 00:00:05,500\nOriginal second cue\n",
  )
  let metadata = o + "chapters.ffmetadata"
  write(
    metadata, ";FFMETADATA1\n[CHAPTER]\nTIMEBASE=1/1000\nSTART=0\nEND=2500\ntitle=Opening\n[CHAPTER]\nTIMEBASE=1/1000\nSTART=2500\nEND=6000\ntitle=Detail 标题\n",
  )
  let mp4 = o + "source with spaces.mp4"
  v.run([
    "ffmpeg", "-v", "error", "-nostdin", "-n", "-f", "lavfi", "-i", "testsrc2=size=160x90:rate=24:duration=6",
    "-f", "lavfi", "-i", "sine=frequency=440:sample_rate=48000:duration=6", "-f",
    "lavfi", "-i", "sine=frequency=880:sample_rate=48000:duration=6", "-i", srt,
    "-i", metadata, "-map", "0:v", "-map", "1:a", "-map", "2:a", "-map", "3:s", "-map_chapters",
    "4", "-c:v", "libx264", "-threads", "1", "-preset", "ultrafast", "-c:a", "aac",
    "-c:s", "mov_text", "-metadata:s:a:0", "language=eng", "-metadata:s:a:1", "language=fra",
    "-metadata:s:s:0", "language=zho", "-metadata:s:s:0", "handler_name=中文",
    "-t", "6", mp4,
  ])
  let new_srt = o + "English.srt"
  write(
    new_srt, "1\n00:00:00,501 --> 00:00:01,777\nCafé & 🌱\nSecond line.\n\n2\n00:00:03,001 --> 00:00:05,551\nA quieter conclusion.\n",
  )
  let draft = o + "editable.json"
  v.run([edit, "import", new_srt, "6000", draft])
  let expected = at(read(draft), "cues")
  let originals = hashes([mp4, srt, new_srt, draft, metadata])
  let inspection = v.probe([exe, "inspect", mp4])
  let subtitles = rows(inspection, "inspection.tracks").filter(t => {
    t is { "kind": "subtitle", .. }
  })
  assert_eq(subtitles.length(), 1)
  assert_eq(num(subtitles[0], "index"), 3)
  assert_eq(str(subtitles[0], "language"), "zho")
  let preview = v.probe([
    exe, "preview", draft, mp4, "eng", "English captions 🌱",
  ])
  assert_true(
    preview is { "new_track": "append", "new_track_default": false, .. },
  )
  let bundle = o + "captioned MP4"
  let receipt = v.probe([
    exe, "attach", draft, mp4, "eng", "English captions 🌱", bundle,
  ])
  assert_true(
    receipt
    is {
      "verified_cues": 2,
      "added_track": {
        "index": 4,
        "language": "eng",
        "is_default": false,
        "forced": false,
        ..
      },
      ..
    },
  )
  assert_eq(str(receipt, "output_probe.chapters.1.tags.title"), "Detail 标题")
  v.verify_streams(mp4, bundle)
  let extracted = o + "extracted English"
  v.run([exe, "extract", bundle + "/media.mp4", "4", extracted])
  assert_eq(at(read(extracted + "/captions.json"), "cues"), expected)
  v.run([exe, "extract", bundle + "/media.mp4", "3", o + "extracted Chinese"])
  assert_eq(
    str(read(o + "extracted Chinese/captions.json"), "cues.0.text"),
    "字幕 & captions",
  )
  assert_true(
    @fs.read_file(extracted + "/captions.vtt").text().contains("&amp;"),
  )
  let edited = o + "corrected.json"
  v.run([
    edit,
    "set",
    extracted + "/captions.json",
    "2",
    "3001",
    "5551",
    "Corrected wording.",
    edited,
  ])
  v.run([
    exe,
    "attach",
    edited,
    mp4,
    "eng",
    "English corrected",
    o + "revised MP4",
  ])
  v.run([
    exe,
    "extract",
    o + "revised MP4/media.mp4",
    "4",
    o + "reopened correction",
  ])
  assert_eq(
    str(read(o + "reopened correction/captions.json"), "cues.1.text"),
    "Corrected wording.",
  )
  assert_eq(at(read(bundle + "/captions.json"), "cues"), expected)
  let mkv = o + "source.mkv"
  v.run([
    "ffmpeg", "-v", "error", "-nostdin", "-n", "-f", "lavfi", "-i", "testsrc2=size=160x90:rate=2:duration=6",
    "-i", srt, "-i", metadata, "-map", "0:v", "-map", "1:s", "-map_chapters", "2",
    "-c:v", "ffv1", "-threads", "1", "-c:s", "srt", "-metadata:s:s:0", "language=zho",
    "-t", "6", mkv,
  ])
  let mkv_bundle = o + "captioned MKV"
  v.run([exe, "attach", draft, mkv, "eng", "English captions 🌱", mkv_bundle])
  v.run([exe, "extract", mkv_bundle + "/media.mkv", "2", o + "extracted MKV"])
  assert_eq(at(read(o + "extracted MKV/captions.json"), "cues"), expected)
  v.verify_streams(mkv, mkv_bundle)
  let no_captions = o + "uncaptioned.mp4"
  v.run([
    "ffmpeg", "-v", "error", "-nostdin", "-n", "-i", mp4, "-map", "0:v", "-map",
    "0:a", "-map_chapters", "0", "-c", "copy", no_captions,
  ])
  let first_preview = v.probe([
    exe, "preview", draft, no_captions, "und", "Unlabelled captions",
  ])
  assert_true(
    first_preview
    is { "new_track_default": true, "new_track_forced": false, .. },
  )
  let first = o + "first captions"
  let first_receipt = v.probe([
    exe, "attach", draft, no_captions, "und", "Unlabelled captions", first,
  ])
  assert_true(
    first_receipt
    is {
      "added_track": {
        "language": "und",
        "is_default": true,
        "forced": false,
        ..
      },
      ..
    },
  )
  v.run([exe, "extract", first + "/media.mp4", "3", o + "first extracted"])
  assert_eq(at(read(o + "first extracted/captions.json"), "cues"), expected)
  let kept = digest(bundle + "/media.mp4")
  v.reject([exe, "attach", draft, mp4, "eng", "English", bundle])
  assert_eq(digest(bundle + "/media.mp4"), kept)
  dangling(o + "dangling")
  v.reject([exe, "attach", draft, mp4, "eng", "English", o + "dangling"])
  for index in ["0", "99"] {
    let dest = o + "wrong-stream-" + index
    v.reject([exe, "extract", mp4, index, dest])
    absent(dest)
  }
  let wrong = read(draft)
  put(wrong, "duration_ms", 7000)
  save(o + "wrong-duration.json", wrong)
  let overlap = read(draft)
  put(at(overlap, "cues.1"), "start_ms", 1000)
  save(o + "overlap.json", overlap)
  for
    item in [
      (o + "wrong-duration.json", "eng", "wrong duration"),
      (draft, "en", "wrong language"),
      (o + "overlap.json", "eng", "overlap"),
    ] {
    v.reject([exe, "attach", item.0, mp4, item.1, "English", o + item.2])
    absent(o + item.2)
  }
  unchanged(originals)
  v.summary("RESULT.json", {
    "status": "passed",
    "checks": [
      "Existing caption_edit import -> inspect/preview -> append selectable English MP4 captions",
      "Two audio languages, Chinese subtitle and chapters retained; all existing stream packet hashes identical",
      "Actual added MP4 track extracted by explicit index with exact Unicode, line breaks and millisecond timings",
      "Existing caption_edit correction -> new media version -> selected-track reopening",
      "Matroska subtitle append/extract with exact cues and unchanged FFV1/subrip packet payloads",
      "First MP4 caption track uses unknown language with its default disposition disclosed in preview",
      "MP4 video/audio fully decoded; inputs and earlier versions unchanged", "Existing/dangling destinations, wrong stream, mismatched duration, language and overlap refused",
    ],
    "commands": v.commands.length(),
    "source_files_sha256": originals,
  })
}
