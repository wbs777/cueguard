///|
test "merge nested cues and retain a target that spans multiple islands" {
  debug_inspect(
    @cueguard.gaps([(0, 4), (2, 5), (8, 12)], [(0, 1), (2, 8)], 1),
    content="Some([(0, 1), (2, 3), (9, 12)])",
  )
  debug_inspect(
    @cueguard.gaps([(0, 1)], [(0, 1)], -1),
    content="Some([(0, 1)])",
  )
  assert_true(@cueguard.gaps([(3, 2)], [], 0) is None)
}

///|
test "reverse gaps use the original target clock" {
  let a = "1\n00:00:00,000 --> 00:00:01,000\nA"
  let b = "1\n00:00:00,000 --> 00:00:01,200\nB"
  assert_eq(
    @cueguard.gap_report(a, b, 200),
    "only_in\tstart_ms\tend_ms\tduration_ms\nsource\t0\t200\t200\ntarget\t800\t1200\t400\n",
  )
}
