///|
priv struct PlayerCaptions {
  engine : String
  enabled : Bool
  target : String
  generation : Int32
  pending : String
  displayed : String
  translating : String
  text : String
  translation : String
  error : String
}

///|
fn PlayerCaptions::new() -> PlayerCaptions {
  {
    engine: "qwen",
    enabled: false,
    target: "off",
    generation: 0,
    pending: "",
    displayed: "",
    translating: "",
    text: "",
    translation: "",
    error: "",
  }
}

///|
fn PlayerCaptions::invalidate(self : PlayerCaptions) -> PlayerCaptions {
  {
    ..self,
    generation: self.generation + 1,
    displayed: "",
    text: "",
    translation: "",
    error: "",
  }
}

// Browser audio I/O only. Routing, requests, generation guards and UI state stay in MoonBit.
// Cut on speech pauses, with a bounded fallback for continuous speech.

///|
fn caption_boundary(seconds : Double, quiet : Double) -> Bool {
  seconds >= 2.7 || (seconds >= 0.6 && quiet >= 0.1)
}

///|
fn caption_quiet_tail(
  samples : FixedArray[Float],
  rate : Double,
  prior : Double,
) -> Double {
  // Inspect every fourth sample. Count the quiet tail across callbacks;
  // a short pause inside a syllable should not generate another request.
  for i = samples.length() - 1; i >= 0; i = i - 4 {
    if samples[i].to_double().abs() > 0.01 {
      return (samples.length() - 1 - i).to_double() / rate
    }
  }
  prior + samples.length().to_double() / rate
}

///|
fn player_audio_resume() -> Unit {
({fn perform() -> @bridge.V {
{
match @bridge.attempt(()=>{
let a_c : @bridge.V = @bridge.alternative(@bridge.get(@bridge.global("globalThis"),"AudioContext"),()=>@bridge.get(@bridge.global("globalThis"),"webkitAudioContext"))
if @bridge.truth(@bridge.value(!@bridge.truth(a_c))) {
return Some(@bridge.missing)
}
let s : @bridge.V = @bridge.put(@bridge.global("globalThis"),"__mooncastPlayerAudio",@bridge.alternative(@bridge.get(@bridge.global("globalThis"),"__mooncastPlayerAudio"),()=>@bridge.object([("ctx",@bridge.construct(a_c,[])),("nodes",@bridge.construct(@bridge.global("WeakMap"),[]))])))
@bridge.call(@bridge.call(@bridge.get(s,"ctx"),"resume",[]),"catch",[@bridge.value(()=>{
@bridge.missing

})]) |> ignore
None
}) {
Ok(Some(result)) => return result
Ok(None) => ()
Err(_) => {
()
}
}
}
@bridge.missing

}
perform()}) |> ignore
}

///|
fn player_audio_stop() -> Unit {
({
let s : @bridge.V = @bridge.get(@bridge.global("globalThis"),"__mooncastPlayerAudio")
if @bridge.truth(s) {
@bridge.put(s,"active",@bridge.value(false)) |> ignore
@bridge.put(s,"queue",@bridge.null_value) |> ignore
@bridge.put(s,"samples",@bridge.list([])) |> ignore
@bridge.put(s,"count",@bridge.value(0)) |> ignore
}
@bridge.missing

}) |> ignore
}

