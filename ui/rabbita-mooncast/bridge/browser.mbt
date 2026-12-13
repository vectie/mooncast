///|
/// Browser and Node interop. All control flow, callbacks and domain logic
/// live in MoonBit. Values crossing the host boundary use Rabbita's JS API.
pub type V = @js.Value

///|
pub fn[T] value(item : T) -> V {
  @js.Value::cast_from(item)
}

///|
pub let null_value : V = value((@js.Nullable::null() : @js.Nullable[V]))

///|
pub let missing : V = global("undefined")

///|
pub fn global(name : String) -> V {
  @js.globalThis.get_with_string(name)
}

///|
pub fn present(item : V) -> Bool {
  !item.is_undefined() && !item.is_null()
}

///|
pub fn get(target : V, key : String) -> V {
  if present(target) {
    target.get_with_string(key)
  } else {
    missing
  }
}

///|
pub fn put(target : V, key : String, item : V) -> V {
  target.set_with_string(key, item)
  item
}

///|
pub fn call(target : V, name : String, args : FixedArray[V]) -> V {
  target.apply_with_string(name, args)
}

///|
pub fn invoke(target : V, args : FixedArray[V]) -> V {
  target.apply(args)
}

///|
pub fn construct(target : V, args : FixedArray[V]) -> V {
  target.new(args)
}

///|
pub fn method_if(target : V, name : String, args : FixedArray[V]) -> V {
  if present(get(target, name)) {
    call(target, name, args)
  } else {
    missing
  }
}

///|
pub fn invoke_if(target : V, args : FixedArray[V]) -> V {
  if present(target) {
    invoke(target, args)
  } else {
    missing
  }
}

///|
pub fn text(item : V) -> String {
  if item.is_string() {
    item.cast()
  } else {
    global("String").apply([item])
  }
}

///|
pub fn number(item : V) -> Double {
  if item.is_number() {
    item.cast()
  } else {
    global("Number").apply([item])
  }
}

///|
pub fn truth(item : V) -> Bool {
  if item.is_bool() {
    item.cast()
  } else {
    global("Boolean").apply([item])
  }
}

///|
pub fn equal(a : V, b : V) -> Bool {
  if a.is_number() && b.is_number() {
    number(a) == number(b)
  } else {
    global("Object").apply_with_string("is", [a, b])
  }
}

///|
pub fn add(a : V, b : V) -> V {
  if a.is_string() || b.is_string() {
    value(text(a) + text(b))
  } else {
    value(number(a) + number(b))
  }
}

///|
pub fn alternative(item : V, f : () -> V) -> V {
  if truth(item) {
    item
  } else {
    f()
  }
}

///|
pub fn or_else(item : V, f : () -> V) -> V {
  if present(item) {
    item
  } else {
    f()
  }
}

///|
pub fn and_then(item : V, f : () -> V) -> V {
  if truth(item) {
    f()
  } else {
    item
  }
}

///|
pub fn defaulted(item : V, f : () -> V) -> V {
  if item.is_undefined() {
    f()
  } else {
    item
  }
}

///|
pub fn object(items : Array[(String, V)]) -> V {
  let obj = @js.Object::new()
  for (k, v) in items {
    obj[k] = v
  }
  obj.to_value()
}

///|
pub fn list(items : FixedArray[V]) -> V {
  value(items)
}

///|
pub fn entries(item : V) -> Array[V] {
  let items = call(global("Array"), "from", [item])
  Array::makei(items.get_with_string("length"), i => items.get_with_index(i))
}

///|
pub fn spread(items : FixedArray[V]) -> FixedArray[V] {
  call(list(items), "flat", []).cast()
}

///|
pub fn kind(item : V) -> String {
  if item.is_string() {
    "string"
  } else if item.is_bool() {
    "boolean"
  } else if item.is_number() {
    "number"
  } else if item.is_undefined() {
    "undefined"
  } else if item.is_symbol() {
    "symbol"
  } else if present(get(item, "call")) {
    "function"
  } else {
    "object"
  }
}

///|
pub fn attempt(action : () -> V?) -> Result[V?, V] {
  let result : V? = @js.Error_::wrap(() => value(action())) catch {
    @js.Error_(cause) => return Err(cause)
  }
  Ok(result)
}

///|
pub fn throw_error(error : V) -> V {
  let signal = call(global("AbortSignal"), "abort", [error])
  call(signal, "throwIfAborted", [])
}

///|
pub fn checked(action : () -> V) -> V raise {
  @js.Error_::wrap(action)
}

///|
pub async fn wait(action : () -> V) -> V {
  let promise : @js.Promise[V] = call(global("Promise"), "resolve", [
    checked(action),
  ]).cast()
  promise.wait()
}

///|
pub fn promise(action : async () -> V) -> V {
  value(@js.Promise::from_async(action))
}

///|
pub fn loader(path : String) -> V {
  call(
    call(global("process"), "getBuiltinModule", [value("module")]),
    "createRequire",
    [value(path)],
  )
}

///|
pub fn factory(build : (FixedArray[V]) -> V) -> V {
  let proxy = global("Proxy")
  construct(proxy, [
    global("Object"),
    object([
      (
        "construct",
        value((_ : V, args : FixedArray[V]) => {
          let result = build(args)
          result
        }),
      ),
    ]),
  ])
}

///|
priv suberror Invalid {
  Invalid(V)
}

///|
pub async fn attempt_async(action : async () -> V?) -> Result[V?, V] {
  let result = action() catch {
    @js.Error_(cause) => return Err(cause)
    Invalid(cause) => return Err(cause)
    reason =>
      return Err(construct(global("Error"), [value(reason.to_string())]))
  }
  Ok(result)
}

///|
pub fn invalid(error : V) -> V raise {
  raise Invalid(error)
}

///|
pub async fn resolve(item : V) -> V {
  wait(() => item)
}
