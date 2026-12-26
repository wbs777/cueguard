///|
test "compare SRT and VTT with identifier, NOTE and placement" {
  let a = "1\n00:00:01,000 --> 00:00:02,000\nA"
  let b = "\u{feff}WEBVTT title\r\n\r\nNOTE comment\r\nmetadata\r\n\r\nid\r\n00:01.000 --> 00:00:02.000 align:start\r\nB"
  assert_eq(@cueguard.report(a, b, 0), @cueguard.report(a, a, 0))
  assert_eq(@cueguard.estimate(b, a), @cueguard.estimate(a, a))
  assert_eq(@cueguard.gap_report(a, b, 0), @cueguard.gap_report(a, a, 0))
}

///|
test "VTT invalid time, missing separator and truncated cue" {
  let a = "WEBVTT\n\n00:01.000 --> 00:02.000\ntext"
  assert_eq(@cueguard.parse_track(a).1, 0)
  assert_eq(@cueguard.parse_track(a + "\n00:03.000 --> 00:04.000").1, 5)
  assert_eq(@cueguard.parse_track(a + "\n\n00:03.000 --> 00:04.000").1, 7)
  assert_eq(@cueguard.parse_track("WEBVTT\n\n00:60.000 --> 01:01.000\nT").1, 3)
  assert_eq(@cueguard.parse_track("WEBVTT\n\n00:01,000 --> 00:02.000\nT").1, 3)
}