///|
fn player_audio_poll(
  generation : Int32,
  take_chunk : Bool,
) -> String {
let generation = @bridge.value(generation)
let take = @bridge.value(take_chunk)
({fn perform() -> @bridge.V {
let s : @bridge.V = @bridge.get(@bridge.global("globalThis"),"__mooncastPlayerAudio")
let v : @bridge.V = @bridge.call(@bridge.global("document"),"getElementById",[@bridge.value("standalone-video")])
if @bridge.truth(@bridge.alternative(@bridge.value(!@bridge.truth(s)),()=>@bridge.value(!@bridge.truth(v)))) {
return @bridge.call(@bridge.global("JSON"),"stringify",[@bridge.object([("error",@bridge.value("Audio capture is unavailable. Open media, then retry captions."))])])
}
let reset : @bridge.V = @bridge.value(()=>{
@bridge.put(s,"quiet",@bridge.value(0)) |> ignore
@bridge.put(s,"clearLine",@bridge.value(false)) |> ignore
@bridge.put(s,"samples",@bridge.list([])) |> ignore
@bridge.put(s,"count",@bridge.value(0)) |> ignore
@bridge.put(s,"queue",@bridge.null_value) |> ignore
@bridge.put(s,"start",@bridge.get(v,"currentTime")) |> ignore
@bridge.missing

})
if @bridge.truth(@bridge.and_then(@bridge.get(s,"video"),()=>@bridge.value(!@bridge.equal(@bridge.get(s,"video"),v)))) {
let old : @bridge.V = @bridge.call(@bridge.get(s,"nodes"),"get",[@bridge.get(s,"video")])
if @bridge.truth(old) {
@bridge.call(@bridge.get(old,"source"),"disconnect",[]) |> ignore
@bridge.call(@bridge.get(old,"processor"),"disconnect",[]) |> ignore
@bridge.call(@bridge.get(old,"mute"),"disconnect",[]) |> ignore
@bridge.call(@bridge.get(s,"nodes"),"delete",[@bridge.get(s,"video")]) |> ignore
}
}
if @bridge.truth(@bridge.alternative(@bridge.value(!@bridge.equal(@bridge.get(s,"video"),v)),()=>@bridge.value(!@bridge.equal(@bridge.get(s,"generation"),generation)))) {
@bridge.put(s,"active",@bridge.value(true)) |> ignore
@bridge.put(s,"video",v) |> ignore
@bridge.put(s,"generation",generation) |> ignore
@bridge.put(s,"reset",@bridge.value(false)) |> ignore
@bridge.invoke(reset,[]) |> ignore
}
{
match @bridge.attempt(()=>{
if @bridge.truth(@bridge.value(!@bridge.truth(@bridge.call(@bridge.get(s,"nodes"),"has",[v])))) {
let source : @bridge.V = @bridge.call(@bridge.get(s,"ctx"),"createMediaElementSource",[v])
let processor : @bridge.V = @bridge.call(@bridge.get(s,"ctx"),"createScriptProcessor",[@bridge.value(2048),@bridge.value(1),@bridge.value(1)])
let mute : @bridge.V = @bridge.call(@bridge.get(s,"ctx"),"createGain",[])
@bridge.put(@bridge.get(mute,"gain"),"value",@bridge.value(0)) |> ignore
@bridge.call(source,"connect",[@bridge.get(@bridge.get(s,"ctx"),"destination")]) |> ignore
@bridge.call(source,"connect",[processor]) |> ignore
@bridge.call(processor,"connect",[mute]) |> ignore
@bridge.call(mute,"connect",[@bridge.get(@bridge.get(s,"ctx"),"destination")]) |> ignore
let flush : @bridge.V = @bridge.value(()=>{
let length : Ref[@bridge.V] = Ref(@bridge.missing)
if @bridge.truth(@bridge.value(@bridge.number(@bridge.get(s,"count")) < @bridge.number(@bridge.value(1600)))) {
return @bridge.missing
}
let data : @bridge.V = @bridge.construct(@bridge.global("Float32Array"),[@bridge.get(s,"count")])
let mut n : @bridge.V = @bridge.value(0)
for item_20512 in @bridge.entries(@bridge.get(s,"samples")) {
let a : @bridge.V = item_20512
@bridge.call(data,"set",[a,n]) |> ignore
({ n = @bridge.add(n,@bridge.get(a,"length"))
n }) |> ignore
}
length.val = @bridge.call(@bridge.global("Math"),"min",[@bridge.value(64000),@bridge.call(@bridge.global("Math"),"floor",[@bridge.value(@bridge.number(@bridge.value(@bridge.number(@bridge.get(data,"length")) * @bridge.number(@bridge.value(16000)))) / @bridge.number(@bridge.get(@bridge.get(s,"ctx"),"sampleRate")))])])
let wav : @bridge.V = @bridge.construct(@bridge.global("Uint8Array"),[@bridge.add(@bridge.value(44),@bridge.value(@bridge.number(length.val) * @bridge.number(@bridge.value(2))))])
let d : @bridge.V = @bridge.construct(@bridge.global("DataView"),[@bridge.get(wav,"buffer")])
let str : @bridge.V = @bridge.value((p : @bridge.V,t : @bridge.V)=>{
for i = @bridge.value(0); @bridge.truth(@bridge.value(@bridge.number(i) < @bridge.number(@bridge.get(t,"length")))); i = @bridge.add(i,@bridge.value(1)) {
@bridge.put(wav,@bridge.text(@bridge.add(p,i)),@bridge.call(t,"charCodeAt",[i])) |> ignore
}
@bridge.missing

})
@bridge.invoke(str,[@bridge.value(0),@bridge.value("RIFF")]) |> ignore
@bridge.call(d,"setUint32",[@bridge.value(4),@bridge.value(@bridge.number(@bridge.get(wav,"length")) - @bridge.number(@bridge.value(8))),@bridge.value(true)]) |> ignore
@bridge.invoke(str,[@bridge.value(8),@bridge.value("WAVEfmt ")]) |> ignore
@bridge.call(d,"setUint32",[@bridge.value(16),@bridge.value(16),@bridge.value(true)]) |> ignore
@bridge.call(d,"setUint16",[@bridge.value(20),@bridge.value(1),@bridge.value(true)]) |> ignore
@bridge.call(d,"setUint16",[@bridge.value(22),@bridge.value(1),@bridge.value(true)]) |> ignore
@bridge.call(d,"setUint32",[@bridge.value(24),@bridge.value(16000),@bridge.value(true)]) |> ignore
@bridge.call(d,"setUint32",[@bridge.value(28),@bridge.value(32000),@bridge.value(true)]) |> ignore
@bridge.call(d,"setUint16",[@bridge.value(32),@bridge.value(2),@bridge.value(true)]) |> ignore
@bridge.call(d,"setUint16",[@bridge.value(34),@bridge.value(16),@bridge.value(true)]) |> ignore
@bridge.invoke(str,[@bridge.value(36),@bridge.value("data")]) |> ignore
@bridge.call(d,"setUint32",[@bridge.value(40),@bridge.value(@bridge.number(length.val) * @bridge.number(@bridge.value(2))),@bridge.value(true)]) |> ignore
let mut energy : @bridge.V = @bridge.value(0)
for i = @bridge.value(0); @bridge.truth(@bridge.value(@bridge.number(i) < @bridge.number(length.val))); i = @bridge.add(i,@bridge.value(1)) {
let x : @bridge.V = @bridge.get(data,@bridge.text(@bridge.call(@bridge.global("Math"),"min",[@bridge.value(@bridge.number(@bridge.get(data,"length")) - @bridge.number(@bridge.value(1))),@bridge.call(@bridge.global("Math"),"floor",[@bridge.value(@bridge.number(@bridge.value(@bridge.number(i) * @bridge.number(@bridge.get(@bridge.get(s,"ctx"),"sampleRate")))) / @bridge.number(@bridge.value(16000)))])])))
({ energy = @bridge.add(energy,@bridge.value(@bridge.number(x) * @bridge.number(x)))
energy }) |> ignore
@bridge.call(d,"setInt16",[@bridge.add(@bridge.value(44),@bridge.value(@bridge.number(i) * @bridge.number(@bridge.value(2)))),@bridge.call(@bridge.global("Math"),"max",[@bridge.value(-@bridge.number(@bridge.value(32768))),@bridge.call(@bridge.global("Math"),"min",[@bridge.value(32767),@bridge.call(@bridge.global("Math"),"round",[@bridge.value(@bridge.number(x) * @bridge.number(@bridge.value(32767)))])])]),@bridge.value(true)]) |> ignore
}
if @bridge.truth(@bridge.value(@bridge.number(@bridge.value(@bridge.number(energy) / @bridge.number(@bridge.call(@bridge.global("Math"),"max",[@bridge.value(1),length.val])))) > @bridge.number(@bridge.value(0.000001)))) {
let mut raw : @bridge.V = @bridge.value("")
for i = @bridge.value(0); @bridge.truth(@bridge.value(@bridge.number(i) < @bridge.number(@bridge.get(wav,"length")))); i = @bridge.add(i,@bridge.value(8192)) {
({ raw = @bridge.add(raw,@bridge.call(@bridge.global("String"),"fromCharCode",@bridge.spread([@bridge.call(@bridge.global("Array"),"from",[@bridge.call(wav,"subarray",[i,@bridge.add(i,@bridge.value(8192))])])])))
raw }) |> ignore
}
@bridge.put(s,"queue",@bridge.object([("audio",@bridge.invoke(@bridge.global("btoa"),[raw])),("key",@bridge.add(@bridge.add(@bridge.add(@bridge.add(@bridge.get(s,"generation"),@bridge.value(":")),@bridge.get(s,"start")),@bridge.value(":")),@bridge.get(v,"currentTime")))])) |> ignore
}
@bridge.put(s,"samples",@bridge.list([])) |> ignore
@bridge.put(s,"count",@bridge.value(0)) |> ignore
@bridge.put(s,"start",@bridge.get(v,"currentTime")) |> ignore
@bridge.missing

})
@bridge.put(processor,"onaudioprocess",@bridge.value((e : @bridge.V)=>{
if @bridge.truth(@bridge.alternative(@bridge.alternative(@bridge.alternative(@bridge.value(!@bridge.truth(@bridge.get(s,"active"))),()=>@bridge.value(!@bridge.equal(@bridge.get(s,"video"),v))),()=>@bridge.get(v,"paused")),()=>@bridge.get(v,"seeking"))) {
return @bridge.missing
}
let a : @bridge.V = @bridge.construct(@bridge.global("Float32Array"),[@bridge.call(@bridge.get(e,"inputBuffer"),"getChannelData",[@bridge.value(0)])])
@bridge.call(@bridge.get(s,"samples"),"push",[a]) |> ignore
@bridge.put(s,"count",@bridge.add(@bridge.get(s,"count"),@bridge.get(a,"length"))) |> ignore
let rate = @bridge.number(@bridge.get(@bridge.get(s,"ctx"),"sampleRate"))
let previous = @bridge.number(@bridge.get(s,"quiet"))
let quiet = caption_quiet_tail(a.cast(), rate, previous)
@bridge.put(s,"quiet",@bridge.value(quiet)) |> ignore
if previous < 2.4 && quiet >= 2.4 {
  @bridge.put(s,"clearLine",@bridge.value(true)) |> ignore
}
if caption_boundary(@bridge.number(@bridge.get(s,"count")) / rate, quiet) {
@bridge.invoke(flush,[]) |> ignore
}
@bridge.missing

})) |> ignore
@bridge.call(v,"addEventListener",[@bridge.value("seeking"),@bridge.value(()=>{
if @bridge.truth(@bridge.value(@bridge.equal(@bridge.get(s,"video"),v))) {
@bridge.invoke(reset,[]) |> ignore
@bridge.put(s,"reset",@bridge.value(true)) |> ignore
}
@bridge.missing

})]) |> ignore
@bridge.call(v,"addEventListener",[@bridge.value("ratechange"),@bridge.value(()=>{
if @bridge.truth(@bridge.value(@bridge.equal(@bridge.get(s,"video"),v))) {
@bridge.invoke(reset,[]) |> ignore
@bridge.put(s,"reset",@bridge.value(true)) |> ignore
}
@bridge.missing

})]) |> ignore
@bridge.call(v,"addEventListener",[@bridge.value("pause"),@bridge.value(()=>{
if @bridge.truth(@bridge.and_then(@bridge.get(s,"active"),()=>@bridge.value(@bridge.equal(@bridge.get(s,"video"),v)))) {
@bridge.invoke(flush,[]) |> ignore
}
@bridge.missing

})]) |> ignore
@bridge.call(v,"addEventListener",[@bridge.value("ended"),@bridge.value(()=>{
if @bridge.truth(@bridge.and_then(@bridge.get(s,"active"),()=>@bridge.value(@bridge.equal(@bridge.get(s,"video"),v)))) {
@bridge.invoke(flush,[]) |> ignore
}
@bridge.missing

})]) |> ignore
@bridge.call(@bridge.get(s,"nodes"),"set",[v,@bridge.object([("source",source),("processor",processor),("mute",mute)])]) |> ignore
}
None
}) {
Ok(Some(result)) => return result
Ok(None) => ()
Err(failure) => {
let e : @bridge.V = failure
return @bridge.call(@bridge.global("JSON"),"stringify",[@bridge.object([("error",@bridge.add(@bridge.value("This media cannot provide playback audio for captions: "),@bridge.get(e,"message")))])])
}
}
}
if @bridge.truth(@bridge.get(s,"reset")) {
@bridge.put(s,"reset",@bridge.value(false)) |> ignore
return @bridge.call(@bridge.global("JSON"),"stringify",[@bridge.object([("reset",@bridge.value(true))])])
}
if @bridge.truth(@bridge.get(s,"clearLine")) {
  @bridge.put(s,"clearLine",@bridge.value(false)) |> ignore
  return @bridge.call(@bridge.global("JSON"),"stringify",[@bridge.object([("silence",@bridge.value(true))])])
}
if @bridge.truth(@bridge.and_then(take,()=>@bridge.get(s,"queue"))) {
let q : @bridge.V = @bridge.get(s,"queue")
@bridge.put(s,"queue",@bridge.null_value) |> ignore
return @bridge.call(@bridge.global("JSON"),"stringify",[q])
}
return @bridge.value("")

}
perform()}).cast()
}

