///|
let production_gates : ReadOnlyArray[String] = [
  "G0", "G1", "G2", "G3", "G4", "G5", "G6", "G7",
]

///|
priv struct NextAction {
  title : String
  detail : String
  label : String
  message : Msg
}

///|
fn next_gate(gates : Json) -> String? {
  production_gates
  .iter()
  .find_first(code => {
    let gate = property(gates, code)
    gate is Object(_) && text_value(gate, "status") != "passed"
  })
}

///|
fn next_action(code : String?) -> NextAction {
  match code {
    Some("G0") =>
      {
        title: "Confirm the paid production boundary",
        detail: "Complete qualification, scope, rights owner, duration, and budget.",
        label: "Review qualification",
        message: InspectGate("G0"),
      }
    Some("G1") =>
      {
        title: "Clear brief and rights",
        detail: "Review the brief and resolve rights and data-use blockers.",
        label: "Open creative review",
        message: Open(Creative),
      }
    Some("G2") =>
      {
        title: "Lock the story system",
        detail: "Approve the IP bible, script, and claims ledger.",
        label: "Review story",
        message: Open(Creative),
      }
    Some("G3") =>
      {
        title: "Approve the animatic and spend plan",
        detail: "Check timing, route coverage, and producer and finance approval.",
        label: "Review the animatic",
        message: Open(Creative),
      }
    Some("G4") =>
      {
        title: "Resolve every shot finding",
        detail: "Inspect technical, continuity, and rights evidence before the master cut.",
        label: "Inspect scenes and shots",
        message: Open(Graph),
      }
    Some("G5") =>
      {
        title: "Accept the exact master",
        detail: "Bind creative, compliance, and client decisions to one master.",
        label: "Review master and delivery",
        message: Open(Delivery),
      }
    Some("G6") =>
      {
        title: "Authorize a destination",
        detail: "Prepare the delivery package. Each destination needs its own publication authorization.",
        label: "Open delivery",
        message: Open(Delivery),
      }
    Some(code) =>
      {
        title: "Close the operating loop",
        detail: "Review retention, cost, margin, and repeat-order evidence.",
        label: "Review gate evidence",
        message: InspectGate(code),
      }
    None =>
      {
        title: "Episode workflow complete",
        detail: "Revisit delivery evidence, client acceptance, and measured economics.",
        label: "Review delivery",
        message: Open(Delivery),
      }
  }
}

///|
fn gate_state(gate : Json, next : Bool) -> (String, @design.Tone) {
  match text_value(gate, "status") {
    "passed" => ("Passed", Success)
    "failed" => ("Blocked", Error)
    "pending" if property(gate, "ready") is True => ("Ready", Accent)
    "pending" if next => ("Up next", Accent)
    "pending" => ("Pending", Neutral)
    _ => ("Unknown", Neutral)
  }
}

///|
fn Ui::text_lines(
  self : Ui,
  text : String,
  width : Double,
  role : @design.TextRole,
  max_lines : Int32,
) -> Int32 {
  if text == "" {
    return 0
  }
  let style = studio_theme.typography(role)
  if self.target is Some(target) &&
    target.text_lines(
      text,
      width~,
      size=style.size,
      bold=style.bold,
      max_lines~,
    )
    is Some(count) {
    return count
  }
  let max_per_line = (width / (style.size * 0.56)).floor().to_int().max(1)
  ((text.length() + max_per_line - 1) / max_per_line).min(max_lines)
}

