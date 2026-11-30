///|
let canvas_color = 0xFF080A0EU

///|
let panel_color = 0xFF11151BU

///|
let border_color = 0xFF303842U

///|
let label_color = 0xFFF4F6F8U

///|
let muted_color = 0xFFB1B8C2U

///|
let accent_color = 0xFFB8FF61U

///|
let header_height = 110.0

///|
priv struct Ui {
  width : Double
  height : Double
  mut y : Double
  mut hit_top : Double
  commands : Array[@loppia.Draw]
  actions : Array[(@loppia.Rect, Msg)]
}

///|
fn bounds(
  x : Double,
  y : Double,
  width : Double,
  height : Double,
) -> @loppia.Rect {
  { x, y, width, height, }
}

///|
fn Ui::panel(self : Ui, rect : @loppia.Rect, color : UInt32) -> Unit {
  if rect.y + rect.height > 0.0 && rect.y < self.height && rect.width > 0.0 {
    self.commands.push(Rounded(rect, 8.0, color))
  }
}

///|
fn Ui::label(
  self : Ui,
  rect : @loppia.Rect,
  text : String,
  size~ : Double = 14.0,
  color~ : UInt32 = label_color,
  bold~ : Bool = false,
) -> Unit {
  if rect.y + rect.height > 0.0 && rect.y < self.height && rect.width > 0.0 {
    self.commands.push(Text(rect, text, { size, color, bold, }))
  }
}

///|
fn Ui::button(
  self : Ui,
  rect : @loppia.Rect,
  label : String,
  message : Msg,
  primary~ : Bool = false,
  active~ : Bool = false,
) -> Unit {
  self.panel(rect, if primary || active { accent_color } else { border_color })
  let inner = bounds(
    rect.x + 1.0,
    rect.y + 1.0,
    rect.width - 2.0,
    rect.height - 2.0,
  )
  if !primary {
    self.panel(inner, if active { 0xFF27351DU } else { panel_color })
  }
  self.label(
    bounds(rect.x + 9.0, rect.y, rect.width - 17.0, rect.height),
    label,
    size=13.0,
    bold=true,
    color=if primary { canvas_color } else { label_color },
  )
  self.action(rect, message)
}

///|
fn Ui::action(self : Ui, rect : @loppia.Rect, message : Msg) -> Unit {
  let top = rect.y.max(self.hit_top)
  let bottom = (rect.y + rect.height).min(self.height)
  if top < bottom {
    self.actions.push((bounds(rect.x, top, rect.width, bottom - top), message))
  }
}

///|
fn Ui::row(
  self : Ui,
  label : String,
  message : Msg,
  primary~ : Bool = false,
) -> Unit {
  self.button(
    bounds(14.0, self.y, self.width - 28.0, 44.0),
    label,
    message,
    primary~,
  )
  self.y += 52.0
}

///|
fn Ui::heading(self : Ui, label : String) -> Unit {
  self.label(
    bounds(14.0, self.y, self.width - 28.0, 38.0),
    label,
    size=22.0,
    bold=true,
  )
  self.y += 45.0
}

///|
fn Ui::paragraph(self : Ui, text : String) -> Unit {
  let limit = ((self.width - 28.0) / 8.0).to_int().max(12)
  let mut line = ""
  for word in text.split(" ") {
    let part = word.to_owned()
    if line != "" && line.length() + part.length() >= limit {
      self.label(
        bounds(14.0, self.y, self.width - 28.0, 20.0),
        line,
        color=muted_color,
      )
      self.y += 20.0
      line = ""
    }
    line = if line == "" { part } else { line + " " + part }
  }
  if line != "" {
    self.label(
      bounds(14.0, self.y, self.width - 28.0, 20.0),
      line,
      color=muted_color,
    )
    self.y += 28.0
  }
}