///|
fn player_caption_controls(
  dispatch : @rabbita.Emit[Msg],
  model : Model,
  has_media : Bool,
) -> @rabbita.Html {
  let state = model.player_captions
  @html.div(class="player-caption-controls", [
    @html.button(
      disabled=!has_media,
      attrs=@html.Attrs::build().aria_pressed(state.enabled.to_string()),
      on_click=dispatch(TogglePlayerCaptions),
      if state.enabled {
        "Stop captions"
      } else if state.error != "" {
        "Retry captions"
      } else {
        "Live captions"
      },
    ),
    @html.label(
      class="player-setting",
      attrs=@html.Attrs::build().for_("player-caption-target"),
      [
        @html.span("Translate to"),
        @html.select(
          id="player-caption-target",
          on_change=dispatch.map(value => SetPlayerTranslation(value)),
          [
            ("off", "Off"),
            ("en", "English"),
            ("zh", "中文"),
            ("ja", "日本語"),
            ("ko", "한국어"),
            ("fr", "Français"),
            ("de", "Deutsch"),
            ("es", "Español"),
            ("ru", "Русский"),
            ("ar", "العربية"),
          ].map(item => {
            @html.option(value=item.0, selected=state.target == item.0, item.1)
          }),
        ),
      ],
    ),
    if state.enabled {
      @html.span(
        attrs=@html.Attrs::build().role("status"),
        if state.pending != "" {
          "Transcribing locally…"
        } else if state.translating != "" {
          "Translating locally…"
        } else {
          "Listening during playback…"
        },
      )
    } else {
      @html.nothing
    },
    @html.details([
      @html.summary("Local model details"),
      @html.p(
        "Speech is recognized locally at pauses. Translations follow each line. Keep a draft to save captured lines.",
      ),
    ]),
  ])
}