///|
fn Ui::project_overview(self : Ui, model : Model) -> Unit {
  let column = @design.page_bounds(self.width)
  let loading = model.pending_index is Some(_) || model.pending_page is Some(_)
  if model.notice != "" {
    self.status_message(
      column,
      model.notice,
      if loading {
        Neutral
      } else {
        Error
      },
    )
  }
  if model.project is Null {
    if loading {
      self.status_message(
        column,
        "Loading project and production evidence…",
        Neutral,
      )
    } else if model.notice != "" {
      self.control(
        bounds(column.x, self.y, column.width, @design.touch_size),
        "Retry workspace",
        Refresh,
        variant=Filled,
        center=true,
      )
      self.y += 56.0
    } else {
      self.next_card(
        column,
        "NEXT · G0",
        {
          title: "Define the episode customers will accept",
          detail: "Set the outcome, audience, rights owner, duration, and budget.",
          label: "Start episode",
          message: Open(Create),
        },
        Enabled,
      )
    }
    self.overview_shortcuts(column, has_project=false)
    return
  }
  let project = model.project
  let gates = property(project, "gates")
  let gate = next_gate(gates)
  let top = self.y
  let wide = gates is Object(_) && column.width >= 640.0
  let summary_width = if wide {
    (column.width - 16.0) / 2.0
  } else {
    column.width
  }
  self.project_summary({ ..column, width: summary_width, }, project)
  let summary_end = self.y
  if gates is Object(_) {
    let next_column = if wide {
      self.y = top
      { ..column, x: column.x + summary_width + 16.0, width: summary_width, }
    } else {
      column
    }
    self.next_card(
      next_column,
      gate.map(code => "NEXT · " + code).unwrap_or("WORKFLOW COMPLETE"),
      next_action(gate),
      if loading {
        Disabled
      } else {
        Enabled
      },
    )
  }
  self.y = self.y.max(summary_end)
  self.overview_shortcuts(column, has_project=true)
  if gates is Object(_) {
    self.production_progress(column, gates, gate.unwrap_or(""))
  }
  self.project_facts(column, project)
}

///|
fn Ui::status_message(
  self : Ui,
  column : @loppia.Rect,
  message : String,
  tone : @design.Tone,
) -> Unit {
  let lines = self.text_lines(message, column.width - 24.0, Body, 3)
  let height = lines.to_double() * 22.0 + 16.0
  let color = if tone is Error {
    studio_theme.colors.on_error_container
  } else {
    muted_color
  }
  if tone is Error {
    let rect = bounds(column.x, self.y, column.width, height)
    if self.visible(rect) {
      self.commands.push(
        Rounded(
          rect,
          studio_theme.control_radius,
          studio_theme.colors.error_container,
        ),
      )
    }
  }
  self.typeset(
    bounds(column.x + 12.0, self.y + 8.0, column.width - 24.0, height - 16.0),
    message,
    Body,
    color~,
    lines~,
  )
  self.y += height + 12.0
}

///|
fn Ui::project_summary(
  self : Ui,
  column : @loppia.Rect,
  project : Json,
) -> Unit {
  let title = text_value(project, "title")
  let objective = text_value(project, "objective")
  let inner = column.width - 32.0
  let title_lines = self.text_lines(title, inner, Title, 2).max(1)
  let title_height = title_lines.to_double() * 34.0
  let objective_lines = if title == objective {
    0
  } else {
    self.text_lines(objective, inner, Body, 2)
  }
  let objective_height = objective_lines.to_double() * 22.0
  let duration = number(project, "target_duration_seconds").to_int()
  let time = if duration > 0 {
    let minutes = duration / 60
    let seconds = duration % 60
    if seconds == 0 {
      " · \{minutes} min"
    } else {
      " · \{minutes}m \{seconds}s"
    }
  } else {
    ""
  }
  let revision = number(project, "revision").to_int()
  let stage = text_value(project, "stage").replace_all(old="-", new=" ")
  let x = column.x + 16.0
  let height = 68.0 +
    title_height +
    (if objective_lines > 0 { objective_height + 4.0 } else { 0.0 })
  self.design_panel(bounds(column.x, self.y, column.width, height), raised=true)
  self.typeset(
    bounds(x, self.y + 12.0, inner, 18.0),
    "Revision \{revision}" + time,
    Caption,
    color=muted_color,
  )
  self.typeset(
    bounds(x, self.y + 32.0, inner, title_height),
    title,
    Title,
    lines=title_lines,
  )
  let objective_y = self.y + 32.0 + title_height + 4.0
  if objective_lines > 0 {
    self.typeset(
      bounds(x, objective_y, inner, objective_height),
      objective,
      Body,
      color=muted_color,
      lines=objective_lines,
    )
  }
  if stage != "" {
    let stage_width = (stage.length().to_double() * 6.8 + 20.0).min(inner)
    self.badge(
      bounds(x, self.y + height - 28.0, stage_width, 20.0),
      stage,
      Neutral,
    )
  }
  self.y += height + 12.0
}

