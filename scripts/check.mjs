import {engine, readTrack} from "./core.mjs";

const usage = "check.mjs (report|gaps) source target [shift_ms] | drift source target [window_ms] | timing track [min_duration_ms] [min_pause_ms]";
function number(s, min = 0) {
  if (!/^-?\d+$/.test(s) || +s < min || +s > 359999999) throw Error("invalid millisecond argument");
  return +s;
}

function run([mode, a, b, c, ...extra]) {
  if (extra.length || !a) throw Error(usage);
  if (mode === "timing") return engine.timing(readTrack(a), number(b ?? "500"), number(c ?? "80"));
  if (!b || !["report", "gaps", "drift"].includes(mode)) throw Error(usage);
  const param = mode === "drift" ? number(c ?? "60000", 10000) : number(c ?? "0", -359999999);
  return engine[mode](readTrack(a), readTrack(b), param);
}
try {
  const tsv = run(process.argv.slice(2));
  if (tsv.startsWith("ERROR")) throw Error(tsv);
  process.stdout.write(tsv);
} catch (err) {
  console.error(err.message);
  process.exitCode = 2;
}
