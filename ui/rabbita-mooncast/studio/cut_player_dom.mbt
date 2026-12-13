///|
/// A scoped HTML media adapter. It owns no network client and cannot create a
/// delivery build. Rabbita unloads it when the generation, row or project ends.
fn cut_player_dom_watch(
  id : String,
  notify : (String, Double, Double) -> Unit,
) -> () -> Unit {
let id = @bridge.value(id)
let notify = @bridge.value(notify)
({fn perform() -> @bridge.V {
let tick : Ref[@bridge.V] = Ref(@bridge.missing)
if @bridge.truth(@bridge.value(@bridge.equal(@bridge.value(@bridge.kind(@bridge.global("document"))),@bridge.value("undefined")))) {
return @bridge.value(()=>{
@bridge.missing

})
}
let mut active : @bridge.V = @bridge.value(true)
let mut video : @bridge.V = @bridge.null_value
let mut observer : @bridge.V = @bridge.null_value
let mut timer : @bridge.V = @bridge.null_value
let mut frame : @bridge.V = @bridge.null_value
let handlers : @bridge.V = @bridge.list([])
let state : @bridge.V = @bridge.object([("active",@bridge.value(true)),("end",@bridge.null_value),("serial",@bridge.value(0))])
let send : @bridge.V = @bridge.value((kind : @bridge.V)=>{
if @bridge.truth(@bridge.and_then(active,()=>video)) {
@bridge.invoke(notify,[kind,@bridge.get(video,"currentTime"),@bridge.get(video,"duration")]) |> ignore
}
@bridge.missing

})
let stop_range : @bridge.V = @bridge.value(()=>{
@bridge.put(state,"end",@bridge.null_value) |> ignore
({let prior = @bridge.get(state,"serial")
@bridge.put(state,"serial",@bridge.add(@bridge.get(state,"serial"),@bridge.value(1))) |> ignore
prior}) |> ignore
if @bridge.truth(@bridge.value(!@bridge.equal(frame,@bridge.null_value))) {
@bridge.invoke(@bridge.global("cancelAnimationFrame"),[frame]) |> ignore
}
({ frame = @bridge.null_value
frame }) |> ignore
@bridge.missing

})
let check_end : @bridge.V = @bridge.value(()=>{
if @bridge.truth(@bridge.alternative(@bridge.alternative(@bridge.value(!@bridge.truth(active)),()=>@bridge.value(!@bridge.truth(video))),()=>@bridge.value(@bridge.equal(@bridge.get(state,"end"),@bridge.null_value)))) {
return @bridge.missing
}
if @bridge.truth(@bridge.value(@bridge.number(@bridge.get(video,"currentTime")) >= @bridge.number(@bridge.get(state,"end")))) {
let end : @bridge.V = @bridge.get(state,"end")
@bridge.invoke(stop_range,[]) |> ignore
@bridge.call(video,"pause",[]) |> ignore
if @bridge.truth(@bridge.value(!@bridge.equal(@bridge.get(video,"currentTime"),end))) {
@bridge.put(video,"currentTime",end) |> ignore
}
@bridge.invoke(send,[@bridge.value("time")]) |> ignore
}
@bridge.missing

})
tick.val = @bridge.value(()=>{
({ frame = @bridge.null_value
frame }) |> ignore
@bridge.invoke(check_end,[]) |> ignore
if @bridge.truth(@bridge.and_then(active,()=>@bridge.value(!@bridge.equal(@bridge.get(state,"end"),@bridge.null_value)))) {
({ frame = @bridge.invoke(@bridge.global("requestAnimationFrame"),[tick.val])
frame }) |> ignore
}
@bridge.missing

})
@bridge.put(state,"stop",stop_range) |> ignore
@bridge.put(state,"start",@bridge.value((end : @bridge.V)=>{
@bridge.invoke(stop_range,[]) |> ignore
@bridge.put(state,"end",end) |> ignore
({ frame = @bridge.invoke(@bridge.global("requestAnimationFrame"),[tick.val])
frame }) |> ignore
@bridge.missing

})) |> ignore
let attach : @bridge.V = @bridge.value(()=>{
if @bridge.truth(@bridge.alternative(@bridge.value(!@bridge.truth(active)),()=>video)) {
return @bridge.missing
}
let node : @bridge.V = @bridge.call(@bridge.global("document"),"getElementById",[id])
if @bridge.truth(@bridge.value(!@bridge.truth(node))) {
return @bridge.missing
}
({ video = node
video }) |> ignore
@bridge.put(video,"__mooncastCutPlayback",state) |> ignore
if @bridge.truth(observer) {
@bridge.call(observer,"disconnect",[]) |> ignore
({ observer = @bridge.null_value
observer }) |> ignore
}
let on : @bridge.V = @bridge.value((name : @bridge.V,handler : @bridge.V)=>{
@bridge.call(video,"addEventListener",[name,handler]) |> ignore
@bridge.call(handlers,"push",[@bridge.list([name,handler])]) |> ignore
@bridge.missing

})
let metadata : @bridge.V = @bridge.value(()=>{
if @bridge.truth(@bridge.and_then(@bridge.and_then(@bridge.call(@bridge.global("Number"),"isFinite",[@bridge.get(video,"duration")]),()=>@bridge.value(@bridge.number(@bridge.get(video,"duration")) > @bridge.number(@bridge.value(0)))),()=>@bridge.value(@bridge.number(@bridge.get(video,"readyState")) >= @bridge.number(@bridge.value(1))))) {
@bridge.invoke(@bridge.global("clearTimeout"),[timer]) |> ignore
({ timer = @bridge.null_value
timer }) |> ignore
@bridge.invoke(send,[@bridge.value("metadata")]) |> ignore
} else {
@bridge.invoke(stop_range,[]) |> ignore
@bridge.call(video,"pause",[]) |> ignore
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
@bridge.invoke(check_end,[]) |> ignore
@bridge.invoke(send,[@bridge.value("time")]) |> ignore
@bridge.missing

})]) |> ignore
@bridge.invoke(on,[@bridge.value("seeked"),@bridge.value(()=>{
@bridge.invoke(check_end,[]) |> ignore
@bridge.invoke(send,[@bridge.value("time")]) |> ignore
@bridge.missing

})]) |> ignore
@bridge.invoke(on,[@bridge.value("pause"),@bridge.value(()=>{
if @bridge.truth(@bridge.get(video,"paused")) {
@bridge.invoke(stop_range,[]) |> ignore
}
@bridge.missing

})]) |> ignore
@bridge.invoke(on,[@bridge.value("ended"),@bridge.value(()=>{
@bridge.invoke(stop_range,[]) |> ignore
@bridge.invoke(send,[@bridge.value("time")]) |> ignore
@bridge.missing

})]) |> ignore
@bridge.invoke(on,[@bridge.value("error"),@bridge.value(()=>{
@bridge.invoke(@bridge.global("clearTimeout"),[timer]) |> ignore
@bridge.invoke(stop_range,[]) |> ignore
@bridge.call(video,"pause",[]) |> ignore
@bridge.invoke(send,[@bridge.value("error")]) |> ignore
@bridge.missing

})]) |> ignore
({ timer = @bridge.invoke(@bridge.global("setTimeout"),[@bridge.value(()=>{
if @bridge.truth(@bridge.and_then(active,()=>@bridge.value(@bridge.number(@bridge.get(video,"readyState")) < @bridge.number(@bridge.value(1))))) {
@bridge.invoke(stop_range,[]) |> ignore
@bridge.call(video,"pause",[]) |> ignore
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
if @bridge.truth(@bridge.value(!@bridge.truth(active))) {
return @bridge.missing
}
({ active = @bridge.value(false)
active }) |> ignore
@bridge.put(state,"active",@bridge.value(false)) |> ignore
@bridge.invoke(stop_range,[]) |> ignore
@bridge.invoke(@bridge.global("clearTimeout"),[timer]) |> ignore
if @bridge.truth(observer) {
@bridge.call(observer,"disconnect",[]) |> ignore
}
if @bridge.truth(video) {
for item_29700 in @bridge.entries(handlers) {
let group_29711 : @bridge.V = item_29700
let name : @bridge.V = @bridge.get(group_29711,"0")
let handler : @bridge.V = @bridge.get(group_29711,"1")
@bridge.call(video,"removeEventListener",[name,handler]) |> ignore
}
@bridge.call(video,"pause",[]) |> ignore
@bridge.call(@bridge.global("Reflect"),"deleteProperty",[video,@bridge.value("__mooncastCutPlayback")]) |> ignore
@bridge.call(video,"removeAttribute",[@bridge.value("src")]) |> ignore
@bridge.call(video,"load",[]) |> ignore
}
@bridge.missing

})

}
perform()}).cast()
}

///|
fn cut_player_dom_command(
  id : String,
  action : String,
  start_ms : Int32,
  end_ms : Int32,
  notify : (String, Double, Double) -> Unit,
) -> Unit {
let id = @bridge.value(id)
let action = @bridge.value(action)
let start_ms = @bridge.value(start_ms)
let end_ms = @bridge.value(end_ms)
let notify = @bridge.value(notify)
({fn perform() -> @bridge.V {
if @bridge.truth(@bridge.value(@bridge.equal(@bridge.value(@bridge.kind(@bridge.global("document"))),@bridge.value("undefined")))) {
return @bridge.missing
}
let video : @bridge.V = @bridge.call(@bridge.global("document"),"getElementById",[id])
let state : @bridge.V = @bridge.and_then(video,()=>@bridge.get(video,"__mooncastCutPlayback"))
if @bridge.truth(@bridge.alternative(@bridge.value(!@bridge.truth(state)),()=>@bridge.value(!@bridge.truth(@bridge.get(state,"active"))))) {
return @bridge.missing
}
@bridge.call(state,"stop",[]) |> ignore
if @bridge.truth(@bridge.value(@bridge.equal(action,@bridge.value("stop")))) {
@bridge.call(video,"pause",[]) |> ignore
return @bridge.missing
}
if @bridge.truth(@bridge.alternative(@bridge.alternative(@bridge.alternative(@bridge.get(video,"error"),()=>@bridge.value(@bridge.number(@bridge.get(video,"readyState")) < @bridge.number(@bridge.value(1)))),()=>@bridge.value(!@bridge.truth(@bridge.call(@bridge.global("Number"),"isFinite",[@bridge.get(video,"duration")])))),()=>@bridge.value(@bridge.number(@bridge.get(video,"duration")) <= @bridge.number(@bridge.value(0))))) {
@bridge.call(video,"pause",[]) |> ignore
@bridge.invoke(notify,[@bridge.value("unavailable"),@bridge.get(video,"currentTime"),@bridge.get(video,"duration")]) |> ignore
return @bridge.missing
}
if @bridge.truth(@bridge.alternative(@bridge.value(@bridge.equal(action,@bridge.value("mark-start"))),()=>@bridge.value(@bridge.equal(action,@bridge.value("mark-end"))))) {
@bridge.call(video,"pause",[]) |> ignore
@bridge.invoke(notify,[action,@bridge.get(video,"currentTime"),@bridge.get(video,"duration")]) |> ignore
return @bridge.missing
}
if @bridge.truth(@bridge.alternative(@bridge.alternative(@bridge.alternative(@bridge.alternative(@bridge.value(!@bridge.equal(action,@bridge.value("preview"))),()=>@bridge.value(@bridge.number(start_ms) < @bridge.number(@bridge.value(0)))),()=>@bridge.value(@bridge.number(end_ms) <= @bridge.number(start_ms))),()=>@bridge.value(@bridge.number(@bridge.value(@bridge.number(end_ms) - @bridge.number(start_ms))) > @bridge.number(@bridge.value(180000)))),()=>@bridge.value(@bridge.number(@bridge.value(@bridge.number(end_ms) / @bridge.number(@bridge.value(1000)))) > @bridge.number(@bridge.get(video,"duration"))))) {
return @bridge.missing
}
let serial : @bridge.V = @bridge.get(state,"serial")
{
match @bridge.attempt(()=>{
@bridge.call(video,"pause",[]) |> ignore
@bridge.put(video,"currentTime",@bridge.value(@bridge.number(start_ms) / @bridge.number(@bridge.value(1000)))) |> ignore
@bridge.call(state,"start",[@bridge.value(@bridge.number(end_ms) / @bridge.number(@bridge.value(1000)))]) |> ignore
let play_serial : @bridge.V = @bridge.get(state,"serial")
let result : @bridge.V = @bridge.call(video,"play",[])
if @bridge.truth(@bridge.and_then(result,()=>@bridge.get(result,"catch"))) {
@bridge.call(result,"catch",[@bridge.value(()=>{
if @bridge.truth(@bridge.and_then(@bridge.get(state,"active"),()=>@bridge.value(@bridge.equal(@bridge.get(state,"serial"),play_serial)))) {
@bridge.call(state,"stop",[]) |> ignore
@bridge.call(video,"pause",[]) |> ignore
@bridge.invoke(notify,[@bridge.value("play-error"),@bridge.get(video,"currentTime"),@bridge.get(video,"duration")]) |> ignore
}
@bridge.missing

})]) |> ignore
}
None
}) {
Ok(Some(result)) => return result
Ok(None) => ()
Err(_) => {
if @bridge.truth(@bridge.and_then(@bridge.get(state,"active"),()=>@bridge.value(@bridge.number(@bridge.get(state,"serial")) >= @bridge.number(serial)))) {
@bridge.call(state,"stop",[]) |> ignore
@bridge.call(video,"pause",[]) |> ignore
@bridge.invoke(notify,[@bridge.value("play-error"),@bridge.get(video,"currentTime"),@bridge.get(video,"duration")]) |> ignore
}
}
}
}
@bridge.missing

}
perform()}) |> ignore
}
