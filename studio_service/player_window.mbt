///|
#derive(FromJson)
priv struct SpeechWindow {
  source : String
  start : Int32
  end : Int32
  engine : String
  target : String
}

///|
async fn StudioService::player_window(
  self : StudioService,
  body : Bytes,
) -> Json {
  let w : SpeechWindow = @json.from_json(@json.parse(@utf8.decode(body)))
  guard w.start >= 0 &&
    w.end > w.start &&
    w.end <= 86400000 &&
    w.end - w.start <= 8000 &&
    player_translation_language(w.target) is Some(language) else {
    fail("Invalid source window or language.")
  }
  guard local_caption_slots.try_acquire() else {
    fail("Local speech model is busy. Pause live captions and resume.")
  }
  defer local_caption_slots.release()
  let path = self.player_path(w.source)
  let (text, translation) = match w.engine {
    "whisper" | "whisper-local" => {
      guard @fs.exists(local_caption_model()) else {
        fail("Install a Whisper model or import a transcript.")
      }
      let (text, _) = self.recognize_window(
        path,
        w.source,
        w.start,
        w.end - w.start,
        false,
      )
      (
        text,
        if w.engine == "whisper-local" {
          local_player_translation(text, language)
        } else {
          translate_player_text(text, language)
        },
      )
    }
    "qwen" => {
      let key = "speech-" + @async.now().to_string() + ".wav"
      let wav = self.editor_render_files.prepare_owned_path(key)
      defer @async.protect_from_cancel(() => {
        ignore(self.editor_render_files.remove(key))
      })
      player_encode([
        "-ss",
        seconds_text(w.start),
        "-protocol_whitelist",
        "file",
        "-i",
        path,
        "-t",
        seconds_text(w.end - w.start),
        "-vn",
        "-ac",
        "1",
        "-ar",
        "16000",
        "-c:a",
        "pcm_s16le",
        wav,
      ])
      recognize_player_wav(wav, language)
    }
    _ => fail("Choose Whisper or Qwen.")
  }
  {
    "start": w.start,
    "end": w.end,
    "text": text.trim().to_owned(),
    "translation": translation,
  }
}
