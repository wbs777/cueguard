///|
test "strict clock and boundaries" {
  assert_eq(@cueguard.time_ms("01:02:03,456"), 3723456)
  assert_eq(@cueguard.time_ms("99:59:59,999"), 359999999)
  for
    bad in [
      "1:02:03,456", "00:60:00,000", "00:00:60,000", "00:00:01.000", "00:00:0x,000",
    ] {
    assert_eq(@cueguard.time_ms(bad), -1)
  }
}

///|
test "BOM CRLF multiline, no trailing separator" {
  let (a, line) = @cueguard.parse_srt(
    "\u{feff}5\r\n00:00:01,000 --> 00:00:02,000\r\n你好\r\n🙂\r\n\r\n6\r\n00:00:02,001 --> 00:00:02,021\r\nx",
  )
  assert_eq(line, 0)
  debug_inspect(a, content="[(1000, 2000), (2001, 2021)]")
}

///|
test "invalid input never returns a partial report" {
  for
    bad in [
      "", "1\nbad\nhello", "1\n00:00:02,000 --> 00:00:01,000\nhi", "1\n00:00:01,000 --> 00:00:02,000\n",
      "1\n00:00:01,000 --> 00:00:02,000\nx\n\n2\n00:00:00,000 --> 00:00:01,000\ny",
    ] {
    let (a, err) = @cueguard.parse_srt(bad)
    assert_true(a.is_empty() && err > 0)
  }
}

///|
test "split, merged, nested and partial coverage" {
  let a = [(0, 100), (10, 20), (100, 180), (180, 200)]
  let b = [(0, 12), (12, 120), (15, 18), (80, 135), (145, 180)]
  debug_inspect(@cueguard.coverage(a, b, 0), content="Some([100, 10, 70, 0])")
  debug_inspect(@cueguard.coverage(a, [], 0), content="Some([0, 0, 0, 0])")
}

///|
test "bad intervals rejected" {
  assert_true(@cueguard.coverage([(1, 1)], [], 0) is None)
  assert_true(@cueguard.coverage([], [(1, 2), (0, 3)], 0) is None)
  assert_true(@cueguard.coverage([], [], 2147483647) is None)
}

///|
test "ties, zero evidence and negative shifts" {
  debug_inspect(
    @cueguard.offsets([(0, 100)], [(0, 200)], [-100, 0, 0, 100]),
    content="Some(([-100, 0], 100))",
  )
  debug_inspect(
    @cueguard.offsets([(0, 100)], [(300, 500)], [0]),
    content="Some(([], 0))",
  )
  debug_inspect(
    @cueguard.offsets([(0, 100)], [(300, 400)], [-300, 0]),
    content="Some(([-300], 100))",
  )
}

///|
test "report stays text-free and offset direction is explicit" {
  let s = "1\n00:00:00,000 --> 00:00:01,000\nprivate"
  let t = "1\n00:00:00,400 --> 00:00:01,400\nsecret"
  let r = @cueguard.report(s, t, 0)
  assert_true(r.contains("600\t400\tpartial"))
  assert_false(r.contains("private") || r.contains("secret"))
  assert_true(@cueguard.estimate(s, t).contains("target shift=-400 ms"))
  assert_true(@cueguard.report(s, t, -400).contains("1000\t0\tcovered"))
  assert_true(@cueguard.report(s, "bad", 0).contains("ERROR\ttarget"))
}

///|
test "exhaustive small timelines against occupancy oracle" {
  for mask in 0..<256 {
    let track = []
    for i in 0..<8 {
      if ((mask >> i) & 1) == 1 {
        track.push((i, i + 1))
      }
    }
    for delta in -2..<3 {
      let a = []
      for start in 0..<8 {
        for finish in (start + 1)..<9 {
          a.push((start, finish))
        }
      }
      guard @cueguard.coverage(a, track, delta) is Some(out) else {
        fail("unexpected rejection")
      }
      for k, cue in a {
        let mut total = 0
        for t in cue.0..<cue.1 {
          let b = t - delta
          if b >= 0 && b < 8 && ((mask >> b) & 1) == 1 {
            total += 1
          }
        }
        assert_eq(out[k], total)
      }
    }
  }
}