///|
fn Ui::header(self : Ui, screen : Screen) -> Unit {
  self.hit_top = 0.0
  self.commands.push(
    Fill(bounds(0.0, 0.0, self.width, header_height), canvas_color),
  )
  self.commands.push(
    Fill(bounds(0.0, header_height - 1.0, self.width, 1.0), border_color),
  )
  self.label(
    bounds(14.0, 0.0, self.width - 112.0, 52.0),
    "Mooncast",
    size=22.0,
    bold=true,
  )
  self.button(
    bounds(self.width - 91.0, 4.0, 77.0, 44.0),
    "Server",
    Edit("server", "Mooncast server", ""),
  )
  let step = (self.width - 28.0) / 4.0
  let tabs = [
    ("Projects", Projects),
    ("Overview", Overview),
    ("Creative", Creative),
    ("Delivery", Delivery),
  ]
  for index, tab in tabs {
    self.button(
      bounds(14.0 + step * index.to_double(), 54.0, step - 5.0, 44.0),
      tab.0,
      Open(tab.1),
      active=tab.1 == screen,
    )
  }
}

///|
fn Ui::project_overview(self : Ui, model : Model) -> Unit {
  let button_width = (self.width - 36.0) / 2.0
  self.button(
    bounds(14.0, self.y, button_width, 44.0),
    "Cut Editor",
    Open(Editor),
  )
  self.button(
    bounds(22.0 + button_width, self.y, button_width, 44.0),
    "Client Review",
    Open(Review),
  )
  self.y += 56.0
  if model.pending_index is Some(_) || model.pending_page is Some(_) {
    self.paragraph("Loading project and production evidence…")
  }
  if model.project is Null {
    if model.pending_index is None &&
      model.pending_page is None &&
      model.notice == "" {
      self.heading("No project selected")
      self.paragraph(
        "Start with a payable objective, audience, and rights owner.",
      )
    }
    self.row("Start episode", Open(Create), primary=true)
    self.row("Projects", Open(Projects))
    return
  }
  let project = model.project
  self.heading(text_value(project, "title"))
  self.paragraph(text_value(project, "objective"))
  let gate = text_value(project, "current_gate")
  let revision = number(project, "revision").to_int()
  self.paragraph("Revision \{revision} · " + text_value(project, "stage"))
  if gate != "" {
    self.paragraph("Current gate " + gate)
  }
  self.row("Refresh project", Refresh)
  self.row("Episodes and scenes", Open(Graph))
  self.heading("G0–G7 production gates")
  let gates = property(project, "gates")
  for code in ["G0", "G1", "G2", "G3", "G4", "G5", "G6", "G7"] {
    let evidence = property(gates, code)
    let name = text_value(evidence, "name")
    let status = text_value(evidence, "status")
    let card = bounds(14.0, self.y, self.width - 28.0, 43.0)
    self.panel(card, panel_color)
    self.label(
      bounds(24.0, self.y, self.width - 135.0, 43.0),
      code + "  " + name,
      bold=true,
    )
    self.label(
      bounds(self.width - 95.0, self.y, 78.0, 43.0),
      status,
      size=12.0,
      color=if status == "passed" { accent_color } else { muted_color },
    )
    self.y += 51.0
  }
}

///|
fn Ui::project_index(self : Ui, model : Model) -> Unit {
  self.heading("Projects")
  self.row("New", Open(Create), primary=true)
  if model.projects.is_empty() {
    self.paragraph("No projects yet.")
  }
  for project in model.projects {
    self.row(project.title, Select(project.id))
    self.paragraph("Revision \{project.revision} · " + project.stage)
  }
  self.row("Refresh project list", Refresh)
}

