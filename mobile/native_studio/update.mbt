///|
fn load_index(model : Model) -> (Model, Array[Effect]) {
  let id = model.request_id + 1
  (
    { ..model, pending_index: Some(id), request_id: id, notice: "", },
    [Request(id, "GET", "/api/v2/projects", Json::null())],
  )
}

///|
fn load_page(model : Model, path : String) -> (Model, Array[Effect]) {
  let id = model.request_id + 1
  (
    { ..model, pending_page: Some(id), request_id: id, notice: "", },
    [Request(id, "GET", path, Json::null())],
  )
}

///|
fn select_project(model : Model, id : String) -> (Model, Array[Effect]) {
  load_page(
    {
      ..model,
      selected: id,
      overview_gate: "",
      screen: Overview,
      project: Json::null(),
      scroll: 0.0,
    },
    project_path(id),
  )
}

///|
fn open_screen(model : Model, screen : Screen) -> (Model, Array[Effect]) {
  let next = {
    ..model,
    screen,
    scroll: 0.0,
    resource: Json::null(),
    resource_title: "",
    pending_page: None,
    creative_draft: None,
    notice: "",
  }
  match screen {
    Creative if model.selected != "" =>
      load_page(next, project_path(model.selected))
    Overview | Graph if model.selected != "" && model.project is Null =>
      load_page(next, project_path(model.selected))
    Delivery if model.selected != "" =>
      load_page(next, project_path(model.selected) + "/delivery-builds")
    Editor => load_page(next, "/api/editor/projects")
    _ => (next, [])
  }
}

///|
fn write_project(model : Model) -> (Model, Array[Effect]) {
  let draft = model.draft
  let duration = @string.parse_int(draft.duration) catch { _ => 0 }
  let budget = @string.parse_double(draft.budget) catch { _ => 0.0 }
  if draft.id.trim().is_empty() ||
    draft.title.trim().is_empty() ||
    duration < 180 ||
    duration > 480 ||
    !budget.is_finite() ||
    budget <= 0.0 {
    return (
      {
        ..model,
        notice: "Enter a project ID, title, 180–480 seconds, and a positive budget.",
      },
      [],
    )
  }
  let channels = draft.channels
    .split(",")
    .map(channel => channel.trim().to_owned())
    .filter(channel => channel != "")
    .collect()
  let body : Json = {
    "project_id": draft.id.trim().to_owned(),
    "title": draft.title.trim().to_owned(),
    "objective": draft.objective,
    "audience": draft.audience,
    "channels": Json(channels),
    "rights_owner": draft.owner,
    "rights_confirmed": draft.rights,
    "target_duration_seconds": duration,
    "max_budget_cny": budget,
  }
  let id = model.request_id + 1
  (
    { ..model, request_id: id, pending_write: Some(id), notice: "", },
    [Request(id, "POST", "/api/v2/projects", body)],
  )
}

///|
fn edit_field(draft : Draft, key : String, value : String) -> Draft {
  match key {
    "id" => { ..draft, id: value, }
    "title" => { ..draft, title: value, }
    "objective" => { ..draft, objective: value, }
    "audience" => { ..draft, audience: value, }
    "channels" => { ..draft, channels: value, }
    "owner" => { ..draft, owner: value, }
    "duration" => { ..draft, duration: value, }
    "budget" => { ..draft, budget: value, }
    _ => draft
  }
}

