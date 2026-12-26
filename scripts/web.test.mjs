import {test} from "node:test";
import {strict as assert} from "node:assert";
import {readFileSync} from "node:fs";

test("offline bundle changes modes and discards stale local reads",async t=>{
  const html = readFileSync("dist/cueguard.html","utf8");
  const el = Object.fromEntries([...html.matchAll(/ id="(\w+)"/g)].map(([,id])=>[id,{click(){this.onclick()}}]));
  for (const [,id,data] of html.matchAll(/<textarea id="(\w+)"[^>]*>([\s\S]*?)<\/textarea>/g)) el[id].value=data;
  el.mode.value="report";
  el.ms.valueAsNumber=0;
  globalThis.document={getElementById:id=>el[id]};
  t.after(()=>{delete globalThis.document});
  const script = html.match(/<script type="module">([\s\S]+?)<\/script>/)[1];
  await import("data:text/javascript;base64,"+Buffer.from(script).toString("base64"));
  assert.match(el.out.textContent,/missing/);
  for (const [mode,header] of [["gaps","only_in"],["drift","window_start_ms"],["timing","cue"]]) {
    el.mode.value=mode;
    el.mode.onchange();
    assert.equal(el.save.disabled,true);
    el.run.click();
    assert.ok(el.out.textContent.startsWith(header));
  }
  assert.ok(el.target.hidden);
  const bytes = new TextEncoder().encode("WEBVTT\n\n00:00.000 --> 00:00.300\nX");
  el.srcFile.files=[{size:bytes.length,arrayBuffer:async()=>bytes.buffer}];
  await el.srcFile.onchange();
  el.run.click();
  assert.match(el.out.textContent,/short_duration/);
  const pending = el.srcFile.onchange();
  el.src.value="edited";
  el.src.oninput();
  await pending;
  assert.equal(el.src.value,"edited");
  el.srcFile.files=[{size:8388609}];
  await el.srcFile.onchange();
  assert.equal(el.save.disabled,true);
  assert.match(el.note.textContent,/导入失败/);
});
