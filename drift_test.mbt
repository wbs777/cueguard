///|
test "different offsets across edits and silent window exclusion" {
  let a = "WEBVTT\n\n00:01.000 --> 00:02.000\nA\n\n00:22.000 --> 00:23.000\nB"
  let b = "WEBVTT\n\n00:01.300 --> 00:02.300\nX\n\n00:21.500 --> 00:22.500\nY"
  assert_eq(
    @cueguard.drift_report(a, b, 10000),
    "window_start_ms\tsource_ms\tbaseline_ms\tbest_ms\tshift_ms\tstatus\n0\t1000\t700\t1000\t-300\tunique\n20000\t1000\t500\t1000\t500\tunique\n",
  )
}

///|
test "split long cues, preserve ties and distinguish no signal" {
  let a = "WEBVTT\n\n00:09.000 --> 00:21.000\nA"
  let b = "WEBVTT\n\n00:09.000 --> 00:11.000\nX"
  let t = @cueguard.drift_report(a, b, 10000)
  assert_true(t.contains("0\t1000\t1000\t1000\t-\tambiguous"))
  assert_true(t.contains("10000\t10000\t1000\t2000\t-\tambiguous"))
  assert_true(t.contains("20000\t1000\t0\t0\t-\tno_match"))
  assert_eq(@cueguard.drift_report(a, b, 1), "ERROR\twindow")
}
