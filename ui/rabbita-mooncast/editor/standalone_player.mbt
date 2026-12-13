///|
fn standalone_player_route() -> Bool {
@bridge.call(@bridge.get(@bridge.global("location"),"pathname"),"endsWith",[@bridge.value("/player")]).cast()
}

///|
fn standalone_player_location(player : Bool) -> Unit {
let player = @bridge.value(player)
({fn perform() -> @bridge.V {
if @bridge.truth(@bridge.alternative(@bridge.value(!@bridge.truth(@bridge.get(@bridge.global("globalThis"),"location"))),()=>@bridge.value(!@bridge.truth(@bridge.get(@bridge.global("globalThis"),"history"))))) {
return @bridge.missing
}
let prefix : @bridge.V = (if @bridge.truth(@bridge.call(@bridge.get(@bridge.global("location"),"pathname"),"startsWith",[@bridge.value("/apps/mooncast/")])) { @bridge.value("/apps/mooncast") } else { @bridge.value("") })
@bridge.call(@bridge.global("history"),"replaceState",[@bridge.null_value,@bridge.value(""),@bridge.add(prefix,(if @bridge.truth(player) { @bridge.value("/editor/player") } else { @bridge.value("/editor") }))]) |> ignore
@bridge.missing

}
perform()}) |> ignore
}

///|
fn standalone_player_release(url : String) -> Unit {
let url = @bridge.value(url)
({
@bridge.method_if(@bridge.method_if(@bridge.get(@bridge.global("globalThis"),"document"),"getElementById",[@bridge.value("standalone-video")]),"pause",[]) |> ignore
if @bridge.truth(@bridge.call(url,"startsWith",[@bridge.value("blob:")])) {
@bridge.call(@bridge.global("URL"),"revokeObjectURL",[url]) |> ignore
}
@bridge.missing

}) |> ignore
}

///|
fn standalone_player_pause() -> Unit {
@bridge.method_if(@bridge.method_if(@bridge.get(@bridge.global("globalThis"),"document"),"getElementById",[@bridge.value("standalone-video")]),"pause",[]) |> ignore
}

///|
fn standalone_player_render_url(model : Model) -> String {
  if model.export_state.download_url != "" {
    model.export_state.download_url
  } else if model.preview_job.map(preview_state).unwrap_or("") == "succeeded" {
    authoritative_media_url(model)
  } else {
    ""
  }
}

///|
fn standalone_player_view(
  dispatch : @rabbita.Emit[Msg],
  model : Model,
) -> @rabbita.Html {
  let render_url = standalone_player_render_url(model)
  let url = if model.player_file_url != "" {
    model.player_file_url
  } else {
    render_url
  }
  @html.section(
    class="standalone-player",
    attrs=@html.Attrs::build().aria_label("Player"),
    [
      @html.div(class="player-toolbar", [
        @html.h1(
          if model.player_file_name != "" {
            model.player_file_name
          } else {
            "Player"
          },
        ),
        @html.label(class="player-open-file", [
          @html.span("Open video or audio"),
          @html.input(
            id="standalone-player-file",
            input_type=@html.File,
            accept="video/*,audio/*",
            on_change=dispatch.map(_ => OpenPlayerFile),
          ),
        ]),
        if model.previous_source is Some(p) {
          @html.button(
            on_click=dispatch(Cut(ReturnToSource)),
            class="player-return",
            "Return to " + p.name,
          )
        } else {
          @html.nothing
        },
        if model.player_file_url != "" &&
          render_url != "" &&
          render_url != model.player_file_url {
          @html.button(
            on_click=dispatch(ClosePlayerFile),
            "Latest project render",
          )
        } else {
          @html.nothing
        },
        @html.label(class="player-setting", [
          @html.span("Playback speed"),
          @html.select(
            on_change=dispatch.map(value => SetPlaybackSpeed(value)),
            ["0.5", "0.75", "1", "1.25", "1.5", "2", "4"].map(value => {
              @html.option(
                value~,
                selected=value == model.playback_speed,
                value + "×",
              )
            }),
          ),
        ]),
        @html.button(
          on_click=dispatch(SwitchWorkspaceLens(EditorLens)),
          "Back to editing",
        ),
      ]),
      player_caption_controls(dispatch, model, url != ""),
      story_view(dispatch, model.story),
      if model.player_file_url != "" {
        cut_toolbar(dispatch, model.room)
      } else if render_url != "" {
        @html.button(
          on_click=dispatch(Cut(OpenResult(render_url, "Project render"))),
          "Edit this render",
        )
      } else {
        @html.nothing
      },
      if model.player_captions.error != "" {
        @html.p(
          class="error-text",
          attrs=@html.Attrs::build().role("alert"),
          model.player_captions.error,
        )
      } else {
        @html.nothing
      },
      if url == "" {
        @html.div(class="standalone-player-empty", [
          @html.h2("Open something to watch"),
          @html.p(
            "Choose a video or audio file above, or render your edit and return here.",
          ),
        ])
      } else {
        @html.div(
          class="standalone-player-screen",
          Map::from_array([
            (
              url,
              @html.div(class="player-video-frame", [
                @html.video(
                  id="standalone-video",
                  src=url,
                  controls=true,
                  preload="metadata",
                  attrs=@html.Attrs::build().aria_label(
                    if model.player_file_name == "" {
                      "Latest project render"
                    } else {
                      model.player_file_name
                    },
                  ),
                  "This media format could not be played.",
                ),
                player_caption_output(model),
              ]),
            ),
          ]),
        )
      },
      if model.room.expanded {
        cut_panel(dispatch, model.room, model.player_captions.target)
      } else {
        @html.nothing
      },
      if model.player_file_name == "" {
        @html.p(
          class="standalone-player-name",
          if url != "" {
            "Latest project render"
          } else {
            "Local files stay on this computer."
          },
        )
      } else {
        @html.nothing
      },
    ],
  )
}
