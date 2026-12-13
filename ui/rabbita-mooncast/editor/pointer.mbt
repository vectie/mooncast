///|
fn is_primary_pointer(event : @dom.MouseEvent) -> Bool {
let event = @bridge.value(event)
@bridge.value(!@bridge.equal(@bridge.get(event,"isPrimary"),@bridge.value(false))).cast()
}

///|
fn capture_edit_pointer(
  event : @dom.MouseEvent,
  graph : Bool,
) -> Bool {
let event = @bridge.value(event)
let graph = @bridge.value(graph)
({fn perform() -> @bridge.V {
if @bridge.truth(@bridge.alternative(@bridge.value(@bridge.equal(@bridge.get(event,"isPrimary"),@bridge.value(false))),()=>@bridge.value(!@bridge.equal(@bridge.get(event,"button"),@bridge.value(0))))) {
return @bridge.value(false)
}
let child : @bridge.V = (if @bridge.truth(@bridge.call(@bridge.get(@bridge.global("Element"),"prototype"),"isPrototypeOf",[@bridge.get(event,"target")])) { @bridge.get(event,"target") } else { @bridge.get(event,"currentTarget") })
let control : @bridge.V = @bridge.method_if(child,"closest",[@bridge.value("button,a,input,select,textarea,[contenteditable]")])
if @bridge.truth(@bridge.and_then(@bridge.and_then(graph,()=>control),()=>@bridge.value(!@bridge.truth(@bridge.call(@bridge.get(control,"classList"),"contains",[@bridge.value("workspace-node-select")]))))) {
return @bridge.value(false)
}
if @bridge.truth(@bridge.and_then(@bridge.call(@bridge.global("Number"),"isInteger",[@bridge.get(event,"pointerId")]),()=>@bridge.get(child,"setPointerCapture"))) {
{
match @bridge.attempt(()=>{
@bridge.call(child,"setPointerCapture",[@bridge.get(event,"pointerId")]) |> ignore
None
}) {
Ok(Some(result)) => return result
Ok(None) => ()
Err(_) => {
()
}
}
}
}
return @bridge.value(true)

}
perform()}).cast()
}

///|
fn pointer_local_x(event : @dom.MouseEvent) -> Double {
let event = @bridge.value(event)
@bridge.value(@bridge.number(@bridge.get(event,"clientX")) - @bridge.number(@bridge.get(@bridge.call(@bridge.get(event,"currentTarget"),"getBoundingClientRect",[]),"left"))).cast()
}

///|
fn editor_pointer(
  event : @dom.MouseEvent,
  offset_x~ : Double = 0.0,
) -> @common.Mouse {
  @common.Mouse::new(
    screen={ x: event.get_screen_x(), y: event.get_screen_y(), },
    client={ x: event.get_client_x(), y: event.get_client_y(), },
    offset={ x: offset_x, y: 0.0, },
  )
}
