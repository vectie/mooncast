///|
fn audition_model() -> Model raise {
  let base = roll_ui_model()
  let timeline = timeline(base).unwrap()
  let source = timeline.tracks[0]
  let audio : Array[@api.Track] = ["voice", "music", "sfx"].mapi((i, id) => {
    track_id: id,
    kind: "audio",
    label: Some(id),
    mix: Some({
      volume_db: -12.0 * i.to_double(),
      pan: 0.0,
      muted: id == "sfx",
    }),
    clips: [{ ..source.clips[0], clip_id: id, }],
  })
  {
    ..base,
    playing: true,
    workspace: Some({
      ..base.workspace.unwrap(),
      timeline: Some({ ..timeline, tracks: [source, ..audio], }),
    }),
  }
}

///|
fn install_audition_dom() -> Unit {
({
@bridge.put(@bridge.global("globalThis"),"__auditionOld",@bridge.call(@bridge.global("Object"),"fromEntries",[@bridge.call(@bridge.list([@bridge.value("document"),@bridge.value("HTMLMediaElement")]),"map",[@bridge.value((k : @bridge.V)=>{
@bridge.list([k,@bridge.call(@bridge.global("Object"),"getOwnPropertyDescriptor",[@bridge.global("globalThis"),k])])
})])])) |> ignore
let media : @bridge.V = @bridge.factory(arguments=>{let instance_6282 = @bridge.call(@bridge.global("Object"),"create",[@bridge.get(@bridge.global("Object"),"prototype")])
@bridge.put(instance_6282,"load",@bridge.value(()=>{
({let prior = @bridge.get(instance_6282,"loads")
@bridge.put(instance_6282,"loads",@bridge.add(@bridge.get(instance_6282,"loads"),@bridge.value(1))) |> ignore
prior}) |> ignore
@bridge.missing

})) |> ignore
@bridge.put(instance_6282,"pause",@bridge.value(()=>{
({let prior = @bridge.get(instance_6282,"pauses")
@bridge.put(instance_6282,"pauses",@bridge.add(@bridge.get(instance_6282,"pauses"),@bridge.value(1))) |> ignore
prior}) |> ignore
@bridge.missing

})) |> ignore
@bridge.invoke(@bridge.value(()=>{
@bridge.put(instance_6282,"muted",@bridge.value(false)) |> ignore
@bridge.put(instance_6282,"volume",@bridge.value(1)) |> ignore
@bridge.put(instance_6282,"currentTime",@bridge.value(0)) |> ignore
@bridge.put(instance_6282,"loads",@bridge.value(0)) |> ignore
@bridge.put(instance_6282,"pauses",@bridge.value(0)) |> ignore
@bridge.missing

}),arguments) |> ignore
instance_6282})
@bridge.put(@bridge.global("globalThis"),"__auditionMedia",@bridge.call(@bridge.global("Object"),"fromEntries",[@bridge.call(@bridge.list([@bridge.value("a"),@bridge.value("b"),@bridge.value("c"),@bridge.value("voice"),@bridge.value("music"),@bridge.value("sfx")]),"map",[@bridge.value((k : @bridge.V)=>{
@bridge.list([@bridge.add(@bridge.value("program-media-"),k),@bridge.construct(media,[])])
})])])) |> ignore
@bridge.call(@bridge.global("Object"),"defineProperty",[@bridge.global("globalThis"),@bridge.value("HTMLMediaElement"),@bridge.object([("configurable",@bridge.value(true)),("value",media)])]) |> ignore
@bridge.call(@bridge.global("Object"),"defineProperty",[@bridge.global("globalThis"),@bridge.value("document"),@bridge.object([("configurable",@bridge.value(true)),("value",@bridge.object([("getElementById",@bridge.value((id : @bridge.V)=>{
@bridge.alternative(@bridge.get(@bridge.get(@bridge.global("globalThis"),"__auditionMedia"),@bridge.text(id)),()=>@bridge.null_value)
}))]))])]) |> ignore
@bridge.missing

}) |> ignore
}

///|
fn audition_media_state(id : String) -> String {
let id = @bridge.value(id)
@bridge.call(@bridge.global("JSON"),"stringify",[@bridge.get(@bridge.get(@bridge.global("globalThis"),"__auditionMedia"),@bridge.text(@bridge.add(@bridge.value("program-media-"),id)))]).cast()
}

///|
fn restore_audition_dom() -> Unit {
({
for item_6871 in @bridge.entries(@bridge.call(@bridge.global("Object"),"entries",[@bridge.get(@bridge.global("globalThis"),"__auditionOld")])) {
let group_6881 : @bridge.V = item_6871
let k : @bridge.V = @bridge.get(group_6881,"0")
let v : @bridge.V = @bridge.get(group_6881,"1")
if @bridge.truth(v) {
@bridge.call(@bridge.global("Object"),"defineProperty",[@bridge.global("globalThis"),k,v]) |> ignore
} else {
@bridge.call(@bridge.global("Reflect"),"deleteProperty",[@bridge.global("globalThis"),@bridge.value(@bridge.text(k))]) |> ignore
}
}
@bridge.call(@bridge.global("Reflect"),"deleteProperty",[@bridge.global("globalThis"),@bridge.value("__auditionMedia")]) |> ignore
@bridge.call(@bridge.global("Reflect"),"deleteProperty",[@bridge.global("globalThis"),@bridge.value("__auditionOld")]) |> ignore
@bridge.missing

}) |> ignore
}

