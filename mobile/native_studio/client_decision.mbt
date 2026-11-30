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
fn submit_review_decision(model : Model) -> (Model, Array[Effect]) {
  guard model.screen == Review && review_can_decide(model.resource) else {
    return (model, [])
  }
  let draft = model.review_decision
  let actor = draft.actor.trim().to_owned()
  let note = draft.note.trim().to_owned()
  guard decision_label(draft.kind) != "" &&
    actor != "" &&
    (draft.kind == "accept" || note != "") &&
    draft.confirmed else {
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
fn Ui::client_decision(self : Ui, model : Model) -> Unit {
  let decisions = items(property(model.resource, "decisions"))
  if decisions.last() is Some(receipt) {
    self.paragraph(decision_status(text_value(receipt, "decision")))
    return
  }
  guard review_can_decide(model.resource) else { return }
  self.heading("Delivery decision")
  let draft = model.review_decision
  for kind in ["accept", "request-revision", "reject"] {
    self.row(
      decision_label(kind),
      ChooseDecision(kind),
      primary=draft.kind == kind,
    )
  }
  if draft.kind != "" && model.pending_write is None {
    self.row(
      if draft.actor == "" {
        "Authorized decision maker"
      } else {
        draft.actor
      },
      Edit("decision-actor", "Authorized decision maker", draft.actor),
    )
    let placeholder = if draft.kind == "accept" {
      "Decision note (optional)"
    } else {
      "Decision note"
    }
    self.row(
      if draft.note == "" {
        placeholder
      } else {
        draft.note
      },
      Edit("decision-note", placeholder, draft.note),
    )
    self.row(
      (if draft.confirmed { "✓ " } else { "" }) + "I am authorized to decide",
      ConfirmDecision,
    )
    self.row("Submit decision", SubmitDecision, primary=true)
  }
}