///|
fn apply_reply(
  model : Model,
  id : Int32,
  status : Int32,
  response : Json,
) -> (Model, Array[Effect]) {
  let ok = status >= 200 && status < 300
  if model.pending_index == Some(id) {
    let next = { ..model, pending_index: None, }
    if !ok {
      return ({ ..next, notice: reply_error(status, response), }, [])
    }
    let projects = project_summaries(response)
    let next = { ..next, projects, }
    if next.selected == "" &&
      next.screen == Overview &&
      projects.get(0) is Some(first) {
      select_project(next, first.id)
    } else {
      (next, [])
    }
  } else if model.pending_page == Some(id) {
    let next = { ..model, pending_page: None, }
    if !ok {
      ({ ..next, notice: reply_error(status, response), }, [])
    } else if next.screen == Export {
      finish_export(next, response)
    } else if next.screen == Overview ||
      next.screen == Creative ||
      next.screen == Graph {
      if text_value(response, "id") == next.selected {
        ({ ..next, project: response, }, [])
      } else {
        ({ ..next, notice: "Mooncast returned a different project.", }, [])
      }
    } else if next.screen == Editor && next.resource_title != "" {
      if text_value(response, "project_id") == next.resource_title {
        (
          {
            ..next,
            resource: response,
            clip: next.clip.bind(clip => find_clip(response, clip.id)),
          },
          [],
        )
      } else {
        (
          { ..next, notice: "Mooncast returned a different editor project.", },
          [],
        )
      }
    } else if next.screen == Ledger &&
      (
        text_value(response, "episode_id") != next.resource_title ||
        text_value(response, "project_id") != next.selected
      ) {
      ({ ..next, notice: "Mooncast returned a different episode ledger.", }, [])
    } else {
      ({ ..next, resource: response, }, [])
    }
  } else if model.pending_write == Some(id) {
    let next = { ..model, pending_write: None, }
    let project = text_value(response, "id")
    if !ok {
      ({ ..next, notice: reply_error(status, response), }, [])
    } else if next.screen == Editor {
      editor_command_finished(next, response)
    } else if next.screen == Export {
      finish_export(next, response)
    } else if next.screen == Review {
      finish_review_write(next, response)
    } else if next.screen == Creative {
      finish_creative_write(next, response)
    } else if project == "" {
      (
        {
          ..next,
          notice: "The project receipt did not include its ID. Refresh the project list.",
        },
        [],
      )
    } else {
      let (next, effects) = load_index({
        ..next,
        selected: project,
        project: response,
        draft: new_draft(),
        screen: Creative,
        scroll: 0.0,
      })
      (
        {
          ..next,
          notice: "Project and seven governed creative drafts created.",
        },
        effects,
      )
    }
  } else {
    (model, [])
  }
}

///|
fn open_review(model : Model, locator : String) -> (Model, Array[Effect]) {
  let token = locator.trim().to_owned()
  if token.length() < 12 || token != path_segment(token) {
    return (
      { ..model, notice: "Enter the review token from your Mooncast server.", },
      [],
    )
  }
  load_page(
    {
      ..model,
      screen: Review,
      resource: Json::null(),
      resource_title: token,
      scroll: 0.0,
      review_note: "",
      review_time: "0",
      review_decision: new_review_decision(),
    },
    "/api/client/" + token,
  )
}

