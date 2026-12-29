///|
fn apply_proxy(
  m : Model,
  url : String,
  audio : String,
) -> (@rabbita.Cmd, Model) {
  if url == m.watch.proxy {
    return (@rabbita.none, m)
  }
  let pending = Some(
    (media_ms(false), !@bridge.truth(@bridge.get(video_el(), "paused"))),
  )
  standalone_player_pause()
  player_audio_stop()
  watch_set({ ..m, player_captions: m.player_captions.invalidate(), }, {
    ..m.watch,
    proxy: url,
    ahead: Ahead::new(),
    proof: Proof::new(),
    audio,
    pending,
    failed: false,
  })
}

///|
fn track_reply(
  send : @rabbita.Emit[Msg],
  model : Model,
  task : String,
  reply : Json,
) -> (@rabbita.Cmd, Model) {
  let m = {
    ..model,
    room: { ..model.room, job: CutJob::idle(model.room.job.token), },
  }
  match reply {
    { "wave": String(wave), "info": info, .. } =>
      watch_set(m, { ..m.watch, info, nav: { ..m.watch.nav, wave, }, })
    { "proxy": String(url), .. } => apply_proxy(m, url, task)
    { "srt": String(text), .. } => {
      let cues = Ok(parse_lines(text, media_ms(true))) catch { e => Err(e) }
      update_cut(send, LinesLoaded(m.room.key, cues), m)
    }
    { "streams": Array(_), .. } => watch_set(m, { ..m.watch, info: reply, })
    _ => processing_error(m, "Cannot read tracks. Reopen the file.")
  }
}

///|
fn track_task(
  send : @rabbita.Emit[Msg],
  m : Model,
  task : String,
  label : String,
) -> @rabbita.Html {
  @html.button(
    disabled=m.room.key == "" || m.room.job.action != "",
    attrs=@html.Attrs::build().aria_pressed((m.watch.audio == task).to_string()),
    on_click=send(Cut(RunTask(task))),
    label,
  )
}

///|
fn watch_tracks(send : @rabbita.Emit[Msg], m : Model) -> @rabbita.Html {
  @html.div([
    @html.div(class="cut-tools", [
      if m.watch.proxy == "" {
        track_task(send, m, "compatible", "Make compatible MP4")
      } else {
        @html.button(on_click=send(Watch(Direct)), "Play original")
      },
      if m.watch.info is Null {
        track_task(send, m, "tracks", "Inspect tracks")
      } else {
        @html.nothing
      },
    ]),
    @html.p(
      "Selected audio applies to playback, transcription, new moments and cut exports.",
    ),
    if m.room.job.action != "" {
      @html.div(class="cut-tools", [
        @html.span(m.room.job.progress),
        @html.button(on_click=send(Cut(CancelTask)), "Stop waiting"),
      ])
    } else {
      @html.nothing
    },
    if m.watch.info is { "streams": Array(streams), .. } {
      @html.div(
        streams.map(s => {
          guard s
            is {
              "index": Number(i, ..),
              "codec_type": String(kind),
              "codec_name": String(codec),
              ..
            } else {
            return @html.nothing
          }
          let lang = match s {
            { "tags": { "language": String(language), .. }, .. } =>
              " · " + language
            _ => ""
          }
          let title = match s {
            { "tags": { "title": String(t), .. }, .. } => " · " + t
            _ => ""
          }
          let n = i.to_int().to_string()
          let name = "#" + n + " · " + codec + lang + title
          @html.div(class="cut-tools", [
            match kind {
              "audio" => track_task(send, m, "audio:" + n, "Play audio " + name)
              "subtitle" =>
                track_task(
                  send,
                  m,
                  "text:" + n,
                  (if m.room.draft.cues.is_empty() {
                    "Import captions "
                  } else {
                    "Replace draft captions with "
                  }) +
                  name,
                )
              "video" if s
                is {
                  "width": Number(width, ..),
                  "height": Number(height, ..),
                  ..
                } =>
                @html.p(
                  "Video " +
                  name +
                  " · " +
                  width.to_int().to_string() +
                  " × " +
                  height.to_int().to_string(),
                )
              _ => @html.nothing
            },
          ])
        }),
      )
    } else {
      @html.nothing
    },
  ])
}