///|
fn player_caption_output(model : Model) -> @rabbita.Html {
  let state = model.player_captions
  @html.div(class="player-caption-output", [
    if state.enabled && state.text != "" && model.watch.reading.mode != "Off" {
      @html.div(
        class="player-caption-text",
        attrs=@html.Attrs::build().aria_live("polite"),
        [
          if model.watch.reading.mode != "Translation" ||
            state.translation == "" {
            @html.p(state.text)
          } else {
            @html.nothing
          },
          if state.translation != "" && model.watch.reading.mode != "Original" {
            @html.p(class="player-caption-translation", state.translation)
          } else {
            @html.nothing
          },
        ],
      )
    } else {
      @html.nothing
    },
  ])
}

///|
fn player_caption_reply(
  state : PlayerCaptions,
  generation : Int32,
  key : String,
  result : Result[Json, Error],
) -> PlayerCaptions {
  guard key == state.pending && key != "" else { return state }
  let next = { ..state, pending: "", }
  guard state.enabled && generation == state.generation else { return next }
  match result {
    Ok({ "text": String(text), "translation": String(translation), .. }) =>
      { ..next, displayed: key, text, translation, }
    Ok({ "error": String(error), .. }) => { ..next, enabled: false, error, }
    _ =>
      {
        ..next,
        enabled: false,
        error: if state.engine == "whisper-local" {
          "Check local Whisper and retry captions."
        } else {
          "Local captions unavailable. Check Qwen ASR (18731) and retry."
        },
      }
  }
}
