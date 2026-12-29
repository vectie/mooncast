///|
#derive(FromJson)
priv struct PlayerSpan {
  focus : Int32?
  source : String?
  start : Int32
  end : Int32
}

///|
#derive(FromJson)
priv struct PlayerRender {
  mode : String?
  source : String
  parts : Array[PlayerSpan]
  srt : String
  shape : String
}

///|
fn seconds_text(ms : Int32) -> String {
  (ms.to_double() / 1000).to_string()
}

///|
async fn player_encode(args : Array[String]) -> Unit {
  let result = @process.run_capture({
    executable: bundled_ffmpeg,
    arguments: ["-nostdin", "-v", "error", "-y", ..args],
    working_directory: None,
    timeout_ms: 3600000,
    max_output_bytes: 8192,
  })
  guard result.exit_code == Some(0) && !result.timed_out else {
    fail(
      "Media conversion failed. Check the source tracks, selection and free space.",
    )
  }
}

///|
fn player_fit(shape : String) -> String raise {
  let box = match shape {
    "source" => return "scale=ceil(iw/2)*2:ceil(ih/2)*2"
    "portrait" => "720:1280"
    "square" => "1080:1080"
    "wide" => "1280:720"
    _ => fail("Unknown output size.")
  }
  "scale=" +
  box +
  ":force_original_aspect_ratio=decrease:force_divisible_by=2,pad=" +
  box +
  ":(ow-iw)/2:(oh-ih)/2,setsar=1"
}

