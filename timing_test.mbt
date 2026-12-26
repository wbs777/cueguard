///|
test "flash and overlap can coexist, a nested cue does not own the next pause" {
  let s = "WEBVTT\n\n00:00.000 --> 00:02.000\nsecret\n\n00:01.000 --> 00:01.100\nX\n\n00:02.040 --> 00:03.000\nY"
  let t = @cueguard.timing_report(s, 500, 80)
  assert_true(t.contains("2\t1000\t1100\tshort_duration\t100\t-"))
  assert_true(t.contains("2\t1000\t1100\toverlap\t100\t1"))
  assert_true(t.contains("3\t2040\t3000\tshort_pause\t40\t1"))
  assert_false(t.contains("secret"))
  assert_false(@cueguard.timing_report(s, 100, 40).contains("short"))
}

///|
test "adjacency is not a positive pause" {
  let s = "WEBVTT\n\n00:00.000 --> 00:01.000\nA\n\n00:01.000 --> 00:02.000\nB"
  assert_eq(
    @cueguard.timing_report(s, 0, 200),
    "cue\tstart_ms\tend_ms\tissue\tvalue_ms\trelated_cue\n",
  )
  assert_eq(@cueguard.timing_report(s, -1, 0), "ERROR\tthreshold")
}
