///|
/// Only the retained R633 journey may report the executable/source pins.
/// Read both the working package closure and retained tree on both sides of
/// the journey so changes to any reachable non-test source fail the check.
async fn caption_pins(root : String, native : String) -> Json {
  let frozen = required_input("MOONCAST_CAPTION_FROZEN_ROOT")
  let executable = digest(native)
  assert_eq(
    executable, "480b74d956fdd6adbcaec070330790cb8a217748341767ca326af9415a23de55",
  )
  let manifest = frozen + "/identity/final/SOURCE_MANIFEST.json"
  let bytes = @fs.read_file(manifest).binary()
  let sum = @crypto.bytes_to_hex_string(@crypto.sha256(bytes))
  assert_eq(
    sum, "db9f12d0c633e65030028a290047792d38407156bf28eef04b26d946e3d92185",
  )
  guard @json.parse(@utf8.decode(bytes)) is Array(entries) else {
    fail("Expected frozen source manifest")
  }
  let known = Map([])
  for row in entries {
    known[str(row, "0")] = str(row, "3")
  }
  let pins = Map([])
  async fn verify(path : String) -> String {
    guard known.get(path) is Some(expected) else {
      fail("No frozen source pin for " + path)
    }
    let source = @fs.read_file(root + "/" + path).binary()
    assert_eq(
      @crypto.bytes_to_hex_string(@crypto.sha256(source)),
      expected,
      msg=path,
    )
    assert_eq(digest(frozen + "/source/" + path), expected, msg=path)
    pins[path] = expected
    @utf8.decode(source)
  }
  ignore(verify("moon.mod"))
  let packages = Map([])
  let pending = ["cmd/caption_edit"]
  while pending.pop() is Some(pkg) {
    if packages.contains(pkg) {
      continue
    }
    packages[pkg] = true
    let def = verify(pkg + "/moon.pkg")
    for dep in def.split("\"vectie/mooncast/").drop(1) {
      guard dep.split_once("\"") is Some((path, _)) else {
        fail("Malformed package dependency")
      }
      pending.push(path.to_owned())
    }
    for name in @fs.readdir(root + "/" + pkg, include_hidden=true) {
      if name.has_suffix(".mbt") &&
        !name.has_suffix("_test.mbt") &&
        !name.has_suffix("_wbtest.mbt") {
        ignore(verify(pkg + "/" + name))
      }
    }
  }
  let names = packages.keys().to_array()
  names.sort()
  {
    "executable_sha256": executable,
    "source_manifest_sha256": sum,
    "packages": names,
    "source_pins": pins,
    "scope": "Exact local application package source-input closure against retained R633. External artifacts/toolchain inherited from pinned executable.",
  }
}

///|
fn required_input(key : String) -> String raise {
  guard @env.get_env_var(key) is Some(value) && !value.is_blank() else {
    fail("Required retained caption journey needs " + key)
  }
  value
}

///|
async fn spaced_sbv(v : Verification, cli : String, native : String) -> Unit {
  let input = v.out + "/spaced.sbv"
  let bundle = v.out + "/spaced-bundle"
  let text = "\u{feff}\r\n0:00:00.000,0:00:01.001\r  🌱 &amp; literal  \rSecond line\n\n0:00:00.000,0:00:02.000\r\n東京\r\n"
  write(input, text)
  let preview = v.probe([cli, "preview", input, "2000"], label="spaced-preview")
  v.run([cli, "import", input, "2000", bundle], label="spaced-import")
  for report in [preview, read(bundle + "/import.json")] {
    assert_true(at(report, "losses").stringify().contains("SRT reimport trims"))
  }
  let draft = bundle + "/captions.json"
  let kept = "  🌱 &amp; literal  \nSecond line"
  assert_eq(str(read(draft), "cues.0.text"), kept)
  assert_eq(@fs.read_file(bundle + "/source.sbv").text(), text)
  let stem = v.out + "/spaced-export"
  v.run([native, "export", draft, stem], label="spaced-native-export")
  assert_true(@fs.read_file(stem + ".srt").text().contains("\n" + kept + "\n"))
  assert_true(
    @fs.read_file(stem + ".vtt")
    .text()
    .contains("\n  🌱 &amp;amp; literal  \nSecond line\n"),
  )
  let reopened = v.out + "/spaced-reopened.json"
  v.run(
    [native, "import", stem + ".srt", "2000", reopened],
    label="spaced-native-srt-reimport",
  )
  assert_eq(at(read(reopened), "cues"), [
    { "start_ms": 0, "end_ms": 1001, "text": "🌱 &amp; literal\nSecond line" },
    { "start_ms": 0, "end_ms": 2000, "text": "東京" },
  ])
  assert_eq(str(read(draft), "cues.0.text"), kept)
}

