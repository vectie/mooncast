///|
test "suite media can only go to the explicitly selected loopback port" {
  assert_eq(suite_endpoint(None), None)
  assert_eq(suite_endpoint(Some("18730")), Some("http://127.0.0.1:18730"))
  for
    bad in [
      "", "0", "-1", "65536", "80@other:80", "80/path", "https://example.com",
    ] {
    try suite_endpoint(Some(bad)) catch {
      _ => ()
    } noraise {
      _ => fail("Invalid suite port accepted")
    }
  }
}
