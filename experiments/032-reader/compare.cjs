// Compare the published WebAssembly artifact and the current native library.
"use strict";
const assert = require("node:assert/strict");
const { readFileSync, writeFileSync, mkdtempSync, rmSync } = require("node:fs");
const { execFileSync, spawnSync } = require("node:child_process");
const { tmpdir } = require("node:os");
const { join } = require("node:path");
const root = join(__dirname, "../..");
const site = join(root, "docs/try");
const { read } = require(join(site, "reader.js"));
const program = new WebAssembly.Module(readFileSync(join(site, "reader.wasm")));
const runner = process.env.FACTGRAPH_REHEARSAL_GRAPH || join(root, "target/release/examples/rehearsal_graph");
const source = readFileSync(join(site, "depot.graph"), "utf8").replace(/^without .*$/m, "");
const names = [...source.matchAll(/^(?:observation|assumption) \| (.+)$/gm)].map(m => m[1]);
const dir = mkdtempSync(join(tmpdir(), "factgraph-"));
const file = join(dir, "in.graph");
let count = 0;
function compare(doc) {
  writeFileSync(file, doc);
  const cli = JSON.parse(execFileSync(runner, [file,"--reading-json"], { encoding:"utf8" }));
  const { reading, error } = read(program, doc);
  assert.equal(error, undefined);
  assert.deepEqual(reading, cli);
  count++;
}

try {
  assert.equal(names.length, 7);
  for (let mask = 0; mask < 128; mask++) {
    const doc = source + names.flatMap((n,i) => mask & 1 << i ? [] : ["without | " + n]).join("\n");
    compare(doc);
    compare(doc.replaceAll(" | Gate log at 21:04 ;", " | Gate log at 21:04 ; " + names[4] + " ;"));
  }
  compare("observation | α\nclaim | β\nclaim | γ\nsupport | γ | β\nsupport | β | γ\nsupport | γ | α");
  for (const args of [["--json"], ["--reading-json", "--missing", "β"]]) {
    const bad = spawnSync(runner, [file, ...args], { encoding: "utf8" });
    assert.equal(bad.status, 1);
    assert.match(bad.stderr, /--reading-json/);
  }
  console.log(`Compared ${count} complete readings with the native library.`);
} finally {
  rmSync(dir, { recursive: true });
}
