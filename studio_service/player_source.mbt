///|
fn player_digest(s : String) -> Bool {
  s.length() == 64 &&
  s.iter().all(c => (c >= 'a' && c <= 'f') || (c >= '0' && c <= '9'))
}

///|
// The same 4 MiB boundaries are used by the File reader. The final name
// becomes visible only after checking the complete ordered digest list.
async fn StudioService::stage_player_source(
  self : StudioService,
  id : String,
  size : Int32,
  offset : Int32,
  body : Bytes,
) -> Json {
  guard player_digest(id) &&
    size > 0 &&
    size <= 2000000000 &&
    offset >= 0 &&
    offset <= size else {
    fail("Invalid media size or key.")
  }
  guard self.player_stage_lock.try_acquire() else {
    fail("Another import is running. Retry shortly.")
  }
  defer self.player_stage_lock.release()
  let key = "player-" + id
  let target = self.editor_render_files.prepare_owned_path(key + ".media")
  if @fs.exists(target) {
    return { "offset": size }
  }
  let temp = self.editor_render_files.prepare_owned_path(key + ".part")
  let current = if @fs.exists(temp) {
    let f = @fs.open(temp, mode=ReadOnly)
    defer f.close()
    f.size().to_int()
  } else {
    0
  }
  if body.is_empty() && current < size {
    return { "offset": current }
  }
  if !body.is_empty() {
    guard current == offset && body.length() == (size - offset).min(4194304) else {
      fail("Source changed. Resume the import.")
    }
    @fs.write_file(temp, body, create_mode=OpenOrCreate, append=true)
  }
  let next = current + body.length()
  if next == size {
    let f = @fs.open(temp, mode=ReadOnly)
    defer f.close()
    let chunks = []
    for pos = 0; pos < size; pos = pos + 4194304 {
      let bytes = f.read_exactly((size - pos).min(4194304))
      chunks.push(@crypto.bytes_to_hex_string(@crypto.sha256(bytes)))
    }
    if sha256_text(chunks.join("")) != id {
      ignore(self.editor_render_files.remove(key + ".part"))
      fail("Source verification failed. Select the original file again.")
    }
    @fs.rename(temp, target)
  }
  { "offset": next }
}

///|
async fn StudioService::player_path(
  self : StudioService,
  source : String,
) -> String {
  let files = self.editor_render_files
  if player_digest(source) {
    return files.owned_path("player-" + source + ".media")
  }
  match path_segments(source) {
    ["api", "editor", "utility-concats", id, "media"] => {
      guard self.get_utility_concat(id).state == "succeeded" else {
        fail("Combine the source first.")
      }
      files.owned_path(utility_concat_output_key(id))
    }
    ["api", "editor", "projects", project, "jobs" | "exports", id, "media"] => {
      guard self.get_editor_job(project, id).job.state == "succeeded" else {
        fail("Render is unavailable.")
      }
      files.owned_path(editor_render_key(project, id))
    }
    ["api", "editor", "projects", project, "takes", take, "source"] =>
      self.materialize_media(
        self.find_editor_take(project, take).media_digest,
        ".media",
      )
    ["api", "editor", "media", digest] =>
      self.materialize_media(digest, ".media")
    ["api", "player", "cuts", id] if id.has_prefix("lib-") =>
      self.film_path(id[4:].to_owned())
    ["api", "player", "cuts", id] if player_digest(id) =>
      files.owned_path("cut-" + id + ".mp4")
    _ => fail("Download this asset and open the local file to process it.")
  }
}

///|
/// Open an immutable local render for streaming. The caller closes the file.
pub async fn StudioService::open_player_export(
  self : StudioService,
  id : String,
) -> @fs.File? {
  if id.has_prefix("lib-") {
    let path = self.film_path(id[4:].to_owned()) catch { _ => return None }
    return Some(@fs.open(path, mode=ReadOnly))
  }
  guard player_digest(id) else { return None }
  let path = self.editor_render_files.owned_path("cut-" + id + ".mp4")
  guard @fs.exists(path) else { return None }
  Some(@fs.open(path, mode=ReadOnly))
}

///|
async fn StudioService::player_media(
  self : StudioService,
  id : String,
  request : @host_http.Request,
) -> @host_http.Response {
  guard self.open_player_export(id) is Some(f) else {
    return @host_http.not_found()
  }
  defer f.close()
  let length = f.size()
  guard length <= 2147483647L else { return @host_http.payload_too_large() }
  let size = length.to_int()
  if request.request_method is Head {
    return @host_http.response(200, "OK", b"", content_type="video/mp4", headers={
      "Accept-Ranges": "bytes",
      "Content-Length": size.to_string(),
    })
  }
  if request.headers.get("range") is Some(range) {
    guard @host_http.parse_range(range, size) is Some(r) else {
      return @host_http.response(416, "Range Not Satisfiable", b"", headers={
        "Content-Range": "bytes */\{size}",
      })
    }
    let stop = r.start + (r.end_inclusive - r.start).min(4194303)
    let bytes = f.read_exactly_at(
      stop - r.start + 1,
      position=r.start.to_int64(),
    )
    return @host_http.response(
      206,
      "Partial Content",
      bytes,
      content_type="video/mp4",
      headers={
        "Content-Range": "bytes \{r.start}-\{stop}/\{size}",
        "Accept-Ranges": "bytes",
      },
    )
  }
  @host_http.response(
    200,
    "OK",
    f.read_exactly(size),
    content_type="video/mp4",
    headers={ "Accept-Ranges": "bytes" },
  )
}
