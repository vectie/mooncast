///|
// Mooncast Studio surface and text roles from ui/rabbita-mooncast/studio/studio.css.
let studio_theme : @design.Theme = @design.Theme::new({
  canvas: 0xFF080A0EU,
  surface: 0xFF11151BU,
  raised: 0xFF171C23U,
  outline: 0xFF252B34U,
  outline_strong: 0xFF3A424EU,
  on_surface: 0xFFF4F6F8U,
  on_surface_muted: 0xFFB1B8C2U,
  primary: 0xFFB8FF61U,
  on_primary: 0xFF0A0C0FU,
  primary_container: 0xFF23301BU,
  on_primary_container: 0xFFCAFF89U,
  success_container: 0xFF192C22U,
  on_success_container: 0xFFA6E5B8U,
  error_container: 0xFF372129U,
  on_error_container: 0xFFFFB3BEU,
})

///|
// Track hues retain the distinctions used in the Lepusa Cut Editor.
let timeline_video : UInt32 = 0xFF35486BU

///|
let timeline_audio : UInt32 = 0xFF284D43U

///|
let timeline_caption : UInt32 = 0xFF4F3A63U

///|
// Paths are the MoonVis suite icons in docs/assets/icon-language/svg.
let refresh_icon : @design.Icon = {
  path: "M20 4v6h-6M4 20v-6h6M20 10a8 8 0 0 0-14-5M4 14a8 8 0 0 0 14 5",
  weight: 1.65,
}

///|
let settings_icon : @design.Icon = {
  path: "M3 6h3m5 0h10M3 12h10m5 0h3M3 18h3m5 0h10M6 6a2.5 2.5 0 1 0 5 0a2.5 2.5 0 1 0-5 0M13 12a2.5 2.5 0 1 0 5 0a2.5 2.5 0 1 0-5 0M6 18a2.5 2.5 0 1 0 5 0a2.5 2.5 0 1 0-5 0",
  weight: 1.65,
}

///|
let edit_icon : @design.Icon = {
  path: "m15 4 5 5M3 21l1-6L16 3a2.1 2.1 0 0 1 3 0l2 2a2.1 2.1 0 0 1 0 3L9 20l-6 1Z",
  weight: 1.65,
}

///|
let review_icon : @design.Icon = {
  path: "M13 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2v6M7 7h10M7 11h6M7 15h3m4 3 3 3 5-6",
  weight: 1.65,
}

///|
let chevron_icon : @design.Icon = { path: "m9 5 7 7-7 7", weight: 1.65, }

///|
let back_icon : @design.Icon = { path: "m15 5-7 7 7 7", weight: 1.65, }

///|
let play_icon : @design.Icon = { path: "m7 3 14 9-14 9V3Z", weight: 1.65, }

///|
let check_icon : @design.Icon = { path: "m4 12 5 5L20 6", weight: 1.65, }

///|
let link_icon : @design.Icon = {
  path: "m10 7 3-3a5 5 0 0 1 7 7l-3 3M7 10l-3 3a5 5 0 0 0 7 7l3-3M8 16l8-8",
  weight: 1.65,
}

///|
let undo_icon : @design.Icon = {
  path: "M9 4 3 10l6 6M3 10h11a7 7 0 0 1 7 7v3",
  weight: 1.65,
}

///|
let redo_icon : @design.Icon = {
  path: "m15 4 6 6-6 6M21 10H10a7 7 0 0 0-7 7v3",
  weight: 1.65,
}

///|
let download_icon : @design.Icon = {
  path: "M12 3v13m-5-5 5 5 5-5M4 15v5a1 1 0 0 0 1 1h14a1 1 0 0 0 1-1v-5",
  weight: 1.65,
}

///|
fn Ui::control(
  self : Ui,
  rect : @loppia.Rect,
  title : String,
  message : Msg,
  variant~ : @design.ButtonVariant = Quiet,
  state~ : @design.ButtonState = Enabled,
  icon? : @design.Icon,
  center~ : Bool = false,
) -> Unit {
  guard self.visible(rect) else { return }
  self.commands.append(
    studio_theme.button(rect, title, variant, state~, icon?, center~),
  )
  if !(state is Disabled) {
    self.action(rect, message)
  }
}

///|
fn Ui::visible(self : Ui, rect : @loppia.Rect) -> Bool {
  rect.y + rect.height > self.hit_top &&
  rect.y < self.height &&
  rect.width > 0.0
}

