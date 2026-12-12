///|
extern "js" fn scene_attachment(
  blob : @dom.Blob,
  audio : Bool,
) -> @js.Promise[String] =
  #|(blob,audio)=>audio?new Promise(resolve=>{const f=new FileReader();f.onload=()=>resolve(f.result.split(",")[1]);f.onerror=()=>resolve("");f.readAsDataURL(blob)}):
  #| createImageBitmap(blob).then(im=>{const c=document.createElement("canvas");c.width=1280;c.height=720;
  #| const ctx=c.getContext("2d"),s=Math.min(c.width/im.width,c.height/im.height),w=im.width*s,h=im.height*s;
  #| ctx.drawImage(im,(1280-w)/2,(720-h)/2,w,h);im.close();return c.toDataURL("image/jpeg",.86).split(",")[1]}).catch(()=>"")

///|
extern "js" fn title_image(title : String) -> String =
  #|title=>{const c=document.createElement("canvas");c.width=1280;c.height=720;const ctx=c.getContext("2d");
  #|ctx.fillStyle="#101626";ctx.fillRect(0,0,1280,720);ctx.font="500 54px system-ui";ctx.fillStyle="#eef2ff";ctx.textAlign="center";
  #|const lines=[""];for(const ch of title){if(ctx.measureText(lines.at(-1)+ch).width>1080)lines.push("");lines[lines.length-1]+=ch}
  #|lines.forEach((l,i)=>ctx.fillText(l,640,380+(i-(lines.length-1)/2)*70,1080));
  #|return c.toDataURL("image/jpeg",.9).split(",")[1]}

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
