///|
test "project selection rejects a response from an earlier selection" {
  let (first, _) = reduce(initial_model(), Connect("fixture"))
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
  let model = { ..initial_model(), screen: Review, review_author: "Reviewer", }
  let (pending, _) = reduce(model, Edited("invite", "client_fixture_token"))
  let (loaded, _) = reduce(
    pending,
    Reply(pending.request_id, 200, {
      "binding": { "master_sha256": "master", "build_digest": "build" },
      "portal": { "status": "active", "scopes": ["annotation-write"] },
    }),
  )
  let (loaded, _) = reduce(loaded, Edited("annotation", "Check mix"))
  let (loaded, _) = reduce(loaded, Edited("timecode", "3.5"))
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

///|
test "client decisions require deliberate confirmation and close the exact build" {
  let model = {
    ..initial_model(),
    screen: Review,
    resource_title: "client_fixture_token",
    resource: {
      "portal": {
        "portal_id": "portal",
        "status": "active",
        "scopes": ["delivery-decision"],
      },
      "binding": { "master_sha256": "master", "build_digest": "build" },
      "decisions": [],
    },
  }
  let (chosen, _) = reduce(model, ChooseDecision("reject"))
  let (named, _) = reduce(chosen, Edited("decision-actor", "Reviewer"))
  let (draft, _) = reduce(named, Edited("decision-note", "Wrong ending"))
  let (_, effects) = reduce(draft, SubmitDecision)
  assert_true(effects.is_empty())
  let (confirmed, _) = reduce(draft, ConfirmDecision)
  let (pending, effects) = reduce(confirmed, SubmitDecision)
  guard effects
    is [Request(id, "POST", "/api/client/client_fixture_token/decision", body)] else {
    fail("Expected a decision for this invitation")
  }
  assert_eq(text_value(body, "expected_master_sha256"), "master")
  assert_eq(text_value(body, "expected_build_digest"), "build")
  assert_true(property(body, "human_confirmed") is True)
  let (closed, _) = reduce(
    pending,
    Reply(id, 200, {
      "portal_id": "portal",
      "master_sha256": "master",
      "build_digest": "build",
      "decision": "reject",
    }),
  )
  assert_false(review_can_decide(closed.resource))
}

///|
test "creative revisions and approvals target the exact saved artifact" {
  let model = {
    ..initial_model(),
    screen: Creative,
    selected: "fixture",
    project: {
      "id": "fixture",
      "revision": 5,
      "bible": {
        "artifact_type": "ip-bible",
        "version": 2,
        "digest": "digest-v2",
        "content": { "title": "Old" },
      },
    },
  }
  let (selected, _) = reduce(model, InspectArtifact("bible"))
  let (named, _) = reduce(selected, Edited("artifact-actor", "Producer"))
  let (draft, _) = reduce(
    named,
    Edited("artifact-content", "{\"title\":\"New\"}"),
  )
  let (pending, effects) = reduce(draft, ReviseArtifact)
  guard effects
    is [
      Request(
        id,
        "POST",
        "/api/v2/projects/fixture/creative/ip-bible/revise",
        body,
      ),
    ] else {
    fail("Expected a governed creative revision")
  }
  assert_eq(number(body, "expected_project_revision"), 5.0)
  assert_eq(number(body, "expected_artifact_version"), 2.0)
  assert_eq(text_value(body, "expected_artifact_digest"), "digest-v2")
  let (saved, _) = reduce(
    pending,
    Reply(id, 200, {
      "project": {
        "id": "fixture",
        "revision": 6,
        "bible": {
          "artifact_type": "ip-bible",
          "version": 3,
          "digest": "digest-v3",
          "content": { "title": "New" },
        },
      },
    }),
  )
  let (named, _) = reduce(saved, Edited("artifact-role", "producer"))
  let (_, effects) = reduce(named, DecideArtifact("approve"))
  assert_true(effects.is_empty())
  let (confirmed, _) = reduce(named, ConfirmCreativeDecision)
  let (_, effects) = reduce(confirmed, DecideArtifact("approve"))
  guard effects
    is [
      Request(
        _,
        "POST",
        "/api/v2/projects/fixture/creative/ip-bible/decision",
        body,
      ),
    ] else {
    fail("Expected a decision on the updated artifact")
  }
  assert_eq(text_value(body, "expected_artifact_digest"), "digest-v3")
}

///|
test "editor exports bind the existing timeline range, format, and revision" {
  let model = {
    ..initial_model(),
    resource_title: "fixture",
    screen: Editor,
    client_id: "fixture-client",
    resource: {
      "project_id": "fixture",
      "revision": 5,
      "snapshot": {
        "timeline": {
          "output": {
            "width": 1080,
            "height": 1920,
            "fps": { "numerator": 25, "denominator": 1 },
          },
          "tracks": [
            { "clips": [{ "start_tick": 2000, "duration_ticks": 3000 }] },
          ],
        },
      },
    },
  }
  let (ready, _) = reduce(model, OpenExport)
  let (pending, effects) = reduce(ready, StartExport)
  guard effects
    is [Request(id, "POST", "/api/editor/projects/fixture/exports", body)] else {
    fail("Expected the revision-bound production export")
  }
  let contract = property(body, "export")
  assert_eq(number(contract, "expected_editor_revision"), 5.0)
  assert_eq(number(property(contract, "range"), "duration_ticks"), 5000.0)
  assert_eq(number(property(contract, "spec"), "height"), 1920.0)
  assert_eq(
    text_value(body, "idempotency_key"),
    text_value(contract, "request_id"),
  )
  let (next, _) = reduce(
    pending,
    Reply(id, 201, {
      "project_id": "other",
      "job_id": ready.export_id,
      "state": "succeeded",
    }),
  )
  assert_true(next.export_receipt is Null)
}

///|
test "splitting an editor clip uses timeline ticks and the loaded revision" {
  let resource : Json = {
    "project_id": "fixture",
    "revision": 3,
    "snapshot": {
      "timeline": {
        "timebase": { "ticks_per_second": 1000 },
        "tracks": [
          {
            "track_id": "picture",
            "clips": [
              {
                "clip_id": "shot",
                "start_tick": 2000,
                "duration_ticks": 3000,
                "source_in_tick": 0,
                "source_out_tick": 3000,
              },
            ],
          },
        ],
      },
    },
  }
  let (selected, _) = reduce(
    {
      ..initial_model(),
      client_id: "fixture-client",
      screen: Editor,
      resource_title: "fixture",
      resource,
    },
    ChooseClip("shot"),
  )
  let (pending, effects) = reduce(selected, EditTimeline("split"))
  guard effects
    is [Request(id, "POST", "/api/editor/projects/fixture/commands", body)] else {
    fail("Expected a split request")
  }
  assert_eq(number(body, "expected_revision"), 3.0)
  let payload = property(property(body, "command"), "payload")
  assert_eq(number(payload, "split_tick"), 3500.0)
  let key = text_value(body, "idempotency_key")
  let (stale, _) = reduce(pending, Reply(id, 200, resource))
  assert_true(stale.edit_undo.is_empty())
  let (saved, _) = reduce(
    pending,
    Reply(id, 200, { "project_id": "fixture", "revision": 4 }),
  )
  let (_, effects) = reduce(saved, EditTimeline("undo"))
  guard effects is [Request(_, "POST", _, body)] else {
    fail("Expected an undo request")
  }
  assert_eq(number(body, "expected_revision"), 4.0)
  assert_eq(
    text_value(
      property(property(body, "command"), "payload"),
      "target_command_id",
    ),
    "http:" + key,
  )
}
