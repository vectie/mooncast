///|
test "notes on the second B have their own position, version and decision" {
  let d = CutRoom::new().draft
    .append(7000, 8000)
    .append(0, 500)
    .append(7000, 8000)
  let first : CutVersion = {
    draft: d,
    url: "wide",
    shape: "wide",
    accepted: true,
    notes: [],
  }
  let next = first.annotate(1500, "Check this name")
  assert_eq(next.notes[0].occurrence, 3)
  assert_eq(next.notes[0].source_ms, 7000)
  assert_false(next.accepted)
  assert_true(first.accepted)
  assert_true(first.notes.is_empty())
  let room = { ..CutRoom::new(), versions: [next], output: next.url, }
  assert_false(room.edit(AcceptCut).versions[0].accepted)
  assert_eq(room.edit(RestoreCut).shape, "wide")
  assert_eq(room.edit(RestoreCut).edit(UndoCut).shape, "source")
}

///|
test "a frame-only change is an edit, and the old version can restore its frame" {
  let version : CutVersion = {
    url: "/api/player/cuts/square01",
    draft: CutRoom::new().draft.append(1000, 3000),
    shape: "square",
    notes: [],
    accepted: true,
  }
  let room = {
    ..CutRoom::new(),
    draft: version.draft,
    shape: version.shape,
    versions: [version],
    output: version.url,
  }
  let (_, changed) = update_cut(_ => @rabbita.none, Shape("portrait"), {
    ..initial_model(),
    room,
  })
  assert_eq(changed.room.output, "")
  assert_eq(changed.room.edit(UndoCut).shape, "square")
  let selected = changed.room.edit(SelectVersion(version.url))
  let panel = review_panel(_ => @rabbita.none, selected).render_to_string()
  assert_true(panel.contains("Restore this edit"))
  let restored = selected.edit(RestoreCut)
  assert_eq(restored.shape, "square")
  assert_eq(restored.draft, version.draft)
  assert_eq(restored.versions, [version])
  assert_eq(restored.edit(UndoCut).shape, "portrait")
  assert_false(
    review_panel(_ => @rabbita.none, restored)
    .render_to_string()
    .contains("Restore this edit"),
  )
}
