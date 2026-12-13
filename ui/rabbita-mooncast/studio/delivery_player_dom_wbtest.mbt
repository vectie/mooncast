///|
fn delivery_network_trap() -> () -> Unit {
({fn perform() -> @bridge.V {
let old : @bridge.V = @bridge.get(@bridge.global("globalThis"),"fetch")
@bridge.put(@bridge.global("globalThis"),"__deliveryNetworkCalls",@bridge.value(0)) |> ignore
@bridge.put(@bridge.global("globalThis"),"fetch",@bridge.value(()=>{
({let prior = @bridge.get(@bridge.global("globalThis"),"__deliveryNetworkCalls")
@bridge.put(@bridge.global("globalThis"),"__deliveryNetworkCalls",@bridge.add(@bridge.get(@bridge.global("globalThis"),"__deliveryNetworkCalls"),@bridge.value(1))) |> ignore
prior}) |> ignore
return @bridge.throw_error(@bridge.construct(@bridge.global("Error"),[@bridge.value("Network forbidden during caption navigation")]))

})) |> ignore
return @bridge.value(()=>{
@bridge.put(@bridge.global("globalThis"),"fetch",old) |> ignore
@bridge.call(@bridge.global("Reflect"),"deleteProperty",[@bridge.global("globalThis"),@bridge.value("__deliveryNetworkCalls")]) |> ignore
@bridge.missing

})

}
perform()}).cast()
}

///|
fn delivery_network_calls() -> Int32 {
@bridge.get(@bridge.global("globalThis"),"__deliveryNetworkCalls").cast()
}

///|

///|

///|

///|
fn delivery_dom_fixture_bind(id : String) -> Unit {
let id = @bridge.value(id)
({
@bridge.put(@bridge.global("document"),"getElementById",@bridge.value((key : @bridge.V)=>{
(if @bridge.truth(@bridge.value(@bridge.equal(key,id))) { @bridge.get(@bridge.get(@bridge.global("globalThis"),"__cutDom"),"video") } else { @bridge.null_value })
})) |> ignore
@bridge.missing

}) |> ignore
}

///|
fn delivery_dom_fixture_duration(seconds : Double) -> Unit {
let seconds = @bridge.value(seconds)
({
@bridge.put(@bridge.get(@bridge.get(@bridge.global("globalThis"),"__cutDom"),"video"),"duration",seconds) |> ignore
@bridge.missing

}) |> ignore
}

///|
fn delivery_dom_fixture_mode(mode : String) -> Unit {
let mode = @bridge.value(mode)
({fn perform() -> @bridge.V {
let d : @bridge.V = @bridge.get(@bridge.global("globalThis"),"__cutDom")
if @bridge.truth(@bridge.value(@bridge.equal(mode,@bridge.value("unavailable")))) {
@bridge.put(@bridge.get(d,"video"),"readyState",@bridge.value(0)) |> ignore
@bridge.put(@bridge.get(d,"video"),"duration",@bridge.global("NaN")) |> ignore
return @bridge.missing
}
if @bridge.truth(@bridge.value(@bridge.equal(mode,@bridge.value("ready")))) {
@bridge.put(@bridge.get(d,"video"),"readyState",@bridge.value(1)) |> ignore
@bridge.put(@bridge.get(d,"video"),"duration",@bridge.value(4)) |> ignore
return @bridge.missing
}
if @bridge.truth(@bridge.value(@bridge.equal(mode,@bridge.value("throw")))) {
let time : @bridge.V = @bridge.get(@bridge.get(d,"video"),"currentTime")
@bridge.call(@bridge.global("Object"),"defineProperty",[@bridge.get(d,"video"),@bridge.value("currentTime"),@bridge.object([("configurable",@bridge.value(true)),("get",@bridge.value(()=>time)),("set",@bridge.value(()=>{
return @bridge.throw_error(@bridge.construct(@bridge.global("Error"),[@bridge.value("seek failed")]))

}))])]) |> ignore
return @bridge.missing
}
if @bridge.truth(@bridge.value(@bridge.equal(mode,@bridge.value("reset")))) {
@bridge.call(@bridge.global("Object"),"defineProperty",[@bridge.get(d,"video"),@bridge.value("currentTime"),@bridge.object([("configurable",@bridge.value(true)),("writable",@bridge.value(true)),("value",@bridge.value(0))])]) |> ignore
return @bridge.missing
}
if @bridge.truth(@bridge.value(@bridge.equal(mode,@bridge.value("retain")))) {
@bridge.put(@bridge.global("globalThis"),"__deliveryStaleCallback",@bridge.call(@bridge.get(d,"listeners"),"get",[@bridge.value("timeupdate")])) |> ignore
return @bridge.missing
}
if @bridge.truth(@bridge.value(@bridge.equal(mode,@bridge.value("stale")))) {
@bridge.method_if(@bridge.global("globalThis"),"__deliveryStaleCallback",[]) |> ignore
@bridge.call(@bridge.global("Reflect"),"deleteProperty",[@bridge.global("globalThis"),@bridge.value("__deliveryStaleCallback")]) |> ignore
}
@bridge.missing

}
perform()}) |> ignore
}

