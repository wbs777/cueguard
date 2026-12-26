import {readdirSync} from "node:fs";
import {join} from "node:path";
import {engine, readTrack} from "./core.mjs";

function list(dir) {
  const map = new Map();
  for (const item of readdirSync(dir,{withFileTypes:true})) {
    if (!item.isFile() || !/\.(srt|vtt)$/i.test(item.name)) continue;
    const stem = item.name.slice(0,-4);
    if (!map.has(stem)) map.set(stem,[]);
    map.get(stem).push(join(dir,item.name));
  }
  return map;
}

function inspect(left, right) {
  if (left?.length > 1 || right?.length > 1) return ["ambiguous_name"];
  if (!left) return ["no_source"];
  if (!right) return ["no_target"];
  let a,b;
  try { a = readTrack(left[0]); } catch { return ["source_read_error"]; }
  try { b = readTrack(right[0]); } catch { return ["target_read_error"]; }
  const tsv = engine.gaps(a,b,0);
  if (tsv.startsWith("ERROR")) return [tsv.split("\t").slice(1).join("_")];
  let source = 0, target = 0;
  for (const row of tsv.trimEnd().split("\n").slice(1)) {
    const [side,,,ms] = row.split("\t");
    if (side === "source") source += Number(ms);
    else target += Number(ms);
  }
  return [source + target ? "review" : "aligned",source,target];
}

try {
  if (process.argv.length !== 4) throw Error("batch.mjs source_dir target_dir");
  const a = list(process.argv[2]), b = list(process.argv[3]);
  const names = [...new Set([...a.keys(),...b.keys()])].sort();
  if (!names.length) throw Error("no subtitles found");
  console.log("stem_json\tstatus\tsource_only_ms\ttarget_only_ms");
  let status = 0;
  for (const stem of names) {
    const [state,x="",y=""] = inspect(a.get(stem),b.get(stem));
    if (state === "review") status = Math.max(status,1);
    else if (state !== "aligned") status = 2;
    console.log([JSON.stringify(stem),state,x,y].join("\t"));
  }
  process.exitCode = status;
} catch (error) {
  console.error(error.message);
  process.exitCode = 2;
}