///|
fn Ui::next_card(
  self : Ui,
  column : @loppia.Rect,
  eyebrow : String,
  item : NextAction,
  state : @design.ButtonState,
) -> Unit {
  let x = column.x + 16.0
  let inner = column.width - 32.0
  let title_lines = self.text_lines(item.title, inner, Heading, 2)
  let title_height = title_lines.to_double() * 24.0
  let detail_lines = self.text_lines(item.detail, inner, Body, 3)
  let detail_height = detail_lines.to_double() * 22.0
  let height = 104.0 + title_height + detail_height
  self.design_panel(bounds(column.x, self.y, column.width, height))
  let rail = bounds(column.x + 1.0, self.y + 16.0, 3.0, 32.0)
  if self.visible(rail) {
    self.commands.push(Rounded(rail, 1.5, accent_color))
  }
  self.typeset(
    bounds(x, self.y + 12.0, inner, 20.0),
    eyebrow,
    Caption,
    color=studio_theme.colors.on_primary_container,
  )
  self.typeset(
    bounds(x, self.y + 34.0, inner, title_height),
    item.title,
    Heading,
    lines=title_lines,
  )
  self.typeset(
    bounds(x, self.y + 38.0 + title_height, inner, detail_height),
    item.detail,
    Body,
    color=muted_color,
    lines=detail_lines,
  )
  self.control(
    bounds(x, self.y + height - 60.0, inner, @design.touch_size),
    item.label,
    item.message,
    variant=Filled,
    state~,
    center=true,
  )
  self.y += height + 12.0
}

///|
fn Ui::overview_shortcuts(
  self : Ui,
  column : @loppia.Rect,
  has_project~ : Bool,
) -> Unit {
  let half = (column.width - 8.0) / 2.0
  self.control(
    bounds(column.x, self.y, half, @design.touch_size),
    "Cut Editor",
    Open(Editor),
    variant=Outlined,
    icon=edit_icon,
  )
  self.control(
    bounds(column.x + half + 8.0, self.y, half, @design.touch_size),
    "Client Review",
    Open(Review),
    variant=Outlined,
    icon=review_icon,
  )
  self.y += 52.0
  if has_project {
    self.control(
      bounds(column.x, self.y, column.width, @design.touch_size),
      "Episodes and scenes",
      Open(Graph),
    )
    self.glyph(
      bounds(column.x + column.width - 32.0, self.y + 15.0, 18.0, 18.0),
      chevron_icon,
      muted_color,
    )
    self.y += 60.0
  }
}

///|
fn Ui::production_progress(
  self : Ui,
  column : @loppia.Rect,
  gates : Json,
  next : String,
) -> Unit {
  let passed = production_gates
    .filter(code => text_value(property(gates, code), "status") == "passed")
    .length()
  self.typeset(
    bounds(column.x, self.y, column.width - 84.0, 28.0),
    "Production gates",
    Heading,
  )
  self.typeset(
    bounds(column.x + column.width - 84.0, self.y, 84.0, 28.0),
    "\{passed} of 8 passed",
    Caption,
    color=muted_color,
    align=End,
  )
  self.y += 36.0
  let row_height = @design.touch_size
  self.design_panel(
    bounds(column.x, self.y, column.width, row_height * 8.0 + 8.0),
  )
  self.y += 4.0
  for index, code in production_gates {
    let gate = property(gates, code)
    let (label, tone) = gate_state(gate, code == next)
    let name = text_value(gate, "name")
    let row = bounds(column.x + 1.0, self.y, column.width - 2.0, row_height)
    let x = column.x + 12.0
    let end = column.x + column.width - 12.0
    let name_width = column.width - 164.0
    self.badge(
      bounds(x, self.y + 13.0, 30.0, 22.0),
      code,
      if next == code {
        Accent
      } else {
        Neutral
      },
    )
    self.typeset(
      bounds(x + 40.0, self.y + 4.0, name_width, 40.0),
      name,
      Label,
      lines=self.text_lines(name, name_width, Label, 2),
    )
    self.badge(bounds(end - 84.0, self.y + 13.0, 62.0, 22.0), label, tone)
    self.glyph(
      bounds(end - 14.0, self.y + 17.0, 14.0, 14.0),
      chevron_icon,
      muted_color,
    )
    self.action(row, InspectGate(code))
    self.y += row_height
    let divider = bounds(x + 40.0, self.y - 1.0, (end - x - 40.0).max(0.0), 1.0)
    if index < 7 && self.visible(divider) {
      self.commands.push(Fill(divider, studio_theme.colors.outline))
    }
  }
  self.y += 4.0
}

