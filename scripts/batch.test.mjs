import {test} from "node:test";
import {strict as assert} from "node:assert";
import {mkdtempSync, mkdirSync, rmSync, writeFileSync} from "node:fs";
import {tmpdir} from "node:os";
import {join} from "node:path";
import {spawnSync} from "node:child_process";

test("batch keeps good rows alongside ambiguities, unmatched files and errors", t => {
  const dir = mkdtempSync(join(tmpdir(),"batch-"));
  t.after(() => rmSync(dir,{recursive:true,force:true}));
  const a = join(dir,"a"), b = join(dir,"b");
  mkdirSync(a); mkdirSync(b);
  const run = () => spawnSync(process.execPath,["scripts/batch.mjs",a,b],{encoding:"utf8"});
  const s = "1\n00:00:00,000 --> 00:00:01,000\nprivate";
  const v = "WEBVTT\n\n00:00.000 --> 00:01.000\nprivate";
  const put = (dir,name,data) => writeFileSync(join(dir,name),data);
  assert.equal(run().status,2);
  put(a,"=X.srt",s); put(b,"=X.VTT",v);
  assert.equal(run().status,0);
  put(a,"episode.srt",s); put(b,"episode.vtt",v.replace("01.000","00.800"));
  assert.equal(run().status,1);
  put(a,"broken.srt","bad"); put(b,"broken.vtt",v);
  put(a,"duplicate.srt",s); put(a,"duplicate.vtt",v); put(b,"duplicate.vtt",v);
  put(a,"alone.srt",s); put(b,"orphan.vtt",v);
  const r = run();
  assert.equal(r.status,2);
  for (const row of ['"=X"\taligned\t0\t0','"episode"\treview\t200\t0',
      '"broken"\tsource_line=1','"duplicate"\tambiguous_name','"alone"\tno_target','"orphan"\tno_source']) {
    assert.ok(r.stdout.includes(row),row);
  }
  assert.doesNotMatch(r.stdout,/private/);
});
