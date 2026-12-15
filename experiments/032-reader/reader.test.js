"use strict";
const test = require("node:test");
const assert = require("node:assert/strict");
const { readFileSync } = require("node:fs");
const { join } = require("node:path");
const { gzipSync } = require("node:zlib");

const root = join(__dirname, "../../docs/try");
const { read } = require(join(root, "reader.js"));
const bytes = readFileSync(join(root, "reader.wasm"));
const program = new WebAssembly.Module(bytes);
const example = readFileSync(join(root, "depot.graph"), "utf8");
const all = example.replace(/^without .*$/m, "");
const names = [...all.matchAll(/^(?:observation|assumption) \| (.+)$/gm)].map(m => m[1]);

test("one local module with a bounded text input", () => {
  assert.deepEqual(WebAssembly.Module.imports(program), []);
  assert.ok(gzipSync(bytes).length < 1_000_000);
  assert.match(read(program, "#".repeat(16 * 1024 + 1)).error, /16 KiB/);
  assert.match(read(program, "声".repeat(6000)).error, /16 KiB/);
  assert.match(read(program, "claim | X\n".repeat(97)).error, /96 statements/);
  const many = Array.from({length:13}, (_,i) => "observation | o" + i);
  assert.match(read(program, many.join("\n")).error, /12 observations/);
  assert.match(read(program, "observation | X").error, /claim/);
  assert.match(read(program, "claim | X\n# gap\nsupport | X | Y").error, /^3: .*Y/);
  assert.match(read(program, "claim | X\nwithout | X").error, /^2: /);
  assert.equal(read(program, "claim | 早い").reading.snapshot.claims[0].name, "早い");
});

function status(a, b) {
  if (a) return b ? "contested" : "supported";
  return b ? "refuted" : "open";
}

test("the clock and the witness under every combination of seven choices", () => {
  assert.equal(names.length, 7);
  // Independently compute the answers without using a graph or a list of supports.
  for (let mask = 0; mask < 128; mask++) {
    const flags = names.map((_, i) => Boolean(mask & 1 << i));
    const [a,b,c,log,guard,utc,local] = flags;
    const said = a || b || c;
    const early = (said && guard) || (log && local);
    const late = log && utc;
    const text = all + names.flatMap((n,i) => flags[i] ? [] : ["without | " + n]).join("\n");
    const r = read(program, text).reading;
    assert.deepEqual(r.snapshot.leaves.map(l => l.in), flags);
    assert.deepEqual(r.snapshot.claims.map(c => c.status),
      [status(early, late), status(late, early), said ? "supported" : "open"]);
    assert.equal(r.snapshot.conflicts.length, Number(utc && local) + Number(early && late));
    assert.equal(r.snapshot.claims[0].support.length,
      Number(log && local) + (guard ? flags.slice(0,3).filter(Boolean).length : 0));
    assert.equal(r.opposites[r.snapshot.claims[0].name], r.snapshot.claims[1].name);
  }
});

test("new dependency, unchanged settings", () => {
  const original = example + "\nwithout | " + names[4];
  const shared = original.replaceAll(" | Gate log at 21:04 ;", " | Gate log at 21:04 ; " + names[4] + " ;");
  const states = t => read(program,t).reading.snapshot.claims.map(c => c.status);
  assert.deepEqual(states(original), ["refuted","supported","supported"]);
  assert.deepEqual(states(shared), ["open","open","supported"]);
});

test("a citation loop needs a source, and a task can reopen", () => {
  const source = [
    "observation | Log","claim | A","claim | B","task | Verify",
    "support | A | B","support | B | A","support | Verify | A",
  ].join("\n");
  const statuses = t => read(program,t).reading.snapshot.claims.map(r => r.status);
  const withLog = source + "\nsupport | A | Log";
  assert.deepEqual(statuses(source), ["open","open","open"]);
  assert.deepEqual(statuses(withLog), ["supported","supported","closed"]);
  assert.deepEqual(statuses(withLog + "\nwithout | Log"), statuses(source));
});
