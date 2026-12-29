///|
test "seek before background fill; completed blocks do not repeat" {
  assert_eq(next_block(48205, 62000, [0]), Some(48000))
  assert_eq(next_block(48205, 62000, [0, 48000, 60000]), Some(12000))
  assert_eq(next_block(12000, 12001, [0, 12000]), None)
}
