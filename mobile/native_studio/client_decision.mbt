///|
priv struct ReviewDecision {
  kind : String
  actor : String
  note : String
  confirmed : Bool
  submitted : Bool
}

///|
fn new_review_decision() -> ReviewDecision {
  { kind: "", actor: "", note: "", confirmed: false, submitted: false, }
}

///|
fn decision_label(kind : String) -> String {
  match kind {
    "accept" => "Accept exact build"
    "request-revision" => "Request changes"
    "reject" => "Reject build"
    _ => ""
  }
}

///|
fn decision_status(kind : String) -> String {
  match kind {
    "accept" => "Build accepted."
    "request-revision" => "Changes requested. This review is closed."
    "reject" => "Build rejected. This review is closed."
    _ => ""
  }
}

///|
fn review_has_scope(resource : Json, scope : String) -> Bool {
  let portal = property(resource, "portal")
  text_value(portal, "status") == "active" &&
  items(property(portal, "scopes")).any(item => item == Json::string(scope))
}

///|
fn review_can_decide(resource : Json) -> Bool {
  review_has_scope(resource, "delivery-decision") &&
  items(property(resource, "decisions")).is_empty()
}

///|
fn decision_ready(draft : ReviewDecision) -> Bool {
  decision_label(draft.kind) != "" &&
  draft.actor.trim() != "" &&
  (draft.kind == "accept" || draft.note.trim() != "") &&
  draft.confirmed
}

///|
fn submit_review_decision(model : Model) -> (Model, Array[Effect]) {
  guard model.screen == Review && review_can_decide(model.resource) else {
    return (model, [])
  }
  let draft = model.review_decision
  let actor = draft.actor.trim().to_owned()
  let note = draft.note.trim().to_owned()
  guard decision_ready(draft) else {
    return (
      {
        ..model,
        notice: "Choose a decision, provide the authorized name and any required note, and confirm.",
      },
      [],
    )
  }
  let binding = property(model.resource, "binding")
  let master = text_value(binding, "master_sha256")
  let build = text_value(binding, "build_digest")
  guard master != "" && build != "" else { return (model, []) }
  let id = model.request_id + 1
  let body : Json = {
    "expected_master_sha256": master,
    "expected_build_digest": build,
    "human_confirmed": true,
    "actor": actor,
    "note": note,
    "decision": draft.kind,
  }
  (
    {
      ..model,
      request_id: id,
      pending_write: Some(id),
      review_decision: { ..draft, confirmed: false, submitted: true, },
      notice: "Saving the client decision…",
    },
    [
      Request(
        id,
        "POST",
        "/api/client/" + model.resource_title + "/decision",
        body,
      ),
    ],
  )
}

///|
fn finish_review_write(
  model : Model,
  response : Json,
) -> (Model, Array[Effect]) {
  let path = "/api/client/" + model.resource_title
  if !model.review_decision.submitted {
    let (next, effects) = load_page({ ..model, review_note: "", }, path)
    return ({ ..next, notice: "Annotation recorded.", }, effects)
  }
  let binding = property(model.resource, "binding")
  let kind = model.review_decision.kind
  let next = { ..model, review_decision: new_review_decision(), scroll: 0.0, }
  guard text_value(response, "portal_id") ==
    text_value(property(model.resource, "portal"), "portal_id") &&
    text_value(response, "master_sha256") ==
    text_value(binding, "master_sha256") &&
    text_value(response, "build_digest") == text_value(binding, "build_digest") &&
    text_value(response, "decision") == kind else {
    let (next, effects) = load_page(next, path)
    return (
      { ..next, notice: "The decision receipt could not be verified.", },
      effects,
    )
  }
  let resource = match next.resource {
    Object(fields) => {
      let updated = fields.copy()
      updated["decisions"] = Json::array([response])
      Json::object(updated)
    }
    other => other
  }
  let next = { ..next, resource, notice: "", }
  if kind == "accept" {
    let (next, effects) = load_page(next, path)
    ({ ..next, notice: decision_status(kind), }, effects)
  } else {
    (next, [])
  }
}

///|
fn Ui::client_decision(self : Ui, column : @loppia.Rect, model : Model) -> Unit {
  guard review_can_decide(model.resource) else { return }
  let top = self.y
  let index = self.commands.length()
  let inner = inset_column(column, 14.0)
  let pending = model.pending_write is Some(_) || model.pending_page is Some(_)
  self.y += 14.0
  self.flow_text(inner, "Delivery decision", Heading)
  let policy = property(model.resource, "revision_policy")
  if policy is Object(_) {
    let remaining = number(policy, "remaining").to_int()
    let maximum = number(policy, "maximum").to_int()
    self.y += 4.0
    self.flow_text(
      inner,
      "\{remaining} of \{maximum} revision rounds remain.",
      Body,
      color=muted_color,
    )
  }
  self.y += 8.0
  let draft = model.review_decision
  for kind in ["accept", "request-revision", "reject"] {
    let selected = draft.kind == kind
    self.flow_action(
      inner,
      decision_label(kind),
      ChooseDecision(kind),
      state=if pending {
        Disabled
      } else if selected {
        Selected
      } else {
        Enabled
      },
      icon?=if selected { Some(check_icon) } else { None },
    )
  }
  if draft.kind != "" {
    self.y += 8.0
    self.input_field(
      inner,
      "decision-actor",
      "Authorized decision maker",
      draft.actor,
      placeholder="Enter name",
      disabled=pending,
    )
    let note_label = if draft.kind == "accept" {
      "Decision note (optional)"
    } else {
      "Decision note (required)"
    }
    self.input_field(
      inner,
      "decision-note",
      note_label,
      draft.note,
      placeholder="Enter a note",
      disabled=pending,
    )
    self.flow_action(
      inner,
      if draft.confirmed {
        "Authority confirmed"
      } else {
        "I am authorized to decide"
      },
      ConfirmDecision,
      state=if pending {
        Disabled
      } else if draft.confirmed {
        Selected
      } else {
        Enabled
      },
      icon?=if draft.confirmed { Some(check_icon) } else { None },
    )
    let ready = decision_ready(draft)
    self.flow_action(
      inner,
      "Submit decision",
      SubmitDecision,
      variant=Filled,
      state=action_state(pending || !ready),
    )
  }
  self.y += 8.0
  self.panel_behind(index, bounds(column.x, top, column.width, self.y - top))
}
