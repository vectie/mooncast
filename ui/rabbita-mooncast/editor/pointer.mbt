///|
extern "js" fn is_primary_pointer(event : @dom.MouseEvent) -> Bool =
  #|(event) => event.isPrimary !== false

///|
extern "js" fn capture_edit_pointer(
  event : @dom.MouseEvent,
  graph : Bool,
) -> Bool =
  #|(event, graph) => {
  #|  if (event.isPrimary === false || event.button !== 0) return false
  #|  const child = event.target instanceof Element ? event.target : event.currentTarget
  #|  const control = child?.closest?.('button,a,input,select,textarea,[contenteditable]')
  #|  if (graph && control && !control.classList.contains('workspace-node-select')) return false
  #|  if (Number.isInteger(event.pointerId) && child?.setPointerCapture) {
  #|    try { child.setPointerCapture(event.pointerId) } catch {}
  #|  }
  #|  return true
  #|}

///|
extern "js" fn pointer_local_x(event : @dom.MouseEvent) -> Double =
  #|(event) => event.clientX - event.currentTarget.getBoundingClientRect().left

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
