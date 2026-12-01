///|
test "the Overview next action is visible and opens evidence for the earliest unfinished gate" {
  let model = {
    ..initial_model(),
    connected: true,
    selected: "fixture",
    project: {
      "id": "fixture",
      "title": "A long production title that will wrap",
      "objective": "Deliver an episode with approved production evidence.",
      "stage": "draft",
      "gates": {
        "G0": {
          "name": "Qualified scenario",
          "status": "pending",
          "ready": false,
        },
        "G1": { "name": "Rights and IP bible", "status": "passed" },
      },
    },
  }
  for (width, height) in [(320.0, 660.0), (780.0, 400.0)] {
    let (frame, _) = workspace_frame(model, width, height)
    let label = frame
      .commands()
      .iter()
      .find_first(command => command is TextBlock(_, "Review qualification", _))
    guard label is Some(TextBlock(rect, _, _)) else {
      fail("Expected the next action in the first viewport")
    }
    guard frame.hit(rect.x + rect.width / 2.0, rect.y + rect.height / 2.0)
      is Some(InspectGate("G0")) else {
      fail("Expected the visible action to open G0 evidence")
    }
  }
  let (details, effects) = reduce(model, InspectGate("G0"))
  assert_true(details.screen is Gate)
  assert_eq(details.overview_gate, "G0")
  assert_true(effects.is_empty())
  let (back, _) = reduce(details, Back)
  assert_true(back.screen is Overview)
  assert_eq(back.selected, "fixture")
}

///|
test "empty Overview provides creation and preserves editor and review access" {
  let (frame, _) = workspace_frame(
    { ..initial_model(), connected: true, },
    375.0,
    700.0,
  )
  for title in ["Start episode", "Cut Editor", "Client Review"] {
    assert_true(
      frame
      .commands()
      .iter()
      .any(command => command is TextBlock(_, text, _) && text == title),
    )
  }
}
