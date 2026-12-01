///|
fn open_export(model : Model) -> (Model, Array[Effect]) {
  guard text_value(model.resource, "project_id") == model.resource_title &&
    model.resource_title != "" else {
    return (model, [])
  }
  let job = if model.export_id == "" {
    "loppia-export-" + model.client_id + "-" + model.request_id.to_string()
  } else {
    model.export_id
  }
  ({ ..model, screen: Export, export_id: job, scroll: 0.0, notice: "", }, [])
}

///|
fn export_path(model : Model) -> String {
  "/api/editor/projects/" + path_segment(model.resource_title) + "/exports"
}

///|
fn export_job_path(model : Model) -> String {
  export_path(model) + "/" + path_segment(model.export_id)
}

///|
fn export_valid(model : Model) -> Bool {
  model.screen == Export &&
  model.export_id != "" &&
  model.export_id != "." &&
  model.export_id != ".." &&
  model.export_id.length() <= 128 &&
  model.export_id == path_segment(model.export_id) &&
  model.resource_title != "" &&
  text_value(model.resource, "project_id") == model.resource_title
}

///|
fn start_export(model : Model) -> (Model, Array[Effect]) {
  guard export_valid(model) else { return invalid_export_id(model) }
  let timeline = editor_timeline(model.resource)
  let output = property(timeline, "output")
  let mut duration = 0.0
  for track in items(property(timeline, "tracks")) {
    for clip in items(property(track, "clips")) {
      duration = duration.max(
        number(clip, "start_tick") + number(clip, "duration_ticks"),
      )
    }
  }
  let width = number(output, "width")
  let height = number(output, "height")
  guard duration > 0.0 && width > 0.0 && height > 0.0 else {
    return (
      {
        ..model,
        notice: "The timeline needs clips and a valid output format.",
      },
      [],
    )
  }
  let body : Json = {
    "export": {
      "job_id": model.export_id,
      "request_id": model.export_id,
      "expected_editor_revision": number(model.resource, "revision"),
      "range": { "start_tick": 0, "duration_ticks": duration },
      "quality": "original",
      "max_attempts": 2,
      "spec": {
        "width": width,
        "height": height,
        "fps": property(output, "fps"),
        "container": "mp4",
        "video_codec": "h264",
        "audio_codec": "aac",
        "subtitle_mode": "embedded-and-sidecar",
        "ai_label_mode": "retain-visible",
        "retain_sources": true,
        "cost_ceiling": "5000",
      },
    },
    "idempotency_key": model.export_id,
  }
  write_export(model, export_path(model), body)
}

///|
fn write_export(
  model : Model,
  route : String,
  body : Json,
) -> (Model, Array[Effect]) {
  let id = model.request_id + 1
  (
    {
      ..model,
      request_id: id,
      pending_write: Some(id),
      notice: "Mooncast is exporting the timeline…",
    },
    [Request(id, "POST", route, body)],
  )
}

///|
fn fetch_export(model : Model) -> (Model, Array[Effect]) {
  if export_valid(model) {
    load_page(model, export_job_path(model))
  } else {
    invalid_export_id(model)
  }
}

///|
fn invalid_export_id(model : Model) -> (Model, Array[Effect]) {
  ({ ..model, notice: "Enter a valid Mooncast export job ID.", }, [])
}

///|
fn retry_export(model : Model) -> (Model, Array[Effect]) {
  if export_valid(model) &&
    text_value(model.export_receipt, "state") == "failed" {
    write_export(model, export_job_path(model) + "/retry", Json::null())
  } else {
    (model, [])
  }
}

///|
fn finish_export(model : Model, receipt : Json) -> (Model, Array[Effect]) {
  if text_value(receipt, "project_id") == model.resource_title &&
    text_value(receipt, "job_id") == model.export_id &&
    text_value(property(property(receipt, "result"), "job"), "kind") == "export" {
    ({ ..model, export_receipt: receipt, notice: "", }, [])
  } else {
    ({ ..model, notice: "Mooncast returned a different export receipt.", }, [])
  }
}

///|
fn Ui::export_editor(self : Ui, model : Model) -> Unit {
  let column = @design.page_bounds(self.width)
  self.flow_action(
    column,
    "Cut Editor",
    Back,
    variant=Quiet,
    icon=back_icon,
    state=action_state(model.pending_write is Some(_)),
  )
  self.flow_text(column, "Timeline export", Title)
  self.y += 8.0
  if model.notice != "" {
    self.overview_message(
      column,
      model.notice,
      if model.pending_write is Some(_) {
        Neutral
      } else {
        Error
      },
    )
  }
  let output = property(editor_timeline(model.resource), "output")
  let revision = number(model.resource, "revision").to_int()
  let width = number(output, "width").to_int()
  let height = number(output, "height").to_int()
  let inner = inset_column(column, 14.0)
  let top = self.y
  let panel_index = self.commands.length()
  self.y += 12.0
  self.flow_text(inner, "Timeline revision \{revision}", Heading)
  self.flow_text(inner, "\{width} × \{height} · MP4", Body, color=muted_color)
  self.y += 12.0
  let pending = model.pending_page is Some(_) || model.pending_write is Some(_)
  self.input_field(
    inner,
    "export-id",
    "Export job ID",
    model.export_id,
    disabled=pending,
  )
  let state = text_value(model.export_receipt, "state")
  if state == "" {
    self.flow_action(
      inner,
      "Export / resume",
      StartExport,
      variant=Filled,
      icon=download_icon,
      state=action_state(pending),
    )
  }
  self.flow_action(
    inner,
    "Load export receipt",
    LoadExport,
    variant=Quiet,
    icon=refresh_icon,
    state=action_state(pending),
  )
  if model.pending_page is Some(_) {
    self.flow_text(
      inner,
      "Loading the export receipt…",
      Body,
      color=muted_color,
    )
  }
  if state != "" {
    self.y += 8.0
    self.flow_text(inner, "Export receipt", Heading)
    self.y += 4.0
    let (label, tone) : (String, @design.Tone) = match state {
      "succeeded" => ("Complete", Success)
      "failed" => ("Failed", Error)
      other => (other, Neutral)
    }
    self.badge(bounds(inner.x, self.y, 96.0, 24.0), label, tone)
    self.y += 32.0
    if state == "failed" {
      self.flow_action(
        inner,
        "Retry export",
        RetryExport,
        variant=Filled,
        state=action_state(pending),
      )
    } else if state == "succeeded" &&
      text_value(model.export_receipt, "output_digest") != "" {
      self.flow_action(
        inner,
        "Play export",
        Play(export_job_path(model) + "/media"),
        variant=Filled,
        icon=play_icon,
      )
    }
  }
  self.y += 8.0
  self.panel_behind(
    panel_index,
    bounds(column.x, top, column.width, self.y - top),
  )
}
