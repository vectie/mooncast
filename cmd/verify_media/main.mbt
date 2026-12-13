///|
/// Each scenario writes to an exclusive folder. Keep all subprocess logs,
/// including expected failures, even when a later assertion fails.
struct Verification {
  source : String
  build : String
  out : String
  commands : Array[Json]
  mut failures : Int32
}

///|
fn Verification::exe(self : Verification, name : String) -> String {
  self.build + "/native/debug/build/cmd/" + name + "/" + name + ".exe"
}

///|
async fn Verification::raw(
  self : Verification,
  args : Array[String],
  fail_expected~ : Bool = false,
  label~ : String = "",
) -> Bytes {
  let n = self.commands.length()
  let stem = if label == "" {
    (if n < 10 { "0" } else { "" }) + n.to_string()
  } else {
    label
  }
  let result = @async.with_timeout_opt(360000, () => {
    @process.collect_output(args[0], args[1:])
  })
  guard result is Some((code, stdout, stderr)) else {
    fail("timeout: " + args.join(" "))
  }
  @fs.write_file(
    self.out + "/" + stem + ".stdout",
    stdout.binary(),
    create_mode=CreateNew,
  )
  @fs.write_file(
    self.out + "/" + stem + ".stderr",
    stderr.binary(),
    create_mode=CreateNew,
  )
  self.commands.push({
    "argv": args,
    "exit_code": code,
    "expected_success": !fail_expected,
    "label": stem,
  })
  @fs.write_file(
    self.out + "/commands.json",
    Json::array(self.commands).stringify(indent=2) + "\n",
    create_mode=if n == 0 { CreateNew } else { TruncateExisting },
  )
  assert_eq(
    code == 0,
    !fail_expected,
    msg=@json.to_json(args).stringify() + "\n" + stderr.text(),
  )
  if fail_expected {
    self.failures += 1
  }
  stdout.binary()
}

///|
async fn Verification::run(
  self : Verification,
  args : Array[String],
  label~ : String = "",
) -> Unit {
  ignore(self.raw(args, label~))
}

///|
async fn Verification::reject(
  self : Verification,
  args : Array[String],
  label~ : String = "",
) -> Unit {
  ignore(self.raw(args, label~, fail_expected=true))
}

///|
async fn Verification::probe(
  self : Verification,
  args : Array[String],
  label~ : String = "",
) -> Json {
  @json.parse(@utf8.decode(self.raw(args, label~)))
}

///|
async fn Verification::summary(
  self : Verification,
  filename : String,
  report : Json,
) -> Unit {
  save(self.out + "/" + filename, report)
  println(report.stringify(indent=2))
}

///|
async fn digest(path : String) -> String {
  @crypto.bytes_to_hex_string(@crypto.sha256(@fs.read_file(path).binary()))
}

///|
async fn hashes(paths : Array[String]) -> Map[String, String] {
  let result = Map([])
  for p in paths {
    result[p] = digest(p)
  }
  result
}

///|
async fn unchanged(before : Map[String, String]) -> Unit {
  for p, h in before {
    assert_eq(digest(p), h, msg=p)
  }
}

///|
async fn tree(folder : String) -> Map[String, String] {
  let result = Map([])
  for name in @fs.readdir(folder, include_hidden=true) {
    let file = folder + "/" + name
    if @fs.kind(file) is Regular {
      result[name] = digest(file)
    }
  }
  result
}

///|
async fn copy_all(src : String, dest : String) -> Unit {
  @fs.mkdir(dest, recursive=false, allow_exist=false)
  for name in @fs.readdir(src, include_hidden=true) {
    let path = src + "/" + name
    match @fs.kind(path, follow_symlink=false) {
      Regular =>
        @fs.write_file(
          dest + "/" + name,
          @fs.read_file(path).binary(),
          create_mode=CreateNew,
        )
      Directory => copy_all(path, dest + "/" + name)
      _ => fail("Unexpected entry " + name)
    }
  }
}

///|
async fn read(path : String) -> Json {
  @json.parse(@fs.read_file(path).text())
}

///|
async fn write(path : String, text : String) -> Unit {
  @fs.write_file(path, text, create_mode=CreateNew)
}

///|
async fn save(path : String, value : Json) -> Unit {
  write(path, value.stringify(indent=2) + "\n")
}

///|
async fn absent(path : String) -> Unit {
  assert_false(@fs.exists(path), msg=path)
}

///|
async fn dangling(path : String) -> Unit {
  @fs.symlink(target=path + ".missing", path)
}

///|
fn at(data : Json, key : String) -> Json raise {
  let mut current = data
  for part in key.split(".") {
    let next = match current {
      Array(items) => items.get(@string.parse_int(part))
      Object(obj) => obj.get(part.to_owned())
      _ => None
    }
    guard next is Some(value) else {
      fail("Missing " + key + " in " + data.stringify())
    }
    current = value
  }
  current
}

///|
fn rows(data : Json, key : String) -> Array[Json] raise {
  @json.from_json(at(data, key))
}

///|
fn str(data : Json, key : String) -> String raise {
  @json.from_json(at(data, key))
}

///|
fn num(data : Json, key : String) -> Int32 raise {
  @json.from_json(at(data, key))
}

///|
fn col(data : Json, path : String, key : String) -> Json raise {
  let result = []
  for entry in rows(data, path) {
    result.push(at(entry, key))
  }
  Json::array(result)
}

///|
fn ms(data : Json, key : String) -> Int32 raise {
  (@string.parse_double(str(data, key)) * 1000.0 + 0.5).to_int()
}

///|
fn put(data : Json, key : String, value : Json) -> Unit {
  guard data is Object(obj) else { abort("Expected object") }
  obj[key] = value
}

///|
async fn main {
  let args = @env.args()
  let usage = "usage: verify_media SCENARIO --source ROOT --target BUILD --output NEW_FOLDER"
  guard args.length() == 8 else { fail(usage) }
  let options : Map[String, String] = Map([])
  for i = 2; i < 8; i = i + 2 {
    options[args[i]] = args[i + 1]
  }
  guard options.get("--source") is Some(source) &&
    options.get("--target") is Some(build) &&
    options.get("--output") is Some(dest) else {
    fail(usage)
  }
  let scenario : async (Verification) -> Unit = match args[1] {
    "chapter_media" => chapter_media
    "caption_media" => caption_media
    "ass_captions" => ass_captions
    "bilingual_captions" => bilingual_captions
    "scene_index" => scene_index
    "audio_edition" => audio_edition
    "project_collection" => project_collection
    "review_sheet" => review_sheet
    "screening" => screening
    "local_caption_import" => local_caption_import
    "sbv_captions" => v => caption_journey(v, "sbv")
    "ttml_captions" => v => caption_journey(v, "ttml")
    "json3_captions" => v => caption_journey(v, "json3")
    _ => fail(usage)
  }
  let source = @fs.realpath(source)
  let build = @fs.realpath(build)
  @fs.mkdir(dest, recursive=false, allow_exist=false)
  scenario({
    source,
    build,
    out: @fs.realpath(dest),
    commands: [],
    failures: 0,
  })
}
