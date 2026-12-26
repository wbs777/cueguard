///|
/// Split the source union at fixed clock boundaries. The target stays whole:
/// a shifted cue may cross into a window from either side of it.
pub fn drift_report(
  original : String,
  translation : String,
  window_ms : Int32,
) -> String {
  if window_ms < 10000 || window_ms > 359999999 {
    return "ERROR\twindow"
  }
  let (a, x) = parse_track(original)
  let (b, y) = parse_track(translation)
  if x != 0 {
    return "ERROR\tsource\tline=\{x}"
  }
  if y != 0 {
    return "ERROR\ttarget\tline=\{y}"
  }
  if a.length() > 10000 || b.length() > 10000 {
    return "ERROR\tcue_limit"
  }
  guard compact(a) is Some(src) else { return "ERROR\tsource" }
  guard compact(b) is Some(dst) else { return "ERROR\ttarget" }
  let prefix = [0]
  for i, span in dst {
    prefix.push(prefix[i] + span.1 - span.0)
  }
  let out = StringBuilder()
  out.write_string(
    "window_start_ms\tsource_ms\tbaseline_ms\tbest_ms\tshift_ms\tstatus\n",
  )
  let mut idx = 0
  while idx < src.length() {
    let mut start = src[idx].0 / window_ms * window_ms
    while idx < src.length() && src[idx].0 < start + window_ms {
      let end = start + window_ms
      let scores = Array::make(41, 0)
      let mut duration = 0
      while idx < src.length() && src[idx].0 < end {
        let (u, v) = src[idx]
        let left = if u < start { start } else { u }
        let right = if v > end { end } else { v }
        duration += right - left
        for k in 0..<41 {
          let d = (k - 20) * 100
          scores[k] += covered_before(dst, prefix, right - d) -
            covered_before(dst, prefix, left - d)
        }
        if v > end {
          break
        }
        idx += 1
      }
      let mut best = 0
      let mut ties = 0
      let mut shift = 0
      for i, value in scores {
        if value > best {
          best = value
          ties = 1
          shift = (i - 20) * 100
        } else if value == best {
          ties += 1
        }
      }
      let result = if best == 0 {
        "-\tno_match"
      } else if ties > 1 {
        "-\tambiguous"
      } else {
        "\{shift}\tunique"
      }
      out.write_string(
        "\{start}\t\{duration}\t\{scores[20]}\t\{best}\t\{result}\n",
      )
      start = end
    }
  }
  out.to_string()
}
