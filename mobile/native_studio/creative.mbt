///|
let creative_artifacts : Array[(String, String)] = [
  ("brief", "Brief"),
  ("rights", "Rights ledger"),
  ("bible", "IP bible"),
  ("script", "Script"),
  ("claims_ledger", "Claims ledger"),
  ("storyboard", "Storyboard"),
  ("animatic", "Animatic"),
]

///|
priv struct CreativeDraft {
  key : String
  content : String
  actor : String
  role : String
  note : String
  confirmed : Bool
}

///|
fn artifact_draft(project : Json, key : String) -> CreativeDraft? {
  let details = property(project, key)
  guard details is Object(_) else { return None }
  Some({
    key,
    content: property(details, "content").stringify(),
    actor: "",
    role: "",
    note: "",
    confirmed: false,
  })
}

///|
fn CreativeDraft::change(
  self : CreativeDraft,
  key : String,
  value : String,
) -> CreativeDraft {
  let draft = { ..self, confirmed: false, }
  match key {
    "artifact-content" => { ..draft, content: value, }
    "artifact-actor" => { ..draft, actor: value, }
    "artifact-role" => { ..draft, role: value, }
    _ => { ..draft, note: value, }
  }
}

///|
fn write_creative(model : Model, action : String) -> (Model, Array[Effect]) {
  guard model.screen == Creative && model.creative_draft is Some(draft) else {
    return (model, [])
  }
  let details = property(model.project, draft.key)
  let artifact_type = text_value(details, "artifact_type")
  let digest = text_value(details, "digest")
  guard model.selected != "" && artifact_type != "" && digest != "" else {
    return (model, [])
  }
  let actor = draft.actor.trim().to_owned()
  let role = draft.role.trim().to_owned()
  guard actor != "" && (action == "revise" || (role != "" && draft.confirmed)) else {
    return (
      {
        ..model,
        notice: "Enter your name. Decisions also require a role and explicit confirmation.",
      },
      [],
    )
  }
  let fields : Map[String, Json] = {
    "expected_project_revision": Json(number(model.project, "revision")),
    "expected_artifact_version": Json(number(details, "version")),
    "expected_artifact_digest": Json(digest),
    "actor": Json(actor),
  }
  let route = if action == "revise" {
    fields["content"] = @json.parse(draft.content) catch {
      _ =>
        return (
          { ..model, notice: "Creative revision must be valid JSON.", },
          [],
        )
    }
    "revise"
  } else {
    fields["actor_role"] = Json(role)
    fields["human_confirmed"] = Json(true)
    fields["decision"] = Json(action)
    fields["note"] = Json(draft.note)
    "decision"
  }
  let id = model.request_id + 1
  (
    {
      ..model,
      request_id: id,
      pending_write: Some(id),
      creative_draft: Some({ ..draft, confirmed: false, }),
      notice: "Saving creative evidence…",
    },
    [
      Request(
        id,
        "POST",
        project_path(model.selected) +
        "/creative/" +
        path_segment(artifact_type) +
        "/" +
        route,
        Json::object(fields),
      ),
    ],
  )
}

///|
fn finish_creative_write(
  model : Model,
  response : Json,
) -> (Model, Array[Effect]) {
  let project = property(response, "project")
  guard text_value(project, "id") == model.selected &&
    number(project, "revision") > number(model.project, "revision") else {
    return (
      {
        ..model,
        notice: "The receipt could not be verified. Reopen Creative to refresh the project.",
      },
      [],
    )
  }
  let draft = model.creative_draft.bind(previous => {
    artifact_draft(project, previous.key).map(next => {
      ..next,
      actor: previous.actor,
      role: previous.role,
    })
  })
  (
    {
      ..model,
      project,
      creative_draft: draft,
      scroll: 0.0,
      notice: "Creative evidence saved.",
    },
    [],
  )
}

///|
fn Ui::artifact_detail(
  self : Ui,
  project : Json,
  draft : CreativeDraft,
  saving : Bool,
) -> Unit {
  self.row("Creative artifacts", InspectArtifact(""))
  let details = property(project, draft.key)
  for (key, title) in creative_artifacts {
    if key == draft.key {
      self.heading(title)
    }
  }
  let version = number(details, "version").to_int()
  self.paragraph("Version \{version} · " + text_value(details, "status"))
  let latest = property(details, "latest_decision")
  self.paragraph(text_value(latest, "note"))
  if saving {
    return
  }
  for
    (key, label, value) in [
      ("artifact-content", "Edit draft JSON", draft.content),
      ("artifact-actor", "Your name", draft.actor),
      ("artifact-role", "Role", draft.role),
      ("artifact-note", "Decision note", draft.note),
    ] {
    self.row(
      if value == "" || key == "artifact-content" {
        label
      } else {
        value
      },
      Edit(key, label, value),
    )
  }
  self.row("Save new version", ReviseArtifact, primary=true)
  self.heading("Decide on the saved version")
  self.row(
    (if draft.confirmed { "✓ " } else { "" }) + "I confirm this decision",
    ConfirmCreativeDecision,
  )
  self.row("Approve version", DecideArtifact("approve"))
  self.row("Reject version", DecideArtifact("reject"))
  self.row("Reload creative artifacts", Refresh)
}