///|
async fn caption_journey(
  v : Verification,
  ext : String,
  debug_build~ : Bool = false,
) -> Unit {
  let cli = v.exe(ext + "_captions")
  let native = if debug_build {
    v.exe("caption_edit")
  } else {
    let executable = required_input("MOONCAST_CAPTION_EDIT")
    let dir = required_input("MOONCAST_" + ext.to_upper() + "_EVIDENCE")
    assert_eq(
      @fs.realpath(v.out + "/.."),
      @fs.realpath(dir),
      msg="Retain --output directly inside " + dir,
    )
    executable
  }
  let pinned = !debug_build && ext != "json3"
  let pins = if pinned { caption_pins(v.source, native) } else { Json::null() }
  let input = v.source + "/fixtures/" + ext + "-captions." + ext
  let before = hashes([native, cli, input])
  let bundle = v.out + "/imported"
  let lang = if ext == "ttml" { ["en"] } else { [] }
  let preview = v.probe(
    [cli, "preview", input, "6000", ..lang],
    label="preview",
  )
  let import_args = [cli, "import", input, "6000", ..lang, bundle]
  v.run(import_args, label="import")
  let report = read(bundle + "/import.json")
  let draft = bundle + "/captions.json"
  let original = digest(draft)
  assert_eq(at(preview, "cues"), at(read(draft), "cues"))
  assert_eq(digest(bundle + "/source." + ext), before[input])
  assert_eq(str(report, "draft_sha256"), original)
  assert_eq(str(report, "source_sha256"), before[input])
  assert_true(
    @utf8.decode(v.raw([native, "show", draft], label="native-show")).contains(
      "Hello 東京 & friends.",
    ),
  )
  let revised = v.out + "/revised.json"
  v.run(
    [
      native, "set", draft, "2", "2400", "4100", "Revised 🌱 caption.", revised,
    ],
    label="native-correct",
  )
  assert_true(
    @utf8.decode(v.raw([native, "show", revised], label="native-reopen")).contains(
      "Revised 🌱 caption.",
    ),
  )
  let edited = read(revised)
  assert_eq(at(edited, "cues.1"), {
    "start_ms": 2400,
    "end_ms": 4100,
    "text": "Revised 🌱 caption.",
  })
  assert_eq(at(edited, "cues.0"), at(preview, "cues.0"))
  let stem = v.out + "/corrected"
  v.run([native, "export", revised, stem], label="native-export")
  assert_true(
    @fs.read_file(stem + ".srt")
    .text()
    .contains("00:00:02,400 --> 00:00:04,100\nRevised 🌱 caption."),
  )
  assert_true(
    @fs.read_file(stem + ".vtt").text().contains("Hello 東京 &amp; friends."),
  )
  let reopened = v.out + "/reopened.json"
  v.run(
    [native, "import", stem + ".srt", "6000", reopened],
    label="native-srt-reimport",
  )
  assert_eq(at(read(reopened), "cues"), at(edited, "cues"))
  if ext == "sbv" {
    spaced_sbv(v, cli, native)
  }
  v.reject(import_args, label="existing-destination")
  let bad = v.out + "/invalid." + ext
  let text = @fs.read_file(input).text()
  write(
    bad,
    match ext {
      "sbv" => text.replace_all(old="\n\n", new="\n")
      "ttml" => text.replace_all(old="<div>", new="<div begin='1s'>")
      _ =>
        text.replace_all(old="\"tStartMs\"", new="\"aAppend\":1,\"tStartMs\"")
    },
  )
  let rejected = v.out + "/must-not-exist"
  v.reject(
    [cli, "import", bad, "6000", ..lang, rejected],
    label="unsupported-profile",
  )
  for invalid in ["0", "6000.5", "NaN", "Infinity", "01"] {
    v.reject([cli, "import", input, invalid, ..lang, rejected])
  }
  absent(rejected)
  unchanged(before)
  assert_eq(digest(draft), original)
  assert_eq(digest(bundle + "/source." + ext), before[input])
  if pinned {
    assert_eq(caption_pins(v.source, native), pins)
  }
  v.summary("journey.json", {
    "outcome": "passed",
    "profile": ext,
    "native": native,
    "native_sha256": before[native],
    "pins": pins,
    "runtime_rebuilt": false,
    "scope": if debug_build {
      "local debug consumer"
    } else {
      "retained consumer"
    },
    "source_sha256": before[input],
    "draft_sha256": original,
    "revised_sha256": digest(revised),
    "output_srt_sha256": digest(stem + ".srt"),
  })
}

///|
async fn local_caption_import(v : Verification) -> Unit {
  for ext in ["sbv", "json3", "ttml"] {
    let out = v.out + "/" + ext
    @fs.mkdir(out, recursive=false, allow_exist=false)
    caption_journey(
      { source: v.source, build: v.build, out, commands: [], failures: 0, },
      ext,
      debug_build=true,
    )
  }
}
