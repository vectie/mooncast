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
  column : @loppia.Rect,
  project : Json,
  draft : CreativeDraft,
  saving : Bool,
) -> Unit {
  self.flow_action(
    column,
    "Creative artifacts",
    InspectArtifact(""),
    variant=Quiet,
    icon=back_icon,
    state=action_state(saving),
  )
  let details = property(project, draft.key)
  for (key, title) in creative_artifacts {
    if key == draft.key {
      self.flow_text(column, title, Heading)
    }
  }
  let version = number(details, "version").to_int()
  self.flow_text(
    column,
    "Version \{version} · " + text_value(details, "status"),
    Body,
    color=muted_color,
  )
  let note = text_value(property(details, "latest_decision"), "note")
  if note != "" {
    self.y += 8.0
    self.flow_text(column, note, Body, max_lines=16, color=muted_color)
  }
  self.y += 12.0
  let inner = inset_column(column, 14.0)
  let top = self.y
  let index = self.commands.length()
  self.y += 14.0
  self.flow_text(inner, "Revise draft", Heading)
  self.y += 8.0
  self.flow_action(
    inner,
    "Edit draft JSON",
    Edit("artifact-content", "Edit draft JSON", draft.content),
    icon=edit_icon,
    state=action_state(saving),
  )
  self.input_field(
    inner,
    "artifact-actor",
    "Your name",
    draft.actor,
    disabled=saving,
  )
  self.input_field(inner, "artifact-role", "Role", draft.role, disabled=saving)
  self.flow_action(
    inner,
    "Save new version",
    ReviseArtifact,
    variant=Filled,
    state=action_state(saving),
  )
  self.y += 10.0
  self.panel_behind(index, bounds(column.x, top, column.width, self.y - top))
  self.y += 12.0
  let top = self.y
  let index = self.commands.length()
  self.y += 14.0
  self.flow_text(inner, "Decide on the saved version", Heading)
  self.y += 8.0
  self.input_field(
    inner,
    "artifact-note",
    "Decision note",
    draft.note,
    disabled=saving,
  )
  self.flow_action(
    inner,
    if draft.confirmed {
      "Decision confirmed"
    } else {
      "I confirm this decision"
    },
    ConfirmCreativeDecision,
    state=if saving {
      Disabled
    } else if draft.confirmed {
      Selected
    } else {
      Enabled
    },
    icon?=if draft.confirmed { Some(check_icon) } else { None },
  )
  self.flow_action(
    inner,
    "Approve version",
    DecideArtifact("approve"),
    state=action_state(saving),
  )
  self.flow_action(
    inner,
    "Reject version",
    DecideArtifact("reject"),
    state=action_state(saving),
  )
  self.flow_action(
    inner,
    "Reload creative artifacts",
    Refresh,
    variant=Quiet,
    icon=refresh_icon,
    state=action_state(saving),
  )
  self.y += 8.0
  self.panel_behind(index, bounds(column.x, top, column.width, self.y - top))
}
