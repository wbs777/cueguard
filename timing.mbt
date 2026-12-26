///|
/// List actionable timing warnings. A zero threshold turns off that rule.
/// A short pause is measured against the entire preceding union.
pub fn timing_report(
  data : String,
  min_duration : Int32,
  min_pause : Int32,
) -> String {
  if min_duration < 0 || min_pause < 0 {
    return "ERROR\tthreshold"
  }
  let (rows, err) = parse_track(data)
  if err > 0 {
    return "ERROR\tsource\tline=\{err}"
  }
  if rows.length() > 10000 {
    return "ERROR\tcue_limit"
  }
  let overlaps = scan(rows)
  let out = StringBuilder()
  out.write_string("cue\tstart_ms\tend_ms\tissue\tvalue_ms\trelated_cue\n")
  let mut high = 0
  let mut owner = 0
  for i, span in rows {
    let (s, e) = span
    let (overlap, other) = overlaps[i]
    if e - s < min_duration {
      out.write_string("\{i+1}\t\{s}\t\{e}\tshort_duration\t\{e-s}\t-\n")
    }
    if overlap > 0 {
      out.write_string("\{i+1}\t\{s}\t\{e}\toverlap\t\{overlap}\t\{other+1}\n")
    } else if i > 0 && s > high && s - high < min_pause {
      out.write_string("\{i+1}\t\{s}\t\{e}\tshort_pause\t\{s-high}\t\{owner}\n")
    }
    if e > high {
      high = e
      owner = i + 1
    }
  }
  out.to_string()
}
