///|
/// Node test projections use the exact minified compiler output embedded
/// in native exports. No network or external services are available to the
/// isolated VM. The native verifier passes its generated page as a payload.
fn loader() -> @bridge.V {
  let cwd : String = @bridge.global("process").apply_with_string(
    "cwd",
    ([] : FixedArray[@bridge.V]),
  )
  @bridge.loader(cwd + "/package.json")
}

///|
fn script_dir() -> @bridge.V {
  let path = @bridge.invoke(loader(), [@bridge.value("node:path")])
  @bridge.call(path, "resolve", [@bridge.value("../../scripts")])
}

///|
fn array_callback(fn_ : @bridge.V) -> @bridge.V {
  let handler = @bridge.value((_ : @bridge.V, _ : @bridge.V, args : @bridge.V) => {
    @bridge.invoke(fn_, [@bridge.call(@bridge.global("Array"), "from", [args])])
  })
  @bridge.construct(@bridge.global("Proxy"), [
    fn_,
    @bridge.object([("apply", handler)]),
  ])
}

///|
fn main {
  let args = @bridge.entries(@bridge.get(@bridge.global("process"), "argv"))
  if args.get(2) is Some(payload) {
    verify_screening_player(payload, args[3])
    return
  }
  let fixture = screening_player_harness()
  brief(fixture)
  caption_edit(fixture)
  caption_replace(fixture)
  caption_resume(fixture)
  caption_sync(fixture)
  caption_timing(fixture)
  chapter_author(fixture)
  history(fixture)
  merge(fixture)
  notebook(fixture)
  repeat()
  revisions(fixture)
  triage(fixture)
}
