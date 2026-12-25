///|
fn main {
  let a = "1\n00:00:00,000 --> 00:00:01,000\n你好\n\n2\n00:00:02,000 --> 00:00:03,000\n再见"
  let b = "1\n00:00:00,400 --> 00:00:00,900\nHello\n\n2\n00:00:00,900 --> 00:00:01,400\nthere"
  println(@cueguard.estimate(a, b))
  println(@cueguard.report(a, b, -400))
}
