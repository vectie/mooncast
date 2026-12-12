///|
test "section source remains read-only while the editable cut follows scene timing" {
  let board = parse_board(
    "{\"sections\":[{\"heading\":\"Demo\",\"paragraphs\":[\"A\",\"B\"]}],\"sources\":[\"page 7\"]}",
  )
  let changed = board.edit(EditScene(0, "narration", "C"))
  assert_eq(changed.scenes[0].original, "A\nB")
  assert_true(changed.scenes[0].reference.contains("page 7"))
  assert_eq(parse_board(Json(changed).stringify()), changed)
  let story = { ..Story::new(), board: changed, lengths: [6320], }
  assert_eq(story.assembly().conform()[0].text, "C")
  assert_eq(story.assembly().parts[0].end, 6320)
}
