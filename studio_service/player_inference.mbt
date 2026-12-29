///|
// Deployment policy belongs to the host, not to a media file or browser request.
fn suite_endpoint(port : String?) -> String? raise {
  guard port is Some(raw) else { return None }
  let n = @string.parse_int(raw) catch { _ => 0 }
  guard n >= 1 && n <= 65535 && n.to_string() == raw else {
    fail("Set MOONSUITE_LUNAFLUX_PORT to a local port number.")
  }
  Some("http://127.0.0.1:" + raw)
}

///|
fn suite_url() -> String? raise {
  suite_endpoint(@env.get_env_var("MOONSUITE_LUNAFLUX_PORT"))
}

///|
fn inference_name() -> String {
  if @env.get_env_var("MOONSUITE_LUNAFLUX_PORT") is Some(_) ||
    @env.get_env_var("MOONCAST_LUNAFLUX_URL") is Some(_) {
    "LunaFlux"
  } else {
    "Local Qwen3-VL"
  }
}

///|
fn chat_request(
  model : String,
  instruction : String,
  text : String,
  jpeg : String,
) -> Json {
  let user : Json = if jpeg == "" {
    Json(text)
  } else {
    [
      { "type": "text", "text": text },
      {
        "type": "image_url",
        "image_url": { "url": Json("data:image/jpeg;base64," + jpeg) },
      },
    ]
  }
  {
    "model": model,
    "stream": false,
    "temperature": 0,
    "max_tokens": 900,
    "messages": [
      { "role": "system", "content": instruction },
      { "role": "user", "content": user },
    ],
  }
}

///|
fn model_object(reply : String) -> Json raise {
  let clean = reply.trim().to_owned()
  let start = clean.find("{").unwrap_or(0)
  let end = clean.rev_find("}").unwrap_or(clean.length() - 1)
  guard end >= start else { fail("Empty model reply.") }
  @json.parse(clean[start:end + 1])
}

///|
async fn inference(
  instruction : String,
  text : String,
  jpeg~ : String = "",
) -> Json {
  let args = ["-H", "Content-Type: application/json"]
  let (url, model) = match
    (suite_url(), @env.get_env_var("MOONCAST_LUNAFLUX_URL")) {
    (Some(base), _) => (base, if jpeg == "" { "chat" } else { "vision" })
    (None, Some(base)) => {
      guard @env.get_env_var("MOONCAST_LUNAFLUX_MODEL") is Some(id) &&
        !id.is_blank() else {
        fail("Set MOONCAST_LUNAFLUX_MODEL.")
      }
      guard base.has_prefix("https://") ||
        base.has_prefix("http://127.0.0.1:") ||
        base.has_prefix("http://localhost:") else {
        fail("Use HTTPS or a local LunaFlux tunnel.")
      }
      if @env.get_env_var("MOONCAST_LUNAFLUX_HEADERS") is Some(file) {
        args.push("-H")
        args.push("@" + file)
      }
      (base, id)
    }
    (None, None) => ("http://127.0.0.1:18733", "mooncast-vision")
  }
  let body = chat_request(model, instruction, text, jpeg).stringify()
  guard @utf8.encode(body).length() < 115000 else {
    fail("Select a smaller excerpt or frame.")
  }
  let result = player_model_call(
    [..args, "--data-binary", body, url + "/v1/chat/completions"],
    inference_name(),
    seconds=120,
  )
  guard result
    is {
      "choices": [{ "message": { "content": String(reply), .. }, .. }, ..],
      ..
    } else {
    fail("Missing inference reply.")
  }
  model_object(reply)
}

///|
async fn StudioService::review_phrase(
  self : StudioService,
  body : Bytes,
) -> Json {
  let input = @json.parse(@utf8.decode(body))
  let w : ListenRequest = @json.from_json(input)
  guard w.start >= 0 &&
    w.end > w.start &&
    w.end - w.start <= 8000 &&
    w.end <= 86400000 &&
    input
    is {
      "action": String(action),
      "text": String(text),
      "context": String(context),
      ..
    } else {
    fail("Select one phrase.")
  }
  if action == "words" {
    let (_, srt) = self.recognize_window(
      self.player_path(w.source),
      w.source,
      w.start,
      w.end - w.start,
      false,
      words=true,
    )
    return { "srt": srt }
  }
  let candidate = match action {
    "correct" => {
      let value = inference(
        "Correct only likely recognition errors in the current phrase using adjacent lines. Preserve language. No inventions. Return only JSON {\"text\":\"corrected phrase\"}.",
        Json({ "phrase": text, "context": context }).stringify(),
      )
      guard value is { "text": String(t), .. } else {
        fail("Missing suggestion.")
      }
      t
    }
    "retry" => self.listen_line(w, w.start, w.end)
    _ => text
  }
  guard !candidate.is_blank() else { fail("No words recognized.") }
  {
    "text": candidate,
    "translation": self.cached_translation(candidate, w.engine, w.target),
  }
}
