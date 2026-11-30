///|
test "project selection rejects a response from an earlier selection" {
  let (first, _) = reduce(initial_model(), Connect)
  let (loaded, _) = reduce(
    first,
    Reply(first.request_id, 200, {
      "projects": [{ "project_id": "a", "title": "First" }],
    }),
  )
  let (second, _) = reduce(loaded, Select("b"))
  let (stale, _) = reduce(second, Reply(loaded.request_id, 200, { "id": "a" }))
  assert_eq(stale.selected, "b")
  assert_true(stale.project is Null)
  let (ready, _) = reduce(stale, Reply(second.request_id, 200, { "id": "b" }))
  assert_eq(text_value(ready.project, "id"), "b")
}

///|
test "project creation uses Mooncast's governed request and clears rights for the next draft" {
  let draft = {
    ..new_draft(),
    id: "fixture",
    title: "Fixture",
    channels: "review-only, douyin",
    rights: true,
  }
  let (pending, effects) = reduce(
    { ..initial_model(), screen: Create, draft, },
    CreateProject,
  )
  guard effects is [Request(id, "POST", "/api/v2/projects", body)] else {
    fail("Expected a governed project request")
  }
  assert_true(property(body, "rights_confirmed") is True)
  assert_eq(property(body, "channels"), ["review-only", "douyin"])
  let (saved, _) = reduce(
    pending,
    Reply(id, 201, { "id": "fixture", "title": "Fixture" }),
  )
  assert_true(saved.screen is Creative)
  assert_false(saved.draft.rights)
}

///|
test "client annotations are bound to the returned master and build" {
  let model = {
    ..initial_model(),
    review_author: "Reviewer",
    review_note: "Check mix",
    review_time: "3.5",
  }
  let (pending, _) = reduce(model, Edited("invite", "client_fixture_token"))
  let (loaded, _) = reduce(
    pending,
    Reply(pending.request_id, 200, {
      "binding": { "master_sha256": "master", "build_digest": "build" },
    }),
  )
  let (_, effects) = reduce(loaded, AddAnnotation)
  guard effects
    is [
      Request(_, "POST", "/api/client/client_fixture_token/annotations", body),
    ] else {
    fail("Expected an annotation")
  }
  assert_eq(text_value(body, "expected_master_sha256"), "master")
  assert_eq(text_value(body, "expected_build_digest"), "build")
  assert_eq(number(body, "timecode_seconds"), 3.5)
}
