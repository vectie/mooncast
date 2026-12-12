///|
async test "opt-in speech window decodes the selected local file and returns text" {
  guard @env.get_env_var("MOONCAST_LOCAL_CAPTION_TEST_AUDIO") is Some(path) else {
    return
  }
  let service = StudioService::new(
    "/tmp/mooncast-speech-window-" + @async.now().to_string(),
  )
  let bytes = @fs.read_file(path).binary()
  let id = sha256_text(@crypto.bytes_to_hex_string(@crypto.sha256(bytes)))
  ignore(service.stage_player_source(id, bytes.length(), 0, bytes))
  let body : Json = {
    "source": id,
    "engine": "whisper",
    "start": 0,
    "end": 8000,
    "target": "off",
  }
  let result = service.player_window(@utf8.encode(body.stringify()))
  guard result is { "text": String(text), .. } && !text.is_blank() else {
    fail("Expected recognized speech")
  }
  if @env.get_env_var("MOONCAST_LOCAL_CAPTION_TEST_EXPECT_SOURCE")
    is Some(expected) {
    assert_true(text.to_lower().contains(expected.to_lower()))
  }
}
