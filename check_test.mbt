///|
test "nested cues keep the enclosing owner" {
  debug_inspect(
    @cueguard.scan([(0, 8000), (1000, 2000), (3000, 4500), (8000, 9000)]),
    content="[(0, -1), (1000, 0), (1500, 0), (0, -1)]",
  )
}

///|
test "nonpositive time and out-of-order input are isolated" {
  debug_inspect(
    @cueguard.scan([(-1, 9999), (10, 20), (9, 999), (15, 15), (20, 22)]),
    content="[(-1, -1), (0, -1), (-2, -1), (-1, -1), (0, -1)]",
  )
}

///|
test "maximum moves and ties" {
  debug_inspect(
    @cueguard.scan([(0, 200), (100, 300), (120, 300), (299, 301)]),
    content="[(0, -1), (100, 0), (180, 1), (1, 1)]",
  )
}

///|
test "empty input" {
  debug_inspect(@cueguard.scan([]), content="[]")
}
