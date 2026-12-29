///|
#derive(ToJson, FromJson)
priv struct LibraryFilm {
  id : String
  path : String
  stamp : String
  duration : Int32
  cover : String
  look : String
  copies : Int32
}

///|
#derive(ToJson, FromJson)
priv struct LibraryCatalog {
  folder : String
  watch : Bool
  films : Array[LibraryFilm]
  skipped : Int32
}

///|
fn media_root() -> String {
  @env.get_env_var("MOONCAST_LIBRARY_ROOT").unwrap_or(
    "/Volumes/Vectie/MoonSuite/Media",
  )
}

///|
async fn media_folder(folder : String) -> String {
  let root = media_root()
  guard folder == root || folder.has_prefix(root + "/") else {
    fail("Select a folder under " + root)
  }
  guard @fs.exists(folder) && @fs.kind(folder) is Directory else {
    fail("Connect the disk and select a media folder.")
  }
  let path = @fs.realpath(folder)
  let base = @fs.realpath(root)
  guard path == base || path.has_prefix(base + "/") else {
    fail("Choose a local media folder.")
  }
  path
}

///|
async fn StudioService::catalog(self : StudioService) -> LibraryCatalog {
  if self.editor_render_files.get_json("watch-library.json") is Some(value) {
    return @json.from_json(value)
  }
  { folder: media_root(), watch: false, films: [], skipped: 0, }
}

///|
async fn film_stamp(path : String) -> String {
  let (sec, nano) = @fs.mtime(path)
  "\{sec}.\{nano}:\{@fs.file_size(path)}"
}

///|
async fn StudioService::film_path(self : StudioService, id : String) -> String {
  let catalog = self.catalog()
  guard catalog.films.iter().find_first(f => f.id == id) is Some(film) else {
    fail("Reconnect this library.")
  }
  let base = media_folder(catalog.folder)
  let path = @fs.realpath(base + "/" + film.path)
  guard path.has_prefix(base + "/") && film_stamp(path) == film.stamp else {
    fail("This file changed. Refresh the library.")
  }
  path
}

///|
async fn frame_data(path : String, at : Int32, width : Int32) -> Bytes {
  let r = @process.run_capture({
    executable: bundled_ffmpeg,
    arguments: [
      "-nostdin",
      "-v",
      "error",
      "-ss",
      seconds_text(at),
      "-protocol_whitelist",
      "file",
      "-i",
      path,
      "-frames:v",
      "1",
      "-vf",
      if width == 8 {
        "scale=8:8,format=gray"
      } else {
        "scale=\{width}:-2"
      },
      "-c:v",
      if width == 8 {
        "rawvideo"
      } else {
        "mjpeg"
      },
      "-q:v",
      "6",
      "-f",
      "image2pipe",
      "-",
    ],
    timeout_ms: 20000,
    max_output_bytes: 1048576,
    working_directory: None,
  })
  guard r.exit_code == Some(0) && r.stdout.length() > 0 && !r.output_truncated else {
    fail("Cannot read this frame.")
  }
  r.stdout
}

///|
async fn fingerprint(path : String) -> String {
  let file = @fs.open(path, mode=ReadOnly)
  defer file.close()
  let chunks = []
  for left = file.size(); left > 0L; left = left - 4194304L {
    let bytes = file.read_exactly(left.min(4194304L).to_int())
    chunks.push(@crypto.bytes_to_hex_string(@crypto.sha256(bytes)))
  }
  sha256_text(chunks.join(""))
}

///|
fn visual_hash(gray : Bytes) -> String {
  guard gray.length() == 64 else { return "" }
  let mut total = 0
  for b in gray {
    total += b.to_int()
  }
  let buf = StringBuilder()
  for b in gray {
    buf.write_string(if b.to_int() * 64 > total { "1" } else { "0" })
  }
  buf.to_string()
}

///|
async fn inspect_film(
  file : String,
  path : String,
  stamp : String,
) -> LibraryFilm {
  let r = @process.run_capture({
    executable: bundled_ffprobe,
    arguments: [
      "-v", "error", "-protocol_whitelist", "file", "-show_entries", "format=duration",
      "-of", "default=nw=1:nk=1", file,
    ],
    timeout_ms: 20000,
    max_output_bytes: 1024,
    working_directory: None,
  })
  let duration = (@string.parse_double(@utf8.decode(r.stdout).trim()) * 1000.0).to_int()
  guard duration > 0 else { fail("Unknown duration.") }
  let at = duration / 5
  let cover = @base64.encode(frame_data(file, at, 160))
  let look = visual_hash(frame_data(file, at, 8))
  { id: fingerprint(file), path, stamp, duration, cover, look, copies: 1, }
}

