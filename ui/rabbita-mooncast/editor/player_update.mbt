///|
// These commands belong to a viewing session, not the active editor
// project. A project reload must not absorb a pending speech reply.
fn update_player(
  dispatch : @rabbita.Emit[Msg],
  msg : Msg,
  model : Model,
) -> (@rabbita.Cmd, Model) {
  match msg {
    Cut(action) => update_cut(dispatch, action, model)
    Compose(action) => update_story(dispatch, action, model)
    OpenPlayerFile =>
      queue_update(dispatch, model, ImportFiles("standalone-player-file"))
    ClosePlayerFile => {
      standalone_player_release(model.player_file_url)
      player_audio_stop()
      (
        @rabbita.none,
        {
          ..model,
          player_file_url: "",
          room: CutRoom::new(),
          watch: model.watch.source_changed(),
          player_file_name: "",
          player_captions: model.player_captions.invalidate(),
        },
      )
    }
    TogglePlayerCaptions => {
      player_audio_resume()
      let state = model.player_captions.invalidate()
      if state.enabled {
        player_audio_stop()
      }
      (
        @rabbita.none,
        { ..model, player_captions: { ..state, enabled: !state.enabled, }, },
      )
    }
    SetPlayerTranslation(target) => {
      let allowed = [
        "off", "en", "zh", "ja", "ko", "fr", "de", "es", "ru", "ar",
      ]
      if !allowed.contains(target) {
        return (@rabbita.none, model)
      }
      (
        @rabbita.none,
        {
          ..model,
          player_captions: { ..model.player_captions.invalidate(), target, },
        },
      )
    }
    PollPlayerCaptions => {
      let state = model.player_captions
      guard model.workspace_lens == PlayerLens && state.enabled else {
        return (@rabbita.none, model)
      }
      let sample = @json.parse(
        player_audio_poll(state.generation, state.pending == ""),
      ) catch {
        _ => Json::null()
      }
      match sample {
        { "reset": True, .. } =>
          (@rabbita.none, { ..model, player_captions: state.invalidate(), })
        { "error": String(error), .. } =>
          (
            @rabbita.none,
            {
              ..model,
              player_captions: { ..state.invalidate(), enabled: false, error, },
            },
          )
        { "audio": String(audio), "key": String(key), .. } if state.pending ==
          "" =>
          (
            @http.post("/api/player/captions")
            .with_json({
              "audio": audio,
              "target_language": state.target,
              "engine": state.engine,
            })
            .expect_json(result => {
              dispatch(PlayerCaptionsLoaded(state.generation, key, result))
            }),
            { ..model, player_captions: { ..state, pending: key, }, },
          )
        _ => (@rabbita.none, model)
      }
    }
    PlayerCaptionsLoaded(generation, key, result) => {
      let state = player_caption_reply(
        model.player_captions,
        generation,
        key,
        result,
      )
      let live = if state.enabled &&
        model.player_captions.pending == key &&
        generation == state.generation {
        live_window(model.watch.live, key, state.text, state.translation)
      } else {
        model.watch.live
      }
      (
        @rabbita.none,
        { ..model, player_captions: state, watch: { ..model.watch, live, }, },
      )
    }
    _ => (@rabbita.none, model)
  }
}
