///|
/// TSV uses source cue positions, not possibly unreliable SRT sequence IDs.
/// The rows never contain input text. Coverage is temporal, not semantic.
pub fn report(original : String, translation : String, delta : Int32) -> String {
  let (src, err) = parse_track(original)
  if err > 0 {
    return "ERROR\tsource\tline=\{err}"
  }
  let (dst, err2) = parse_track(translation)
  if err2 > 0 {
    return "ERROR\ttarget\tline=\{err2}"
  }
  if src.length() > 10000 || dst.length() > 10000 {
    return "ERROR\tcue_limit"
  }
  guard coverage(src, dst, delta) is Some(hits) else { return "ERROR\tshift" }
  let text = StringBuilder()
  text.write_string("cue\tstart_ms\tend_ms\tcovered_ms\tgap_ms\tstatus\n")
  for i, row in src {
    let (a, b) = row
    let gap = b - a - hits[i]
    let status = if hits[i] == 0 {
      "missing"
    } else if gap > 0 {
      "partial"
    } else {
      "covered"
    }
    text.write_string("\{i+1}\t\{a}\t\{b}\t\{hits[i]}\t\{gap}\t\{status}\n")
  }
  text.to_string()
}

///|
/// Evaluate shifts from -2000 to +2000ms at 100ms steps.
/// Show ties, a no-match condition, and the baseline score.
pub fn estimate(original : String, translation : String) -> String {
  let (a, e) = parse_track(original)
  let (b, f) = parse_track(translation)
  if e > 0 || f > 0 || a.length() > 10000 || b.length() > 10000 {
    return "invalid input"
  }
  let steps = []
  for i in 0..<41 {
    steps.push((i - 20) * 100)
  }
  guard offsets(a, b, steps) is Some((choices, best)) else {
    return "invalid input"
  }
  guard offsets(a, b, [0]) is Some((_, base)) else { return "invalid input" }
  if choices.is_empty() {
    return "no match"
  }
  if choices.length() > 1 {
    return "ambiguous: \{choices.length()} shifts, best=\{best} ms, baseline=\{base} ms"
  }
  "target shift=\{choices[0]} ms, best=\{best} ms, baseline=\{base} ms"
}
