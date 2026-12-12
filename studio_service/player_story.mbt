///|
#derive(FromJson)
priv struct StoryScene {
  jpeg : String
  narration : String
  minimum : Int32
  recording : String
}

///|
#derive(FromJson)
priv struct StoryRequest {
  scenes : Array[StoryScene]
  voice : String
}

///|
async fn story_sound_duration(path : String) -> Int32 {
  let r = @process.run_capture({
    executable: bundled_ffprobe,
    arguments: [
      "-v", "error", "-protocol_whitelist", "file", "-show_entries", "format=duration",
      "-of", "default=nw=1:nk=1", path,
    ],
    working_directory: None,
    timeout_ms: 20000,
    max_output_bytes: 1024,
  })
  guard r.exit_code == Some(0) else {
    fail("Cannot read the narration. Choose a short audio recording.")
  }
  let d = @string.parse_double(@utf8.decode(r.stdout).trim())
  guard d > 0 && d <= 300 else {
    fail("Use a recording under five minutes per scene.")
  }
  (d * 1000).to_int() + 100
}

///|
async fn StudioService::story_clip(
  self : StudioService,
  scene : StoryScene,
  voice : String,
) -> (String, Int32) {
  guard scene.minimum >= 1000 &&
    scene.minimum <= 300000 &&
    scene.narration.length() <= 4000 else {
    fail("Use 1–300 seconds and up to 4000 characters per scene.")
  }
  let id = sha256_text(
    Json([
      scene.jpeg,
      scene.narration,
      scene.minimum.to_string(),
      scene.recording,
      voice,
    ]).stringify(),
  )
  let files = self.editor_render_files
  let key = "scene-" + id
  let clip = files.prepare_owned_path(key + ".mp4")
  if !@fs.exists(clip) {
    let jpeg = @base64.decode(scene.jpeg)
    guard jpeg.length() > 3 && jpeg[:2] == b"\xff\xd8"[:] else {
      fail("Choose a supported image.")
    }
    defer @async.protect_from_cancel(() => {
      for ext in [".jpg", ".txt", ".aiff", ".audio", "-pending.mp4"] {
        ignore(files.remove(key + ext))
      }
    })
    ignore(files.put_blob(key + ".jpg", jpeg))
    let image = files.owned_path(key + ".jpg")
    let pending = files.prepare_owned_path(key + "-pending.mp4")
    let args = ["-loop", "1", "-framerate", "25", "-f", "image2", "-i", image]
    let mut length = scene.minimum
    if scene.recording != "" || (voice != "none" && !scene.narration.is_blank()) {
      let audio = if scene.recording != "" {
        ignore(files.put_blob(key + ".audio", @base64.decode(scene.recording)))
        files.owned_path(key + ".audio")
      } else {
        ignore(files.put_blob(key + ".txt", @utf8.encode(scene.narration)))
        let wav = files.prepare_owned_path(key + ".aiff")
        let r = @process.run_capture({
          executable: "/usr/bin/say",
          arguments: [
            "-v",
            voice,
            "-o",
            wav,
            "-f",
            files.owned_path(key + ".txt"),
          ],
          working_directory: None,
          timeout_ms: 60000,
          max_output_bytes: 1024,
        })
        guard r.exit_code == Some(0) else {
          fail("Install this macOS voice or choose silent timing.")
        }
        wav
      }
      length = length.max(story_sound_duration(audio))
      args.append(["-protocol_whitelist", "file", "-i", audio])
    } else {
      args.append(["-f", "lavfi", "-i", "anullsrc=r=48000:cl=stereo"])
    }
    player_encode(
      [
        ..args,
        "-t",
        seconds_text((length + 39) / 40 * 40),
        "-vf",
        player_fit("wide"),
        "-c:v",
        "libx264",
        "-tune",
        "stillimage",
        "-preset",
        "veryfast",
        "-pix_fmt",
        "yuv420p",
        "-af",
        "apad",
        "-ar",
        "48000",
        "-ac",
        "2",
        "-c:a",
        "aac",
        pending,
      ],
    )
    ignore(probe_utility_concat_input(pending))
    @fs.rename(pending, clip)
  }
  let info = probe_utility_concat_input(clip)
  (@fs.realpath(clip), (info.duration_seconds * 1000 + 0.5).to_int())
}

///|
async fn StudioService::render_story(
  self : StudioService,
  body : Bytes,
) -> Json {
  let input : StoryRequest = @json.from_json(@json.parse(@utf8.decode(body)))
  guard input.scenes.length() > 0 &&
    input.scenes.length() <= 64 &&
    ["Samantha", "Tingting", "Kyoko", "Thomas", "none"].contains(input.voice) else {
    fail("Choose a local voice and 1–64 scenes.")
  }
  guard self.player_render_slot.try_acquire() else {
    fail("Another video is rendering. Retry shortly.")
  }
  defer self.player_render_slot.release()
  let clips = []
  let lengths = []
  for scene in input.scenes {
    let (path, ms) = self.story_clip(scene, input.voice)
    clips.push(path)
    lengths.push(ms)
  }
  let id = sha256_text("story:" + clips.join("\n"))
  let key = "cut-" + id
  let files = self.editor_render_files
  let path = files.prepare_owned_path(key + ".mp4")
  if !@fs.exists(path) {
    let temp = files.prepare_owned_path(key + "-pending.mp4")
    defer @async.protect_from_cancel(() => {
      ignore(files.remove(key + ".txt"))
      ignore(files.remove(key + "-pending.mp4"))
    })
    ignore(
      files.put_blob(key + ".txt", @utf8.encode(utility_concat_manifest(clips))),
    )
    player_encode([
      "-f",
      "concat",
      "-safe",
      "0",
      "-i",
      files.owned_path(key + ".txt"),
      "-c",
      "copy",
      "-movflags",
      "+faststart",
      temp,
    ])
    ignore(probe_utility_concat_input(temp))
    @fs.rename(temp, path)
  }
  { "url": "/api/player/cuts/" + id, "lengths": Json(lengths) }
}