///|
test "completed-output event bridge seeks zero and cue times without playing, survives failed seeks and releases stale callbacks" {
  install_cut_player_dom()
  defer restore_cut_player_dom()
  let mut model = transcript_fixture_model()
  let g = model.delivery_media_generation
  let notify = (kind, seconds, duration) => {
    model = step(model, DeliveryPlayerEvent(g, kind, seconds, duration))
  }
  let cleanup = delivery_player_dom_watch("fixture", notify)
  assert_true(model.delivery_transcript.ready)
  delivery_player_dom_seek("fixture", 3000, notify)
  cut_player_dom_fixture_event("seeked", 3.0)
  assert_eq(model.delivery_transcript.seconds, 3.0)
  delivery_player_dom_seek("fixture", 0, notify)
  cut_player_dom_fixture_event("seeked", 0.0)
  assert_eq(model.delivery_transcript.seconds, 0.0)
  assert_true(
    @json.parse(cut_player_dom_fixture_status())
    is { "time": Number(0, ..), "plays": Number(0, ..), .. },
  )
  delivery_dom_fixture_mode("throw")
  delivery_player_dom_seek("fixture", 1000, notify)
  assert_true(model.delivery_transcript.media_error is Some(_))
  assert_eq(model.delivery_transcript.seconds, 0.0)
  delivery_dom_fixture_mode("reset")
  delivery_player_dom_seek("fixture", 1000, notify)
  cut_player_dom_fixture_event("seeked", 1.0)
  assert_eq(model.delivery_transcript.media_error, None)
  delivery_player_dom_seek("fixture", 3000, notify)
  cut_player_dom_fixture_event("seeked", 2.0)
  assert_true(model.delivery_transcript.media_error is Some(_))
  delivery_dom_fixture_mode("retain")
  cleanup()
  let seconds = model.delivery_transcript.seconds
  delivery_dom_fixture_mode("stale")
  delivery_player_dom_seek("fixture", 3000, notify)
  assert_eq(model.delivery_transcript.seconds, seconds)
  assert_true(
    @json.parse(cut_player_dom_fixture_status())
    is {
      "listeners": Number(0, ..),
      "src": String(""),
      "loads": Number(1, ..),
      ..
    },
  )
  cleanup()
  assert_false(model.busy)
}

///|
test "metadata-unavailable completed video disables navigation until explicit fresh selection" {
  install_cut_player_dom()
  defer restore_cut_player_dom()
  delivery_dom_fixture_mode("unavailable")
  let mut model = transcript_fixture_model()
  let g = model.delivery_media_generation
  let notify = (kind, seconds, duration) => {
    model = step(model, DeliveryPlayerEvent(g, kind, seconds, duration))
  }
  let cleanup = delivery_player_dom_watch("fixture", notify)
  defer cleanup()
  delivery_player_dom_seek("fixture", 0, notify)
  assert_false(model.delivery_transcript.ready)
  assert_true(model.delivery_transcript.media_error is Some(_))
  delivery_dom_fixture_mode("ready")
  cut_player_dom_fixture_event("loadedmetadata", 0.0)
  assert_false(model.delivery_transcript.ready)
  let retried = step(model, RetryDeliveryMedia)
  assert_eq(retried.delivery_transcript.media_error, None)
}
