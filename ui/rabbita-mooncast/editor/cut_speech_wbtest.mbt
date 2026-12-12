///|
test "resume beyond two hours retains reviewed text and separates missing windows" {
  let d = CutRoom::new().draft
  let pass = SpeechPass::begin(7198000, 7215000, "qwen", "zh")
  let a = { ..d, speech: Some(pass), }.heard(7198000, 7206000, "one", "一")
  let b : Assembly = @json.from_json(@json.parse(Json(a).stringify()))
  let c = b
    .heard(7206000, 7214000, "", "")
    .heard(7214000, 7215000, "two", "二")
  assert_eq(c.speech.unwrap().blanks, [7206000])
  assert_eq(c.cues.last().unwrap().end, 7215000)
  let checked = { ..c, speech: Some(pass), }.heard(
    7198000, 7206000, "other", "另",
  )
  assert_eq(checked.cues, c.cues)
  assert_eq(checked.speech.unwrap().suggestions.length(), 1)
  assert_eq(checked.heard(7198000, 7206000, "duplicate", ""), checked)
}
