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
