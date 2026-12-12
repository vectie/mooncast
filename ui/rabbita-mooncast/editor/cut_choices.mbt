///|
#derive(Eq, Debug)
struct Suggestion {
  title : String
  ranges : Array[LineCue]
}

///|
// A local, explainable editor: compare matched excerpts with a context
// assembly. Never silently delete an accepted occurrence.
fn Assembly::choices(self : Assembly, query : String) -> Array[Suggestion] {
  let words = query.trim().to_owned().to_lower()
  if self.cues.is_empty() {
    return []
  }
  let hits = []
  let context : Array[LineCue] = []
  for i, c in self.cues {
    if words != "" &&
      !c.text.to_lower().contains(words) &&
      !c.translation.to_lower().contains(words) {
      continue
    }
    if hits.length() == 3 {
      break
    }
    hits.push(c)
    let before = self.cues[(i - 1).max(0)]
    let after = self.cues[(i + 1).min(self.cues.length() - 1)]
    let start = if c.start - before.end <= 3000 {
      before.start
    } else {
      c.start
    }
    let end = if after.start - c.end <= 3000 {
      after.end.max(c.end)
    } else {
      c.end
    }
    if context.last() is Some(last) && last.end >= start {
      context[context.length() - 1] = { ..last, end: last.end.max(end), }
    } else {
      context.push(LineCue::{ ..c, start, end, })
    }
  }
  if hits.is_empty() {
    return []
  }
  let first = Suggestion::{ title: "Matching lines", ranges: hits, }
  if context == hits {
    if hits.length() == 1 {
      return [first]
    }
    return [first, { title: "Last point first", ranges: hits.rev(), }]
  }
  [first, { title: "With surrounding lines", ranges: context, }]
}

///|
fn Assembly::propose(
  self : Assembly,
  ranges : Array[LineCue],
  replace : Bool,
) -> Assembly {
  let mut out = if replace {
    { ..self, parts: self.parts.filter(p => p.locked), }
  } else {
    self
  }
  for c in ranges {
    if replace &&
      out.parts.any(p => p.locked && p.start == c.start && p.end == c.end) {
      continue
    }
    out = out.append(c.start, c.end)
  }
  out
}

///|
fn choice_panel(
  send : @rabbita.Emit[CutAction],
  room : CutRoom,
) -> @rabbita.Html {
  let draft = room.draft
  if draft.cues.is_empty() {
    return @html.nothing
  }
  let choices = draft.choices(room.search)
  @html.details(
    [
      @html.summary("Compare local cuts"),
      @html.small(
        "First three matches for the transcript search, in source order. Check qualifications before using a short excerpt.",
      ),
      if choices.is_empty() {
        @html.p("No matching lines. Change the search.")
      } else {
        @html.nothing
      },
      ..choices.map(choice => {
        let duration = choice.ranges.fold(init=0, fn(t, c) {
          t + c.end - c.start
        })
        @html.div(
          [
            @html.div(class="cut-tools", [
              @html.button(
                on_click=send(AuditionChoice(choice.ranges)),
                "Play · " + choice.title,
              ),
              @html.span(film_time(duration)),
              @html.button(
                on_click=send(UseChoice(choice.ranges, false)),
                "Append all",
              ),
              if !draft.parts.is_empty() {
                @html.button(
                  on_click=send(UseChoice(choice.ranges, true)),
                  "Keep locked first, replace rest",
                )
              } else {
                @html.nothing
              },
            ]),
            ..choice.ranges.map(c => {
              @html.div(class="cut-tools", [
                @html.button(
                  on_click=send(AuditionChoice([c])),
                  film_time(c.start) + " – " + film_time(c.end),
                ),
                @html.button(on_click=send(TakeLine(c)), "Add this"),
                @html.span(
                  draft.cues
                  .iter()
                  .filter(x => x.start < c.end && x.end > c.start)
                  .map(x => x.text)
                  .join(" "),
                ),
              ])
            }),
          ],
        )
      }),
    ],
  )
}
