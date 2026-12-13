///|
fn test_dom_loader(path : String) -> @js.Value {
@bridge.loader(path)
}

///|
fn test_dom_package_path() -> String {
@bridge.add(@bridge.call(@bridge.global("process"),"cwd",[]),@bridge.value("/package.json")).cast()
}
