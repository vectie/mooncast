///|
test "speech starts after leading silence and excludes trailing silence" {
  let data = Bytes::makei(640 * 80, i => {
    if i >= 640 * 10 && i < 640 * 27 {
      1
    } else {
      0
    }
  })
  assert_eq(voice_spans(data), [(200, 540)])
  assert_eq(voice_spans(Bytes::make(640 * 30, 0)), [])
}

///|
test "LunaFlux chat: bind multimedia to the user and decode JSON suggestions" {
  let packet = chat_request(
    "MiniCPM-V-4.7-35B-A3B", "system", "Describe", "abcd",
  )
  assert_true(
    packet
    is {
      "messages": [
        _,
        {
          "content": [
            _,
            {
              "type": "image_url",
              "image_url": { "url": "data:image/jpeg;base64,abcd", .. },
              ..
            },
          ],
          ..
        },
      ],
      ..
    },
  )
  assert_true(
    model_object("Answer:\n{\"text\":\"字幕\"}") is { "text": "字幕", .. },
  )
}
