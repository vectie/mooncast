///|
test "Client Review keeps playback and decisions bound to an open invitation" {
  let model = {
    ..initial_model(),
    connected: true,
    screen: Review,
    resource_title: "client_fixture_token",
    viewport_width: 375.0,
    viewport_height: 1600.0,
    resource: {
      "portal": {
        "status": "active",
        "scopes": ["master-read", "annotation-write", "delivery-decision"],
      },
      "project": { "title": "Fixture", "target_duration_seconds": 180 },
      "binding": {
        "master_sha256": "master",
        "build_id": "fixture-build",
        "build_digest": "build",
      },
      "review_master_url": "master",
      "decisions": [],
    },
  }
  let (frame, _) = workspace_frame(model, 375.0, 1600.0)
  guard frame
    .commands()
    .iter()
    .find_first(draw => draw is TextBlock(_, "Play episode master", _))
    is Some(TextBlock(play, _, _)) else {
    fail("Expected the episode master on the review surface")
  }
  assert_true(
    frame.hit(play.x + play.width / 2.0, play.y + play.height / 2.0)
    is Some(Play("/api/client/client_fixture_token/master")),
  )
  let (selected, _) = reduce(model, ChooseDecision("reject"))
  let (frame, _) = workspace_frame(selected, 375.0, 1600.0)
  guard frame
    .commands()
    .iter()
    .find_first(draw => draw is TextBlock(_, "Submit decision", _))
    is Some(TextBlock(submit, _, _)) else {
    fail("Expected an explicit decision submission")
  }
  assert_true(
    frame.hit(submit.x + submit.width / 2.0, submit.y + submit.height / 2.0)
    is None,
  )
  let closed = {
    ..model,
    resource: {
      "portal": property(model.resource, "portal"),
      "decisions": [{ "decision": "reject" }],
      "review_master_url": "master",
    },
  }
  let (frame, _) = workspace_frame(closed, 375.0, 1600.0)
  assert_false(
    frame
    .commands()
    .iter()
    .any(draw => draw is TextBlock(_, "Play episode master", _)),
  )
  let (_, effects) = reduce(closed, AddAnnotation)
  assert_true(effects.is_empty())
}
