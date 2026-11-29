///|
fn http_header_map(
  headers : Map[String, String],
) -> Map[@http.CaseInsensitiveString, String] {
  Map::from_array(
    [
      for name, value in headers => (CaseInsensitiveString(name), value)
    ],
  )
}

///|
fn portable_header_map(
  headers : Map[@http.CaseInsensitiveString, String],
) -> Map[String, String] {
  Map::from_array([ for name, value in headers => (name.to_string(), value) ])
}
