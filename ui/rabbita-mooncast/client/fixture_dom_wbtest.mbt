///|
#module("node:module")
extern "js" fn test_dom_loader(path : String) -> @js.Value = "createRequire"

///|
extern "js" fn test_dom_package_path() -> String =
  #| () => process.cwd() + '/package.json'
