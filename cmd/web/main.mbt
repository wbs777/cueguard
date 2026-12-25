///|
#export_name("report")
pub fn web_report(a : String, b : String, shift : Int32) -> String {
  @cueguard.report(a, b, shift)
}

///|
#export_name("estimate")
pub fn web_estimate(a : String, b : String) -> String {
  @cueguard.estimate(a, b)
}
