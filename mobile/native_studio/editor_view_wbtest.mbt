///|
test "Cut Editor shows usable clip navigation and keeps unavailable history inert" {
  let resource : Json = {
    "project_id": "fixture",
    "revision": 3,
    "snapshot": {
      "timeline": {
        "timebase": { "ticks_per_second": 1000 },
        "tracks": [
          {
            "track_id": "picture",
            "kind": "video",
            "clips": [
              { "clip_id": "short", "start_tick": 0, "duration_ticks": 100 },
              { "clip_id": "long", "start_tick": 100, "duration_ticks": 9000 },
            ],
          },
        ],
      },
    },
  }
  let model = {
    ..initial_model(),
    connected: true,
    screen: Editor,
    resource_title: "fixture",
    resource,
  }
  for width in [320.0, 800.0] {
    let (frame, _) = workspace_frame(model, width, 900.0)
    guard frame
      .commands()
      .iter()
      .find_first(draw => draw is TextBlock(_, "Select first clip", _))
      is Some(TextBlock(button, _, _)) else {
      fail("Expected a full-size way to select a short clip")
    }
    assert_true(
      frame.hit(button.x + button.width / 2.0, button.y + button.height / 2.0)
      is Some(ChooseClip("short")),
    )
    let (selected, _) = reduce(model, ChooseClip("short"))
    let (selected_frame, _) = workspace_frame(selected, width, 900.0)
    guard selected_frame
      .commands()
      .iter()
      .find_first(draw => draw is TextBlock(_, "Next", _))
      is Some(TextBlock(next, _, _)) else {
      fail("Expected a full-size way to select the next clip")
    }
    assert_true(
      selected_frame.hit(next.x + next.width / 2.0, next.y + next.height / 2.0)
      is Some(ChooseClip("long")),
    )
    guard frame
      .commands()
      .iter()
      .find_first(draw => draw is TextBlock(_, "Undo", _))
      is Some(TextBlock(undo, _, _)) else {
      fail("Expected the disabled history control")
    }
    assert_true(
      frame.hit(undo.x + undo.width / 2.0, undo.y + undo.height / 2.0) is None,
    )
  }
}
