///|
#derive(FromJson, ToJson, Eq, Debug)
struct CutNote {
  time : Int32
  text : String
  occurrence : Int32
  source_ms : Int32
  resolved : Bool
}

///|
#derive(FromJson, ToJson, Eq, Debug)
struct CutVersion {
  url : String
  shape : String
  draft : Assembly
  notes : Array[CutNote]
  accepted : Bool
}

///|
fn CutVersion::annotate(
  self : CutVersion,
  time : Int32,
  text : String,
) -> CutVersion {
  let mut offset = 0
  for p in self.draft.parts {
    let end = offset + p.end - p.start
    if time >= offset && time < end && !text.is_blank() {
      let note : CutNote = {
        time,
        text,
        occurrence: p.id,
        source_ms: p.start + time - offset,
        resolved: false,
      }
      return { ..self, notes: [..self.notes, note], accepted: false, }
    }
    offset = end
  }
  self
}

///|
fn review_ms() -> Int32 {
@bridge.call(@bridge.global("Math"),"round",[@bridge.value(@bridge.number(@bridge.alternative(@bridge.get(@bridge.call(@bridge.global("document"),"querySelector",[@bridge.value("#cut-review")]),"currentTime"),()=>@bridge.value(0))) * @bridge.number(@bridge.value(1000)))]).cast()
}

///|
fn seek_review(t : Int32) -> Unit {
let t = @bridge.value(t)
({
let v : @bridge.V = @bridge.call(@bridge.global("document"),"getElementById",[@bridge.value("cut-review")])
if @bridge.truth(v) {
@bridge.call(v,"pause",[]) |> ignore
@bridge.put(v,"currentTime",@bridge.value(@bridge.number(t) / @bridge.number(@bridge.value(1000)))) |> ignore
}
@bridge.missing

}) |> ignore
}

///|
fn CutRoom::record(self : CutRoom, version : CutVersion) -> CutRoom {
  let versions = [version, ..self.versions.filter(v => v.url != version.url)]
  let room = { ..self, versions, output: version.url, comment: "", }
  if !room_store("versions:" + self.key, Json(versions).stringify()) {
    return {
      ..room,
      error: "Review is only in memory. Save the review file before closing.",
    }
  }
  room
}

///|
fn CutRoom::review(self : CutRoom, event : CutAction) -> CutRoom {
  guard self.versions.iter().find_first(v => v.url == self.output) is Some(v) else {
    return self
  }
  match event {
    NoteText(comment) => { ..self, comment, }
    AddNote => self.record(v.annotate(review_ms(), self.comment))
    ResolveNote(i) =>
      self.record({
        ..v,
        accepted: false,
        notes: v.notes.mapi((j, n) => {
          if j == i {
            { ..n, resolved: !n.resolved, }
          } else {
            n
          }
        }),
      })
    AcceptCut if !v.notes.any(n => !n.resolved) =>
      self.record({ ..v, accepted: !v.accepted, })
    SeekNote(n, source) => {
      if source {
        seek_review(n.time)
        audition(
          Json([
            { "start": (n.source_ms - 1200).max(0), "end": n.source_ms + 2500 },
          ]).stringify(),
        )
      } else {
        seek_review(n.time)
      }
      self
    }
    RestoreCut => { ..self.commit_edit(v.draft), shape: v.shape, }
    SaveReview => {
      save_text("cut-review.json", Json(v).stringify())
      self
    }
    _ => self
  }
}

///|
fn review_panel(
  send : @rabbita.Emit[CutAction],
  room : CutRoom,
) -> @rabbita.Html {
  if room.versions.is_empty() {
    return @html.nothing
  }
  let active = room.versions.iter().find_first(v => v.url == room.output)
  @html.details([
    @html.summary("Review exports"),
    @html.div(
      class="cut-tools",
      room.versions.map(v => {
        @html.button(
          class=if room.output == v.url { "is-active" } else { "" },
          on_click=send(SelectVersion(v.url)),
          v.shape +
          " · " +
          v.url[v.url.length() - 8:].to_owned() +
          (if v.accepted { " · Accepted" } else { "" }),
        )
      }),
    ),
    if active is Some(v) {
      @html.div(
        [
          @html.video(
            id="cut-review",
            src=v.url,
            controls=true,
            preload="metadata",
            "Video unavailable.",
          ),
          @html.div(class="cut-tools", [
            @html.input(
              value=room.comment,
              placeholder="Note at current frame",
              on_input=send.map(t => NoteText(t)),
            ),
            @html.button(
              disabled=room.comment.is_blank(),
              on_click=send(AddNote),
              "Add note",
            ),
            @html.button(
              disabled=v.notes.any(n => !n.resolved),
              on_click=send(AcceptCut),
              if v.accepted {
                "Reopen review"
              } else {
                "Accept locally"
              },
            ),
            @html.button(on_click=send(SaveReview), "Save review"),
            if v.accepted {
              @html.div(class="cut-tools", [
                @html.input(
                  value=room.series_name,
                  placeholder="Series name",
                  on_input=send.map(t => SeriesName(t)),
                ),
                @html.button(
                  disabled=room.series_name.is_blank(),
                  on_click=send(SaveMethod),
                  if room.methods.any(m => {
                      m.name == room.series_name.trim().to_owned()
                    }) {
                    "Replace timing preset"
                  } else {
                    "Save timing and frame"
                  },
                ),
              ])
            } else {
              @html.nothing
            },
            @html.a(
              href=v.url,
              download="cut-" + v.shape + ".mp4",
              escape=true,
              "Download version",
            ),
            if v.shape != room.shape || v.draft != room.draft {
              @html.button(on_click=send(RestoreCut), "Restore this edit")
            } else {
              @html.nothing
            },
          ]),
          ..v.notes.mapi((i, n) => {
            @html.div(class="cut-tools", [
              @html.button(on_click=send(SeekNote(n, false)), film_time(n.time)),
              @html.span(n.text),
              @html.button(
                on_click=send(SeekNote(n, true)),
                "Source · use " + n.occurrence.to_string(),
              ),
              @html.button(
                on_click=send(ResolveNote(i)),
                if n.resolved {
                  "Reopen"
                } else {
                  "Resolve"
                },
              ),
            ])
          }),
        ],
      )
    } else {
      @html.nothing
    },
  ])
}
