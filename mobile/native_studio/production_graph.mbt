///|
fn Ui::production_graph(self : Ui, model : Model) -> Unit {
  let column = @design.page_bounds(self.width)
  self.flow_action(
    column,
    "Project overview",
    Open(Overview),
    variant=Quiet,
    icon=back_icon,
  )
  self.flow_text(column, "Episodes and scenes", Title)
  self.y += 12.0
  if model.pending_page is Some(_) {
    self.status_message(column, "Loading the production project…", Neutral)
    return
  }
  let episodes = items(property(model.project, "episodes"))
  if episodes.is_empty() {
    self.status_message(column, "No episodes in this project yet.", Neutral)
    return
  }
  if model.resource_title != "" {
    self.flow_action(
      column,
      "All scenes",
      InspectScene(""),
      variant=Quiet,
      icon=back_icon,
    )
    for episode in episodes {
      for scene in items(property(episode, "scenes")) {
        if text_value(scene, "id") == model.resource_title {
          self.production_scene(column, model.project, scene)
          return
        }
      }
    }
    return
  }
  for episode in episodes {
    self.flow_text(column, text_value(episode, "title"), Heading)
    self.y += 8.0
    self.flow_action(
      column,
      "Episode ledger and actual costs",
      OpenLedger(text_value(episode, "id")),
      icon=review_icon,
    )
    for scene in items(property(episode, "scenes")) {
      let count = items(property(scene, "shot_ids")).length()
      self.project_row(
        column,
        text_value(scene, "title"),
        counted_label(count, "shot"),
        action=InspectScene(text_value(scene, "id")),
      )
    }
    self.y += 12.0
  }
}

///|
fn counted_label(count : Int32, noun : String) -> String {
  "\{count} " + noun + (if count == 1 { "" } else { "s" })
}

///|
fn Ui::production_scene(
  self : Ui,
  column : @loppia.Rect,
  project : Json,
  scene : Json,
) -> Unit {
  self.flow_text(column, text_value(scene, "title"), Heading)
  self.y += 6.0
  self.flow_text(
    column,
    text_value(scene, "summary"),
    Body,
    max_lines=8,
    color=muted_color,
  )
  self.y += 12.0
  let by_id : Map[String, Json] = Map([])
  for shot in items(property(project, "shots")) {
    by_id[text_value(shot, "id")] = shot
  }
  for shot_id in items(property(scene, "shot_ids")) {
    if shot_id is String(id) && by_id.get(id) is Some(shot) {
      let order = number(shot, "order").to_int()
      let duration = number(shot, "duration_seconds")
      let meta = [text_value(shot, "framing"), text_value(shot, "status")]
        .filter(text => text != "")
        .join(" · ")
      let subtitle = text_value(shot, "subtitle")
      let top = self.y
      let index = self.commands.length()
      let inner = inset_column(column, 14.0)
      self.y += 12.0
      self.flow_text(inner, "Shot \{order} · \{duration}s", Heading)
      self.flow_text(inner, meta, Caption, color=muted_color)
      if subtitle != "" {
        self.y += 4.0
        self.flow_text(inner, subtitle, Body, max_lines=12)
      }
      self.y += 12.0
      self.panel_behind(
        index,
        bounds(column.x, top, column.width, self.y - top),
      )
      self.y += 8.0
    }
  }
}

///|
fn Ui::episode_ledger(self : Ui, model : Model) -> Unit {
  let column = @design.page_bounds(self.width)
  self.flow_action(
    column,
    "Episodes and scenes",
    Open(Graph),
    variant=Quiet,
    icon=back_icon,
  )
  self.flow_text(column, "Episode ledger", Title)
  self.y += 12.0
  if model.pending_page is Some(_) {
    self.status_message(column, "Loading the episode ledger…", Neutral)
    return
  }
  let ledger = model.resource
  guard ledger is Object(_) else { return }
  self.flow_text(column, text_value(ledger, "title"), Heading)
  let shots = number(ledger, "shot_count").to_int()
  self.flow_text(
    column,
    counted_label(shots, "shot"),
    Caption,
    color=muted_color,
  )
  self.y += 8.0
  self.flow_text(column, text_value(ledger, "next_action"), Body, max_lines=5)
  let master = text_value(ledger, "master_url")
  if property(ledger, "master_available") is True &&
    master.has_prefix("/api/editor/projects/") {
    self.y += 8.0
    self.flow_action(
      column,
      "Play episode master",
      Play(master),
      variant=Filled,
      icon=play_icon,
    )
  }
  self.y += 16.0
  self.ledger_costs(column, ledger)
  for
    (key, label) in [
      ("client_acceptance_recorded", "Client acceptance"),
      ("payment_evidence_recorded", "Payment evidence"),
    ] {
    self.project_row(
      column,
      label,
      if property(ledger, key) is True {
        "Recorded"
      } else {
        "Pending"
      },
    )
  }
  let blockers = items(property(ledger, "blockers"))
  if !blockers.is_empty() {
    self.y += 12.0
    self.flow_text(column, "Blockers", Heading)
    self.y += 6.0
    for blocker in blockers {
      if blocker is String(text) {
        self.status_message(column, text, Error)
      }
    }
  }
}

///|
fn Ui::ledger_costs(self : Ui, column : @loppia.Rect, ledger : Json) -> Unit {
  let top = self.y
  let index = self.commands.length()
  let inner = inset_column(column, 14.0)
  self.y += 14.0
  self.flow_text(inner, "Actual costs", Heading)
  self.y += 6.0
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
    self.flow_text(inner, label + " · " + amount, Body, color=muted_color)
  }
  self.y += 14.0
  self.panel_behind(index, bounds(column.x, top, column.width, self.y - top))
  self.y += 8.0
}
