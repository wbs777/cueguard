///|
test "dense nested cues revisit the same 10000 islands without a quadratic scan" {
  let a = []
  let b = []
  for i in 0..<10000 {
    a.push((i, 40000 - i))
    b.push((10000 + 2 * i, 10001 + 2 * i))
  }
  guard @cueguard.coverage(a, b, 0) is Some(hits) else {
    fail("valid dense tracks rejected")
  }
  assert_eq(hits.length(), 10000)
  for hit in hits {
    assert_eq(hit, 10000)
  }
  debug_inspect(
    @cueguard.offsets(a, b, [0, 359999999, -359999999]),
    content="Some(([0], 10000))",
  )
}
