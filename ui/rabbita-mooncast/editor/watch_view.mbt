///|
let watch_styles : String =
  #|.mooncast-editor .standalone-player{max-width:none;padding:14px 20px;font-size:13px;--screen:calc(100dvh - 232px)}
  #|.standalone-player .player-toolbar{gap:8px;margin-bottom:12px}
  #|.standalone-player .watch-open{margin:0;justify-content:center}
  #|.standalone-player-empty .watch-open{margin:18px 0 12px}
  #|.standalone-player-empty .watch-open .player-open-file:first-child{background:var(--accent);color:#101820;border-color:var(--accent);font-weight:600}
  #|.standalone-player-empty .watch-open .player-open-file{min-height:40px}
  #|.watch-main .standalone-player-empty:has(.story-board[open]){height:auto;min-height:var(--screen);text-align:left}
  #|.watch-main .standalone-player-empty:has(.story-board[open]) :is(h2,.watch-open){display:none}
  #|.watch-main .standalone-player-empty .story-board{max-width:100%;overflow-wrap:anywhere}
  #|.standalone-player-empty .story-board summary{cursor:pointer}
  #|.standalone-player .player-toolbar .player-setting{flex-wrap:nowrap;white-space:nowrap}
  #|.standalone-player .player-toolbar .player-setting select{width:82px}
  #|.standalone-player .player-toolbar .player-open-file{font-size:13px;padding:6px 10px}
  #|.watch-body:has(.watch-rail){--screen:calc(100dvh - 260px)}
  #|.watch-closed{display:none}
  #|.player-toolbar h1{min-width:0;text-overflow:ellipsis;overflow:hidden;white-space:nowrap;flex:1 1 160px}
  #|.standalone-player .player-setting,.watch-bar,.watch-rail-head{display:flex;align-items:center;gap:8px;flex-wrap:wrap}
  #|.standalone-player :is(button,select,.player-open-file){min-height:32px;padding:6px 10px;font-size:13px;line-height:18px}
  #|.watch-body{display:flex;gap:16px;align-items:flex-start}
  #|.watch-main{min-width:0;flex:1}
  #|.watch-main:has(.reel-pair) :is(.standalone-player-screen,#watch-map,.watch-bar,.standalone-player-empty){display:none}
  #|.reel-pair{display:grid;grid-template-columns:1fr 1fr;background:black}
  #|.reel-pair video{width:100%;min-width:0;height:var(--screen);object-fit:contain}
  #|.watch-rail a{color:var(--accent)}
  #|#watch-map{position:relative;margin-top:4px;background:var(--line);height:16px;cursor:crosshair}
  #|#watch-map:has(img){height:36px}#watch-map img{width:100%;height:100%}
  #|#watch-position{position:absolute;bottom:0;left:0;height:3px;background:var(--accent)}
  #|#watch-thumbnail{display:none;position:absolute;bottom:100%;width:160px;pointer-events:none;background:#101722;color:#f0f6ff;text-align:center;z-index:4;font-variant-numeric:tabular-nums}
  #|#watch-map:hover #watch-thumbnail{display:block}#watch-thumbnail #watch-peek{width:160px;height:90px;object-fit:contain;min-height:0}
  #|.watch-pin{position:absolute;top:0;width:2px;height:100%;background:#ffca79}
  #|.watch-main #standalone-video,.watch-main .standalone-player-empty{height:max(280px,var(--screen));max-height:none;min-height:0}
  #|.watch-main .standalone-player-empty{height:max(360px,calc(100dvh - 166px))}
  #|#watch-frame:fullscreen #standalone-video{height:100vh}
  #|#watch-frame[data-theater]{position:fixed;inset:0;z-index:1000;background:black}
  #|#watch-frame[data-theater] #standalone-video{height:100dvh;width:100vw}
  #|#watch-frame .watch-exit{display:none}
  #|#watch-frame:is([data-theater],:fullscreen) .watch-exit{display:block;position:absolute;right:16px;top:16px;z-index:3;opacity:0;transition:opacity .15s ease-out}
  #|#watch-frame .watch-exit:is(:hover,:focus-visible),#watch-frame:has(#standalone-video:hover) .watch-exit{opacity:1}
  #|.standalone-player .watch-rail .player-open-file{position:relative;cursor:pointer;border:1px solid var(--line-strong);border-radius:7px;display:inline-flex}
  #|.standalone-player .watch-rail .player-open-file input{position:absolute;inset:0;opacity:0;cursor:pointer;width:100%;height:100%;min-height:0}
  #|.standalone-player .watch-rail .player-open-file:is(:hover,:focus-within){border-color:var(--accent)}
  #|.watch-bar{margin-top:10px;gap:6px}
  #|.watch-bar button[aria-pressed=true],.watch-rail button[aria-pressed=true]{color:var(--accent);border-color:var(--accent)}
  #|.watch-rail{width:clamp(350px,32vw,510px);max-width:100%;max-height:calc(var(--screen) + 60px);overflow:auto;padding:0 8px 12px 16px;border-left:1px solid var(--line);scrollbar-color:var(--line-strong) transparent;overflow-wrap:anywhere}
  #|.watch-rail-head{justify-content:space-between;margin-bottom:12px}
  #|.watch-rail-head h2,.standalone-player-empty h2{margin:0;font-size:17px;font-weight:500}
  #|.watch-rail details{padding:8px 0;max-width:100%}
  #|.watch-rail .film-shelf details{margin:0;padding:5px 0}
  #|.watch-rail .film-shelf .player-setting,.watch-rail .film-shelf .cut-tools{margin:4px 0 8px;width:100%}
  #|.watch-rail .film-shelf summary{font-weight:500}
  #|.watch-rail .film-shelf img{border-radius:4px}
  #|.watch-rail summary{cursor:pointer;line-height:24px}
  #|.watch-rail :is(input,textarea,select){max-width:100%;min-width:0;caret-color:var(--accent)}
  #|.watch-rail .player-caption-controls details{margin:0}
  #|.watch-rail p{line-height:1.6}
  #|.standalone-player :focus-visible{outline:2px solid var(--accent);outline-offset:2px}
  #|.standalone-player ::selection{background:var(--accent);color:#0b1318}
  #|@media(max-width:940px){.watch-body:has(.watch-rail){--screen:min(54vh,56vw)}.watch-main .standalone-player-empty{height:clamp(300px,50vh,480px)}.watch-body:has(.watch-rail) .standalone-player-empty{height:280px}}
  #|@media(max-width:940px){.watch-body{flex-direction:column}.watch-main,.watch-rail{width:100%}.watch-rail{max-height:none;padding:12px 0;border:0;border-top:1px solid var(--line)}.mooncast-editor .standalone-player{--screen:min(54vh,56vw);padding:12px}.watch-main #standalone-video{height:var(--screen);min-height:180px}.standalone-player :is(button,select){min-height:40px}}

