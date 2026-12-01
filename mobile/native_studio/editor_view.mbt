///|
fn Ui::editor(self : Ui, model : Model) -> Unit {
  let column = @design.page_bounds(self.width)
  self.flow_text(column, "Cut Editor", Title)
  self.y += 8.0
  if model.notice != "" {
    self.status_message(
      column,
      model.notice,
      if model.pending_write is Some(_) ||
        model.notice == "Timeline edit saved." {
        Neutral
      } else {
        Error
      },
    )
  }
  if model.resource is Null {
    if model.pending_page is Some(_) {
      self.status_message(column, "Loading the editor workspace…", Neutral)
    } else {
      self.flow_action(column, "Reload editor", Refresh, icon=refresh_icon)
      if model.resource_title != "" {
        self.flow_action(
          column,
          "Editor projects",
          Open(Editor),
          variant=Quiet,
          icon=back_icon,
        )
      }
    }
    return
  }
  if model.resource_title == "" {
    self.editor_index(column, model)
    return
  }
  self.flow_action(
    column,
    "Editor projects",
    Open(Editor),
    variant=Quiet,
    icon=back_icon,
    state=action_state(model.pending_write is Some(_)),
  )
  let title = model.projects
    .iter()
    .find_first(project => project.id == model.resource_title)
    .map(project => project.title)
    .unwrap_or("")
  self.flow_text(
    column,
    if title == "" {
      model.resource_title
    } else {
      title
    },
    Heading,
  )
  self.y += 12.0
  let timeline = editor_timeline(model.resource)
  let tracks = items(property(timeline, "tracks"))
  let clips : Array[String] = []
  for track in tracks {
    for clip in items(property(track, "clips")) {
      let id = text_value(clip, "clip_id")
      if id != "" {
        clips.push(id)
      }
    }
  }
  let top = self.y
  if column.width >= 680.0 && !clips.is_empty() {
    let timeline_column = { ..column, width: column.width - 304.0, }
    let inspector_column = {
      ..column,
      x: column.x + timeline_column.width + 16.0,
      width: 288.0,
    }
    self.timeline_panel(timeline_column, model, timeline, tracks)
    let timeline_end = self.y
    self.y = top
    self.clip_inspector(inspector_column, model, clips)
    self.y = self.y.max(timeline_end)
  } else {
    self.timeline_panel(column, model, timeline, tracks)
    if !clips.is_empty() {
      self.y += 12.0
      self.clip_inspector(column, model, clips)
    }
  }
}

///|
fn Ui::editor_index(self : Ui, column : @loppia.Rect, model : Model) -> Unit {
  let projects = items(model.resource)
  if projects.is_empty() {
    self.status_message(column, "No editor projects yet.", Neutral)
  }
  for project in projects {
    let id = text_value(project, "project_id")
    if id != "" {
      let card = bounds(column.x, self.y, column.width, 68.0)
      let inner = inset_column(column, 14.0)
      self.design_panel(card)
      self.typeset(
        bounds(inner.x, self.y + 10.0, inner.width - 28.0, 24.0),
        id,
        Heading,
      )
      let revision = number(project, "revision").to_int()
      self.typeset(
        bounds(inner.x, self.y + 36.0, inner.width - 28.0, 20.0),
        "Revision \{revision}",
        Caption,
        color=muted_color,
      )
      self.glyph(
        bounds(inner.x + inner.width - 16.0, self.y + 26.0, 16.0, 16.0),
        chevron_icon,
        muted_color,
      )
      self.action(card, SelectEditor(id))
      self.y += 76.0
    }
  }
  self.flow_action(
    column,
    "Reload projects",
    Refresh,
    variant=Quiet,
    icon=refresh_icon,
  )
}

///|
fn clock_label(seconds : Double) -> String {
  let total = seconds.max(0.0).to_int()
  let minutes = total / 60
  let remainder = total % 60
  "\{minutes}:" +
  (if remainder < 10 { "0" } else { "" }) +
  remainder.to_string()
}