///|
async fn StudioService::render_player_cut(
  self : StudioService,
  body : Bytes,
) -> Json {
  let input : PlayerRender = @json.from_json(@json.parse(@utf8.decode(body)))
  guard !input.parts.is_empty() &&
    input.parts.length() <= 64 &&
    input.srt.length() <= 4000000 else {
    fail(
      "Use 1–64 selections and a subtitle track below 4 million characters.",
    )
  }
  guard self.player_render_slot.try_acquire() else {
    fail("Another cut is rendering. Try again after it finishes.")
  }
  defer self.player_render_slot.release()
  let paths : Array[String] = []
  let data : Map[String, (Double, Bool)] = Map([])
  for part in input.parts {
    let path = self.player_path(part.source.unwrap_or(input.source))
    paths.push(path)
    if data.get(path) is None {
      let info = player_inspect(path)
      guard info
        is {
          "format": { "duration": String(duration), .. },
          "streams": Array(streams),
          ..
        } &&
        streams.any(s => s is { "codec_type": "video", .. }) else {
        fail("Each reel source needs a picture and a duration.")
      }
      data[path] = (
        @string.parse_double(duration),
        streams.any(s => s is { "codec_type": "audio", .. }),
      )
    }
  }
  let audio = paths.any(p => data[p].1)
  let fit = if input.shape == "subject" { "" } else { player_fit(input.shape) }
  let args = []
  let filters = []
  let tracks = StringBuilder()
  let sounds = StringBuilder()
  let mut total = 0
  for i, span in input.parts {
    let path = paths[i]
    let (duration, has_sound) = data[path]
    guard span.start >= 0 &&
      span.end > span.start &&
      span.end.to_double() <= duration * 1000 + 80 &&
      span.end - span.start >= 100 &&
      span.end - span.start <= 86400000 - total else {
      fail("Selection outside this source or under 0.1 seconds.")
    }
    // Round cumulative boundaries, not individual clip durations. Otherwise
    // every non-frame-aligned edit can add a frame of drift to all later cues.
    let first = (total * 3 + 50) / 100
    total += span.end - span.start
    let frames = (total * 3 + 50) / 100 - first
    args.append([
      "-ss",
      seconds_text(span.start),
      "-t",
      seconds_text(span.end - span.start),
      "-protocol_whitelist",
      "file",
      "-i",
      path,
    ])
    let fit = if input.shape == "subject" {
      let x = span.focus.unwrap_or(50).max(0).min(100)
      "scale=720:1280:force_original_aspect_ratio=increase:force_divisible_by=2,crop=720:1280:'clip(iw*\{x}/100-360,0,iw-720)':(ih-1280)/2,setsar=1"
    } else {
      fit
    }
    filters.push(
      "[\{i}:v:0]setpts=PTS-STARTPTS,\{fit},fps=30,tpad=stop_mode=clone:stop=3,trim=end_frame=\{frames}[v\{i}]",
    )
    tracks.write_string("[v\{i}]")
    if audio {
      let sound = if has_sound {
        "[\{i}:a:0]asetpts=PTS-STARTPTS,aresample=48000,aformat=channel_layouts=stereo,apad"
      } else {
        "anullsrc=r=48000:cl=stereo"
      }
      filters.push(
        sound +
        ",atrim=duration=" +
        seconds_text(span.end - span.start) +
        "[a\{i}]",
      )
      sounds.write_string("[a\{i}]")
    }
  }
  let n = input.parts.length()
  let id = sha256_text("player-v3:" + @utf8.decode(body))
  let files = self.editor_render_files
  let key = "cut-" + id
  let output = files.prepare_owned_path(key + ".mp4")
  let result : Json = { "url": "/api/player/cuts/" + id, "duration_ms": total }
  if @fs.exists(output) {
    return result
  }
  let temp = files.prepare_owned_path(key + "-pending.mp4")
  defer @async.protect_from_cancel(() => {
    ignore(files.remove(key + "-pending.mp4"))
    ignore(files.remove(key + ".srt"))
    ignore(files.remove(key + ".ffconcat"))
  })
  let copy = input.mode == Some("copy")
  if copy {
    let base = probe_utility_concat_input(paths[0])
    for i, p in paths {
      let part = input.parts[i]
      let stream = probe_utility_concat_input(p)
      guard stream.video == base.video &&
        stream.audio == base.audio &&
        part.start == 0 &&
        (part.end.to_double() - stream.duration_seconds * 1000).abs() <= 50 else {
        fail(
          "Fast copy needs complete clips with matching video and audio. Choose Precise MP4.",
        )
      }
    }
    ignore(
      files.put_blob(
        key + ".ffconcat",
        @utf8.encode(utility_concat_manifest(paths)),
      ),
    )
    args.clear()
    args.append([
      "-f",
      "concat",
      "-safe",
      "0",
      "-protocol_whitelist",
      "file",
      "-i",
      files.owned_path(key + ".ffconcat"),
    ])
  }
  if input.srt != "" {
    ignore(files.put_blob(key + ".srt", @utf8.encode(input.srt)))
    args.append(["-f", "srt", "-i", files.owned_path(key + ".srt")])
  }
  if copy {
    args.append(["-map", "0:v:0", "-map", "0:a:0?", "-c", "copy"])
  } else {
    filters.push(tracks.to_string() + "concat=n=\{n}:v=1:a=0[v]")
    if audio {
      filters.push(sounds.to_string() + "concat=n=\{n}:v=0:a=1[a]")
    }
    args.append([
      "-filter_complex",
      filters.join(";"),
      "-map",
      "[v]",
      "-c:v",
      "libx264",
      "-preset",
      "veryfast",
      "-pix_fmt",
      "yuv420p",
    ])
    if audio {
      args.append(["-map", "[a]", "-c:a", "aac"])
    }
  }
  if input.srt != "" {
    args.append([
      "-map",
      if copy {
        "1:s:0"
      } else {
        "\{n}:s:0"
      },
      "-c:s",
      "mov_text",
    ])
  }
  player_encode([..args, "-movflags", "+faststart", temp])
  let check = probe_utility_concat_input(temp)
  guard (check.audio is Some(_)) == audio &&
    (check.duration_seconds * 1000 - total.to_double()).abs() < 250.0 else {
    fail(
      "Rendered duration or audio does not match this cut. Check selection boundaries.",
    )
  }
  @fs.rename(temp, output)
  result
}

///|
async fn StudioService::player_operation(
  self : StudioService,
  segments : Array[String],
  body : Bytes,
) -> @host_http.Response {
  let result : Json = try {
    match segments {
      ["api", "player", "source", id, size, offset] =>
        self.stage_player_source(
          id,
          @string.parse_int(size),
          @string.parse_int(offset),
          body,
        )
      ["api", "player", "render"] => self.render_player_cut(body)
      ["api", "player", "tracks"] => self.player_tracks(body)
      ["api", "player", "direct"] => player_direct(body)
      ["api", "player", "story"] => self.render_story(body)
      ["api", "player", "window"] => self.player_window(body)
      ["api", "player", "ahead"] => self.listen_ahead(body)
      ["api", "player", "phrase"] => self.review_phrase(body)
      ["api", "player", "library"] => self.library(body)
      ["api", "player", "index"] => self.index_step(body)
      ["api", "player", "ask"] => player_ask(body)
      ["api", "player", "translate"] => player_translate_line(body)
      _ => return @host_http.not_found()
    }
  } catch {
    e => {
      let message = e.to_string()
      {
        "error": message
        .split(" FAILED: ")
        .last()
        .map(s => s.to_owned())
        .unwrap_or(message),
      }
    }
  }
  @host_http.json_response(200, "OK", result.stringify())
}