///|
async fn collect_media(
  root : String,
  prefix : String,
  files : Array[String],
) -> Unit {
  for name in @fs.readdir(root, sort=true) {
    if name.has_prefix(".") {
      continue
    }
    let file = root + "/" + name
    match @fs.kind(file, follow_symlink=false) {
      Directory => collect_media(file, prefix + name + "/", files)
      Regular =>
        if [".mp4", ".mkv", ".webm", ".m4v", ".mov", ".avi", ".ts", ".m2ts"].any(ext => {
              name.to_lower().has_suffix(ext)
            },
          ) {
          files.push(prefix + name)
        }
      _ => ()
    }
  }
}

///|
let scan_slot : @semaphore.Semaphore = @semaphore.Semaphore(1)

///|
async fn StudioService::scan_films(
  self : StudioService,
  folder : String,
  watch : Bool,
) -> LibraryCatalog {
  guard scan_slot.try_acquire() else {
    fail("A library scan is already in progress.")
  }
  defer scan_slot.release()
  let root = media_folder(folder)
  let previous = self.catalog()
  let known : Map[String, LibraryFilm] = Map([], capacity=32)
  if previous.folder == folder {
    for f in previous.films {
      known[f.path] = f
    }
  }
  let files = []
  collect_media(root, "", files)
  let films : Array[LibraryFilm] = []
  let positions : Map[String, Int32] = Map([], capacity=32)
  let mut skipped = 0
  for path in files {
    let file = root + "/" + path
    let entry = try {
      let stamp = film_stamp(file)
      if known.get(path) is Some(f) && stamp == f.stamp {
        { ..f, copies: 1, }
      } else {
        // The catalog only lists one path per digest. Cache other paths
        // separately so a duplicate never triggers a full rehash every tick.
        let cache = "location-" + sha256_text(file) + ".json"
        if self.editor_render_files.get_json(cache) is Some(value) &&
          value is { "stamp": String(saved), .. } &&
          saved == stamp {
          @json.from_json(value)
        } else {
          let entry = inspect_film(file, path, stamp)
          ignore(self.editor_render_files.put_json(cache, Json(entry)))
          entry
        }
      }
    } catch {
      _ => {
        skipped += 1
        continue
      }
    }
    if positions.get(entry.id) is Some(i) {
      films[i] = { ..films[i], copies: films[i].copies + 1, }
    } else {
      positions[entry.id] = films.length()
      films.push(entry)
    }
  }
  let catalog = LibraryCatalog::{ folder, watch, films, skipped, }
  if Json(catalog) != Json(previous) {
    ignore(
      self.editor_render_files.put_json("watch-library.json", Json(catalog)),
    )
  }
  catalog
}

///|
pub async fn StudioService::watch_library(self : StudioService) -> Unit {
  for ;; {
    @async.sleep(20000)
    try {
      let catalog = self.catalog()
      if catalog.watch {
        ignore(self.scan_films(catalog.folder, true))
      }
    } catch {
      _ => ()
    }
  }
}

///|
async fn StudioService::library(self : StudioService, body : Bytes) -> Json {
  let input = @json.parse(@utf8.decode(body))
  let files = self.editor_render_files
  let catalog = match input {
    { "action": "scan", "folder": String(folder), "watch": True, .. } =>
      self.scan_films(folder, true)
    { "action": "stop", .. } => {
      guard scan_slot.try_acquire() else {
        fail("Wait for the scan to finish.")
      }
      defer scan_slot.release()
      let next = { ..self.catalog(), watch: false, }
      ignore(files.put_json("watch-library.json", Json(next)))
      next
    }
    _ => self.catalog()
  }
  if input is { "id": String(id), .. } && catalog.films.any(f => f.id == id) {
    let key = "film-" + id
    if input is { "position": Number(n, ..), .. } {
      ignore(files.put_json(key + "-resume.json", Json(n.to_int())))
    }
    if input is { "tags": String(tags), .. } {
      ignore(files.put_json(key + "-tags.json", Json(tags)))
    }
    if input is { "action": "resume", .. } {
      return { "ok": true }
    }
  }
  let items : Array[Json] = []
  for f in catalog.films {
    let key = "film-" + f.id
    let position = files.get_json(key + "-resume.json").unwrap_or(Json(0))
    let tags = files.get_json(key + "-tags.json").unwrap_or(Json(""))
    items.push({
      "film": Json(f),
      "position": position,
      "tags": tags,
      "index": Json(self.film_index(f.id)),
    })
  }
  {
    "items": Json(items),
    "folder": catalog.folder,
    "watch": catalog.watch,
    "skipped": catalog.skipped,
    "backend": inference_name(),
  }
}