///|
fn watch_tab(
  send : @rabbita.Emit[Msg],
  m : Model,
  name : String,
) -> @rabbita.Html {
  @html.button(
    attrs=@html.Attrs::build().aria_pressed(
      (m.watch.panel == name && !m.room.expanded).to_string(),
    ),
    on_click=send(Watch(Panel(name))),
    name,
  )
}

///|
fn watch_transport(
  send : @rabbita.Emit[Msg],
  m : Model,
  url : String,
) -> @rabbita.Html {
  @html.div(class="watch-bar", [
    if url != "" {
      watch_tab(send, m, "Captions")
    } else {
      @html.nothing
    },
    if m.room.key != "" {
      @html.button(
        on_click=send(Watch(Collect(Capture("last")))),
        attrs=@html.Attrs::build().title("Save the last seconds · B"),
        "Save last " + m.watch.shelf.seconds.to_string() + " s",
      )
    } else {
      @html.nothing
    },
    watch_tab(send, m, "Moments"),
    watch_tab(send, m, "Reel"),
    watch_tab(send, m, "Playback"),
    if m.watch.shelf.saved != "" {
      @html.small(
        attrs=@html.Attrs::build().role("status"),
        m.watch.shelf.saved,
      )
    } else {
      @html.nothing
    },
    if m.player_file_url != "" {
      watch_tab(send, m, "Tracks")
    } else {
      @html.nothing
    },
    if url != "" {
      watch_tab(send, m, "Navigate")
    } else {
      @html.nothing
    },
    if m.player_file_url != "" {
      @html.button(
        on_click=send(Cut(Expand)),
        attrs=@html.Attrs::build().aria_pressed(m.room.expanded.to_string()),
        "Transcript & cut",
      )
    } else if url != "" {
      @html.button(
        on_click=send(Cut(OpenResult(url, "Project render"))),
        "Edit this render",
      )
    } else {
      @html.nothing
    },
    if url != "" {
      watch_tab(send, m, "Shortcuts")
    } else {
      @html.nothing
    },
    if url != "" {
      @html.button(on_click=send(Watch(Shortcut("f", false))), "Full screen")
    } else {
      @html.nothing
    },
    if url != "" &&
      (
        @bridge.truth(
          @bridge.get(@bridge.global("document"), "pictureInPictureEnabled"),
        ) ||
        @bridge.truth(@bridge.get(video_el(), "webkitSetPresentationMode"))
      ) {
      @html.button(
        on_click=send(Watch(Shortcut("pip", false))),
        "Picture in picture",
      )
    } else {
      @html.nothing
    },
  ])
}

