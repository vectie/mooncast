///|
async fn player_inspect(path : String) -> Json {
  let r = @process.run_capture({
    executable: bundled_ffprobe,
    arguments: [
      "-v", "error", "-protocol_whitelist", "file", "-show_entries", "stream=index,codec_type,codec_name,width,height,avg_frame_rate:stream_tags=language,title:chapter=start_time:chapter_tags=title:format=duration",
      "-of", "json", path,
    ],
    working_directory: None,
    timeout_ms: 30000,
    max_output_bytes: 1048576,
  })
  guard r.exit_code == Some(0) else {
    fail("Cannot read the media tracks. Try a different file.")
  }
  @json.parse(@utf8.decode(r.stdout))
}

///|
async fn StudioService::player_tracks(
  self : StudioService,
  body : Bytes,
) -> Json {
  guard @json.parse(@utf8.decode(body))
    is { "source": String(source), "task": String(task), .. } else {
    fail("Choose media first.")
  }
  let path = self.player_path(source)
  let info = player_inspect(path)
  if task == "tracks" {
    return info
  }
  guard info is { "streams": Array(streams), .. } else {
    fail("No media tracks found.")
  }
  let args = ["-protocol_whitelist", "file", "-i", path]
  if task == "wave" {
    let out = @process.run_capture({
      executable: bundled_ffmpeg,
      arguments: [
        "-nostdin", "-v", "error", ..args, "-filter_complex", "[0:a:0]aformat=channel_layouts=mono,aresample=8000,showwavespic=s=1200x80:colors=0x89d9c2:scale=sqrt[wave]",
        "-map", "[wave]", "-frames:v", "1", "-c:v", "png", "-f", "image2pipe", "-",
      ],
      timeout_ms: 120000,
      working_directory: None,
      max_output_bytes: 524288,
    })
    guard out.exit_code == Some(0) else {
      fail("No audio waveform available for this file.")
    }
    return { "wave": @base64.encode(out.stdout), "info": info }
  }
  let track = task.split(":").last().unwrap_or("").to_owned()
  let index = @string.parse_int(track) catch { _ => -1 }
  let matches = fn(kind) {
    streams.any(s => {
      s is { "index": Number(i, ..), "codec_type": String(k), .. } &&
      i.to_int() == index &&
      k == kind
    })
  }
  if task.has_prefix("text:") && matches("subtitle") {
    let result = @process.run_capture({
      executable: bundled_ffmpeg,
      arguments: [
        "-nostdin",
        "-v",
        "error",
        ..args,
        "-map",
        "0:\{index}",
        "-f",
        "srt",
        "-",
      ],
      working_directory: None,
      timeout_ms: 60000,
      max_output_bytes: 8388608,
    })
    guard result.exit_code == Some(0) else {
      fail(
        "This subtitle track is not timed text. Import an SRT or VTT instead.",
      )
    }
    return { "srt": @utf8.decode(result.stdout) }
  }
  guard task == "compatible" || (task.has_prefix("audio:") && matches("audio")) else {
    fail("Choose a listed audio or text track.")
  }
  guard self.player_render_slot.try_acquire() else {
    fail("Finish the current render first.")
  }
  defer self.player_render_slot.release()
  let id = sha256_text("watch-v1:" + source + ":" + task)
  let key = "cut-" + id
  let files = self.editor_render_files
  let output = files.prepare_owned_path(key + ".mp4")
  if !@fs.exists(output) {
    let temp = files.prepare_owned_path(key + "-pending.mp4")
    defer @async.protect_from_cancel(() => {
      ignore(files.remove(key + "-pending.mp4"))
    })
    let sound = if index >= 0 { "0:\{index}" } else { "0:a:0?" }
    player_encode(
      [
        ..args,
        "-map",
        "0:v:0?",
        "-map",
        sound,
        "-vf",
        player_fit("source"),
        "-c:v",
        "libx264",
        "-preset",
        "veryfast",
        "-pix_fmt",
        "yuv420p",
        "-c:a",
        "aac",
        "-ac",
        "2",
        "-movflags",
        "+faststart",
        temp,
      ],
    )
    @fs.rename(temp, output)
  }
  { "proxy": "/api/player/cuts/" + id }
}
