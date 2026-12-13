///|
fn test_dom_loader(path : String) -> @js.Value {
@bridge.loader(path)
}

///|
fn test_dom_package_path() -> String {
@bridge.add(@bridge.call(@bridge.global("process"),"cwd",[]),@bridge.value("/package.json")).cast()
}

///|
fn render_test_dom(root : () -> @rabbita.Val[@rabbita.Html]) -> String {
  @bridge.snapshot(test_dom_loader(test_dom_package_path()), fn(id) {
    @rabbita.new(root).mount(id)
  })
}
