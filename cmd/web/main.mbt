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

///|
#export_name("gaps")
pub fn web_gaps(a : String, b : String, shift : Int32) -> String {
  @cueguard.gap_report(a, b, shift)
}

///|
#export_name("timing")
pub fn web_timing(a : String, duration : Int32, pause : Int32) -> String {
  @cueguard.timing_report(a, duration, pause)
}

///|
#export_name("drift")
pub fn web_drift(a : String, b : String, window : Int32) -> String {
  @cueguard.drift_report(a, b, window)
}
