///|
/// Compare every draft and locator, including original UTF-8 ranges, against
/// retained fixture digests from the original importers.
async test "all three native importers preserve exact draft and mapping bytes" {
  for
    (profile, draft_sha, report_sha) in [
      (
        Sbv,
        "a1f2a81f37c5e5c59de4c0f38713ca8dcea74f817876f569e48c5fb2644b31e4",
        "7c735312e217b0e61a7a40055f00f5d5dab20e2cebb4408a4853a3b4d27ab945",
      ),
      (
        Json3,
        "b66a78724fe5caa8faa7d8c5fb2b42d3fba2370959ff7b9b019f08fd8e253b39",
        "06c3849524c39327732eb43afa2d15a515fea68a2b23cad4ff1eb2034a3e22f5",
      ),
      (
        Ttml,
        "8272fe9b3164fa93462a445ba082fcae8404f388e01672cc33d06fb908c3e215",
        "bda303cd5f7d6f6d88815e054f4500726fe235c14a25c38308e0f534defc47fd",
      ),
    ] {
    let ext = profile.extension()
    let name = ext + "-captions." + ext
    let input = @fs.read_file("fixtures/" + name).binary()
    let (report, draft, cues) = convert(profile, input, name, 6000, "en")
    assert_eq(cues.length(), 3)
    assert_eq(cues[0].text, "Hello 東京 & friends.")
    assert_eq(cues[1].text, "Two lines:\nGrow 🌱 together.")
    assert_eq(hash(@utf8.encode(draft)), draft_sha)
    guard report is Object(obj) else { fail("Missing import report") }
    obj["files"] = {
      "original": "source." + ext,
      "draft": "captions.json",
      "report": "import.json",
    }
    assert_eq(
      hash(@utf8.encode(report.stringify(indent=2, escape_slash=false) + "\n")),
      report_sha,
    )
    if profile is Ttml {
      let (_, _, fr) = convert(profile, input, name, 6000, "FR")
      assert_eq(fr[0].text, "Grandissons ensemble.")
      rejects(profile, input, lang="de")
    }
    for duration in [0, -1, 7200001] {
      rejects(profile, input, duration~)
    }
    rejects(profile, b"\xff")
    rejects(profile, @utf8.encode("x".repeat(2097153)))
  }
}

///|
fn rejects(
  profile : Profile,
  bytes : Bytes,
  duration~ : Int32 = 6000,
  lang~ : String = "en",
) -> Unit raise {
  let result = Some(
    convert(profile, bytes, "original." + profile.extension(), duration, lang),
  ) catch {
    _ => None
  }
  if result is Some((_, text, _)) {
    fail("Unexpected acceptance " + text[:text.length().min(130)].to_owned())
  }
}

///|
test "SBV retains BOM-aware offsets, literal entities, separator and overlap semantics" {
  for newline in ["\n", "\r\n", "\r"] {
    let input = "\u{feff}" +
      "0:00:00.000,0:00:01.000\n  A &amp; 🌱  \n第二行\n\n\n0:00:00.000,0:00:01.000\nSame start\n".replace_all(
        old="\n",
        new=newline,
      )
    let bytes = @utf8.encode(input)
    let parsed = sbv(input)
    assert_eq(parsed.cues[0].text, "  A &amp; 🌱  \n第二行")
    assert_eq(parsed.cues[1].start_ms, 0)
    for i, m in parsed.mappings {
      guard m is Object(fields) else { fail("Missing SBV mapping") }
      let start : Int32 = @json.from_json(fields["source_byte_start"])
      let end : Int32 = @json.from_json(fields["source_byte_end"])
      if i == 0 {
        assert_eq(start, 3)
      }
      assert_eq(
        @utf8.decode(bytes[start:end]),
        "0:00:00.000,0:00:01.000" +
        newline +
        parsed.cues[i].text.replace_all(old="\n", new=newline),
      )
    }
  }
  assert_eq(sbv("1:59:59.999,2:00:00.000\nHello").cues[0].end_ms, 7200000)
  assert_eq(sbv("00:00:00.001,00:00:00.002\nHello").cues[0].start_ms, 1)
}

///|
test "SBV rejects invalid timing, missing separators, control characters and excessive derived bytes" {
  let block = "0:00:00.000,0:00:01.000\n"
  for
    header in [
      "0:00:00,0:00:01", "0:00:00.0,0:00:01.000", "0:00:00.0000,0:00:01.000", "0:60:00.000,1:01:00.000",
      "0:00:60.000,0:01:01.000", "-0:00:00.000,0:00:01.000", "0:00:00.000 --> 0:00:01.000",
      "0:00:00.000, 0:00:01.000", "0:00:01.000,0:00:01.000", "0:00:02.000,0:00:01.000",
      "0:00:00.000,0:00:07.000", "100:00:00.000,100:00:01.000",
    ] {
    rejects(Sbv, @utf8.encode(header + "\nHello"))
  }
  for
    bad in [
      "",
      " ",
      "\n\n",
      "[SUBTITLE]\n" + block + "X",
      "1\n" + block + "X",
      block + "Hi\n" + block + "X",
      "0:00:02.000,0:00:03.000\nX\n\n" + block + "X",
    ] {
    rejects(Sbv, @utf8.encode(bad))
  }
  for
    text in [
      "<b>Hi</b>",
      "a\tB",
      "a\u{0}b",
      "\u{feff}text",
      "a\n \nb",
      "x".repeat(2001),
      "\n",
    ] {
    rejects(Sbv, @utf8.encode(block + text))
  }
  let cue = block + "Hello\n\n"
  assert_eq(sbv(cue.repeat(5000)).cues.length(), 5000)
  rejects(Sbv, @utf8.encode(cue.repeat(5001)))
  rejects(Sbv, @utf8.encode((block + "&".repeat(1000) + "\n\n").repeat(1800)))
}

