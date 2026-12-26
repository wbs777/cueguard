///|
/// Return disjoint regions on the first track's own clock without a match.
pub fn gaps(
  src : Array[(Int32, Int32)],
  dst : Array[(Int32, Int32)],
  delta : Int32,
) -> Array[(Int32, Int32)]? {
  if delta < -359999999 || delta > 359999999 {
    return None
  }
  guard compact(src) is Some(a) else { return None }
  guard compact(dst) is Some(b) else { return None }
  let missing = []
  let mut i = 0
  for span in a {
    let (s, e) = span
    let mut cursor = s
    while i < b.length() && b[i].0 + delta < e {
      let left = b[i].0 + delta
      let right = b[i].1 + delta
      if left > cursor {
        missing.push((cursor, left))
      }
      if right > cursor {
        cursor = right
      }
      if right >= e {
        break
      }
      i += 1
    }
    if cursor < e {
      missing.push((cursor, e))
    }
  }
  Some(missing)
}

///|
/// Preserve native clocks in both directions for seeking in either input.
pub fn gap_report(
  original : String,
  translation : String,
  delta : Int32,
) -> String {
  let (a, err) = parse_track(original)
  if err != 0 {
    return "ERROR\tsource\tline=\{err}"
  }
  let (b, err2) = parse_track(translation)
  if err2 != 0 {
    return "ERROR\ttarget\tline=\{err2}"
  }
  if a.length() > 10000 || b.length() > 10000 {
    return "ERROR\tcue_limit"
  }
  guard gaps(a, b, delta) is Some(x) else { return "ERROR\tshift" }
  guard gaps(b, a, -delta) is Some(y) else { return "ERROR\tshift" }
  let text = StringBuilder()
  text.write_string("only_in\tstart_ms\tend_ms\tduration_ms\n")
  for pair in [("source", x), ("target", y)] {
    for span in pair.1 {
      let (s, e) = span
      text.write_string("\{pair.0}\t\{s}\t\{e}\t\{e-s}\n")
    }
  }
  text.to_string()
}
