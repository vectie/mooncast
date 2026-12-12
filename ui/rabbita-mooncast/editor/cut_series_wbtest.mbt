///|
test "next episode inherits preset but not media, private feedback or decisions" {
  let d = CutRoom::new().draft.append(7000, 8000, note="private").append(0, 500)
  let v : CutVersion = {
    url: "private.mp4",
    shape: "square",
    draft: d,
    notes: [],
    accepted: true,
  }
  let preset = v.preset("Talk")
  assert_false(Json(preset).stringify().contains("private"))
  assert_false(Json(preset).stringify().contains("accepted"))
  let ranges = preset.plan(1200, 4000)
  assert_eq(ranges.map(r => r.start), [1200, 2200])
  assert_eq(ranges[1].end, 2700)
  assert_true(preset.plan(1200, 2699).is_empty())
}
