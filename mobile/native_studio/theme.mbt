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
