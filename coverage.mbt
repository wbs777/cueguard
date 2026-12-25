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
  let out = []
  let mut head = 0
  for row in src {
    let (s, e) = row
    while head < track.length() && track[head].1 + delta <= s {
      head += 1
    }
    let mut k = head
    let mut total = 0
    while k < track.length() && track[k].0 + delta < e {
      let a = track[k].0 + delta
      let b = track[k].1 + delta
      let left = if a > s { a } else { s }
      let right = if b < e { b } else { e }
      total += right - left
      k += 1
    }
    out.push(total)
  }
  Some(out)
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
    guard coverage(a, b, shift) is Some(ms) else { return None }
    let mut sum = 0
    for x in ms {
      sum += x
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
