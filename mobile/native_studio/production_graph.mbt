///|
fn Ui::production_graph(self : Ui, model : Model) -> Unit {
  self.heading("Episodes and scenes")
  self.row("Project overview", Open(Overview))
  if model.pending_page is Some(_) {
    self.paragraph("Loading the production project…")
    return
  }
  let episodes = items(property(model.project, "episodes"))
  if episodes.is_empty() {
    self.paragraph("No episodes in this project yet.")
    return
  }
  if model.resource_title != "" {
    self.row("All scenes", InspectScene(""))
    for episode in episodes {
      for scene in items(property(episode, "scenes")) {
        if text_value(scene, "id") == model.resource_title {
          self.production_scene(model.project, scene)
          return
        }
      }
    }
    return
  }
  for episode in episodes {
    self.heading(text_value(episode, "title"))
    self.row(
      "Episode ledger and actual costs",
      OpenLedger(text_value(episode, "id")),
    )
    for scene in items(property(episode, "scenes")) {
      let count = items(property(scene, "shot_ids")).length()
      self.row(
        text_value(scene, "title") + " · \{count} shots",
        InspectScene(text_value(scene, "id")),
      )
    }
  }
}

///|
fn Ui::production_scene(self : Ui, project : Json, scene : Json) -> Unit {
  self.heading(text_value(scene, "title"))
  self.paragraph(text_value(scene, "summary"))
  let by_id : Map[String, Json] = Map([])
  for shot in items(property(project, "shots")) {
    by_id[text_value(shot, "id")] = shot
  }
  for shot_id in items(property(scene, "shot_ids")) {
    if shot_id is String(id) && by_id.get(id) is Some(shot) {
      let order = number(shot, "order").to_int()
      let duration = number(shot, "duration_seconds")
      self.heading("Shot \{order} · \{duration}s")
      self.paragraph(
        text_value(shot, "framing") + " · " + text_value(shot, "status"),
      )
      self.paragraph(text_value(shot, "subtitle"))
    }
  }
}

///|
fn Ui::episode_ledger(self : Ui, model : Model) -> Unit {
  self.heading("Episode ledger")
  self.row("Episodes and scenes", Open(Graph))
  if model.pending_page is Some(_) {
    self.paragraph("Loading the episode ledger…")
    return
  }
  let ledger = model.resource
  guard ledger is Object(_) else { return }
  self.heading(text_value(ledger, "title"))
  let shots = number(ledger, "shot_count").to_int()
  self.paragraph("\{shots} shots")
  self.paragraph(text_value(ledger, "next_action"))
  let master = text_value(ledger, "master_url")
  if property(ledger, "master_available") is True &&
    master.has_prefix("/api/editor/projects/") {
    self.row("Play episode master", Play(master))
  }
  self.heading("Actual costs")
  for
    (key, label) in [
      ("actual_provider_cost_cny", "Provider"),
      ("actual_labor_cost_cny", "Labor"),
      ("actual_other_cost_cny", "Other"),
    ] {
    let amount = match property(ledger, key) {
      Number(value, ..) => "CNY " + value.to_string()
      _ => "Pending evidence"
    }
    self.paragraph(label + " · " + amount)
  }
  for
    (key, available, pending) in [
      (
        "client_acceptance_recorded", "Client acceptance recorded", "Client acceptance pending",
      ),
      (
        "payment_evidence_recorded", "Payment evidence recorded", "Payment evidence pending",
      ),
    ] {
    self.paragraph(
      if property(ledger, key) is True {
        available
      } else {
        pending
      },
    )
  }
  let blockers = items(property(ledger, "blockers"))
  if !blockers.is_empty() {
    self.heading("Blockers")
    for blocker in blockers {
      if blocker is String(text) {
        self.paragraph(text)
      }
    }
  }
}
