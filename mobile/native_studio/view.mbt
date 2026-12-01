///|
let canvas_color : UInt32 = studio_theme.colors.canvas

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
fn Ui::action(self : Ui, rect : @loppia.Rect, message : Msg) -> Unit {
  let top = rect.y.max(self.hit_top)
  let bottom = (rect.y + rect.height).min(self.height)
  if top < bottom {
    self.actions.push((bounds(rect.x, top, rect.width, bottom - top), message))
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
  let column = @design.page_bounds(self.width)
  self.flow_text(column, "Projects", Title)
  self.y += 12.0
  self.flow_action(column, "New project", Open(Create), variant=Filled)
  self.y += 8.0
  if model.pending_index is Some(_) && model.projects.is_empty() {
    self.status_message(column, "Loading projects…", Neutral)
  } else if model.projects.is_empty() {
    self.status_message(column, "No projects yet.", Neutral)
  }
  for project in model.projects {
    let title = if project.title == "" { project.id } else { project.title }
    self.project_row(
      column,
      title,
      "Revision \{project.revision} · " + project.stage,
      action=Select(project.id),
    )
  }
  self.flow_action(
    column,
    "Refresh project list",
    Refresh,
    variant=Quiet,
    icon=refresh_icon,
    state=action_state(model.pending_index is Some(_)),
  )
}

///|
fn Ui::project_form(self : Ui, model : Model) -> Unit {
  let column = @design.page_bounds(self.width)
  self.flow_action(
    column,
    "Projects",
    Open(Projects),
    variant=Quiet,
    icon=back_icon,
    state=action_state(model.pending_write is Some(_)),
  )
  self.flow_text(column, "Start a saleable episode", Title)
  self.y += 16.0
  let draft = model.draft
  let pending = model.pending_write is Some(_)
  let top = self.y
  let index = self.commands.length()
  let inner = inset_column(column, 14.0)
  self.y += 14.0
  let fields = [
    ("id", "Project ID", draft.id),
    ("title", "Title", draft.title),
    ("objective", "Payable objective", draft.objective),
    ("audience", "Audience", draft.audience),
    ("channels", "Channels", draft.channels),
    ("owner", "Rights owner", draft.owner),
    ("duration", "Duration in seconds", draft.duration),
    ("budget", "Maximum budget (CNY)", draft.budget),
  ]
  for (key, label, value) in fields {
    self.input_field(inner, key, label, value, disabled=pending)
  }
  self.flow_action(
    inner,
    if draft.rights {
      "Rights owner confirmed"
    } else {
      "Confirm rights owner"
    },
    ConfirmRights,
    state=if pending {
      Disabled
    } else if draft.rights {
      Selected
    } else {
      Enabled
    },
    icon?=if draft.rights { Some(check_icon) } else { None },
  )
  self.flow_action(
    inner,
    "Create governed project",
    CreateProject,
    variant=Filled,
    state=action_state(pending),
  )
  if pending {
    self.flow_text(
      inner,
      "Creating project and creative drafts…",
      Body,
      color=muted_color,
    )
  }
  self.y += 12.0
  self.panel_behind(index, bounds(column.x, top, column.width, self.y - top))
}

///|
fn Ui::creative(self : Ui, model : Model) -> Unit {
  let column = @design.page_bounds(self.width)
  self.flow_text(column, "Creative", Title)
  self.y += 12.0
  if model.pending_page is Some(_) {
    self.status_message(column, "Loading creative artifacts…", Neutral)
    return
  }
  if model.project is Null {
    self.status_message(
      column,
      "Select a production project to see its creative drafts.",
      Neutral,
    )
    self.flow_action(column, "Projects", Open(Projects))
    return
  }
  if model.creative_draft is Some(draft) {
    self.artifact_detail(
      column,
      model.project,
      draft,
      model.pending_write is Some(_),
    )
    return
  }
  for (key, title) in creative_artifacts {
    let details = property(model.project, key)
    if details is Object(_) {
      let version = number(details, "version").to_int()
      let status = text_value(details, "status")
      self.project_row(
        column,
        title,
        "Version \{version} · " + status,
        action=InspectArtifact(key),
      )
    }
  }
}

///|
fn Ui::delivery(self : Ui, model : Model) -> Unit {
  let column = @design.page_bounds(self.width)
  self.flow_text(column, "Delivery", Title)
  self.y += 12.0
  if model.selected == "" {
    self.status_message(
      column,
      "Select a production project to see delivery builds.",
      Neutral,
    )
    self.flow_action(column, "Projects", Open(Projects))
    return
  }
  let loading = model.pending_page is Some(_)
  let builds = items(property(model.resource, "builds"))
  if builds.is_empty() {
    self.status_message(
      column,
      if loading {
        "Loading delivery builds…"
      } else {
        "No delivery builds yet."
      },
      Neutral,
    )
  }
  for build in builds {
    self.project_row(
      column,
      text_value(build, "build_id"),
      text_value(build, "state"),
    )
  }
  self.flow_action(
    column,
    "Refresh delivery",
    Refresh,
    variant=Quiet,
    icon=refresh_icon,
    state=action_state(loading),
  )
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
  if model.notice != "" &&
    !(model.screen is (Overview | Editor | Export | Review)) {
    ui.status_message(@design.page_bounds(width), model.notice, Neutral)
  }
  if !model.connected {
    let column = @design.page_bounds(width)
    ui.flow_text(column, "Connect to your Mooncast server", Title)
    ui.y += 12.0
    ui.flow_action(
      column,
      "Connect",
      Edit("server", "Mooncast server", ""),
      variant=Filled,
      icon=link_icon,
    )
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
