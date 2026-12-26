import {test} from "node:test";
import {strict as assert} from "node:assert";
import {mkdtempSync, rmSync, writeFileSync} from "node:fs";
import {tmpdir} from "node:os";
import {join} from "node:path";
import {spawnSync} from "node:child_process";

test("CLI reads mixed formats and rejects invalid arguments and encodings", t => {
  const dir = mkdtempSync(join(tmpdir(),"cueguard-"));
  t.after(() => rmSync(dir,{recursive:true,force:true}));
  const a = join(dir,"a.srt"), b = join(dir,"b.vtt");
  writeFileSync(a,"1\n00:00:00,000 --> 00:00:01,000\nsecret");
  writeFileSync(b,"WEBVTT\n\n00:00.300 --> 00:01.300\nX");
  const run = (...args) => spawnSync(process.execPath,["scripts/check.mjs",...args],{encoding:"utf8"});
  for (const args of [["report",a,b,"-300"],["gaps",a,b],["drift",a,b],["timing",a,"1200"]]) {
    const r = run(...args);
    assert.equal(r.status,0,r.stderr.slice(-200));
    assert.doesNotMatch(r.stdout,/secret/);
    assert.match(r.stdout,/1000/);
  }
  assert.equal(run("report",a,b,"4294967296").status,2);
  writeFileSync(b,Buffer.from([255]));
  assert.equal(run("report",a,b).status,2);
  writeFileSync(b,"broken");
  const r = run("gaps",a,b);
  assert.equal(r.status,2);
  assert.equal(r.stdout,"");
  assert.match(r.stderr,/target\tline=1/);
});
