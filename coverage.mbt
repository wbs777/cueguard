///|
/// Union a sorted track before measuring coverage. Reject bad intervals
/// instead of silently counting them as missing translations.
fn compact(rows : Array[(Int32, Int32)]) -> Array[(Int32, Int32)]? {
  let out : Array[(Int32, Int32)] = []
  let mut last = -1
  for pair in rows {
    let (a, b) = pair
    if a < 0 || b <= a || b > 359999999 || a < last {
      return None
    }
    last = a
    let i = out.length() - 1
    if i >= 0 && out[i].1 >= a {
      if b > out[i].1 {
        out[i] = (out[i].0, b)
      }
    } else {
      out.push(pair)
    }
  }
  Some(out)
}

///|
/// Return covered milliseconds for every source cue after shifting the
/// reference timeline by delta. Negative shifted starts are clipped at zero
/// by the intersection, never written to a file.
pub fn coverage(
  src : Array[(Int32, Int32)],
  dst : Array[(Int32, Int32)],
  delta : Int32,
) -> Array[Int32]? {
  if delta < -359999999 || delta > 359999999 {
    return None
  }
  guard compact(src) is Some(_) else { return None }
  guard compact(dst) is Some(track) else { return None }
  let prefix = [0]
  for i, span in track {
    prefix.push(prefix[i] + span.1 - span.0)
  }
  let out = []
  for row in src {
    out.push(
      covered_before(track, prefix, row.1 - delta) -
      covered_before(track, prefix, row.0 - delta),
    )
  }
  Some(out)
}

///|
/// Locate the first span ending strictly after t. Earlier spans are complete.
fn covered_before(
  track : Array[(Int32, Int32)],
  prefix : Array[Int32],
  t : Int32,
) -> Int32 {
  let mut lo = 0
  let mut hi = track.length()
  while lo < hi {
    let mid = lo + (hi - lo) / 2
    if track[mid].1 <= t {
      lo = mid + 1
    } else {
      hi = mid
    }
  }
  if lo < track.length() && track[lo].0 < t {
    prefix[lo] + t - track[lo].0
  } else {
    prefix[lo]
  }
}

///|
/// Score candidate shifts by the duration of the intersection of the two
/// timeline unions. Return every best shift, never break ties silently.
pub fn offsets(
  src : Array[(Int32, Int32)],
  dst : Array[(Int32, Int32)],
  candidates : Array[Int32],
) -> (Array[Int32], Int32)? {
  guard compact(src) is Some(a) else { return None }
  guard compact(dst) is Some(b) else { return None }
  if a.is_empty() || b.is_empty() || candidates.is_empty() {
    return None
  }
  let mut best = 0
  let mut choices = []
  for shift in candidates {
    if shift < -359999999 || shift > 359999999 {
      return None
    }
    let mut sum = 0
    let mut i = 0
    let mut j = 0
    while i < a.length() && j < b.length() {
      let (s, e) = a[i]
      let (u, v) = b[j]
      let l = if s > u + shift { s } else { u + shift }
      let r = if e < v + shift { e } else { v + shift }
      if r > l {
        sum += r - l
      }
      if e <= v + shift {
        i += 1
      }
      if e >= v + shift {
        j += 1
      }
    }
    if sum > best {
      choices = [shift]
      best = sum
    } else if sum == best && sum > 0 && !choices.contains(shift) {
      choices.push(shift)
    }
  }
  Some((choices, best))
}
