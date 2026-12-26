import {readFileSync, statSync} from "node:fs";

const js = new URL("../_build/js/release/build/cmd/web/web.js", import.meta.url);
export const moduleURL = "data:text/javascript;base64," + readFileSync(js).toString("base64");
export const engine = await import(moduleURL);

export function readTrack(file) {
  const stat = statSync(file);
  if (!stat.isFile() || stat.size > 8388608) throw Error("expected a file up to 8 MiB");
  return new TextDecoder("utf-8", {fatal:true}).decode(readFileSync(file));
}