///|
fn Ui::project_facts(self : Ui, column : @loppia.Rect, project : Json) -> Unit {
  let budget = property(project, "budget")
  guard property(budget, "maximum") is Number(maximum, ..) else { return }
  let currency = text_value(budget, "currency")
  let episodes = items(property(project, "episodes")).length()
  let shots = items(property(project, "shots")).length()
  let audience = text_value(project, "audience")
  self.y += 20.0
  self.typeset(
    bounds(column.x, self.y, column.width, 28.0),
    "Project facts",
    Heading,
  )
  self.y += 36.0
  let height = if audience == "" { 84.0 } else { 114.0 }
  self.design_panel(bounds(column.x, self.y, column.width, height))
  let x = column.x + 16.0
  let inner = column.width - 32.0
  let half = (inner - 16.0) / 2.0
  self.typeset(
    bounds(x, self.y + 14.0, half, 18.0),
    "Budget",
    Caption,
    color=muted_color,
  )
  self.typeset(
    bounds(x + half + 16.0, self.y + 14.0, half, 18.0),
    "Production graph",
    Caption,
    color=muted_color,
  )
  self.typeset(
    bounds(x, self.y + 36.0, half, 24.0),
    currency + " " + maximum.to_string(),
    Heading,
  )
  self.typeset(
    bounds(x + half + 16.0, self.y + 36.0, half, 24.0),
    counted_label(episodes, "episode") + " · " + counted_label(shots, "shot"),
    Body,
  )
  if audience != "" {
    self.typeset(
      bounds(x, self.y + 70.0, inner, 30.0),
      "Audience · " + audience,
      Body,
      color=muted_color,
    )
  }
  self.y += height
}

///|
fn Ui::gate_detail(self : Ui, model : Model) -> Unit {
  let column = @design.page_bounds(self.width)
  let code = model.overview_gate
  let gates = property(model.project, "gates")
  let gate = property(gates, code)
  self.control(
    bounds(column.x, self.y, column.width, @design.touch_size),
    "Project overview",
    Open(Overview),
  )
  self.y += 56.0
  let (state, tone) = gate_state(gate, next_gate(gates) == Some(code))
  self.badge(bounds(column.x, self.y, 88.0, 24.0), code + " · " + state, tone)
  self.y += 36.0
  self.typeset(
    bounds(column.x, self.y, column.width, 58.0),
    text_value(gate, "name"),
    Title,
    lines=2,
  )
  self.y += 54.0
  let reasons = items(property(gate, "reasons"))
  if !reasons.is_empty() {
    self.typeset(
      bounds(column.x, self.y, column.width, 28.0),
      "Evidence needed",
      Heading,
    )
    self.y += 32.0
    for reason in reasons {
      if reason is String(value) {
        self.status_message(
          column,
          value.replace_all(old="_", new=" "),
          Neutral,
        )
      }
    }
  } else {
    self.status_message(
      column,
      if state == "Passed" {
        "The production receipt is recorded."
      } else {
        "No blockers were reported for this gate."
      },
      Neutral,
    )
  }
  let item = next_action(Some(code))
  if !(item.message is InspectGate(_)) {
    self.control(
      bounds(column.x, self.y, column.width, @design.touch_size),
      item.label,
      item.message,
      variant=Outlined,
    )
    self.y += 56.0
  }
}
