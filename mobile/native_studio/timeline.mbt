///|
priv struct ClipDraft {
  id : String
  track : String
  rate : Double
  start : Double
  duration : Double
  source_in : Double
  move_to : String
  in_point : String
  out_point : String
  split_at : String
}

///|
fn ClipDraft::change(
  self : ClipDraft,
  field : String,
  value : String,
) -> ClipDraft {
  match field {
    "move-start" => { ..self, move_to: value, }
    "source-in" => { ..self, in_point: value, }
    "source-out" => { ..self, out_point: value, }
    _ => { ..self, split_at: value, }
  }
}

///|
fn editor_timeline(view : Json) -> Json {
  property(property(view, "snapshot"), "timeline")
}

///|
fn find_clip(view : Json, id : String) -> ClipDraft? {
  let timeline = editor_timeline(view)
  let rate = number(property(timeline, "timebase"), "ticks_per_second")
  guard rate > 0.0 else { return None }
  for track in items(property(timeline, "tracks")) {
    for clip in items(property(track, "clips")) {
      if text_value(clip, "clip_id") == id {
        let start = number(clip, "start_tick")
        let duration = number(clip, "duration_ticks")
        let source_in = number(clip, "source_in_tick")
        let source_out = number(clip, "source_out_tick")
        return Some({
          id,
          track: text_value(track, "track_id"),
          rate,
          start,
          duration,
          source_in,
          move_to: (start / rate).to_string(),
          in_point: (source_in / rate).to_string(),
          out_point: (source_out / rate).to_string(),
          split_at: ((start + duration / 2.0) / rate).to_string(),
        })
      }
    }
  }
  None
}

///|
fn select_clip(model : Model, id : String) -> (Model, Array[Effect]) {
  (
    { ..model, clip: find_clip(model.resource, id), scroll: 0.0, notice: "", },
    [],
  )
}

///|
fn parse_ticks(text : String, rate : Double) -> Double? {
  let value = @string.parse_double(text) catch { _ => return None }
  let ticks = (value * rate).round()
  if ticks.is_finite() && ticks >= 0.0 && ticks < 9.0e15 {
    Some(ticks)
  } else {
    None
  }
}

///|
fn ClipDraft::edit_payload(
  self : ClipDraft,
  kind : String,
  key : String,
) -> Json? {
  match kind {
    "move" =>
      parse_ticks(self.move_to, self.rate).map(start => {
        "clip_id": self.id,
        "track_id": self.track,
        "start_tick": start,
      })
    "trim" => {
      guard parse_ticks(self.in_point, self.rate) is Some(start) &&
        parse_ticks(self.out_point, self.rate) is Some(end) &&
        end > start else {
        return None
      }
      let aligned_start = self.start + start - self.source_in
      if aligned_start < 0.0 {
        return None
      }
      Some({
        "clip_id": self.id,
        "start_tick": aligned_start,
        "source_in_tick": start,
        "source_out_tick": end,
      })
    }
    "split" => {
      guard parse_ticks(self.split_at, self.rate) is Some(point) &&
        point > self.start &&
        point < self.start + self.duration else {
        return None
      }
      Some({
        "clip_id": self.id,
        "split_tick": point,
        "left_clip_id": key + "-l",
        "right_clip_id": key + "-r",
      })
    }
    _ => None
  }
}

///|
fn edit_timeline(model : Model, kind : String) -> (Model, Array[Effect]) {
  guard model.screen == Editor &&
    model.resource_title != "" &&
    text_value(model.resource, "project_id") == model.resource_title &&
    model.client_id != "" else {
    return (model, [])
  }
  let id = model.request_id + 1
  let key = "loppia-" + model.client_id + "-" + id.to_string()
  let payload : Json? = match kind {
    "undo" =>
      model.edit_undo.last().map(target => { "target_command_id": target })
    "redo" =>
      model.edit_redo.last().map(target => { "target_command_id": target })
    _ => model.clip.bind(clip => clip.edit_payload(kind, key))
  }
  guard payload is Some(payload) else {
    return (
      { ..model, notice: "Enter valid clip times within the timeline.", },
      [],
    )
  }
  let revision = number(model.resource, "revision")
  let body : Json = {
    "command": { "type": kind, "payload": payload },
    "expected_revision": revision,
    "idempotency_key": key,
  }
  (
    {
      ..model,
      request_id: id,
      pending_write: Some(id),
      edit_operation: kind,
      edit_command_id: "http:" + key,
      notice: "Saving timeline edit…",
    },
    [
      Request(
        id,
        "POST",
        "/api/editor/projects/" +
        path_segment(model.resource_title) +
        "/commands",
        body,
      ),
    ],
  )
}

///|
fn drop_history(stack : Array[String]) -> Array[String] {
  stack[0:stack.length() - 1].to_owned()
}

///|
fn editor_command_finished(
  model : Model,
  response : Json,
) -> (Model, Array[Effect]) {
  guard text_value(response, "project_id") == model.resource_title &&
    number(response, "revision") > number(model.resource, "revision") else {
    return (
      {
        ..model,
        notice: "The edit receipt could not be verified. Reload the timeline.",
      },
      [],
    )
  }
  let (undo, redo) = match model.edit_operation {
    "undo" =>
      (
        drop_history(model.edit_undo),
        model.edit_redo + [model.edit_undo.last().unwrap_or("")],
      )
    "redo" =>
      (
        model.edit_undo + [model.edit_redo.last().unwrap_or("")],
        drop_history(model.edit_redo),
      )
    _ => (model.edit_undo + [model.edit_command_id], [])
  }
  (
    {
      ..model,
      resource: response,
      edit_undo: undo,
      edit_redo: redo,
      clip: model.clip.bind(clip => find_clip(response, clip.id)),
      scroll: 0.0,
      notice: "Timeline edit saved.",
    },
    [],
  )
}