///|
fn watch_rail(
  send : @rabbita.Emit[Msg],
  m : Model,
  url : String,
) -> @rabbita.Html {
  let panel = if m.room.expanded { "Transcript & cut" } else { m.watch.panel }
  @html.div(
    class=if panel == "" { "watch-closed" } else { "watch-rail" },
    attrs=@html.Attrs::build().style(
      "display",
      if panel == "" {
        "none"
      } else {
        "block"
      },
    ),
    [
      @html.div(class="watch-rail-head", [
        @html.h2(panel),
        @html.button(on_click=send(Watch(Panel(""))), "Close"),
      ]),
      @html.div(
        attrs=@html.Attrs::build().style(
          "display",
          if panel == "Captions" {
            "block"
          } else {
            "none"
          },
        ),
        [
          if panel == "Captions" {
            @html.label(class="player-setting", [
              @html.span("Live model"),
              @html.select(on_change=send.map(v => Watch(LiveEngine(v))), [
                @html.option(
                  value="qwen",
                  selected=m.player_captions.engine != "whisper-local",
                  "Qwen ASR + Index",
                ),
                @html.option(
                  value="whisper-local",
                  selected=m.player_captions.engine == "whisper-local",
                  "Whisper + local Qwen3",
                ),
              ]),
            ])
          } else {
            @html.nothing
          },
          player_caption_controls(send, m, url != ""),
          if panel == "Captions" && url != "" {
            reading_controls(send, m)
          } else {
            @html.nothing
          },
        ],
      ),
      match panel {
        "Transcript & cut" =>
          @html.div([
            cut_toolbar(send, m.room),
            cut_panel(send, m.room, m.player_captions.target),
            story_view(send, m.story),
          ])
        "Tracks" => watch_tracks(send, m)
        "Library" => library_view(send, m)
        "Playback" => monitor_controls(send, m)
        "Moments" => watch_moments(send, m)
        "Reel" => watch_reel(send, m)
        "Navigate" => watch_navigate(send, m)
        "Queue" => watch_queue(send, m)
        "Shortcuts" =>
          @html.div([
            @html.p("Space · Play or pause"),
            @html.p("J / K / L · Shuttle backward, pause, play"),
            @html.p("Left / Right · Skip 5 s, or 1 s with Shift"),
            @html.p("Swipe horizontally over the picture to scrub."),
            @html.p("Shift + Backspace · Undo seek"),
            @html.p("[ / ] · Slower or faster"),
            @html.p("I / O · Mark in and add to draft"),
            @html.p("F · Full screen"),
            @html.p("B · Save the last seconds"),
            @html.p("Comma / period · Step a frame"),
            @html.p("M · Bookmark · S · Save frame"),
            @html.p("A · Set start, loop, stop"),
          ])
        _ => @html.nothing
      },
    ],
  )
}
