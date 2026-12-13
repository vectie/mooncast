///|
/// Read-only completed-output media bridge. Generation-scoped DOM ownership
/// prevents detached media, timeout and seek callbacks from reaching a new output.
fn delivery_player_dom_watch(
  id : String,
  notify : (String, Double, Double) -> Unit,
) -> () -> Unit {
let id = @bridge.value(id)
let notify = @bridge.value(notify)
({fn perform() -> @bridge.V {
if @bridge.truth(@bridge.value(@bridge.equal(@bridge.value(@bridge.kind(@bridge.global("document"))),@bridge.value("undefined")))) {
return @bridge.value(()=>{
@bridge.missing

})
}
let mut video : @bridge.V = @bridge.null_value
let mut observer : @bridge.V = @bridge.null_value
let mut timer : @bridge.V = @bridge.null_value
let handlers : @bridge.V = @bridge.list([])
let state : @bridge.V = @bridge.object([("active",@bridge.value(true)),("pending",@bridge.null_value),("seekTimer",@bridge.null_value)])
let send : @bridge.V = @bridge.value((kind : @bridge.V)=>{
if @bridge.truth(@bridge.and_then(@bridge.get(state,"active"),()=>video)) {
@bridge.invoke(notify,[kind,@bridge.get(video,"currentTime"),@bridge.get(video,"duration")]) |> ignore
}
@bridge.missing

})
@bridge.put(state,"send",send) |> ignore
@bridge.put(state,"cancel",@bridge.value(()=>{
@bridge.invoke(@bridge.global("clearTimeout"),[@bridge.get(state,"seekTimer")]) |> ignore
@bridge.put(state,"seekTimer",@bridge.null_value) |> ignore
@bridge.put(state,"pending",@bridge.null_value) |> ignore
@bridge.missing

})) |> ignore
let attach : @bridge.V = @bridge.value(()=>{
if @bridge.truth(@bridge.alternative(@bridge.value(!@bridge.truth(@bridge.get(state,"active"))),()=>video)) {
return @bridge.missing
}
let node : @bridge.V = @bridge.call(@bridge.global("document"),"getElementById",[id])
if @bridge.truth(@bridge.value(!@bridge.truth(node))) {
return @bridge.missing
}
({ video = node
video }) |> ignore
@bridge.put(video,"__mooncastDeliveryPlayback",state) |> ignore
if @bridge.truth(observer) {
@bridge.call(observer,"disconnect",[]) |> ignore
({ observer = @bridge.null_value
observer }) |> ignore
}
let on : @bridge.V = @bridge.value((name : @bridge.V,fn_value : @bridge.V)=>{
@bridge.call(video,"addEventListener",[name,fn_value]) |> ignore
@bridge.call(handlers,"push",[@bridge.list([name,fn_value])]) |> ignore
@bridge.missing

})
let metadata : @bridge.V = @bridge.value(()=>{
if @bridge.truth(@bridge.and_then(@bridge.and_then(@bridge.value(@bridge.number(@bridge.get(video,"readyState")) >= @bridge.number(@bridge.value(1))),()=>@bridge.call(@bridge.global("Number"),"isFinite",[@bridge.get(video,"duration")])),()=>@bridge.value(@bridge.number(@bridge.get(video,"duration")) > @bridge.number(@bridge.value(0))))) {
@bridge.invoke(@bridge.global("clearTimeout"),[timer]) |> ignore
@bridge.invoke(send,[@bridge.value("metadata")]) |> ignore
} else {
@bridge.invoke(send,[@bridge.value("unavailable")]) |> ignore
}
@bridge.missing

})
@bridge.invoke(on,[@bridge.value("loadedmetadata"),metadata]) |> ignore
@bridge.invoke(on,[@bridge.value("durationchange"),@bridge.value(()=>{
if @bridge.truth(@bridge.value(@bridge.number(@bridge.get(video,"readyState")) >= @bridge.number(@bridge.value(1)))) {
@bridge.invoke(metadata,[]) |> ignore
}
@bridge.missing

})]) |> ignore
@bridge.invoke(on,[@bridge.value("timeupdate"),@bridge.value(()=>{
if @bridge.truth(@bridge.value(@bridge.equal(@bridge.get(state,"pending"),@bridge.null_value))) {
@bridge.invoke(send,[@bridge.value("time")]) |> ignore
}
@bridge.missing

})]) |> ignore
@bridge.invoke(on,[@bridge.value("ended"),@bridge.value(()=>{
@bridge.invoke(send,[@bridge.value("time")])
})]) |> ignore
@bridge.invoke(on,[@bridge.value("seeked"),@bridge.value(()=>{
let target : @bridge.V = @bridge.get(state,"pending")
@bridge.call(state,"cancel",[]) |> ignore
if @bridge.truth(@bridge.and_then(@bridge.value(!@bridge.equal(target,@bridge.null_value)),()=>@bridge.value(@bridge.number(@bridge.call(@bridge.global("Math"),"abs",[@bridge.value(@bridge.number(@bridge.get(video,"currentTime")) - @bridge.number(target))])) > @bridge.number(@bridge.value(0.05))))) {
@bridge.invoke(send,[@bridge.value("seek-error")]) |> ignore
} else {
@bridge.invoke(send,[@bridge.value("seeked")]) |> ignore
}
@bridge.missing

})]) |> ignore
@bridge.invoke(on,[@bridge.value("error"),@bridge.value(()=>{
@bridge.invoke(@bridge.global("clearTimeout"),[timer]) |> ignore
@bridge.call(state,"cancel",[]) |> ignore
@bridge.invoke(send,[@bridge.value("error")]) |> ignore
@bridge.missing

})]) |> ignore
({ timer = @bridge.invoke(@bridge.global("setTimeout"),[@bridge.value(()=>{
if @bridge.truth(@bridge.and_then(@bridge.get(state,"active"),()=>@bridge.value(@bridge.number(@bridge.get(video,"readyState")) < @bridge.number(@bridge.value(1))))) {
@bridge.invoke(send,[@bridge.value("unavailable")]) |> ignore
}
@bridge.missing

}),@bridge.value(8000)])
timer }) |> ignore
if @bridge.truth(@bridge.get(video,"error")) {
@bridge.invoke(send,[@bridge.value("error")]) |> ignore
} else {
if @bridge.truth(@bridge.value(@bridge.number(@bridge.get(video,"readyState")) >= @bridge.number(@bridge.value(1)))) {
@bridge.invoke(metadata,[]) |> ignore
}
}
@bridge.missing

})
({ observer = @bridge.construct(@bridge.global("MutationObserver"),[attach])
observer }) |> ignore
@bridge.call(observer,"observe",[@bridge.get(@bridge.global("document"),"documentElement"),@bridge.object([("childList",@bridge.value(true)),("subtree",@bridge.value(true))])]) |> ignore
@bridge.invoke(attach,[]) |> ignore
return @bridge.value(()=>{
if @bridge.truth(@bridge.value(!@bridge.truth(@bridge.get(state,"active")))) {
return @bridge.missing
}
@bridge.put(state,"active",@bridge.value(false)) |> ignore
@bridge.call(state,"cancel",[]) |> ignore
@bridge.invoke(@bridge.global("clearTimeout"),[timer]) |> ignore
if @bridge.truth(observer) {
@bridge.call(observer,"disconnect",[]) |> ignore
}
if @bridge.truth(video) {
for item_17811 in @bridge.entries(handlers) {
let group_17821 : @bridge.V = item_17811
let name : @bridge.V = @bridge.get(group_17821,"0")
let fn_value : @bridge.V = @bridge.get(group_17821,"1")
@bridge.call(video,"removeEventListener",[name,fn_value]) |> ignore
}
@bridge.call(video,"pause",[]) |> ignore
@bridge.call(@bridge.global("Reflect"),"deleteProperty",[video,@bridge.value("__mooncastDeliveryPlayback")]) |> ignore
@bridge.call(video,"removeAttribute",[@bridge.value("src")]) |> ignore
@bridge.call(video,"load",[]) |> ignore
}
@bridge.missing

})

}
perform()}).cast()
}

