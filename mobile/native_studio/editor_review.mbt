///|
fn Ui::editor(self : Ui, model : Model) -> Unit {
  self.heading("Cut Editor")
  if model.pending_page is Some(_) {
    self.paragraph("Loading the editor workspace…")
    return
  }
  if model.resource_title == "" {
    let projects = items(model.resource)
    if projects.is_empty() {
      self.paragraph("No editor projects yet.")
    }
    for project in projects {
      let id = text_value(project, "project_id")
      if id != "" {
        self.row(id, SelectEditor(id))
      }
    }
    self.row("Refresh editor projects", Refresh)
    return
  }
  self.heading(model.resource_title)
  self.row("Editor projects", Open(Editor))
  let snapshot = property(model.resource, "snapshot")
  let timeline = property(snapshot, "timeline")
  let tracks = items(property(timeline, "tracks"))
  self.heading("Timeline")
  self.paragraph(
    "Revision " + number(model.resource, "revision").to_int().to_string(),
  )
  if model.pending_write is None {
    self.row("Reload timeline", Refresh)
    self.row("Export timeline", OpenExport)
    if !model.edit_undo.is_empty() {
      self.row("Undo timeline edit", EditTimeline("undo"))
    }
    if !model.edit_redo.is_empty() {
      self.row("Redo timeline edit", EditTimeline("redo"))
    }
  }
  if model.clip is Some(clip) {
    self.clip_controls(clip, model.pending_write is Some(_))
  }
  let mut length = 1.0
  for track in tracks {
    for clip in items(property(track, "clips")) {
      length = length.max(
        number(clip, "start_tick") + number(clip, "duration_ticks"),
      )
    }
  }
  let track_width = (self.width - 120.0).max(1.0)
  for track in tracks {
    self.panel(bounds(14.0, self.y, self.width - 28.0, 44.0), panel_color)
    let kind = text_value(track, "kind")
    self.label(bounds(22.0, self.y, 78.0, 44.0), kind, size=12.0, bold=true)
    let color = if kind == "audio" { 0xFF486F57U } else { 0xFF405577U }
    for clip in items(property(track, "clips")) {
      let start = number(clip, "start_tick") / length * track_width
      let width = number(clip, "duration_ticks") / length * track_width
      let id = text_value(clip, "clip_id")
      let selected = model.clip
        .map(current => current.id == id)
        .unwrap_or(false)
      self.panel(
        bounds(100.0 + start, self.y + 8.0, width.max(1.0), 28.0),
        if selected {
          accent_color
        } else {
          color
        },
      )
      self.action(
        bounds(100.0 + start, self.y, width.max(1.0), 44.0),
        ChooseClip(id),
      )
    }
    self.y += 51.0
  }
}

///|
fn Ui::clip_controls(self : Ui, clip : ClipDraft, saving : Bool) -> Unit {
  self.heading("Selected clip")
  self.paragraph(clip.id)
  if saving {
    return
  }
  self.row(
    "Move start · " + clip.move_to + "s",
    Edit("move-start", "Timeline start in seconds", clip.move_to),
  )
  self.row("Apply move", EditTimeline("move"))
  self.row(
    "Source in · " + clip.in_point + "s",
    Edit("source-in", "Source in seconds", clip.in_point),
  )
  self.row(
    "Source out · " + clip.out_point + "s",
    Edit("source-out", "Source out seconds", clip.out_point),
  )
  self.row("Apply trim", EditTimeline("trim"))
  self.row(
    "Split at · " + clip.split_at + "s",
    Edit("split-at", "Timeline split in seconds", clip.split_at),
  )
  self.row("Split clip", EditTimeline("split"))
}

///|
fn Ui::review(self : Ui, model : Model) -> Unit {
  self.heading("Private Client Review")
  if model.resource is Null {
    self.paragraph(
      if model.pending_page is Some(_) {
        "Loading Client Review…"
      } else {
        "Enter the token from a Client Review invitation for this server."
      },
    )
    self.row("Open review token", Edit("invite", "Client Review token", ""))
    return
  }
  let project = property(model.resource, "project")
  self.heading(text_value(project, "title"))
  self.paragraph(text_value(project, "objective"))
  let media = text_value(model.resource, "review_master_url")
  let closed = items(property(model.resource, "decisions")).any(receipt => {
    text_value(receipt, "decision") != "accept"
  })
  if media == "master" &&
    !closed &&
    review_has_scope(model.resource, "master-read") {
    self.row(
      "Play episode master",
      Play("/api/client/" + model.resource_title + "/master"),
    )
  }
  self.client_decision(model)
  if !closed && review_has_scope(model.resource, "annotation-write") {
    self.annotation_form(model)
  }
  for note in items(property(model.resource, "annotations")) {
    self.paragraph(
      text_value(note, "author") +
      " · " +
      number(note, "timecode_seconds").to_string() +
      "s",
    )
    self.paragraph(text_value(note, "body"))
  }
}

///|
fn Ui::annotation_form(self : Ui, model : Model) -> Unit {
  self.heading("Timecoded notes")
  self.row(
    "Timecode in seconds · " + model.review_time,
    Edit("timecode", "Timecode in seconds", model.review_time),
  )
  self.row(
    if model.review_author == "" {
      "Your name"
    } else {
      model.review_author
    },
    Edit("author", "Your name", model.review_author),
  )
  self.row(
    if model.review_note == "" {
      "Annotation"
    } else {
      model.review_note
    },
    Edit("annotation", "Annotation", model.review_note),
  )
  if model.pending_write is None {
    self.row("Add annotation", AddAnnotation, primary=true)
  }
}
