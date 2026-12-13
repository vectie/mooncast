///|
/// A deterministic HTMLMediaElement adapter fixture. Native HTTP separately
/// verifies the retained MP4 and release assets. Cloud-browser restrictions
/// prevented real Chromium playback and pixel acceptance in this environment.
fn install_cut_player_dom() -> Unit {
({fn perform() -> @bridge.V {
@bridge.put(@bridge.global("globalThis"),"__cutDomOld",@bridge.call(@bridge.global("Object"),"fromEntries",[@bridge.call(@bridge.list([@bridge.value("document"),@bridge.value("MutationObserver"),@bridge.value("requestAnimationFrame"),@bridge.value("cancelAnimationFrame")]),"map",[@bridge.value((k : @bridge.V)=>{
@bridge.list([k,@bridge.call(@bridge.global("Object"),"getOwnPropertyDescriptor",[@bridge.global("globalThis"),k])])
})])])) |> ignore
let listeners : @bridge.V = @bridge.construct(@bridge.global("Map"),[])
let frames : @bridge.V = @bridge.construct(@bridge.global("Map"),[])
let mut seq : @bridge.V = @bridge.value(0)
let video : @bridge.V = ({let object_24795 = @bridge.object([])
@bridge.put(object_24795,"currentTime",@bridge.value(0)) |> ignore
@bridge.put(object_24795,"duration",@bridge.value(4)) |> ignore
@bridge.put(object_24795,"readyState",@bridge.value(1)) |> ignore
@bridge.put(object_24795,"error",@bridge.null_value) |> ignore
@bridge.put(object_24795,"paused",@bridge.value(true)) |> ignore
@bridge.put(object_24795,"src",@bridge.value("verified.mp4")) |> ignore
@bridge.put(object_24795,"plays",@bridge.value(0)) |> ignore
@bridge.put(object_24795,"loads",@bridge.value(0)) |> ignore
@bridge.put(object_24795,"addEventListener",@bridge.value((name : @bridge.V,fn_value : @bridge.V)=>{
@bridge.call(listeners,"set",[name,fn_value]) |> ignore
@bridge.missing

})) |> ignore
@bridge.put(object_24795,"removeEventListener",@bridge.value((name : @bridge.V)=>{
@bridge.call(listeners,"delete",[name]) |> ignore
@bridge.missing

})) |> ignore
@bridge.put(object_24795,"pause",@bridge.value(()=>{
@bridge.put(object_24795,"paused",@bridge.value(true)) |> ignore
@bridge.missing

})) |> ignore
@bridge.put(object_24795,"play",@bridge.value(()=>{
@bridge.put(object_24795,"paused",@bridge.value(false)) |> ignore
({let prior = @bridge.get(object_24795,"plays")
@bridge.put(object_24795,"plays",@bridge.add(@bridge.get(object_24795,"plays"),@bridge.value(1))) |> ignore
prior}) |> ignore
return @bridge.call(@bridge.global("Promise"),"resolve",[])

})) |> ignore
@bridge.put(object_24795,"load",@bridge.value(()=>{
({let prior = @bridge.get(object_24795,"loads")
@bridge.put(object_24795,"loads",@bridge.add(@bridge.get(object_24795,"loads"),@bridge.value(1))) |> ignore
prior}) |> ignore
@bridge.missing

})) |> ignore
@bridge.put(object_24795,"removeAttribute",@bridge.value((name : @bridge.V)=>{
if @bridge.truth(@bridge.value(@bridge.equal(name,@bridge.value("src")))) {
@bridge.put(object_24795,"src",@bridge.value("")) |> ignore
}
@bridge.missing

})) |> ignore
object_24795})
@bridge.put(@bridge.global("globalThis"),"__cutDom",@bridge.object([("video",video),("listeners",listeners),("frames",frames)])) |> ignore
@bridge.call(@bridge.global("Object"),"defineProperty",[@bridge.global("globalThis"),@bridge.value("document"),@bridge.object([("configurable",@bridge.value(true)),("value",@bridge.object([("documentElement",@bridge.object([])),("getElementById",@bridge.value((id : @bridge.V)=>{
(if @bridge.truth(@bridge.value(@bridge.equal(id,@bridge.value("fixture")))) { video } else { @bridge.null_value })
}))]))])]) |> ignore
@bridge.call(@bridge.global("Object"),"defineProperty",[@bridge.global("globalThis"),@bridge.value("MutationObserver"),@bridge.object([("configurable",@bridge.value(true)),("value",@bridge.factory(_=>{let instance_25501 = @bridge.call(@bridge.global("Object"),"create",[@bridge.get(@bridge.global("Object"),"prototype")])
@bridge.put(instance_25501,"observe",@bridge.value(()=>{
@bridge.missing

})) |> ignore
@bridge.put(instance_25501,"disconnect",@bridge.value(()=>{
@bridge.missing

})) |> ignore
instance_25501}))])]) |> ignore
@bridge.call(@bridge.global("Object"),"defineProperty",[@bridge.global("globalThis"),@bridge.value("requestAnimationFrame"),@bridge.object([("configurable",@bridge.value(true)),("value",@bridge.value((fn_value : @bridge.V)=>{
@bridge.call(frames,"set",[({ seq = @bridge.add(seq,@bridge.value(1))
seq }),fn_value]) |> ignore
return seq

}))])]) |> ignore
@bridge.call(@bridge.global("Object"),"defineProperty",[@bridge.global("globalThis"),@bridge.value("cancelAnimationFrame"),@bridge.object([("configurable",@bridge.value(true)),("value",@bridge.value((id : @bridge.V)=>{
@bridge.call(frames,"delete",[id])
}))])]) |> ignore
@bridge.missing

}
perform()}) |> ignore
}

