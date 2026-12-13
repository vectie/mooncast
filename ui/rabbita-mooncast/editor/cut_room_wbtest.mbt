///|
test "occurrence identity, undo and durable source time" {
  let r = CutRoom::new()
  let edit = r
    .commit_edit(r.draft.append(7200000, 7202100).append(500, 2000))
    .edit(RepeatPart(0))
  assert_eq(edit.draft.parts.map(p => p.id), [1, 2, 3])
  let saved : Assembly = @json.from_json(
    @json.parse(Json(edit.draft).stringify()),
  )
  assert_eq(film_time(saved.parts[2].start), "02:00:00.000")
  assert_eq(edit.edit(MovePart(2, 0)).edit(UndoCut).draft, saved)
  assert_eq(
    edit.edit(DragPart(Some(2))).edit(DropPart(0)).draft.parts.map(p => p.id),
    [3, 1, 2],
  )
  assert_eq(edit.edit(RemovePart(2)).draft.parts.length(), 2)
}

///|
test "saved Player drafts preserve the frame and remain compatible with assembly-only drafts" {
  let lines = parse_lines("0.5\t2\tA", 3000)
  let room = CutRoom::new()
    .edit(LinesLoaded("", Ok(lines)))
    .edit(TakeLine(lines[0]))
    .edit(RepeatPart(0))
    .edit(Override(1, 1, "A again"))
  let legacy = Json(room.draft).stringify()
  assert_eq(decode_draft(legacy), (room.draft, "source"))
  for shape in ["square", "portrait", "wide", "source"] {
    let edited = room.edit(Shape(shape))
    let saved = edited.encode_draft()
    assert_eq(decode_draft(saved), (room.draft, shape))
    let assembly : Assembly = @json.from_json(@json.parse(saved))
    assert_eq(assembly, room.draft)
    assert_eq(edited.edit(Shape(shape)).history, edited.history)
  }
  let reset = room.edit(Shape("square")).edit(Shape("source"))
  assert_eq(decode_draft(reset.encode_draft()), (room.draft, "source"))
  assert_eq(
    decode_draft(reset.edit(UndoCut).encode_draft()),
    (room.draft, "square"),
  )
}
