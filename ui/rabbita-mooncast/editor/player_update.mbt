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
      let model = close_ahead(model)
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
      let state = model.player_captions
      if !allowed.contains(target) || state.target == target {
        return (@rabbita.none, model)
      }
      // Changing only the output language must not discard audio in progress.
      if model.watch.ahead.active {
        return start_ahead(dispatch, {
          ..model,
          player_captions: { ..state, target, },
        })
      }
      translate_displayed_line(dispatch, {
        ..model,
        player_captions: {
          ..state,
          target,
          translation: "",
          error: if state.enabled {
            ""
          } else {
            state.error
          },
        },
      })
    }
    PollPlayerCaptions => {
      let state = model.player_captions
      guard model.workspace_lens == PlayerLens && state.enabled else {
        return (@rabbita.none, model)
      }
      let raw = player_audio_poll(state.generation, state.pending == "")
      guard raw != "" else { return (@rabbita.none, model) }
      let sample = @json.parse(raw) catch { _ => Json::null() }
      match sample {
        { "silence": True, .. } => {
          // Keep the captured cue and let a late translation finish in the
          // partial draft, but never leave a subtitle hanging over silence.
          let cleared = { ..state, displayed: "", text: "", translation: "", }
          (@rabbita.none, { ..model, player_captions: cleared, })
        }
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
              "target_language": "off",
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
      translate_displayed_line(dispatch, {
        ..model,
        player_captions: state,
        watch: { ..model.watch, live, },
      })
    }
    PlayerLineTranslated(generation, key, target, result) => {
      let state = model.player_captions
      guard key != "" && state.translating == key else {
        return (@rabbita.none, model)
      }
      let next = { ..state, translating: "", }
      let released = { ..model, player_captions: next, }
      if !state.enabled ||
        state.generation != generation ||
        state.target != target {
        return translate_displayed_line(dispatch, released)
      }
      let translation = match result {
        Ok({ "translation": String(line), .. }) if !line.is_blank() => line
        _ => ""
      }
      let live = translated_window(model.watch.live, key, translation)
      let updated = { ..released, watch: { ..model.watch, live, }, }
      if key != state.displayed {
        return translate_displayed_line(dispatch, updated)
      }
      let error = if translation != "" {
        ""
      } else if state.engine == "whisper-local" {
        "Original captions only. Check Ollama qwen3:4b-instruct. Translation will retry on the next line."
      } else {
        "Original captions only. Check Index Translate (18732). Translation will retry on the next line."
      }
      (
        @rabbita.none,
        { ..updated, player_captions: { ..next, translation, error, }, },
      )
    }
    _ => (@rabbita.none, model)
  }
}

///|
// Keep one translation in flight. If the model falls behind, the latest
// visible line is the only queued work, even across seeks or a target change.
fn translate_displayed_line(
  dispatch : @rabbita.Emit[Msg],
  model : Model,
) -> (@rabbita.Cmd, Model) {
  let state = model.player_captions
  let key = state.displayed
  guard state.enabled &&
    state.target != "off" &&
    key != "" &&
    !state.text.is_blank() &&
    state.translation == "" &&
    state.translating == "" else {
    return (@rabbita.none, model)
  }
  (
    @http.post("/api/player/translate")
    .with_json({
      "text": state.text,
      "target_language": state.target,
      "engine": state.engine,
    })
    .expect_json(result => {
      dispatch(
        PlayerLineTranslated(state.generation, key, state.target, result),
      )
    }),
    { ..model, player_captions: { ..state, translating: key, }, },
  )
}
