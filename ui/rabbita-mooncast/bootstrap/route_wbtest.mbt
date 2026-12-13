///|
test "route segments match root and MoonSuite mounts" {
  for mount in ["", "/apps/mooncast"] {
    for path in ["/editor", "/editor/player"] {
      assert_eq(route(mount + path), "editor")
    }
    for path in ["/client", "/client/review"] {
      assert_eq(route(mount + path), "client")
    }
    for path in ["", "/", "/studio", "/editors", "/client-list"] {
      assert_eq(route(mount + path), "studio")
    }
  }
}
