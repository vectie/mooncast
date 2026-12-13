///|
fn present(data : Json) -> Json {
  match data {
    Object(fields) => {
      let values = Map([])
      for k, v in fields {
        if !(v is Null) {
          values[k] = present(v)
        }
      }
      Json::object(values)
    }
    Array(items) => Json::array(items.map(present))
    _ => data
  }
}

///|
fn duplicate(data : Json) -> Json raise {
  @json.parse(data.stringify())
}

///|
async fn size(path : String) -> Int32 {
  @fs.file_size(path).to_int()
}

///|
async fn project_collection(v : Verification) -> Unit {
  let o = v.out + "/"
  let exe = v.exe("project_collect")
  let root = o + "source media café"
  @fs.mkdir(root + "/camera", recursive=true)
  @fs.mkdir(root + "/sound")
  let video = root + "/camera/a.mp4"
  v.run(
    [
      "ffmpeg", "-v", "error", "-nostdin", "-n", "-f", "lavfi", "-i", "color=c=blue:s=160x90:r=24:d=10",
      "-an", "-c:v", "libx264", "-pix_fmt", "yuv420p", video,
    ],
    label="create-synthetic-video",
  )
  @fs.write_file(
    root + "/camera/b.mp4",
    @fs.read_file(video).binary(),
    create_mode=CreateNew,
  )
  let unused = root + "/sound/unused.wav"
  v.ff([
    "-f", "lavfi", "-i", "anullsrc=r=48000:cl=mono", "-t", "12", "-c:a", "pcm_s16le",
    unused,
  ])
  let caption = root + "/captions.srt"
  write(caption, "1\n00:00:00,000 --> 00:00:01,000\nSynthetic café\n")
  let source = read(v.source + "/fixtures/edit-decisions.project.json")
  let refs = rows(source, "media_refs")
  for i, media in refs {
    let uri = if i == 0 { "camera/a.mp4" } else { "camera/b.mp4" }
    let path = root + "/" + uri
    put(at(media, "locator"), "uri", Json::string(uri))
    put(at(media, "metadata"), "sha256", Json::string(digest(path)))
    put(at(media, "metadata"), "size_bytes", @json.to_json(size(path)))
  }
  for
    item in [
      ("unused.audio", "sound/unused.wav", "audio/wav", 12000),
      ("unused.captions", "captions.srt", "application/x-subrip", 1000),
    ] {
    let media = duplicate(refs[0])
    let path = root + "/" + item.1
    put(media, "media_ref_id", Json::string(item.0))
    put(at(media, "locator"), "uri", Json::string(item.1))
    put(media, "metadata", {
      "sha256": digest(path),
      "size_bytes": size(path),
      "mime_type": item.2,
      "duration_ticks": item.3,
    })
    refs.push(media)
  }
  put(source, "media_refs", Json::array(refs))
  let project = o + "input project.json"
  save(project, source)
  let before = hashes([project, video, root + "/camera/b.mp4", unused, caption])
  let preview = v.probe([exe, "preview", project, root], label="preview")
  assert_true(preview is { "media_references": 4, "unique_files": 3, .. })
  let total = size(video) + size(unused) + size(caption)
  match at(preview, "copy_bytes") {
    String(value) => assert_eq(value, total.to_string())
    Number(value, ..) => assert_eq(value, total.to_double())
    _ => fail("copy_bytes missing")
  }
  let bundle = o + "editable bundle café"
  let result = v.probe([exe, "collect", project, root, bundle], label="collect")
  assert_eq(num(result, "unique_files"), 3)
  unchanged(before)
  let collected = read(bundle + "/project.json")
  assert_eq(num(collected, "revision"), num(source, "revision") + 1)
  assert_eq(present(at(collected, "timeline")), present(at(source, "timeline")))
  assert_eq(at(collected, "identity_graph"), at(source, "identity_graph"))
  assert_eq(@fs.readdir(bundle + "/media").length(), 3)
  for media in rows(collected, "media_refs") {
    assert_eq(
      digest(bundle + "/" + str(media, "locator.uri")),
      str(media, "metadata.sha256"),
    )
  }
  assert_eq(
    at(collected, "media_refs.0.locator"),
    at(collected, "media_refs.1.locator"),
  )
  v.reject(
    [exe, "collect", project, root, bundle],
    label="refuse-existing-destination",
  )
  dangling(o + "dangling-output")
  v.reject(
    [exe, "collect", project, root, o + "dangling-output"],
    label="refuse-dangling-destination",
  )
  let bad = duplicate(source)
  put(at(bad, "media_refs.0.metadata"), "sha256", Json::string("0".repeat(64)))
  save(o + "wrong-digest.json", bad)
  v.reject(
    [exe, "collect", o + "wrong-digest.json", root, o + "bad-digest-output"],
    label="refuse-wrong-source-hash",
  )
  absent(o + "bad-digest-output")
  @fs.symlink(target="a.mp4", root + "/camera/alias.mp4")
  @fs.symlink(target="camera", root + "/linked-camera")
  for
    item in [
      ("symlink-input", "camera/alias.mp4", "symlink-output"),
      ("symlink-directory", "linked-camera/b.mp4", ""),
      ("missing-alias", "camera/missing.mp4", "missing-output"),
    ] {
    let invalid = duplicate(source)
    put(at(invalid, "media_refs.1.locator"), "uri", Json::string(item.1))
    let path = o + item.0 + ".json"
    save(path, invalid)
    if item.2 == "" {
      v.reject([exe, "preview", path, root], label="refuse-" + item.0)
    } else {
      v.reject(
        [exe, "collect", path, root, o + item.2],
        label="refuse-" + item.0,
      )
      absent(o + item.2)
    }
  }
  let moved = o + "relocated editable bundle"
  @fs.rename(bundle, moved, replace=false)
  @fs.rename(root, o + "original media retained", replace=false)
  v.run([exe, "verify", moved], label="verify-after-relocation")
  v.run(
    [
      v.exe("chapters"),
      "seed",
      moved + "/project.json",
      "video",
      o + "reopened.chapters.json",
    ],
    label="reopen-through-chapter-authoring",
  )
  assert_eq(num(read(o + "reopened.chapters.json"), "duration_ticks"), 20000)
  let uri = "/" + str(collected, "media_refs.0.locator.uri")
  let probe = v.probe(
    ["ffprobe", "-v", "error", "-show_streams", "-of", "json", moved + uri],
    label="decode-collected-video",
  )
  assert_eq(str(probe, "streams.0.codec_name"), "h264")
  v.run(
    ["ffmpeg", "-v", "error", "-nostdin", "-i", moved + uri, "-f", "null", "-"],
    label="decode-collected-stream",
  )
  v.run(
    [
      "ffprobe",
      "-v",
      "error",
      "-show_streams",
      "-of",
      "json",
      moved + "/" + str(collected, "media_refs.2.locator.uri"),
    ],
    label="decode-collected-audio",
  )
  let tampered = o + "tampered-copy"
  copy_all(moved, tampered)
  {
    let file = @fs.open(tampered + uri, mode=ReadWrite)
    defer file.close()
    file.write_at(b"X", position=0)
  }
  v.reject([exe, "verify", tampered], label="refuse-tampered-media")
  for name in ["manifest-bad", "partial-bundle"] {
    let folder = o + name
    @fs.mkdir(folder)
    @fs.write_file(
      folder + "/project.json",
      @fs.read_file(moved + "/project.json").binary(),
      create_mode=CreateNew,
    )
    if name == "manifest-bad" {
      let manifest = read(moved + "/collection.json")
      let members = rows(manifest, "members")
      ignore(members.pop())
      put(manifest, "members", Json::array(members))
      save(folder + "/collection.json", manifest)
    }
    v.reject([exe, "verify", folder], label="refuse-" + name)
  }
  save(o + "checks.json", Json::array(v.commands))
  v.summary("summary.json", {
    "status": "passed",
    "checks": v.commands.length(),
    "unique_media": 3,
    "native_media_references": 4,
    "portable_bundle": moved,
  })
}
