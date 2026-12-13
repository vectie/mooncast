///|
/// Read only the narrow HTML grammar emitted by the two local exporters.
/// Unknown attribute syntax is a verifier failure. Treat inline script bodies
/// as raw text so less-than operators cannot create fake elements.
struct Page {
  nodes : Array[Json]
  scripts : Array[String]
  images : Array[String]
  urls : Array[String]
  ids : Map[String, Bool]
  mut articles : Int32
}

///|
fn parse_page(html : String) -> Page raise {
  let page : Page = {
    nodes: [],
    scripts: [],
    images: [],
    urls: [],
    ids: Map([]),
    articles: 0,
  }
  let mut rest = html[:]
  while rest.split_once("<") is Some((_, next)) {
    guard next.split_once(">") is Some((raw, tail)) else {
      fail("Unclosed tag")
    }
    rest = tail
    if raw.has_prefix("/") || raw.has_prefix("!") {
      continue
    }
    let end = raw.find_by(c => c <= ' ').unwrap_or(raw.length())
    let tag = raw[:end].to_lower().to_owned()
    let attrs : Map[String, Json] = Map([])
    let mut body = raw[end:].trim()
    while !body.is_empty() && body != "/" {
      let count = body
        .find_by(c => c == '=' || c <= ' ')
        .unwrap_or(body.length())
      guard count > 0 else { fail("Bad attribute " + raw.to_owned()) }
      let key = body[:count].to_lower().to_owned()
      assert_false(key.has_prefix("on") || attrs.contains(key), msg=key)
      body = body[count:].trim_start()
      if body.strip_prefix("=") is Some(after) {
        guard after.trim_start().strip_prefix("\"") is Some(quoted) &&
          quoted.split_once("\"") is Some((value, pending)) else {
          fail("Expected quoted attribute on " + tag)
        }
        body = pending.trim_start()
        let value = value
          .to_owned()
          .replace_all(old="&lt;", new="<")
          .replace_all(old="&gt;", new=">")
          .replace_all(old="&quot;", new="\"")
          .replace_all(old="&#39;", new="'")
          .replace_all(old="&amp;", new="&")
        attrs[key] = Json::string(value)
        if key == "id" {
          assert_false(page.ids.contains(value), msg=value)
          page.ids[value] = true
        }
        if key == "href" || key == "src" {
          assert_false(
            value.has_prefix("/") ||
            value.contains(":") ||
            value.contains("..") ||
            value.contains("\\"),
          )
          page.urls.push(value)
        }
      } else {
        attrs[key] = Json::null()
      }
    }
    let properties = Json::object(attrs)
    match tag {
      "script" => {
        assert_false(attrs.contains("src"))
        guard rest.split_once("</script>") is Some((content, after)) else {
          fail("Missing script end")
        }
        page.scripts.push(content.to_owned())
        rest = after
      }
      "article" => page.articles += 1
      "img" => {
        assert_true(
          !str(properties, "alt").is_empty() &&
          str(properties, "width") == "640" &&
          str(properties, "height") == "360",
        )
        page.images.push(str(properties, "src"))
      }
      "a" => assert_true(attrs.contains("href"))
      _ => ()
    }
    page.nodes.push({ "tag": tag, "attrs": properties })
  }
  page
}

///|
async fn Page::references(self : Page, folder : String) -> Unit {
  for url in self.urls {
    if url.strip_prefix("#") is Some(id) {
      assert_true(self.ids.contains(id.to_owned()), msg=url)
    } else {
      assert_true(
        @fs.kind(folder + "/" + url, follow_symlink=false) is Regular,
        msg=url,
      )
    }
  }
}
