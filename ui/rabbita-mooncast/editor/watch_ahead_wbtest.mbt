///|
test "seek before background fill; completed blocks do not repeat" {
  assert_eq(next_block(48205, 62000, [0]), Some(48000))
  assert_eq(next_block(48205, 62000, [0, 48000, 60000]), Some(12000))
  assert_eq(next_block(12000, 12001, [0, 12000]), None)
}

///|
test "cited article round trips back to a narrated scene; overlaps are not counted twice" {
  let film : Film = {
    id: "xxx",
    path: "Night.mp4",
    duration: 12000,
    cover: "",
    look: "",
    copies: 1,
  }
  let e : Evidence = {
    film,
    start: 1200,
    end: 3500,
    words: "The moon",
    kind: "Speech",
    lines: [],
    search: "moon",
  }
  let packet = article_packet({ ..Inquiry::new(), citations: [e], })
  let board = parse_board(packet.stringify())
  assert_eq(board.scenes[0].narration, "The moon")
  assert_true(board.scenes[0].reference.contains("lib-xxx#t=1.2"))
  assert_eq(proposal([e, e], 3).length(), 1)
  assert_eq(proposal([e], 2).length(), 0)
}

///|
test "ignore empty whisper onset tokens without shifting the next word" {
  let words = word_times(
    "1\n00:00:00,000 --> 00:00:00,010\n\n\n2\n00:00:00,010 --> 00:00:00,370\n There\n\n",
    2320,
  )
  assert_eq(words.length(), 1)
  assert_eq(words[0].start, 10)
  assert_eq(words[0].text, "There")
}

///|
test "an in-range citation is insufficient for a factual answer" {
  let words = "The moon is bright tonight. 今晚月亮很亮。"
  assert_true(supports_quote(words, "The Moon."))
  assert_true(supports_quote(words, "月亮"))
  assert_false(supports_quote(words, "Italy"))
  assert_false(supports_quote(words, ""))
}
