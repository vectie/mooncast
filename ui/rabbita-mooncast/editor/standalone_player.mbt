///|
fn standalone_player_route() -> Bool {
  @bridge.call(
    @bridge.get(@bridge.global("location"), "pathname"),
    "endsWith",
    [@bridge.value("/player")],
  ).cast()
}

///|
fn standalone_player_location(player : Bool) -> Unit {
  let player = @bridge.value(player)
  ({
    fn perform() -> @bridge.V {
      if @bridge.truth(
          @bridge.alternative(
            @bridge.value(
              !@bridge.truth(
                @bridge.get(@bridge.global("globalThis"), "location"),
              ),
            ),
            () => {
              @bridge.value(
                !@bridge.truth(
                  @bridge.get(@bridge.global("globalThis"), "history"),
                ),
              )
            },
          ),
        ) {
        return @bridge.missing
      }
      let prefix : @bridge.V = if @bridge.truth(
          @bridge.call(
            @bridge.get(@bridge.global("location"), "pathname"),
            "startsWith",
            [@bridge.value("/apps/mooncast/")],
          ),
        ) {
        @bridge.value("/apps/mooncast")
      } else {
        @bridge.value("")
      }
      @bridge.call(@bridge.global("history"), "replaceState", [
        @bridge.null_value,
        @bridge.value(""),
        @bridge.add(
          prefix,
          if @bridge.truth(player) {
            @bridge.value("/editor/player")
          } else {
            @bridge.value("/editor")
          },
        ),
      ])
      |> ignore
      @bridge.missing
    }
    perform()
  })
  |> ignore
}

///|
fn standalone_player_release(url : String) -> Unit {
  let url = @bridge.value(url)
  ({
    @bridge.method_if(
      @bridge.method_if(
        @bridge.get(@bridge.global("globalThis"), "document"),
        "getElementById",
        [@bridge.value("standalone-video")],
      ),
      "pause",
      [],
    )
    |> ignore
    if @bridge.truth(@bridge.call(url, "startsWith", [@bridge.value("blob:")])) {
      @bridge.call(@bridge.global("URL"), "revokeObjectURL", [url]) |> ignore
    }
    @bridge.missing
  })
  |> ignore
}

///|
fn standalone_player_pause() -> Unit {
  @bridge.method_if(
    @bridge.method_if(
      @bridge.get(@bridge.global("globalThis"), "document"),
      "getElementById",
      [@bridge.value("standalone-video")],
    ),
    "pause",
    [],
  )
  |> ignore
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
  let url = watch_url(model)
  @html.section(
    class="standalone-player",
    attrs=@html.Attrs::build()
      .aria_label("Player")
      .on_dragover(e => {
        e.prevent_default()
        @rabbita.none
      })
      .on_drop(e => queue_drop(dispatch, e)),
    [
      @html.node("style", @html.Attrs::build(), watch_styles),
      @html.node(
        "style",
        @html.Attrs::build(),
        monitor_style(model.watch.monitor),
      ),
      @html.node(
        "style",
        @html.Attrs::build(),
        reading_style(model.watch.reading),
      ),
      @html.div(class="player-toolbar", [
        @html.h1(
          if model.player_file_name != "" {
            model.player_file_name
          } else {
            "Player"
          },
        ),
        if url != "" {
          watch_open(dispatch)
        } else {
          @html.nothing
        },
        watch_tab(dispatch, model, "Library"),
        if url != "" || !watch_history().is_empty() {
          watch_tab(dispatch, model, "Queue")
        } else {
          @html.nothing
        },
        if url == "" && !model.watch.shelf.items.is_empty() {
          watch_tab(dispatch, model, "Moments")
        } else {
          @html.nothing
        },
        if url == "" {
          watch_tab(dispatch, model, "Reel")
        } else {
          @html.nothing
        },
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
        if url != "" {
          @html.label(class="player-setting", [
            @html.span("Playback speed"),
            @html.select(
              on_change=dispatch.map(value => SetPlaybackSpeed(value)),
              watch_rates.map(value => {
                @html.option(
                  value~,
                  selected=value == model.playback_speed,
                  value + "×",
                )
              }),
            ),
          ])
        } else {
          @html.nothing
        },
      ]),
      @html.div(class="watch-body", [
        @html.div(class="watch-main", [
          reel_compare(model),
          if url == "" {
            @html.div(class="standalone-player-empty", [
              @html.h2("Drop files or a folder here"),
              watch_open(dispatch),
              story_view(dispatch, model.story),
            ])
          } else {
            @html.div(
              class="standalone-player-screen",
              Map::from_array([
                (
                  url,
                  @html.div(id="watch-frame", class="player-video-frame", [
                    @html.video(
                      id="standalone-video",
                      src=url,
                      controls=true,
                      preload="metadata",
                      attrs=@html.Attrs::build()
                        .aria_label(
                          if model.player_file_name == "" {
                            "Latest project render"
                          } else {
                            model.player_file_name
                          },
                        )
                        .attribute("playsinline", "")
                        .on_wheel(e => {
                          if e.get_delta_x().abs() > e.get_delta_y().abs() {
                            e.prevent_default()
                            dispatch(
                              Watch(
                                Jump(
                                  media_ms(false) +
                                  (e.get_delta_x() * 20.0).to_int(),
                                ),
                              ),
                            )
                          } else {
                            @rabbita.none
                          }
                        }),
                      "This media format could not be played.",
                    ),
                    player_caption_output(model),
                    @html.button(
                      class="watch-exit",
                      on_click=dispatch(Watch(Shortcut("f", false))),
                      "Exit full screen",
                    ),
                  ]),
                ),
              ]),
            )
          },
          if url != "" {
            watch_time(dispatch, model)
          } else {
            @html.nothing
          },
          if url != "" {
            watch_transport(dispatch, model, url)
          } else {
            @html.nothing
          },
          if model.watch.failed {
            @html.div(class="cut-tools", [
              @html.span("This format cannot play directly."),
              track_task(dispatch, model, "compatible", "Convert locally"),
              @html.span(model.room.job.progress),
            ])
          } else {
            @html.nothing
          },
          @html.span(
            id="watch-window-message",
            attrs=@html.Attrs::build().role("status"),
            "",
          ),
          if model.player_captions.error != "" {
            @html.p(
              class="error-text",
              attrs=@html.Attrs::build().role("alert"),
              model.player_captions.error,
            )
          } else {
            @html.nothing
          },
          if model.room.error != "" {
            @html.p(
              class="error-text",
              attrs=@html.Attrs::build().role("alert"),
              model.room.error,
            )
          } else {
            @html.nothing
          },
        ]),
        watch_rail(dispatch, model, url),
      ]),
    ],
  )
}

///|
fn watch_open(dispatch : @rabbita.Emit[Msg]) -> @rabbita.Html {
  @html.div(class="player-toolbar watch-open", [
    @html.label(class="player-open-file", [
      @html.span("Open video or audio"),
      @html.input(
        id="standalone-player-file",
        input_type=@html.File,
        multiple=true,
        accept="video/*,audio/*,.mkv,.flv,.avi,.m2ts,.ts,.wmv,.srt,.vtt",
        on_change=dispatch.map(_ => OpenPlayerFile),
      ),
    ]),
    @html.label(class="player-open-file", [
      @html.span("Open folder"),
      @html.input(
        id="watch-folder",
        multiple=true,
        input_type=@html.File,
        attrs=@html.Attrs::build().attribute("webkitdirectory", ""),
        on_change=dispatch.map(_ => Watch(Queue(ImportFiles("watch-folder")))),
      ),
    ]),
  ])
}