///|
fn Ui::project_form(self : Ui, model : Model) -> Unit {
  self.heading("Start a saleable episode")
  let draft = model.draft
  let fields = [
    ("id", "Project id", draft.id),
    ("title", "Title", draft.title),
    ("objective", "Payable objective", draft.objective),
    ("audience", "Audience", draft.audience),
    ("channels", "Channels", draft.channels),
    ("owner", "Rights owner", draft.owner),
    ("duration", "Duration seconds", draft.duration),
    ("budget", "Maximum budget CNY", draft.budget),
  ]
  for field in fields {
    self.label(
      bounds(14.0, self.y, self.width - 28.0, 20.0),
      field.1,
      size=12.0,
      color=muted_color,
    )
    self.y += 21.0
    self.row(
      if field.2 == "" {
        "Enter " + field.1
      } else {
        field.2
      },
      Edit(field.0, field.1, field.2),
    )
  }
  if model.pending_write is Some(_) {
    self.paragraph("Creating project and creative drafts…")
  } else {
    self.row(
      if draft.rights {
        "Rights owner confirmed"
      } else {
        "Rights remain pending"
      },
      ConfirmRights,
    )
    self.row("Create governed project", CreateProject, primary=true)
  }
}

///|
fn Ui::creative(self : Ui, model : Model) -> Unit {
  self.heading("Creative")
  if model.pending_page is Some(_) {
    self.paragraph("Loading creative artifacts…")
    return
  }
  if model.project is Null {
    self.paragraph("Select a production project to see its creative drafts.")
    self.row("Projects", Open(Projects))
    return
  }
  if model.creative_draft is Some(draft) {
    self.artifact_detail(model.project, draft, model.pending_write is Some(_))
    return
  }
  for artifact in creative_artifacts {
    let details = property(model.project, artifact.0)
    if details is Object(_) {
      self.row(
        artifact.1 + " · v" + number(details, "version").to_int().to_string(),
        InspectArtifact(artifact.0),
      )
      self.paragraph(text_value(details, "status"))
    }
  }
}

///|
fn Ui::delivery(self : Ui, model : Model) -> Unit {
  self.heading("Delivery")
  if model.selected == "" {
    self.paragraph("Select a production project to see delivery builds.")
    self.row("Projects", Open(Projects))
    return
  }
  let builds = items(property(model.resource, "builds"))
  if builds.is_empty() {
    self.paragraph(
      if model.pending_page is Some(_) {
        "Loading delivery builds…"
      } else {
        "No delivery builds yet."
      },
    )
  }
  for build in builds {
    self.label(
      bounds(14.0, self.y, self.width - 28.0, 24.0),
      text_value(build, "build_id"),
      bold=true,
    )
    self.y += 26.0
    self.paragraph(text_value(build, "state"))
  }
  self.row("Refresh delivery", Refresh)
}

///|
fn workspace_frame(
  model : Model,
  width : Double,
  height : Double,
) -> (@loppia.Frame[Msg], Double) {
  let ui : Ui = {
    width,
    height,
    y: header_height + 14.0 - model.scroll,
    hit_top: header_height,
    commands: [],
    actions: [],
  }
  if model.notice != "" {
    ui.paragraph(model.notice)
  }
  if !model.connected {
    ui.heading("Connect to your Mooncast server")
    ui.row("Connect", Edit("server", "Mooncast server", ""), primary=true)
  } else {
    match model.screen {
      Projects => ui.project_index(model)
      Create => ui.project_form(model)
      Creative => ui.creative(model)
      Delivery => ui.delivery(model)
      Graph => ui.production_graph(model)
      Ledger => ui.episode_ledger(model)
      Overview => ui.project_overview(model)
      Editor => ui.editor(model)
      Export => ui.export_editor(model)
      Review => ui.review(model)
    }
  }
  let bottom = ui.y + model.scroll + 14.0
  ui.header(model.screen)
  (@loppia.Frame::new(commands=ui.commands, actions=ui.actions), bottom)
}

///|
fn scroll_limit(model : Model) -> Double {
  (workspace_frame(model, model.viewport_width, model.viewport_height).1 -
  model.viewport_height).max(0.0)
}

///|
fn workspace_view(model : Model) -> @loppia.View[Msg] {
  @loppia.View::surface(
    (width, height) => workspace_frame(model, width, height).0,
    background=canvas_color,
  )
}
