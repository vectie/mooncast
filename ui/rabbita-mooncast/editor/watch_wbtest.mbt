///|
test "continuous timeline uses half open intervals and source time" {
  assert_eq(queue_at([12000, 7000], 11999), Some((0, 11999)))
  assert_eq(queue_at([12000, 7000], 12000), Some((1, 0)))
  assert_eq(queue_at([7000, 12000], 12000), Some((1, 5000)))
  assert_eq(queue_at([0, 12000], 12000), None)
  assert_false(watch_shortcut("backspace", false))
  assert_true(watch_shortcut("backspace", true))
}

///|
test "frame navigation respects probed fractional and integer rates" {
  let meta : Json = {
    "streams": [{ "codec_type": "video", "avg_frame_rate": "25/1" }],
  }
  assert_eq(frame_target(meta, 2000, true), 2040)
  assert_eq(frame_target(meta, 2040, false), 2000)
  assert_eq(frame_target(meta, 0, false), 0)
  assert_eq(
    source_fps({
      "streams": [{ "codec_type": "video", "avg_frame_rate": "0/0" }],
    }),
    None,
  )
}

///|
test "sidecars match full basename and sparse live windows preserve corrections" {
  assert_true(subtitle_pair("night.part.2.MP4", "night.part.2.srt"))
  assert_false(subtitle_pair("night.mp4", "night-alt.srt"))
  let live = live_window(
    live_window([], "1:0:4", "First", "一"),
    "1:8:12",
    "Third",
    "三",
  )
  let merged = merge_live(
    [{ id: 5, start: 100, end: 2000, text: "Corrected", translation: "", }],
    live,
  )
  assert_eq(merged.length(), 2)
  assert_eq(merged[0].text, "Corrected")
  assert_eq(merged[1].start, 8000)
  assert_eq(merged[1].id, 6)
  assert_eq(merged[1].translation, "三")
}

///|
test "portable notes keep the source, translation, note and original clock" {
  let p : Moment = {
    key: "file:abc",
    name: "clip.mp4",
    start: 1250,
    end: 3456,
    duration: 6000,
    note: "Intro",
    still: "",
    lines: [
      { id: 1, start: 1200, end: 3300, text: "Hello", translation: "你好", },
    ],
  }
  assert_true(p.matches("你好"))
  assert_true(p.matches("INTRO"))
  assert_true(moments_text([p], false).contains("file:abc"))
  let srt = moments_text([p], true)
  assert_true(srt.contains("00:00:01,250 --> 00:00:03,456"))
  assert_true(srt.contains("你好"))
}

///|
test "reel conforms trimmed lines on each occurrence including repeats" {
  let p : Moment = {
    key: "file:abc",
    name: "clip.mp4",
    start: 1200,
    end: 2500,
    duration: 6000,
    note: "",
    still: "",
    lines: [
      { id: 1, start: 1000, end: 3300, text: "Hello", translation: "你好", },
    ],
  }
  let cues = reel_lines([p, p])
  assert_eq(cues[0].start, 0)
  assert_eq(cues[0].end, 1300)
  assert_eq(cues[1].start, 1300)
  assert_eq(cues[1].end, 2600)
  assert_eq(cues[1].translation, "你好")
}

///|
test "director only uses real excerpts, deduplicates overlap and fits the requested budget" {
  let p : Moment = {
    key: "file:a",
    name: "night.mp4",
    start: 0,
    end: 2500,
    duration: 6000,
    note: "Moon walk",
    still: "",
    lines: [
      { id: 1, start: 0, end: 2000, text: "Hello", translation: "你好", },
    ],
  }
  let q = { ..p, start: 2400, end: 4500, lines: [], }
  let next = { ..q, start: 2500, end: 4500, }
  let clips = [p, q, next, { ..p, key: "file:b", }]
  let ranked = director_choices(
    {
      "choices": [
        { "id": 99, "reason": "invented" },
        { "id": 0, "reason": "opening" },
        { "id": 1, "reason": "overlap" },
        { "id": 3, "reason": "duplicate" },
        { "id": 2, "reason": "second" },
      ],
    },
    clips,
  )
  assert_eq(ranked.length(), 4)
  assert_eq(director_limit(ranked, 4499).length(), 1)
  assert_eq(director_limit(ranked, 4500).length(), 2)
  assert_eq(ranked_candidates(clips, "你好")[0].1, "你好")
}