///|
fn Ui::timeline_panel(
  self : Ui,
  column : @loppia.Rect,
  model : Model,
  timeline : Json,
  tracks : Array[Json],
) -> Unit {
  let pending = model.pending_write is Some(_) || model.pending_page is Some(_)
  let rate = number(property(timeline, "timebase"), "ticks_per_second")
  let length = tracks.fold(init=0.0, (total, track) => {
    items(property(track, "clips")).fold(init=total, (end, clip) => {
      end.max(number(clip, "start_tick") + number(clip, "duration_ticks"))
    })
  })
  let revision = number(model.resource, "revision").to_int()
  let occupied = tracks.filter(track => {
    !items(property(track, "clips")).is_empty()
  })
  let extra_tracks = tracks.length() - occupied.length()
  let can_collapse = self.width < 720.0 &&
    extra_tracks > 0 &&
    !occupied.is_empty()
  let visible_tracks = if can_collapse && !model.show_empty_tracks {
    occupied
  } else {
    tracks
  }
  let track_height = if visible_tracks.is_empty() {
    36.0
  } else {
    visible_tracks.length().to_double() * 48.0 + 28.0
  }
  let disclosure_height = if can_collapse { 52.0 } else { 0.0 }
  self.design_panel(
    bounds(
      column.x,
      self.y,
      column.width,
      track_height + disclosure_height + 148.0,
    ),
  )
  let inner = inset_column(column, 12.0)
  self.y += 12.0
  self.typeset(
    bounds(inner.x, self.y, inner.width - 102.0, 28.0),
    "Timeline",
    Heading,
  )
  self.badge(
    bounds(inner.x + inner.width - 98.0, self.y + 2.0, 98.0, 24.0),
    "Revision \{revision}",
    Neutral,
  )
  self.y += 32.0
  if can_collapse {
    let label = if model.show_empty_tracks {
      "Hide empty tracks"
    } else {
      "Show " + counted_label(extra_tracks, "empty track")
    }
    self.flow_action(
      inner,
      label,
      ToggleEmptyTracks,
      variant=Quiet,
      state=if model.show_empty_tracks { Selected } else { Enabled },
    )
  }
  if visible_tracks.is_empty() {
    self.flow_text(
      inner,
      "No tracks in this timeline.",
      Body,
      color=muted_color,
    )
    self.y += 14.0
  } else {
    self.timeline_tracks(
      inner,
      visible_tracks,
      length,
      rate,
      model.clip.map(clip => clip.id).unwrap_or(""),
      pending,
    )
  }
  let (left, right) = half_columns(inner)
  self.control(
    bounds(left.x, self.y, left.width, 48.0),
    "Undo",
    EditTimeline("undo"),
    icon=undo_icon,
    state=action_state(pending || model.edit_undo.is_empty()),
  )
  self.control(
    bounds(right.x, self.y, right.width, 48.0),
    "Redo",
    EditTimeline("redo"),
    icon=redo_icon,
    state=action_state(pending || model.edit_redo.is_empty()),
  )
  self.y += 48.0
  self.control(
    bounds(left.x, self.y, left.width, 48.0),
    "Reload",
    Refresh,
    icon=refresh_icon,
    state=action_state(pending),
  )
  self.control(
    bounds(right.x, self.y, right.width, 48.0),
    "Export",
    OpenExport,
    icon=download_icon,
    variant=Outlined,
    state=action_state(pending),
  )
  self.y += 56.0
}

