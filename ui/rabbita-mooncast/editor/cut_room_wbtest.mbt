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
