///|
fn vtt_time(s : String) -> Int32 {
  if s.contains(",") || !s.contains(".") {
    return -1
  }
  let full = if s.length() == 9 { "00:" + s } else { s }
  time_ms(full.replace_all(old=".", new=","))
}

///|
/// Timing subset of WebVTT. Keep source line numbers, skip NOTE blocks,
/// accept optional identifiers and ignore positioning after the end time.
pub fn parse_track(data : String) -> (Array[(Int32, Int32)], Int32) {
  let input = data.trim_start(chars="\u{feff}").to_owned()
  if !input.has_prefix("WEBVTT") {
    return parse_srt(data)
  }
  let rows : Array[(Int32, Int32)] = []
  let mut line = 0
  let mut state = 0
  let mut start = 0
  let mut finish = 0
  let normalized = input
    .replace_all(old="\r\n", new="\n")
    .replace_all(old="\r", new="\n")
  for raw in normalized.split("\n") {
    line += 1
    let s = raw.trim().to_owned().replace_all(old="\t", new=" ")
    if line == 1 {
      if (s != "WEBVTT" && !s.has_prefix("WEBVTT ")) || s.contains("-->") {
        return ([], 1)
      }
    } else if s == "" {
      if state == 2 || state == 3 {
        return ([], line)
      }
      state = 1
    } else if state == 0 {
      return ([], line)
    } else if state == 5 {
      continue
    } else if state == 1 && (s == "NOTE" || s.has_prefix("NOTE ")) {
      state = 5
    } else if state == 1 && !s.contains("-->") {
      state = 2
    } else if state == 1 || state == 2 {
      guard s.split_once(" --> ") is Some((a, b)) else { return ([], line) }
      if b.contains("-->") {
        return ([], line)
      }
      let right = b.trim().to_owned()
      let end = match right.split_once(" ") {
        Some((stamp, _)) => stamp.to_owned()
        None => right
      }
      start = vtt_time(a.trim().to_owned())
      finish = vtt_time(end)
      if start < 0 ||
        finish <= start ||
        (!rows.is_empty() && rows[rows.length() - 1].0 > start) {
        return ([], line)
      }
      state = 3
    } else {
      if s.contains("-->") {
        return ([], line)
      }
      if state == 3 {
        rows.push((start, finish))
      }
      state = 4
    }
  }
  if rows.is_empty() || state == 2 || state == 3 {
    return ([], line + 1)
  }
  (rows, 0)
}