///|
fn Ui::timeline_tracks(
  self : Ui,
  column : @loppia.Rect,
  tracks : Array[Json],
  length : Double,
  rate : Double,
  selected : String,
  pending : Bool,
) -> Unit {
  let label_width = 62.0
  let lane_x = column.x + label_width
  let lane_width = (column.width - label_width).max(1.0)
  let span = length.max(1.0)
  if rate > 0.0 && length > 0.0 {
    for tick in 0..<3 {
      let fraction = tick.to_double() / 2.0
      let x = lane_x + (lane_width - 48.0).max(0.0) * fraction
      let align : @loppia.TextAlign = match tick {
        0 => Start
        1 => Center
        _ => End
      }
      self.typeset(
        bounds(x, self.y, 48.0, 24.0),
        clock_label(length * fraction / rate),
        Caption,
        color=muted_color,
        align~,
      )
    }
  }
  self.y += 28.0
  for track in tracks {
    let kind = text_value(track, "kind")
    let label = match kind {
      "video" => "Video"
      "audio" => "Audio"
      "overlay" => "Overlay"
      "subtitle" | "caption" => "Captions"
      "" => "Track"
      other => other
    }
    let color = match kind {
      "audio" => timeline_audio
      "subtitle" | "caption" => timeline_caption
      _ => timeline_video
    }
    let lane = bounds(lane_x, self.y + 5.0, lane_width, 38.0)
    if self.visible(lane) {
      self.commands.push(
        Rounded(lane, studio_theme.control_radius, canvas_color),
      )
      self.typeset(
        bounds(column.x, self.y, label_width - 4.0, 48.0),
        label,
        Caption,
        color=muted_color,
      )
      for index, clip in items(property(track, "clips")) {
        let id = text_value(clip, "clip_id")
        let start = (number(clip, "start_tick") / span).clamp(min=0.0, max=1.0)
        let end = ((number(clip, "start_tick") + number(clip, "duration_ticks")) /
        span).clamp(min=start, max=1.0)
        let x = lane_x + start * lane_width
        let width = (end - start) * lane_width
        if id != "" && width > 0.0 {
          let active = id == selected
          let drawn = (width - 2.0).max(0.75).min(width)
          let clip_rect = bounds(x, self.y + 8.0, drawn, 32.0)
          self.commands.push(
            Rounded(
              clip_rect,
              4.0,
              if active {
                studio_theme.colors.primary
              } else {
                color
              },
            ),
          )
          let number = (index + 1).to_string()
          if drawn >= 10.0 + 7.0 * number.length().to_double() {
            self.typeset(
              clip_rect,
              number,
              Caption,
              color=if active {
                studio_theme.colors.on_primary
              } else {
                label_color
              },
              align=Center,
            )
          }
          if !pending {
            self.action(bounds(x, self.y, width, 48.0), ChooseClip(id))
          }
        }
      }
    }
    self.y += 48.0
  }
}

///|
fn Ui::clip_inspector(
  self : Ui,
  column : @loppia.Rect,
  model : Model,
  clips : Array[String],
) -> Unit {
  let inner = inset_column(column, 12.0)
  let top = self.y
  // Allocate the panel from the same field geometry used below.
  let panel_index = self.commands.length()
  self.y += 12.0
  self.flow_text(inner, "Clip inspector", Heading)
  self.y += 8.0
  let pending = model.pending_write is Some(_) || model.pending_page is Some(_)
  if model.clip is Some(clip) {
    self.flow_text(inner, clip.id, Label, max_lines=2)
    self.y += 4.0
    let index = clips.search(clip.id).unwrap_or(0)
    let (left, right) = half_columns(inner)
    self.control(
      bounds(left.x, self.y, left.width, 48.0),
      "Previous",
      ChooseClip(clips[(index - 1).max(0)]),
      icon=back_icon,
      state=action_state(pending || index == 0),
    )
    self.control(
      bounds(right.x, self.y, right.width, 48.0),
      "Next",
      ChooseClip(clips[(index + 1).min(clips.length() - 1)]),
      icon=chevron_icon,
      state=action_state(pending || index == clips.length() - 1),
    )
    self.y += 52.0
    self.input_field(
      inner,
      "move-start",
      "Timeline start (seconds)",
      clip.move_to,
      disabled=pending,
    )
    self.flow_action(
      inner,
      "Apply move",
      EditTimeline("move"),
      state=action_state(pending),
    )
    let trim_top = self.y
    self.input_field(
      left,
      "source-in",
      "Source in (seconds)",
      clip.in_point,
      disabled=pending,
    )
    self.y = trim_top
    self.input_field(
      right,
      "source-out",
      "Source out (seconds)",
      clip.out_point,
      disabled=pending,
    )
    self.flow_action(
      inner,
      "Apply trim",
      EditTimeline("trim"),
      state=action_state(pending),
    )
    self.input_field(
      inner,
      "split-at",
      "Split at (seconds)",
      clip.split_at,
      disabled=pending,
    )
    self.flow_action(
      inner,
      "Split clip",
      EditTimeline("split"),
      state=action_state(pending),
    )
  } else if clips.get(0) is Some(first) {
    self.flow_action(
      inner,
      "Select first clip",
      ChooseClip(first),
      state=action_state(pending),
    )
  }
  self.y += 8.0
  self.panel_behind(
    panel_index,
    bounds(column.x, top, column.width, self.y - top),
  )
}
