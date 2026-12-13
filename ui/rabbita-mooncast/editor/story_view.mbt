///|
fn scene_attachment(
  blob : @dom.Blob,
  audio : Bool,
) -> @js.Promise[String] {
let blob = @bridge.value(blob)
let audio = @bridge.value(audio)
({fn perform() -> @bridge.V {
(if @bridge.truth(audio) { @bridge.construct(@bridge.global("Promise"),[@bridge.value((resolve : @bridge.V)=>{
let f : @bridge.V = @bridge.construct(@bridge.global("FileReader"),[])
@bridge.put(f,"onload",@bridge.value(()=>{
@bridge.invoke(resolve,[@bridge.get(@bridge.call(@bridge.get(f,"result"),"split",[@bridge.value(",")]),@bridge.text(@bridge.value(1)))])
})) |> ignore
@bridge.put(f,"onerror",@bridge.value(()=>{
@bridge.invoke(resolve,[@bridge.value("")])
})) |> ignore
@bridge.call(f,"readAsDataURL",[blob]) |> ignore
@bridge.missing

})]) } else { @bridge.call(@bridge.call(@bridge.invoke(@bridge.global("createImageBitmap"),[blob]),"then",[@bridge.value((im : @bridge.V)=>{
let c : @bridge.V = @bridge.call(@bridge.global("document"),"createElement",[@bridge.value("canvas")])
@bridge.put(c,"width",@bridge.value(1280)) |> ignore
@bridge.put(c,"height",@bridge.value(720)) |> ignore
let ctx : @bridge.V = @bridge.call(c,"getContext",[@bridge.value("2d")])
let s : @bridge.V = @bridge.call(@bridge.global("Math"),"min",[@bridge.value(@bridge.number(@bridge.get(c,"width")) / @bridge.number(@bridge.get(im,"width"))),@bridge.value(@bridge.number(@bridge.get(c,"height")) / @bridge.number(@bridge.get(im,"height")))])
let w : @bridge.V = @bridge.value(@bridge.number(@bridge.get(im,"width")) * @bridge.number(s))
let h : @bridge.V = @bridge.value(@bridge.number(@bridge.get(im,"height")) * @bridge.number(s))
@bridge.call(ctx,"drawImage",[im,@bridge.value(@bridge.number(@bridge.value(@bridge.number(@bridge.value(1280)) - @bridge.number(w))) / @bridge.number(@bridge.value(2))),@bridge.value(@bridge.number(@bridge.value(@bridge.number(@bridge.value(720)) - @bridge.number(h))) / @bridge.number(@bridge.value(2))),w,h]) |> ignore
@bridge.call(im,"close",[]) |> ignore
return @bridge.get(@bridge.call(@bridge.call(c,"toDataURL",[@bridge.value("image/jpeg"),@bridge.value(0.86)]),"split",[@bridge.value(",")]),@bridge.text(@bridge.value(1)))

})]),"catch",[@bridge.value(()=>{
@bridge.value("")
})]) })
}
perform()}).cast()
}

///|
fn title_image(title : String) -> String {
let title = @bridge.value(title)
({fn perform() -> @bridge.V {
let c : @bridge.V = @bridge.call(@bridge.global("document"),"createElement",[@bridge.value("canvas")])
@bridge.put(c,"width",@bridge.value(1280)) |> ignore
@bridge.put(c,"height",@bridge.value(720)) |> ignore
let ctx : @bridge.V = @bridge.call(c,"getContext",[@bridge.value("2d")])
@bridge.put(ctx,"fillStyle",@bridge.value("#101626")) |> ignore
@bridge.call(ctx,"fillRect",[@bridge.value(0),@bridge.value(0),@bridge.value(1280),@bridge.value(720)]) |> ignore
@bridge.put(ctx,"font",@bridge.value("500 54px system-ui")) |> ignore
@bridge.put(ctx,"fillStyle",@bridge.value("#eef2ff")) |> ignore
@bridge.put(ctx,"textAlign",@bridge.value("center")) |> ignore
let lines : @bridge.V = @bridge.list([@bridge.value("")])
for item_5336 in @bridge.entries(title) {
let ch : @bridge.V = item_5336
if @bridge.truth(@bridge.value(@bridge.number(@bridge.get(@bridge.call(ctx,"measureText",[@bridge.add(@bridge.call(lines,"at",[@bridge.value(-@bridge.number(@bridge.value(1)))]),ch)]),"width")) > @bridge.number(@bridge.value(1080)))) {
@bridge.call(lines,"push",[@bridge.value("")]) |> ignore
}
@bridge.put(lines,@bridge.text(@bridge.value(@bridge.number(@bridge.get(lines,"length")) - @bridge.number(@bridge.value(1)))),@bridge.add(@bridge.get(lines,@bridge.text(@bridge.value(@bridge.number(@bridge.get(lines,"length")) - @bridge.number(@bridge.value(1))))),ch)) |> ignore
}
@bridge.call(lines,"forEach",[@bridge.value((l : @bridge.V,i : @bridge.V)=>{
@bridge.call(ctx,"fillText",[l,@bridge.value(640),@bridge.add(@bridge.value(380),@bridge.value(@bridge.number(@bridge.value(@bridge.number(i) - @bridge.number(@bridge.value(@bridge.number(@bridge.value(@bridge.number(@bridge.get(lines,"length")) - @bridge.number(@bridge.value(1)))) / @bridge.number(@bridge.value(2)))))) * @bridge.number(@bridge.value(70)))),@bridge.value(1080)])
})]) |> ignore
return @bridge.get(@bridge.call(@bridge.call(c,"toDataURL",[@bridge.value("image/jpeg"),@bridge.value(0.9)]),"split",[@bridge.value(",")]),@bridge.text(@bridge.value(1)))

}
perform()}).cast()
}

