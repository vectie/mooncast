///|
test "B A B clips boundary text; a local override survives source correction" {
  let lines = parse_lines(
    "1\n00:00:00,000 --> 00:00:02,000\nA\n\n2\n02:00:00,000 --> 02:00:01,000\nB",
    7300000,
  )
  let r = CutRoom::new()
    .edit(LinesLoaded("", Ok(lines)))
    .edit(TakeLine(lines[1]))
    .edit(TakeLine(lines[0]))
    .edit(RepeatPart(0))
  let d = r.edit(Override(0, 2, "local")).edit(Correct(2, "source", false)).draft
  let output = d.conform()
  assert_eq(output.map(c => c.start), [0, 1000, 3000])
  assert_eq(output.map(c => c.text), ["local", "A", "source"])
  assert_eq(parse_lines(subtitles(output, true), 4000).length(), 3)
  assert_eq(
    parse_lines(subtitles(output, false), 4000).last().unwrap().end,
    4000,
  )
}

///|
test "long captions, whisper and regions" {
  let many = Array::makei(5100, i => LineCue::{
    id: i + 1,
    start: i * 1500,
    end: i * 1500 + 1200,
    text: "abc",
    translation: "字",
  })
  let srt = subtitles(many, false)
  assert_eq(parse_lines(srt, 8000000).length(), 5100)
  assert_eq(parse_lines("start\tend\ttext\n200\t520\tok", 600)[0].start, 200)
  assert_eq(parse_lines("0.2\t0.52\tok", 600)[0].end, 520)
  assert_eq(
    parse_lines(
      "{\"segments\":[{\"start\":0,\"end\":0.5,\"text\":\"hi\"}]}", 600,
    )[0].end,
    500,
  )
}

///|
test "select a continuous range, correct terminology and undo without disturbing unrelated translations" {
  let lines = parse_lines("0\t1\tMoon\n2\t3\tSun", 3000)
  let r = CutRoom::new()
    .edit(LinesLoaded("", Ok(lines)))
    .edit(Correct(1, "月", true))
    .edit(Correct(2, "日", true))
  let edit = r.edit(StartRange(lines[0])).edit(EndRange(lines[1]))
  assert_eq(edit.draft.parts.length(), 1)
  assert_eq(edit.draft.parts[0].end, 3000)
  let corrected = edit
    .edit(FindLine("Moon"))
    .edit(ReplaceWith("Earth"))
    .edit(ReplaceTerms)
  assert_eq(corrected.draft.cues.map(c => c.translation), ["", "日"])
  assert_eq(corrected.edit(UndoCut).draft, edit.draft)
}