///|
test "JSON3 requires exact integer tokens and complete independent events" {
  let prefix = "{\"wireMagic\":\"pb3\",\"events\":["
  let event = "{\"tStartMs\":200,\"dDurationMs\":1800,\"segs\":[{\"utf8\":\"Hello\"}]}"
  let source = prefix + event + "]}"
  assert_eq(json3(prefix + event + "," + event + "]}").cues[1].start_ms, 200)
  for
    start in [
      "-1", "0.5", "5000", "200.00000000000000001", "2e2", "200,\"tStartMs\":200",
    ] {
    rejects(Json3, @utf8.encode(source.replace_all(old="200", new=start)))
  }
  for
    key in [
      "aAppend", "id", "wWinId", "wsWinStyleId", "wpWinPosId", "unknownTiming",
    ] {
    rejects(
      Json3,
      @utf8.encode(
        source.replace_all(
          old="\"tStartMs\"",
          new="\"" + key + "\":1,\"tStartMs\"",
        ),
      ),
    )
  }
  for
    text in [
      "",
      " ",
      "<b>Text</b>",
      "a\\n\\nb",
      "a\\tb",
      "\\ud800",
      "x".repeat(2001),
    ] {
    rejects(Json3, @utf8.encode(source.replace_all(old="Hello", new=text)))
  }
  for
    bad in [
      prefix + "]}",
      source.replace_all(old="pb3", new="other"),
      source.replace_all(old="\"dDurationMs\":1800,", new=""),
      source.replace_all(old="{\"utf8\":\"Hello\"}", new=""),
      source.replace_all(old="\"utf8\"", new="\"tOffsetMs\":1801,\"utf8\""),
      prefix + event + "," + event.replace_all(old="200", new="100") + "]}",
    ] {
    rejects(Json3, @utf8.encode(bad))
  }
}

///|
fn xml(body : String) -> String {
  "<tt xmlns='http://www.w3.org/ns/ttml' xml:lang='en'><body><div>" +
  body +
  "</div></body></tt>"
}

///|
test "TTML normalizes text across spans while preserving exact milliseconds and overlaps" {
  let text = "\u{feff}<?xml version='1.0' encoding='UTF-8'?>\r\n" +
    xml(
      "<p begin='0.001s' dur='999ms'> A\r\n<span> B </span> C<br/> D &#38; E </p><p begin='00:00:00.001' end='2s'>Same start</p>",
    )
  let parsed = ttml(text, "EN", 6000)
  assert_eq(parsed.cues[0].text, "A B C\nD & E")
  assert_eq(parsed.cues[0].start_ms, 1)
  assert_eq(parsed.cues[0].end_ms, 1000)
  assert_eq(parsed.cues[1].start_ms, 1)
  assert_eq(
    ttml(xml("<p begin='7199.999s' dur='1ms'>X</p>"), "en", 7200000).cues[0].end_ms,
    7200000,
  )
}

///|
test "TTML rejects malformed or unsupported XML, inherited timing and resource overflows" {
  let para = "<p begin='0s' end='1s'>Hello</p>"
  let doc = xml(para)
  for begin in ["-1s", "0.0001s", "1.5ms", "00:00:00:12", "1f", "1t", "1s"] {
    rejects(Ttml, @utf8.encode(doc.replace_all(old="0s", new=begin)))
  }
  for
    attrs in [
      "begin='0s'", "end='1s'", "begin='0s' end='1s' dur='1s'", "begin='0s' end='7s'",
      "begin='0s' end='1s' region='bottom'", "begin='0s' end='1s' xml:lang='fr' style='hidden'",
      "begin='0s' end='1s' begin='0s'",
    ] {
    rejects(Ttml, @utf8.encode(xml("<p " + attrs + ">X</p>")))
  }
  for
    text in [
      "<span begin='0s'>Timed</span>",
      "<span xml:lang='fr'>Mixed</span>",
      "&unknown;",
      "<![CDATA[text]]>",
      "a<br/><br/>b",
      "&lt;b&gt;",
      "&#0;",
      "&#xD800;",
      "]]>",
      "x".repeat(2001),
      "<span>".repeat(14) + "deep" + "</span>".repeat(14),
    ] {
    rejects(Ttml, @utf8.encode(doc.replace_all(old="Hello", new=text)))
  }
  for
    (old, new) in [
      ("<div>", "<div begin='1s'>"),
      ("xml:lang='en'", ""),
      ("<tt ", "<tt xml:space='preserve' "),
      (
        "<tt ", "<tt xmlns:ttp='http://www.w3.org/ns/ttml#parameter' ttp:frameRate='30' ",
      ),
      ("</p>", "</span>"),
      ("<body>", "<head/><body>"),
      ("http://www.w3.org/ns/ttml", "urn:foreign"),
    ] {
    rejects(Ttml, @utf8.encode(doc.replace_all(old~, new~)))
  }
  for
    bad in [
      "<!DOCTYPE tt SYSTEM 'file:///forbidden'>" + doc,
      doc + doc,
      xml("<p begin='2s' end='3s'>X</p>" + para),
      xml(para.replace_all(old="<p ", new="<p xml:id='same' ").repeat(2)),
      xml(para.repeat(5001)),
    ] {
    rejects(Ttml, @utf8.encode(bad))
  }
}
