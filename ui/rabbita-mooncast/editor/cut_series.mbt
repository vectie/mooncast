///|
// Deliberate allowlist: no source keys, text, references, notes or decisions.
#derive(FromJson, ToJson, Eq, Debug)
struct SeriesMethod {
  name : String
  lengths : Array[Int32]
  shape : String
}

///|
fn CutVersion::preset(self : CutVersion, name : String) -> SeriesMethod {
  {
    name,
    shape: self.shape,
    lengths: self.draft.parts.map(p => p.end - p.start),
  }
}

///|
fn SeriesMethod::plan(
  self : SeriesMethod,
  from : Int32,
  limit : Int32,
) -> Array[LineCue] {
  let mut start = from
  let ranges = []
  for i, length in self.lengths {
    if length < 100 || start > limit - length {
      return []
    }
    ranges.push(LineCue::{
      id: i + 1,
      start,
      end: start + length,
      text: "",
      translation: "",
    })
    start += length
  }
  ranges
}

///|
fn CutRoom::series_action(self : CutRoom, action : CutAction) -> CutRoom {
  match action {
    SeriesName(series_name) => { ..self, series_name, }
    SaveMethod => {
      let name = self.series_name.trim().to_owned()
      guard !name.is_blank() &&
        self.versions.iter().find_first(v => v.url == self.output && v.accepted)
        is Some(v) else {
        return self
      }
      let methods = [v.preset(name), ..self.methods.filter(m => m.name != name)]
      if room_store("series", Json(methods).stringify()) {
        { ..self, methods, series_name: "", error: "", }
      } else {
        { ..self, error: "Cannot save series settings.", }
      }
    }
    DropMethod(name) => {
      let methods = self.methods.filter(m => m.name != name)
      if room_store("series", Json(methods).stringify()) {
        { ..self, methods, }
      } else {
        { ..self, error: "Could not remove the preset.", }
      }
    }
    TryMethod(preset, apply) => {
      let ranges = preset.plan(self.mark.unwrap_or(0), media_ms(true))
      if ranges.is_empty() {
        return {
          ..self,
          error: "Not enough media after the mark. Move the mark earlier.",
        }
      }
      if !apply {
        audition(Json(ranges).stringify())
        return { ..self, error: "", }
      }
      {
        ..self.commit_edit(self.draft.propose(ranges, false)),
        shape: preset.shape,
      }
    }
    _ => self
  }
}

///|
fn preset_panel(
  send : @rabbita.Emit[CutAction],
  room : CutRoom,
) -> @rabbita.Html {
  if room.methods.is_empty() {
    return @html.nothing
  }
  @html.details(
    [
      @html.summary("Use a series preset"),
      @html.small(
        "Start at the mark or the beginning. Appends consecutive shots using only saved durations and frame size.",
      ),
      ..room.methods.map(m => {
        @html.div(class="cut-tools", [
          @html.span(
            m.name +
            " · " +
            m.shape +
            " · " +
            m.lengths.length().to_string() +
            " shots · " +
            film_time(m.lengths.fold(init=0, fn(t, n) { t + n })),
          ),
          @html.button(on_click=send(TryMethod(m, false)), "Preview timing"),
          @html.button(
            on_click=send(TryMethod(m, true)),
            "Append and set frame",
          ),
          @html.button(on_click=send(DropMethod(m.name)), "Forget preset"),
        ])
      }),
    ],
  )
}
