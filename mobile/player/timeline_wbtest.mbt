///|
test "show decoded peaks around the center line and clamp the playhead" {
  let initial = { peaks: b"", progress: 0.0 }
  let state = initial.update(Peaks(b"\x00\xff")).update(Progress(2.0))
  assert_eq(state.progress, 1.0)
  assert_eq(state.update(Progress(-2.0)).progress, 0.0)
  let frame = draw(state).layout(width=360.0, height=64.0).commands()
  inspect(frame.length(), content="6")
  match frame[4] {
    Fill(rect, color) => {
      assert_eq(rect.height, 56.0)
      assert_eq(color, 0xFF73E7C5U)
    }
    _ => fail("Expected an amplitude bar")
  }
  match frame[5] {
    Fill(rect, _) => assert_eq(rect.x, 358.0)
    _ => fail("Expected the playhead")
  }
}
