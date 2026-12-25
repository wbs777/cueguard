///|
/// Parse 00:00:00,000 through 99:59:59,999. No timezone or floating point.
pub fn time_ms(s : String) -> Int32 {
  if s.length() != 12 {
    return -1
  }
  let mut n = 0
  for i in 0..<12 {
    let b = s.at(i).to_int()
    if i == 2 || i == 5 {
      if b != 58 {
        return -1
      }
    } else if i == 8 {
      if b != 44 {
        return -1
      }
    } else {
      if b < 48 || b > 57 || ((i == 3 || i == 6) && b > 53) {
        return -1
      }
      n = n * 10 + b - 48
    }
  }
  n / 10000000 * 3600000 + n / 100000 % 100 * 60000 + n % 100000
}

///|
/// Error location is one-based; zero indicates a clean parse.
/// No subtitle text is retained and errors don't return partial tracks.
pub fn parse_srt(data : String) -> (Array[(Int32, Int32)], Int32) {
  let rows : Array[(Int32, Int32)] = []
  let mut stage = 0
  let mut line = 0
  let mut start = 0
  let mut finish = 0
  let normalized = data
    .trim_start(chars="\u{feff}")
    .to_owned()
    .replace_all(old="\r\n", new="\n")
    .replace_all(old="\r", new="\n")
  for raw in normalized.split("\n") {
    line += 1
    let s = raw.trim().to_owned()
    if s == "" {
      if stage == 1 || stage == 2 {
        return ([], line)
      }
      stage = 0
    } else if stage == 0 {
      for i in 0..<s.length() {
        let c = s.at(i).to_int()
        if c < 48 || c > 57 {
          return ([], line)
        }
      }
      stage = 1
    } else if stage == 1 {
      guard s.split_once("-->") is Some((a, b)) else { return ([], line) }
      start = time_ms(a.trim().to_owned())
      finish = time_ms(b.trim().to_owned())
      if start < 0 ||
        finish <= start ||
        (rows.length() > 0 && rows[rows.length() - 1].0 > start) {
        return ([], line)
      }
      stage = 2
    } else {
      if s.contains("-->") {
        return ([], line)
      }
      if stage == 2 {
        rows.push((start, finish))
      }
      stage = 3
    }
  }
  if stage == 1 || stage == 2 || rows.length() == 0 {
    return ([], line + 1)
  }
  (rows, 0)
}
