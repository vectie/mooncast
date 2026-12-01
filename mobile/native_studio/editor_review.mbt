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
