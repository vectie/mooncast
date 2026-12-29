///|
test "speech starts after leading silence and excludes trailing silence" {
  let data = Bytes::makei(640 * 80, i => {
    if i >= 640 * 10 && i < 640 * 27 {
      1
    } else {
      0
    }
  })
  assert_eq(voice_spans(data), [(200, 540)])
  assert_eq(voice_spans(Bytes::make(640 * 30, 0)), [])
}
