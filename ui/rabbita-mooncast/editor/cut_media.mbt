///|
struct PreviousSource {
  name : String
  url : String
  file : @dom.Blob?
  speed : String
  target : String
}

///|
fn reset_file_input() -> Unit {
({
let f : @bridge.V = @bridge.method_if(@bridge.get(@bridge.global("globalThis"),"document"),"getElementById",[@bridge.value("standalone-player-file")])
if @bridge.truth(f) {
@bridge.put(f,"value",@bridge.value("")) |> ignore
}
@bridge.missing

}) |> ignore
}

///|
fn object_url(blob : @dom.Blob) -> String {
let blob = @bridge.value(blob)
@bridge.call(@bridge.global("URL"),"createObjectURL",[blob]).cast()
}

///|
fn digest_slice(
  blob : @dom.Blob,
  offset : Int32,
) -> @js.Promise[String] {
let b = @bridge.value(blob)
let i = @bridge.value(offset)
({
@bridge.call(@bridge.call(@bridge.call(@bridge.call(@bridge.call(b,"slice",[i,@bridge.add(i,@bridge.value(4194304))]),"arrayBuffer",[]),"then",[@bridge.value((buf : @bridge.V)=>{
@bridge.call(@bridge.get(@bridge.global("crypto"),"subtle"),"digest",[@bridge.value("SHA-256"),buf])
})]),"then",[@bridge.value((h : @bridge.V)=>{
@bridge.call(@bridge.call(@bridge.global("Array"),"from",[@bridge.construct(@bridge.global("Uint8Array"),[h]),@bridge.value((x : @bridge.V)=>{
@bridge.call(@bridge.call(x,"toString",[@bridge.value(16)]),"padStart",[@bridge.value(2),@bridge.value("0")])
})]),"join",[@bridge.value("")])
})]),"catch",[@bridge.value(()=>{
@bridge.value("")
})])
}).cast()
}

///|
fn media_ms(duration : Bool) -> Int32 {
let d = @bridge.value(duration)
({fn perform() -> @bridge.V {
let v : @bridge.V = @bridge.method_if(@bridge.get(@bridge.global("globalThis"),"document"),"getElementById",[@bridge.value("standalone-video")])
return @bridge.alternative(@bridge.call(@bridge.global("Math"),"round",[@bridge.value(@bridge.number((if @bridge.truth(d) { @bridge.get(v,"duration") } else { @bridge.get(v,"currentTime") })) * @bridge.number(@bridge.value(1000)))]),()=>@bridge.value(0))

}
perform()}).cast()
}

///|
fn room_store(key : String, data : String) -> Bool {
let k = @bridge.value(key)
let s = @bridge.value(data)
({fn perform() -> @bridge.V {
{
match @bridge.attempt(()=>{
@bridge.call(@bridge.global("localStorage"),"setItem",[@bridge.add(@bridge.value("mooncast.cut.v1:"),k),s]) |> ignore
return Some(@bridge.value(true))
}) {
Ok(Some(result)) => return result
Ok(None) => ()
Err(_) => {
return @bridge.value(false)
}
}
}
@bridge.missing

}
perform()}).cast()
}

///|
fn room_read(key : String) -> String {
let k = @bridge.value(key)
({fn perform() -> @bridge.V {
{
match @bridge.attempt(()=>{
return Some(@bridge.alternative(@bridge.call(@bridge.global("localStorage"),"getItem",[@bridge.add(@bridge.value("mooncast.cut.v1:"),k)]),()=>@bridge.value("")))
}) {
Ok(Some(result)) => return result
Ok(None) => ()
Err(_) => {
return @bridge.value("")
}
}
}
@bridge.missing

}
perform()}).cast()
}