///|
fn Ui::typeset(
  self : Ui,
  rect : @loppia.Rect,
  text : String,
  role : @design.TextRole,
  color~ : UInt32 = studio_theme.colors.on_surface,
  lines~ : Int32 = 1,
  align~ : @loppia.TextAlign = Start,
) -> Unit {
  if self.visible(rect) && text != "" {
    self.commands.push(
      studio_theme.text(rect, text, role, color~, lines~, align~),
    )
  }
}

///|
fn Ui::design_panel(
  self : Ui,
  rect : @loppia.Rect,
  raised~ : Bool = false,
) -> Unit {
  if self.visible(rect) {
    self.commands.append(studio_theme.panel(rect, raised~))
  }
}

///|
fn Ui::panel_behind(self : Ui, index : Int32, rect : @loppia.Rect) -> Unit {
  if self.visible(rect) {
    for offset, draw in studio_theme.panel(rect) {
      self.commands.insert(index + offset, draw)
    }
  }
}

///|
fn Ui::badge(
  self : Ui,
  rect : @loppia.Rect,
  label : String,
  tone : @design.Tone,
) -> Unit {
  if self.visible(rect) {
    self.commands.append(studio_theme.badge(rect, label, tone))
  }
}

///|
fn Ui::glyph(
  self : Ui,
  rect : @loppia.Rect,
  icon : @design.Icon,
  ink : UInt32,
) -> Unit {
  if self.visible(rect) {
    self.commands.push(icon.draw(rect, ink))
  }
}

///|
fn Ui::flow_text(
  self : Ui,
  column : @loppia.Rect,
  text : String,
  role : @design.TextRole,
  max_lines~ : Int32 = 2,
  color~ : UInt32 = label_color,
) -> Unit {
  let count = self.text_lines(text, column.width, role, max_lines)
  let height = studio_theme.typography(role).line_height * count.to_double()
  self.typeset(
    bounds(column.x, self.y, column.width, height),
    text,
    role,
    color~,
    lines=count,
  )
  self.y += height
}

///|
fn Ui::flow_action(
  self : Ui,
  column : @loppia.Rect,
  label : String,
  message : Msg,
  variant~ : @design.ButtonVariant = Outlined,
  state~ : @design.ButtonState = Enabled,
  icon? : @design.Icon,
) -> Unit {
  self.control(
    bounds(column.x, self.y, column.width, @design.touch_size),
    label,
    message,
    variant~,
    state~,
    icon?,
  )
  self.y += @design.touch_size + 4.0
}

///|
fn Ui::input_field(
  self : Ui,
  column : @loppia.Rect,
  field : String,
  label : String,
  value : String,
  placeholder~ : String = "Edit",
  disabled~ : Bool = false,
) -> Unit {
  self.flow_text(column, label, Caption, color=muted_color)
  self.flow_action(
    column,
    if value == "" {
      placeholder
    } else {
      value
    },
    Edit(field, label, value),
    state=if disabled { Disabled } else { Enabled },
  )
}

///|
fn inset_column(column : @loppia.Rect, inset : Double) -> @loppia.Rect {
  {
    ..column,
    x: column.x + inset,
    width: (column.width - 2.0 * inset).max(0.0),
  }
}

///|
fn half_columns(column : @loppia.Rect) -> (@loppia.Rect, @loppia.Rect) {
  let width = (column.width - 8.0) / 2.0
  ({ ..column, width, }, { ..column, x: column.x + width + 8.0, width, })
}

///|
fn action_state(disabled : Bool) -> @design.ButtonState {
  if disabled {
    Disabled
  } else {
    Enabled
  }
}

///|
fn Ui::project_row(
  self : Ui,
  column : @loppia.Rect,
  title : String,
  detail : String,
  action? : Msg,
) -> Unit {
  let top = self.y
  let index = self.commands.length()
  let inner = inset_column(column, 14.0)
  let text = {
    ..inner,
    width: inner.width - (if action is Some(_) { 24.0 } else { 0.0 }),
  }
  self.y += 10.0
  self.flow_text(text, title, Heading)
  if detail != "" {
    self.y += 2.0
    self.flow_text(text, detail, Body, color=muted_color)
  }
  self.y = (self.y + 10.0).max(top + @design.touch_size)
  let card = bounds(column.x, top, column.width, self.y - top)
  if action is Some(message) {
    self.glyph(
      bounds(
        inner.x + inner.width - 16.0,
        top + (card.height - 16.0) / 2.0,
        16.0,
        16.0,
      ),
      chevron_icon,
      muted_color,
    )
    self.action(card, message)
  }
  self.panel_behind(index, card)
  self.y += 8.0
}
