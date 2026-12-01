///|
let canvas_color : UInt32 = studio_theme.colors.canvas

///|
let panel_color : UInt32 = studio_theme.colors.surface

///|
let label_color : UInt32 = studio_theme.colors.on_surface

///|
let muted_color : UInt32 = studio_theme.colors.on_surface_muted

///|
let accent_color : UInt32 = studio_theme.colors.primary

///|
let header_height = 104.0

///|
priv struct Ui {
  width : Double
  height : Double
  target : @native.FrameTarget?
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
  self.control(
    rect,
    label,
    message,
    variant=if primary { Filled } else { Outlined },
    state=if active { Selected } else { Enabled },
  )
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
    bounds(14.0, self.y, self.width - 28.0, @design.touch_size),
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
fn Ui::header(self : Ui, model : Model) -> Unit {
  self.hit_top = 0.0
  self.commands.push(
    Fill(bounds(0.0, 0.0, self.width, header_height), canvas_color),
  )
  self.commands.push(
    Fill(
      bounds(0.0, header_height - 1.0, self.width, 1.0),
      studio_theme.colors.outline,
    ),
  )
  let column = @design.page_bounds(self.width)
  let end = column.x + column.width
  let refresh = model.connected && model.screen == Overview
  let utilities = if refresh { 200.0 } else { 100.0 }
  self.typeset(
    bounds(column.x, 0.0, column.width - utilities, 52.0),
    "Mooncast",
    Heading,
  )
  if refresh {
    self.control(
      bounds(end - 200.0, 2.0, 100.0, @design.touch_size),
      "Refresh",
      Refresh,
      icon=refresh_icon,
      state=if model.pending_page is Some(_) ||
        model.pending_index is Some(_) ||
        model.pending_write is Some(_) {
        Disabled
      } else {
        Enabled
      },
    )
  }
  self.control(
    bounds(end - 100.0, 2.0, 100.0, @design.touch_size),
    "Server",
    Edit("server", "Mooncast server", ""),
    icon=settings_icon,
    state=if model.pending_write is Some(_) { Disabled } else { Enabled },
  )
  let step = (column.width + 8.0) / 4.0
  let selected = match model.screen {
    Create => Projects
    Graph | Gate | Ledger | Editor | Export | Review => Overview
    screen => screen
  }
  let tabs = [
    ("Projects", Projects),
    ("Overview", Overview),
    ("Creative", Creative),
    ("Delivery", Delivery),
  ]
  for index, tab in tabs {
    self.control(
      bounds(
        column.x - 4.0 + step * index.to_double(),
        52.0,
        step,
        @design.touch_size,
      ),
      tab.0,
      Open(tab.1),
      center=true,
      state=if model.pending_write is Some(_) {
        Disabled
      } else if tab.1 == selected {
        Selected
      } else {
        Enabled
      },
    )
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
  target? : @native.FrameTarget,
) -> (@loppia.Frame[Msg], Double) {
  let ui : Ui = {
    width,
    height,
    target,
    y: header_height + 14.0 - model.scroll,
    hit_top: header_height,
    commands: [],
    actions: [],
  }
  if model.notice != "" && model.screen != Overview {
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
      Gate => ui.gate_detail(model)
      Editor => ui.editor(model)
      Export => ui.export_editor(model)
      Review => ui.review(model)
    }
  }
  let bottom = ui.y + model.scroll + 14.0
  ui.header(model)
  (@loppia.Frame::new(commands=ui.commands, actions=ui.actions), bottom)
}

///|
fn scroll_limit(model : Model, target? : @native.FrameTarget) -> Double {
  (workspace_frame(model, model.viewport_width, model.viewport_height, target?).1 -
  model.viewport_height).max(0.0)
}

///|
fn workspace_view(
  model : Model,
  target : @native.FrameTarget,
) -> @loppia.View[Msg] {
  @loppia.View::surface(
    (width, height) => workspace_frame(model, width, height, target~).0,
    background=canvas_color,
  )
}