///|
fn bind_position(url : String, key : String, rate : Double) -> Unit {
let url = @bridge.value(url)
let key = @bridge.value(key)
let rate = @bridge.value(rate)
({fn perform() -> @bridge.V {
if @bridge.truth(@bridge.value(!@bridge.truth(@bridge.get(@bridge.global("globalThis"),"document")))) {
return @bridge.missing
}
@bridge.invoke(@bridge.global("requestAnimationFrame"),[@bridge.value(()=>{
let v : @bridge.V = @bridge.call(@bridge.global("document"),"getElementById",[@bridge.value("standalone-video")])
if @bridge.truth(@bridge.alternative(@bridge.alternative(@bridge.value(!@bridge.truth(v)),()=>@bridge.value(!@bridge.equal(@bridge.call(v,"getAttribute",[@bridge.value("src")]),url))),()=>@bridge.value(@bridge.equal(@bridge.get(@bridge.get(v,"dataset"),"binding"),key)))) {
return @bridge.missing
}
@bridge.put(@bridge.get(v,"dataset"),"binding",key) |> ignore
@bridge.put(v,"playbackRate",rate) |> ignore
let mut last : @bridge.V = @bridge.value(-@bridge.number(@bridge.value(1)))
let k : @bridge.V = @bridge.add(@bridge.value("mooncast.position:"),key)
let restore : @bridge.V = @bridge.value(()=>{
if @bridge.truth(@bridge.get(v,"_explicitStart")) {return @bridge.missing}
{
match @bridge.attempt(()=>{
let pos : @bridge.V = @bridge.invoke(@bridge.global("Number"),[@bridge.call(@bridge.global("localStorage"),"getItem",[k])])
if @bridge.truth(@bridge.and_then(@bridge.and_then(@bridge.value(!@bridge.truth(@bridge.get(v,"currentTime"))),()=>@bridge.value(@bridge.number(pos) > @bridge.number(@bridge.value(0)))),()=>@bridge.value(@bridge.number(pos) < @bridge.number(@bridge.get(v,"duration"))))) {
@bridge.put(v,"currentTime",pos) |> ignore
}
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

})
if @bridge.truth(@bridge.get(v,"readyState")) {
@bridge.invoke(restore,[]) |> ignore
} else {
@bridge.call(v,"addEventListener",[@bridge.value("loadedmetadata"),restore,@bridge.object([("once",@bridge.value(true))])]) |> ignore
}
let save : @bridge.V = @bridge.value(()=>{
if @bridge.truth(@bridge.alternative(@bridge.value(!@bridge.truth(@bridge.get(v,"duration"))),()=>@bridge.get(v,"_cut"))) {
return @bridge.missing
}
{
match @bridge.attempt(()=>{
@bridge.call(@bridge.global("localStorage"),"setItem",[k,@bridge.invoke(@bridge.global("String"),[@bridge.get(v,"currentTime")])]) |> ignore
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

})
@bridge.call(v,"addEventListener",[@bridge.value("pause"),save]) |> ignore
@bridge.call(v,"addEventListener",[@bridge.value("timeupdate"),@bridge.value(()=>{
let t : @bridge.V = @bridge.call(@bridge.global("Math"),"floor",[@bridge.value(@bridge.number(@bridge.get(v,"currentTime")) / @bridge.number(@bridge.value(2)))])
if @bridge.truth(@bridge.value(!@bridge.equal(t,last))) {
@bridge.invoke(save,[]) |> ignore
({ last = t
last }) |> ignore
}
@bridge.missing

})]) |> ignore
@bridge.missing

})]) |> ignore
@bridge.missing

}
perform()}) |> ignore
}

///|
fn audition(json : String) -> Unit {
let json = @bridge.value(json)
({fn perform() -> @bridge.V {
let tick : Ref[@bridge.V] = Ref(@bridge.missing)
let restore : Ref[@bridge.V] = Ref(@bridge.missing)
let next : Ref[@bridge.V] = Ref(@bridge.missing)
let state : Ref[@bridge.V] = Ref(@bridge.missing)
let v : @bridge.V = @bridge.method_if(@bridge.get(@bridge.global("globalThis"),"document"),"getElementById",[@bridge.value("standalone-video")])
if @bridge.truth(@bridge.value(!@bridge.truth(v))) {
return @bridge.missing
}
let parts : @bridge.V = @bridge.call(@bridge.global("JSON"),"parse",[json])
let prior : @bridge.V = @bridge.or_else(@bridge.get(@bridge.get(v,"_cut"),"prior"),()=>@bridge.get(v,"currentTime"))
if @bridge.truth(@bridge.get(v,"_cut")) {
@bridge.call(@bridge.get(v,"_cut"),"restore",[]) |> ignore
@bridge.invoke(@bridge.global("cancelAnimationFrame"),[@bridge.get(@bridge.get(v,"_cut"),"frame")]) |> ignore
@bridge.call(v,"removeEventListener",[@bridge.value("ended"),@bridge.get(@bridge.get(v,"_cut"),"next")]) |> ignore
@bridge.put(v,"_cut",@bridge.null_value) |> ignore
@bridge.call(v,"pause",[]) |> ignore
@bridge.put(v,"currentTime",prior) |> ignore
}
if @bridge.truth(@bridge.value(!@bridge.truth(@bridge.get(parts,"length")))) {
return @bridge.missing
}
let mut i : @bridge.V = @bridge.value(-@bridge.number(@bridge.value(1)))
tick.val = @bridge.value(()=>{
if @bridge.truth(@bridge.alternative(@bridge.value(!@bridge.equal(@bridge.get(v,"_cut"),state.val)),()=>@bridge.value(!@bridge.truth(@bridge.get(v,"isConnected"))))) {
return @bridge.missing
}
if @bridge.truth(@bridge.and_then(@bridge.value(!@bridge.truth(@bridge.get(v,"seeking"))),()=>@bridge.value(@bridge.number(@bridge.value(@bridge.number(@bridge.get(v,"currentTime")) * @bridge.number(@bridge.value(1000)))) >= @bridge.number(@bridge.get(@bridge.get(parts,@bridge.text(i)),"end"))))) {
@bridge.invoke(next.val,[]) |> ignore
return @bridge.missing
}
@bridge.put(state.val,"frame",@bridge.invoke(@bridge.global("requestAnimationFrame"),[tick.val])) |> ignore
@bridge.missing

})
let edits : @bridge.V = @bridge.construct(@bridge.global("Map"),[])
restore.val = @bridge.value(()=>{
for item_10251 in @bridge.entries(edits) {
let group_10261 : @bridge.V = item_10251
let cue : @bridge.V = @bridge.get(group_10261,"0")
let text : @bridge.V = @bridge.get(group_10261,"1")
@bridge.put(cue,"text",text) |> ignore
}
@bridge.call(edits,"clear",[]) |> ignore
@bridge.missing

})
next.val = @bridge.value(()=>{
@bridge.invoke(@bridge.global("cancelAnimationFrame"),[@bridge.get(state.val,"frame")]) |> ignore
@bridge.invoke(restore.val,[]) |> ignore
if @bridge.truth(@bridge.get(@bridge.get(parts,@bridge.text(@bridge.value(0))),"repeat")) {
({ i = @bridge.value(-@bridge.number(@bridge.value(1)))
i }) |> ignore
}
if @bridge.truth(@bridge.value(@bridge.number(({ i = @bridge.add(i,@bridge.value(1))
i })) >= @bridge.number(@bridge.get(parts,"length")))) {
@bridge.call(v,"pause",[]) |> ignore
@bridge.call(v,"removeEventListener",[@bridge.value("ended"),next.val]) |> ignore
@bridge.put(v,"_cut",@bridge.null_value) |> ignore
@bridge.put(v,"currentTime",prior) |> ignore
return @bridge.missing
}
for item_10511 in @bridge.entries(@bridge.call(@bridge.global("Object"),"entries",[@bridge.or_else(@bridge.get(@bridge.get(parts,@bridge.text(i)),"overrides"),()=>@bridge.object([]))])) {
let group_10521 : @bridge.V = item_10511
let id : @bridge.V = @bridge.get(group_10521,"0")
let text : @bridge.V = @bridge.get(group_10521,"1")
let cue : @bridge.V = @bridge.method_if(@bridge.get(v,"_cueById"),"get",[id])
if @bridge.truth(cue) {
@bridge.call(edits,"set",[cue,@bridge.get(cue,"text")]) |> ignore
@bridge.put(cue,"text",@bridge.call(text,"replaceAll",[@bridge.value("<"),@bridge.value("&lt;")])) |> ignore
}
}
@bridge.put(v,"currentTime",@bridge.value(@bridge.number(@bridge.get(@bridge.get(parts,@bridge.text(i)),"start")) / @bridge.number(@bridge.value(1000)))) |> ignore
@bridge.call(@bridge.call(v,"play",[]),"catch",[@bridge.value(()=>{
@bridge.missing

})]) |> ignore
@bridge.put(state.val,"frame",@bridge.invoke(@bridge.global("requestAnimationFrame"),[tick.val])) |> ignore
@bridge.missing

})
state.val = @bridge.put(v,"_cut",@bridge.object([("prior",prior),("next",next.val),("restore",restore.val)]))
@bridge.call(v,"addEventListener",[@bridge.value("ended"),next.val]) |> ignore
@bridge.invoke(next.val,[]) |> ignore
@bridge.missing

}
perform()}) |> ignore
}