///|
fn cut_player_dom_fixture_event(
  name : String,
  seconds : Double,
) -> Unit {
let name = @bridge.value(name)
let seconds = @bridge.value(seconds)
({
let d : @bridge.V = @bridge.get(@bridge.global("globalThis"),"__cutDom")
@bridge.put(@bridge.get(d,"video"),"currentTime",seconds) |> ignore
@bridge.invoke_if(@bridge.call(@bridge.get(d,"listeners"),"get",[name]),[]) |> ignore
@bridge.missing

}) |> ignore
}

///|
fn cut_player_dom_fixture_status() -> String {
({fn perform() -> @bridge.V {
let d : @bridge.V = @bridge.get(@bridge.global("globalThis"),"__cutDom")
return @bridge.call(@bridge.global("JSON"),"stringify",[@bridge.object([("time",@bridge.get(@bridge.get(d,"video"),"currentTime")),("paused",@bridge.get(@bridge.get(d,"video"),"paused")),("plays",@bridge.get(@bridge.get(d,"video"),"plays")),("loads",@bridge.get(@bridge.get(d,"video"),"loads")),("src",@bridge.get(@bridge.get(d,"video"),"src")),("listeners",@bridge.get(@bridge.get(d,"listeners"),"size")),("frames",@bridge.get(@bridge.get(d,"frames"),"size"))])])

}
perform()}).cast()
}

///|
fn restore_cut_player_dom() -> Unit {
({
for item_26122 in @bridge.entries(@bridge.call(@bridge.global("Object"),"entries",[@bridge.get(@bridge.global("globalThis"),"__cutDomOld")])) {
let group_26132 : @bridge.V = item_26122
let k : @bridge.V = @bridge.get(group_26132,"0")
let v : @bridge.V = @bridge.get(group_26132,"1")
if @bridge.truth(v) {
@bridge.call(@bridge.global("Object"),"defineProperty",[@bridge.global("globalThis"),k,v]) |> ignore
} else {
@bridge.call(@bridge.global("Reflect"),"deleteProperty",[@bridge.global("globalThis"),@bridge.value(@bridge.text(k))]) |> ignore
}
}
@bridge.call(@bridge.global("Reflect"),"deleteProperty",[@bridge.global("globalThis"),@bridge.value("__cutDom")]) |> ignore
@bridge.call(@bridge.global("Reflect"),"deleteProperty",[@bridge.global("globalThis"),@bridge.value("__cutDomOld")]) |> ignore
@bridge.missing

}) |> ignore
}

///|
test "DOM range starts at in point pauses exactly at out point and close releases all resources" {
  install_cut_player_dom()
  defer restore_cut_player_dom()
  let events : Array[(String, Double, Double)] = []
  let notify = (kind, seconds, duration) => {
    events.push((kind, seconds, duration))
  }
  let cleanup = cut_player_dom_watch("fixture", notify)
  assert_eq(events[0], ("metadata", 0.0, 4.0))
  cut_player_dom_command("fixture", "preview", 1250, 2501, notify)
  assert_true(
    @json.parse(cut_player_dom_fixture_status())
    is { "time": Number(1.25, ..), "paused": False, "plays": Number(1, ..), .. },
  )
  cut_player_dom_fixture_event("timeupdate", 2.7)
  assert_true(
    @json.parse(cut_player_dom_fixture_status())
    is {
      "time": Number(2.501, ..),
      "paused": True,
      "frames": Number(0, ..),
      ..
    },
  )
  cut_player_dom_command("fixture", "mark-start", 0, 0, notify)
  assert_eq(events.last(), Some(("mark-start", 2.501, 4.0)))
  cleanup()
  assert_true(
    @json.parse(cut_player_dom_fixture_status())
    is {
      "paused": True,
      "loads": Number(1, ..),
      "src": String(""),
      "listeners": Number(0, ..),
      "frames": Number(0, ..),
      ..
    },
  )
  let count = events.length()
  cut_player_dom_fixture_event("timeupdate", 3.0)
  cut_player_dom_command("fixture", "mark-end", 0, 0, notify)
  assert_eq(events.length(), count)
  cleanup()
}