///|
fn delivery_player_dom_seek(
  id : String,
  target_ms : Int32,
  notify : (String, Double, Double) -> Unit,
) -> Unit {
let id = @bridge.value(id)
let target_ms = @bridge.value(target_ms)
let notify = @bridge.value(notify)
({fn perform() -> @bridge.V {
if @bridge.truth(@bridge.value(@bridge.equal(@bridge.value(@bridge.kind(@bridge.global("document"))),@bridge.value("undefined")))) {
return @bridge.missing
}
let video : @bridge.V = @bridge.call(@bridge.global("document"),"getElementById",[id])
let state : @bridge.V = @bridge.and_then(video,()=>@bridge.get(video,"__mooncastDeliveryPlayback"))
if @bridge.truth(@bridge.alternative(@bridge.value(!@bridge.truth(state)),()=>@bridge.value(!@bridge.truth(@bridge.get(state,"active"))))) {
return @bridge.missing
}
if @bridge.truth(@bridge.alternative(@bridge.alternative(@bridge.alternative(@bridge.get(video,"error"),()=>@bridge.value(@bridge.number(@bridge.get(video,"readyState")) < @bridge.number(@bridge.value(1)))),()=>@bridge.value(!@bridge.truth(@bridge.call(@bridge.global("Number"),"isFinite",[@bridge.get(video,"duration")])))),()=>@bridge.value(@bridge.number(@bridge.get(video,"duration")) <= @bridge.number(@bridge.value(0))))) {
@bridge.call(state,"send",[@bridge.value("unavailable")]) |> ignore
return @bridge.missing
}
if @bridge.truth(@bridge.alternative(@bridge.alternative(@bridge.value(!@bridge.truth(@bridge.call(@bridge.global("Number"),"isInteger",[target_ms]))),()=>@bridge.value(@bridge.number(target_ms) < @bridge.number(@bridge.value(0)))),()=>@bridge.value(@bridge.number(@bridge.value(@bridge.number(target_ms) / @bridge.number(@bridge.value(1000)))) >= @bridge.number(@bridge.get(video,"duration"))))) {
return @bridge.missing
}
@bridge.call(state,"cancel",[]) |> ignore
let target : @bridge.V = @bridge.value(@bridge.number(target_ms) / @bridge.number(@bridge.value(1000)))
{
match @bridge.attempt(()=>{
if @bridge.truth(@bridge.value(@bridge.equal(@bridge.get(video,"currentTime"),target))) {
@bridge.call(state,"send",[@bridge.value("seeked")]) |> ignore
return Some(@bridge.missing)
}
@bridge.put(state,"pending",target) |> ignore
@bridge.put(state,"seekTimer",@bridge.invoke(@bridge.global("setTimeout"),[@bridge.value(()=>{
if @bridge.truth(@bridge.and_then(@bridge.get(state,"active"),()=>@bridge.value(@bridge.equal(@bridge.get(state,"pending"),target)))) {
@bridge.call(state,"cancel",[]) |> ignore
@bridge.call(state,"send",[@bridge.value("seek-error")]) |> ignore
}
@bridge.missing

}),@bridge.value(4000)])) |> ignore
@bridge.put(video,"currentTime",target) |> ignore
None
}) {
Ok(Some(result)) => return result
Ok(None) => ()
Err(_) => {
@bridge.call(state,"cancel",[]) |> ignore
if @bridge.truth(@bridge.get(state,"active")) {
@bridge.invoke(notify,[@bridge.value("seek-error"),@bridge.get(video,"currentTime"),@bridge.get(video,"duration")]) |> ignore
}
}
}
}
@bridge.missing

}
perform()}) |> ignore
}
