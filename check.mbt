///|
/// Validate one interval against the last *maximum* endpoint.
/// Half-open intervals allow exact adjacency. No rounding is applied.
pub fn audit(
  start : Int32,
  finish : Int32,
  high : Int32,
  prev : Int32,
) -> Int32 {
  if start < 0 || finish <= start {
    -1
  } else if prev >= 0 && start < prev {
    -2
  } else if start < high {
    if finish < high {
      finish - start
    } else {
      high - start
    }
  } else {
    0
  }
}

///|
/// Input must be in playback order. Invalid rows never advance the frontier.
pub fn scan(rows : Array[(Int32, Int32)]) -> Array[(Int32, Int32)] {
  let result : Array[(Int32, Int32)] = []
  let mut high = 0
  let mut prev = -1
  let mut owner = -1
  for idx, pair in rows {
    let (s, e) = pair
    let overlap = audit(s, e, high, prev)
    result.push((overlap, if overlap > 0 { owner } else { -1 }))
    if overlap >= 0 {
      prev = s
      if e > high {
        high = e
        owner = idx
      }
    }
  }
  result
}