///|
fn scene_input_id(i : Int32, audio : Bool) -> String {
  "scene-" + i.to_string() + (if audio { "-audio" } else { "-image" })
}

///|
fn story_view(dispatch : @rabbita.Emit[Msg], story : Story) -> @rabbita.Html {
  let send = dispatch.map(a => Compose(a))
  let board = story.board
  @html.details(class="story-board", [
    @html.summary("Create from an article"),
    if story.busy {
      @html.p("Preparing storyboard…")
    } else {
      @html.div(class="cut-tools", [
        @html.label(class="player-open-file", [
          @html.span(
            if board.scenes.is_empty() {
              "Open article or storyboard"
            } else {
              "Replace storyboard"
            },
          ),
          @html.input(
            id="story-source",
            input_type=@html.File,
            accept=".txt,.json,.md",
            on_change=send.map(_ => ImportArticle),
          ),
        ]),
        if board.scenes.is_empty() {
          @html.small("Text paragraphs or article JSON with sections.")
        } else {
          @html.div(class="cut-tools", [
            @html.select(
              attrs=@html.Attrs::build().aria_label("Local narration"),
              on_change=send.map(v => SetVoice(v)),
              [
                ("none", "Silent timing"),
                ("Tingting", "Chinese"),
                ("Samantha", "English"),
                ("Kyoko", "Japanese"),
                ("Thomas", "French"),
              ].map(t => {
                @html.option(value=t.0, selected=board.voice == t.0, t.1)
              }),
            ),
            @html.button(on_click=send(SaveBoard), "Save storyboard"),
            @html.button(on_click=send(BuildStory), "Render locally"),
            if story.result != "" {
              @html.button(
                class="primary",
                on_click=send(PlayStory),
                "Open editable video",
              )
            } else {
              @html.nothing
            },
          ])
        },
      ])
    },
    if story.message != "" {
      @html.p(class="error-text", story.message)
    } else {
      @html.nothing
    },
    if !story.busy && !board.scenes.is_empty() {
      @html.div(
        class="cut-rows",
        board.scenes.mapi((i, s) => {
          @html.div([
            @html.div(class="cut-tools", [
              @html.input(
                value=s.title,
                attrs=@html.Attrs::build().aria_label("Title card"),
                on_input=send.map(v => EditScene(i, "title", v)),
              ),
              @html.label([
                @html.span("Min seconds"),
                @html.input(
                  input_type=@html.Number,
                  value=s.seconds.to_string(),
                  on_input=send.map(v => EditScene(i, "seconds", v)),
                ),
              ]),
              @html.button(
                disabled=i == 0,
                on_click=send(ReorderScene(i, i - 1)),
                "Earlier",
              ),
              @html.button(
                disabled=i + 1 == board.scenes.length(),
                on_click=send(ReorderScene(i, i + 1)),
                "Later",
              ),
            ]),
            @html.textarea(
              value=s.narration,
              attrs=@html.Attrs::build().aria_label("Narration"),
              on_input=send.map(v => EditScene(i, "narration", v)),
              "",
            ),
            @html.div(
              class="cut-tools",
              [
                if s.image != "" && s.image.has_prefix("/9j/") {
                  @html.img(
                    src="data:image/jpeg;base64," + s.image,
                    alt=s.title,
                  )
                } else {
                  @html.nothing
                },
                ..[false, true].map(audio => {
                  @html.label(class="player-open-file", [
                    @html.span(
                      if audio {
                        "Use recording"
                      } else {
                        "Use image"
                      },
                    ),
                    @html.input(
                      id=scene_input_id(i, audio),
                      input_type=@html.File,
                      accept=if audio { "audio/*" } else { "image/*" },
                      on_change=send.map(_ => AttachScene(i, audio)),
                    ),
                  ])
                }),
                if s.image != "" {
                  @html.button(
                    on_click=send(EditScene(i, "image", "")),
                    "Use title",
                  )
                } else {
                  @html.nothing
                },
                if s.recording != "" {
                  @html.button(
                    on_click=send(EditScene(i, "recording", "")),
                    "Remove recording",
                  )
                } else {
                  @html.nothing
                },
              ],
            ),
            @html.details([
              @html.summary("Original and sources"),
              @html.p(s.original),
              @html.p(s.reference),
            ]),
          ])
        }),
      )
    } else {
      @html.nothing
    },
  ])
}
