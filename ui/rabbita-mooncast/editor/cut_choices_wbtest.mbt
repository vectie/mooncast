///|
test "context restores the omitted condition and replaces only unlocked occurrences" {
  let cues = parse_lines(
    "0\t1\tOnly in the lab\n1\t2\tA result\n3\t4\tAnother result\n5\t6\tNot in the field",
    6100,
  )
  let room = CutRoom::new()
    .edit(LinesLoaded("", Ok(cues)))
    .edit(TakeLine(cues[3]))
    .edit(LockPart(0))
    .edit(TakeLine(cues[1]))
  let choices = room.draft.choices("result")
  assert_eq(choices[0].ranges.length(), 2)
  assert_eq(choices[1].ranges.length(), 1)
  assert_eq(choices[1].ranges[0].start, 0)
  assert_eq(choices[1].ranges[0].end, 6000)
  let changed = room.edit(UseChoice(choices[1].ranges, true))
  assert_eq(changed.draft.parts[0], room.draft.parts[0])
  assert_eq(changed.edit(UndoCut).draft, room.draft)
  assert_true(room.draft.choices("not found").is_empty())
}