///|
test "solo switches actual program media audibility live and restores saved gain mute and timing" {
  install_audition_dom()
  defer restore_audition_dom()
  let original = audition_model()
  let voice = update(_ => @rabbita.none, ToggleTrackSolo("voice"), original).1
  assert_eq(voice.solo_track_id, "voice")
  assert_true(
    @json.parse(audition_media_state("voice"))
    is {
      "muted": False,
      "volume": Number(1, ..),
      "loads": Number(0, ..),
      "currentTime": Number(0, ..),
      ..
    },
  )
  assert_true(
    @json.parse(audition_media_state("music"))
    is { "muted": True, "volume": Number(0.8, ..), .. },
  )
  let music = update(_ => @rabbita.none, ToggleTrackSolo("music"), voice).1
  assert_true(
    @json.parse(audition_media_state("voice")) is { "muted": True, .. },
  )
  assert_true(
    @json.parse(audition_media_state("music"))
    is { "muted": False, "volume": Number(0.8, ..), .. },
  )
  let full = update(_ => @rabbita.none, ClearTrackSolo, music).1
  assert_eq(full.solo_track_id, "")
  assert_true(
    @json.parse(audition_media_state("voice")) is { "muted": False, .. },
  )
  assert_true(
    @json.parse(audition_media_state("sfx"))
    is { "muted": True, "volume": Number(0.6, ..), .. },
  )
  assert_eq(
    clips(full).map(clip => clip.to_json()),
    clips(original).map(clip => clip.to_json()),
  )
  assert_eq(
    tracks(full).map(track => track.mix.map(mix => Json(mix))),
    tracks(original).map(track => track.mix.map(mix => Json(mix))),
  )
  assert_eq(full.request_sequence, original.request_sequence)
  assert_eq(full.undo_stack.length(), 0)
  assert_true(full.playing)
  assert_eq(full.playhead_ticks, original.playhead_ticks)
}

///|
test "repeat solo cancels and master or persisted track mute remains authoritative" {
  let original = audition_model()
  let voice = toggle_track_solo(original, "voice")
  assert_eq(toggle_track_solo(voice, "voice").solo_track_id, "")
  assert_true(program_track_muted({ ..voice, muted: true, }, tracks(voice)[1]))
  let muted = toggle_track_solo(original, "sfx")
  assert_true(program_track_muted(muted, tracks(muted)[3]))
  assert_true(program_track_muted(voice, tracks(voice)[0]))
}

///|
test "solo rejects invalid stale busy loading and authoritative selections without mutating commands" {
  let original = audition_model()
  for
    model in [
      { ..original, loading: true, },
      { ..original, busy: true, },
      { ..original, project_id: "other", },
      { ..original, program_surface: AuthoritativePreview, },
    ] {
    let next = toggle_track_solo(model, "voice")
    assert_eq(next.solo_track_id, "")
    assert_true(next.error != "")
    assert_eq(next.request_sequence, original.request_sequence)
  }
  assert_true(toggle_track_solo(original, "v1").error != "")
  assert_true(toggle_track_solo(original, "missing").error != "")
}

///|
test "removed solo track and project change restore the full mix and do not retain audition in drafts" {
  let solo = toggle_track_solo(audition_model(), "voice")
  let workspace = solo.workspace.unwrap()
  let value = timeline(solo).unwrap()
  let changed = {
    ..workspace,
    timeline: Some({
      ..value,
      tracks: value.tracks.filter(track => track.track_id != "voice"),
    }),
  }
  let normalized = normalized_after_snapshot(solo, changed)
  assert_eq(normalized.solo_track_id, "")
  let other = activate_editor_project(solo, "other")
  assert_eq(other.solo_track_id, "")
  assert_eq(activate_editor_project(other, "p").solo_track_id, "")
}

///|
test "audition controls appear in program monitor and identify muted track and rendered preview boundary" {
  let model = toggle_track_solo(audition_model(), "voice")
  let html = monitor_panel(_ => @rabbita.none, model).render_to_string()
  assert_true(html.contains("Audio audition"))
  assert_true(html.contains("Solo music"))
  assert_true(html.contains("Solo sfx (track muted)"))
  assert_true(html.contains("Listening to voice"))
  assert_true(html.contains("Restore full mix"))
  let render = audio_audition_view(_ => @rabbita.none, {
    ..model,
    program_surface: AuthoritativePreview,
  }).render_to_string()
  assert_true(render.contains("disabled"))
  assert_true(render.contains("Full mix"))
}

///|
test "switching to authoritative preview cancels solo and restores DOM mix with master volume" {
  install_audition_dom()
  defer restore_audition_dom()
  let original = { ..audition_model(), volume: "0.5", }
  let solo = update(_ => @rabbita.none, ToggleTrackSolo("voice"), original).1
  let rendered = update(
      _ => @rabbita.none,
      SwitchProgramSurface(AuthoritativePreview),
      solo,
    ).1
  assert_eq(rendered.solo_track_id, "")
  assert_false(rendered.playing)
  assert_true(
    @json.parse(audition_media_state("music"))
    is { "muted": False, "volume": Number(0.4, ..), .. },
  )
  assert_true(@json.parse(audition_media_state("sfx")) is { "muted": True, .. })
  let returned = update(
      _ => @rabbita.none,
      SwitchProgramSurface(InteractiveProxy),
      rendered,
    ).1
  assert_eq(returned.solo_track_id, "")
  assert_eq(returned.request_sequence, original.request_sequence)
}