///|
fn add_annotation(model : Model) -> (Model, Array[Effect]) {
  guard model.screen == Review &&
    review_has_scope(model.resource, "annotation-write") &&
    !review_closed(model.resource) else {
    return (model, [])
  }
  let time = @string.parse_double(model.review_time) catch { _ => -1.0 }
  if !time.is_finite() ||
    time < 0.0 ||
    model.review_author.trim().is_empty() ||
    model.review_note.trim().is_empty() {
    return (
      { ..model, notice: "Enter a timecode, your name, and an annotation.", },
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
    "timecode_seconds": time,
    "author": model.review_author,
    "body": model.review_note,
  }
  (
    {
      ..model,
      request_id: id,
      pending_write: Some(id),
      review_decision: { ..model.review_decision, submitted: false, },
      notice: "",
    },
    [
      Request(
        id,
        "POST",
        "/api/client/" + model.resource_title + "/annotations",
        body,
      ),
    ],
  )
}

///|
fn reduce(
  model : Model,
  message : Msg,
  target? : @native.FrameTarget,
) -> (Model, Array[Effect]) {
  match message {
    Connect(client_id) =>
      load_index({
        ..initial_model(),
        connected: true,
        client_id,
        request_id: model.request_id,
        viewport_width: model.viewport_width,
        viewport_height: model.viewport_height,
      })
    Back if model.pending_write is None =>
      match model.screen {
        Export =>
          (
            {
              ..model,
              screen: Editor,
              pending_page: None,
              scroll: 0.0,
              notice: "",
            },
            [],
          )
        Ledger => open_screen(model, Graph)
        _ => open_screen(model, Overview)
      }
    Open(screen) if model.pending_write is None => open_screen(model, screen)
    InspectGate(code) if model.screen == Overview =>
      (
        { ..model, screen: Gate, overview_gate: code, scroll: 0.0, notice: "", },
        [],
      )
    Select(id) if model.pending_write is None => select_project(model, id)
    InspectScene(id) if model.screen == Graph =>
      ({ ..model, resource_title: id, scroll: 0.0, }, [])
    OpenLedger(id) if model.screen == Graph && model.selected != "" =>
      load_page(
        {
          ..model,
          screen: Ledger,
          resource: Json::null(),
          resource_title: id,
          scroll: 0.0,
        },
        project_path(model.selected) +
        "/episodes/" +
        path_segment(id) +
        "/ledger",
      )
    InspectArtifact(key) if model.screen == Creative &&
      model.pending_write is None =>
      (
        {
          ..model,
          creative_draft: artifact_draft(model.project, key),
          scroll: 0.0,
          notice: "",
        },
        [],
      )
    ReviseArtifact if model.pending_write is None =>
      write_creative(model, "revise")
    DecideArtifact(decision) if model.pending_write is None =>
      write_creative(model, decision)
    ConfirmCreativeDecision if model.pending_write is None =>
      (
        {
          ..model,
          creative_draft: model.creative_draft.map(draft => {
            ..draft,
            confirmed: !draft.confirmed,
          }),
        },
        [],
      )
    SelectEditor(id) if model.pending_write is None =>
      load_page(
        {
          ..model,
          resource: Json::null(),
          resource_title: id,
          scroll: 0.0,
          clip: None,
          show_empty_tracks: false,
          edit_undo: [],
          edit_redo: [],
          export_id: "",
          export_receipt: Json::null(),
        },
        "/api/editor/projects/" + path_segment(id),
      )
    ChooseClip(id) if model.pending_write is None => select_clip(model, id)
    ToggleEmptyTracks if model.screen == Editor =>
      ({ ..model, show_empty_tracks: !model.show_empty_tracks, }, [])
    EditTimeline(kind) if model.pending_write is None =>
      edit_timeline(model, kind)
    OpenExport if model.screen == Editor && model.pending_write is None =>
      open_export(model)
    StartExport if model.pending_write is None && model.pending_page is None =>
      start_export(model)
    LoadExport if model.pending_write is None && model.pending_page is None =>
      fetch_export(model)
    RetryExport if model.pending_write is None && model.pending_page is None =>
      retry_export(model)
    Refresh if model.pending_write is None =>
      if model.screen == Overview && model.selected != "" {
        load_page(model, project_path(model.selected))
      } else if model.screen == Projects || model.screen == Overview {
        load_index(model)
      } else if model.screen == Editor && model.resource_title != "" {
        load_page(
          { ..model, scroll: 0.0, },
          "/api/editor/projects/" + path_segment(model.resource_title),
        )
      } else {
        open_screen(model, model.screen)
      }
    Edit(field, label, value) if model.pending_write is None =>
      (model, [TextInput(field, label, value)])
    Edited("invite", value) if model.screen == Review =>
      open_review(model, value)
    Edited("author", value) => ({ ..model, review_author: value, }, [])
    Edited("annotation", value) => ({ ..model, review_note: value, }, [])
    Edited("timecode", value) => ({ ..model, review_time: value, }, [])
    Edited("export-id", value) if model.screen == Export &&
      model.pending_write is None =>
      (
        {
          ..model,
          export_id: value.trim().to_owned(),
          export_receipt: Json::null(),
          pending_page: None,
          notice: "",
        },
        [],
      )
    Edited(
      "artifact-content"
      | "artifact-actor"
      | "artifact-role"
      | "artifact-note" as key,
      value,
    ) =>
      (
        {
          ..model,
          creative_draft: model.creative_draft.map(draft => {
            draft.change(key, value)
          }),
        },
        [],
      )
    Edited("decision-actor", value) =>
      (
        {
          ..model,
          review_decision: {
            ..model.review_decision,
            actor: value,
            confirmed: false,
          },
        },
        [],
      )
    Edited("decision-note", value) =>
      (
        {
          ..model,
          review_decision: {
            ..model.review_decision,
            note: value,
            confirmed: false,
          },
        },
        [],
      )
    ChooseDecision(kind) if model.pending_write is None =>
      (
        {
          ..model,
          review_decision: { ..model.review_decision, kind, confirmed: false, },
        },
        [],
      )
    ConfirmDecision if model.pending_write is None =>
      (
        {
          ..model,
          review_decision: {
            ..model.review_decision,
            confirmed: !model.review_decision.confirmed,
          },
        },
        [],
      )
    SubmitDecision if model.pending_write is None =>
      submit_review_decision(model)
    Edited(
      "move-start"
      | "source-in"
      | "source-out"
      | "split-at" as field,
      value,
    ) =>
      (
        { ..model, clip: model.clip.map(clip => clip.change(field, value)), },
        [],
      )
    Edited(field, value) =>
      ({ ..model, draft: edit_field(model.draft, field, value), }, [])
    ConfirmRights =>
      ({ ..model, draft: { ..model.draft, rights: !model.draft.rights, }, }, [])
    CreateProject if model.pending_write is None => write_project(model)
    AddAnnotation if model.pending_write is None => add_annotation(model)
    Play(path) => (model, [Media(path)])
    Reply(id, status, response) => apply_reply(model, id, status, response)
    Resize(width, height) =>
      ({ ..model, viewport_width: width, viewport_height: height, }, [])
    Scroll(offset) =>
      (
        {
          ..model,
          scroll: (model.scroll + offset)
          .max(0.0)
          .min(scroll_limit(model, target?)),
        },
        [],
      )
    _ => (model, [])
  }
}
