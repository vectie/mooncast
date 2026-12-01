///|
fn review_closed(resource : Json) -> Bool {
  items(property(resource, "decisions")).any(receipt => {
    match text_value(receipt, "decision") {
      "reject" | "request-revision" => true
      _ => false
    }
  })
}

///|
fn Ui::review(self : Ui, model : Model) -> Unit {
  let column = @design.page_bounds(self.width)
  self.flow_text(column, "Private Client Review", Title)
  self.y += 8.0
  if model.notice != "" {
    self.overview_message(
      column,
      model.notice,
      if model.pending_write is Some(_) ||
        model.notice == "Annotation recorded." ||
        model.notice == decision_status("accept") {
        Neutral
      } else {
        Error
      },
    )
  }
  if model.resource is Null {
    self.review_invitation(column, model.pending_page is Some(_))
    return
  }
  let closed = review_closed(model.resource)
  let decisions = items(property(model.resource, "decisions"))
  if decisions.last() is Some(receipt) {
    let decision = text_value(receipt, "decision")
    self.overview_message(
      column,
      decision_status(decision),
      if closed {
        Error
      } else {
        Neutral
      },
    )
  }
  self.review_master(column, model, closed)
  self.y += 16.0
  let top = self.y
  if column.width >= 680.0 {
    let notes = { ..column, width: column.width - 328.0, }
    let decision = { ..column, x: column.x + notes.width + 16.0, width: 312.0, }
    self.review_notes(notes, model, closed)
    let notes_end = self.y
    self.y = top
    self.client_decision(decision, model)
    self.y = self.y.max(notes_end)
  } else {
    self.review_notes(column, model, closed)
    self.client_decision(column, model)
  }
}

///|
fn Ui::review_invitation(
  self : Ui,
  column : @loppia.Rect,
  loading : Bool,
) -> Unit {
  let inner = inset_column(column, 14.0)
  let top = self.y
  let panel_index = self.commands.length()
  self.y += 14.0
  self.flow_text(inner, "Open an invitation", Heading)
  self.y += 6.0
  self.flow_text(
    inner,
    if loading {
      "Checking the invitation and its build…"
    } else {
      "Enter the token from a Client Review invitation for this server."
    },
    Body,
    color=muted_color,
  )
  self.y += 8.0
  self.flow_action(
    inner,
    "Open review token",
    Edit("invite", "Client Review token", ""),
    variant=Filled,
    icon=link_icon,
    state=action_state(loading),
  )
  self.y += 8.0
  self.panel_behind(
    panel_index,
    bounds(column.x, top, column.width, self.y - top),
  )
}

///|
fn Ui::review_master(
  self : Ui,
  column : @loppia.Rect,
  model : Model,
  closed : Bool,
) -> Unit {
  let top = self.y
  let panel_index = self.commands.length()
  let inner = inset_column(column, 14.0)
  let project = property(model.resource, "project")
  let binding = property(model.resource, "binding")
  self.y += 14.0
  self.flow_text(inner, "Episode master", Caption, color=muted_color)
  self.y += 4.0
  let title = text_value(project, "title")
  self.flow_text(
    inner,
    if title == "" {
      text_value(project, "project_id")
    } else {
      title
    },
    Heading,
  )
  let objective = text_value(project, "objective")
  if objective != "" {
    self.y += 4.0
    self.flow_text(inner, objective, Body, max_lines=3, color=muted_color)
  }
  let build_id = text_value(binding, "build_id")
  let seconds = number(project, "target_duration_seconds")
  if build_id != "" || seconds > 0.0 {
    self.y += 8.0
    let duration = if seconds > 0.0 { clock_label(seconds) } else { "" }
    let build = if build_id != "" { "Build " + build_id } else { "" }
    self.flow_text(
      inner,
      [build, duration].filter(value => value != "").join(" · "),
      Caption,
      max_lines=2,
      color=muted_color,
    )
  }
  let can_play = text_value(model.resource, "review_master_url") == "master" &&
    !closed &&
    review_has_scope(model.resource, "master-read")
  if can_play {
    self.y += 8.0
    self.flow_action(
      inner,
      "Play episode master",
      Play("/api/client/" + model.resource_title + "/master"),
      variant=Filled,
      icon=play_icon,
    )
  }
  let master = text_value(binding, "master_sha256")
  let digest = text_value(binding, "build_digest")
  if master != "" && digest != "" {
    let (left, right) = half_columns(inner)
    self.y += 8.0
    for
      item in [
        (left, "Master SHA-256", master),
        (right, "Build digest", digest),
      ] {
      self.typeset(
        bounds(item.0.x, self.y, item.0.width, 16.0),
        item.1,
        Caption,
        color=muted_color,
      )
      self.typeset(
        bounds(item.0.x, self.y + 18.0, item.0.width, 18.0),
        abbreviated_digest(item.2),
        Caption,
      )
    }
    self.y += 36.0
  }
  self.y += 14.0
  self.panel_behind(
    panel_index,
    bounds(column.x, top, column.width, self.y - top),
  )
}

///|
fn abbreviated_digest(value : String) -> String {
  if value.length() <= 20 {
    value
  } else {
    value[:12].to_owned() + "…" + value[value.length() - 4:].to_owned()
  }
}

///|
fn Ui::review_notes(
  self : Ui,
  column : @loppia.Rect,
  model : Model,
  closed : Bool,
) -> Unit {
  let notes = items(property(model.resource, "annotations"))
  let can_write = !closed &&
    review_has_scope(model.resource, "annotation-write")
  guard can_write || !notes.is_empty() else { return }
  let top = self.y
  let panel_index = self.commands.length()
  let inner = inset_column(column, 14.0)
  self.y += 14.0
  self.flow_text(inner, "Timecoded notes", Heading)
  self.y += 8.0
  if can_write {
    self.annotation_form(inner, model)
  }
  for note in notes {
    let top = self.y
    let index = self.commands.length()
    let details = inset_column(inner, 10.0)
    self.y += 8.0
    let seconds = number(note, "timecode_seconds")
    self.flow_text(
      details,
      seconds.to_string() + "s · " + text_value(note, "author"),
      Caption,
      color=muted_color,
    )
    self.y += 4.0
    self.flow_text(details, text_value(note, "body"), Body, max_lines=128)
    self.y += 8.0
    self.panel_behind(index, bounds(inner.x, top, inner.width, self.y - top))
    self.y += 8.0
  }
  self.y += 8.0
  self.panel_behind(
    panel_index,
    bounds(column.x, top, column.width, self.y - top),
  )
  self.y += 16.0
}

///|
fn Ui::annotation_form(self : Ui, column : @loppia.Rect, model : Model) -> Unit {
  let pending = model.pending_write is Some(_) || model.pending_page is Some(_)
  let (left, right) = half_columns(column)
  let top = self.y
  self.input_field(
    left,
    "timecode",
    "Timecode in seconds",
    model.review_time,
    disabled=pending,
  )
  self.y = top
  self.input_field(
    right,
    "author",
    "Your name",
    model.review_author,
    placeholder="Enter name",
    disabled=pending,
  )
  self.input_field(
    column,
    "annotation",
    "Annotation",
    model.review_note,
    placeholder="Write a note",
    disabled=pending,
  )
  let ready = model.review_author.trim() != "" && model.review_note.trim() != ""
  self.flow_action(
    column,
    "Add annotation",
    AddAnnotation,
    state=action_state(pending || !ready),
  )
}
