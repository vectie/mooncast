///|
test "standalone Player exposes captions translation languages and local model disclosure without a project" {
  let model = {
    ..initial_model(),
    workspace_lens: PlayerLens,
    player_file_url: "blob:test",
  }
  let markup = standalone_player_view(_ => @rabbita.none, model).render_to_string()
  assert_true(markup.contains("Live captions"))
  assert_true(markup.contains("Translate to"))
  assert_true(markup.contains("日本語"))
  assert_true(markup.contains("Local model details"))
  assert_false(markup.contains("Whisper"))
  let live = {
    ..model,
    player_captions: {
      ..PlayerCaptions::new(),
      enabled: true,
      target: "ja",
      generation: 4,
    },
  }
  let switched = activate_editor_project(live, "different-project")
  assert_true(switched.player_captions.enabled)
  assert_eq(switched.player_captions.target, "ja")
  assert_eq(switched.player_captions.generation, 4)
}

///|
test "caption results are discarded after seeking switching file target or stopping but release the one request slot" {
  let active : PlayerCaptions = {
    ..PlayerCaptions::new(),
    enabled: true,
    generation: 2,
    pending: "chunk",
  }
  let result : Result[Json, Error] = Ok({
    "text": "字幕",
    "translation": "Captions",
  })
  let ready = player_caption_reply(active, 2, "chunk", result)
  assert_eq(ready.text, "字幕")
  assert_eq(ready.translation, "Captions")
  assert_eq(ready.pending, "")
  let seeked = active.invalidate()
  assert_eq(seeked.pending, "chunk")
  let stale = player_caption_reply(seeked, 2, "chunk", result)
  assert_eq(stale.text, "")
  assert_eq(stale.pending, "")
  let stopped = { ..active, enabled: false, }
  assert_eq(player_caption_reply(stopped, 2, "chunk", result).text, "")
  assert_eq(
    player_caption_reply(active, 2, "other-file", result).pending,
    "chunk",
  )
  let failed = player_caption_reply(
    active,
    2,
    "chunk",
    Ok({ "error": "Model not available" }),
  )
  assert_false(failed.enabled)
  assert_eq(failed.error, "Model not available")
}

///|
test "live speech cuts after a brief pause or continuous limit, not every quiet sample" {
  let quiet : FixedArray[Float] = FixedArray::make(800, 0.0)
  let tail = caption_quiet_tail(quiet, 16000.0, 0.0)
  assert_false(caption_boundary(1.4, tail))
  assert_true(caption_boundary(1.45, caption_quiet_tail(quiet, 16000.0, tail)))
  assert_false(caption_boundary(0.5, 0.2))
  quiet[799] = 0.3
  assert_eq(caption_quiet_tail(quiet, 16000.0, 0.4), 0.0)
  assert_true(caption_boundary(2.7, 0.0))
}

///|
test "recognition paints immediately, slow translation attaches to its own line, then catches up" {
  let first = "1:0:1.4"
  let second = "1:1.4:3.5"
  let m = {
    ..initial_model(),
    workspace_lens: PlayerLens,
    player_captions: {
      ..PlayerCaptions::new(),
      enabled: true,
      target: "zh",
      generation: 1,
      pending: first,
    },
  }
  let send = _ => @rabbita.none
  let (_, a) = update_player(
    send,
    PlayerCaptionsLoaded(1, first, Ok({ "text": "Moon", "translation": "" })),
    m,
  )
  assert_eq(a.player_captions.text, "Moon")
  assert_eq(a.player_captions.pending, "")
  assert_eq(a.player_captions.translating, first)
  let (_, b) = update_player(
    send,
    PlayerCaptionsLoaded(1, second, Ok({ "text": "Sky", "translation": "" })),
    { ..a, player_captions: { ..a.player_captions, pending: second, }, },
  )
  assert_eq(b.player_captions.text, "Sky")
  assert_eq(b.player_captions.translating, first)
  let late = PlayerLineTranslated(
    1,
    first,
    "zh",
    Ok({ "translation": "月亮" }),
  )
  let (_, c) = update_player(send, late, b)
  assert_eq(c.watch.live[0].translation, "月亮")
  assert_eq(c.watch.live[1].translation, "")
  assert_eq(c.player_captions.translation, "")
  assert_eq(c.player_captions.translating, second)
  let (_, d) = update_player(
    send,
    PlayerLineTranslated(1, second, "zh", Ok({ "translation": "天空" })),
    c,
  )
  assert_eq(d.player_captions.translation, "天空")
  assert_eq(d.watch.live[1].translation, "天空")
  let (_, switched) = update_player(send, SetPlayerTranslation("ja"), b)
  let (_, ignored) = update_player(send, late, switched)
  assert_eq(ignored.player_captions.translation, "")
  assert_eq(ignored.watch.live[0].translation, "")
  assert_eq(ignored.player_captions.text, "Sky")
  assert_eq(ignored.player_captions.generation, 1)
  assert_eq(ignored.player_captions.translating, second)
  let (_, off) = update_player(send, SetPlayerTranslation("off"), d)
  assert_eq(off.player_captions.translation, "")
  assert_eq(off.player_captions.text, "Sky")
  assert_eq(off.player_captions.translating, "")
  let (_, failed) = update_player(
    send,
    PlayerLineTranslated(1, first, "zh", Ok({ "error": "busy" })),
    a,
  )
  assert_true(failed.player_captions.enabled)
  assert_eq(failed.player_captions.text, "Moon")
  assert_true(failed.player_captions.error.contains("Index"))
  assert_true(translated_window([], first, "月亮").is_empty())
}
