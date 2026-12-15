"use strict";
const {readFileSync} = require("node:fs");
const {join} = require("node:path");
const {test} = require("node:test");
const assert = require("node:assert/strict");
const {balance, checkArc, tests, extras} = require("../../docs/blog/forty-points/crossings.js");

function* erased(budget, rays = 4) {
  if (!rays) yield [];
  else for (let count = 0; count <= budget; count++) {
    for (const rest of erased(budget - count, rays - 1)) yield [count, ...rest];
  }
}

test("every distribution of up to ten erasures across the four rays", () => {
  let cases = 0;
  const failures = [];
  for (const counts of erased(10)) {
    cases++;
    const {empty, step, weights, product, sum} = balance(counts);
    assert.equal(empty, counts.indexOf(10));
    if (empty >= 0) {
      assert.equal(step, undefined);
      failures.push(empty);
      continue;
    }
    assert.deepEqual(step, counts.map(n => n + 1));
    assert.equal(weights.length, 4);
    assert.ok(weights.every(w => Number.isInteger(w) && w > 0));
    assert.equal(sum, weights.reduce((a, b) => a+b));
    const sizes = step.map((s, i) => weights[i]*s);
    // The three coordinates after adding the fourth ray (-1,-1,-1).
    assert.deepEqual(sizes.slice(0,3).map(n => n-sizes[3]), [0,0,0]);
    assert.equal(product, sizes[3]);
    for (let f = 2; f <= Math.min(...weights); f++) {
      assert.ok(weights.some(w => w % f !== 0));
    }
  }
  assert.equal(cases, 1001);
  assert.deepEqual(failures.sort(), [0,1,2,3]);
  assert.deepEqual(balance([9,0,0,0]).weights, [1,10,10,10]);
});

function paper() {
  const read = path => readFileSync(join(__dirname, "../..", path));
  const dir = "papers/three-dimensions/";
  assert.deepEqual(read(dir+"paper.pdf"), read("docs/blog/forty-points/paper.pdf"));
  const table = read(dir+"paper.tex").toString().match(/^15 +y +([^\n]+)\n([\s\S]*?)^16 +y /m);
  assert.ok(table, "missing first list on page 9");
  const rows = table[2].trim().split(/\s+/);
  let copies;
  const list = [];
  for (const entry of rows) {
    if (/^[123]$/.test(entry)) copies = Number(entry);
    else {
      assert.match(entry, /^[0-9A-E]{4}$/);
      const vertices = Array.from(entry, c => parseInt(c, 15));
      assert.ok(vertices.every((v, j) => j === 0 || vertices[j-1] < v));
      list.push({code: entry, copies, corners: vertices});
    }
  }
  return {list, y: table[1].trim().split(/\s+/).map(Number)};
}

// Two of four corners in one consecutive stretch suffice. The first two
// encountered are adjacent in cyclic order, hence on different diagonals.
function passes(list, start, length) {
  const arc = new Set(Array.from({length}, (_, i) => (start+i) % 15));
  return list.map(t => t.corners.filter(i => arc.has(i)).length >= 2);
}

test("all 225 start and length choices against the printed tests and allowances", () => {
  const {list, y} = paper();
  assert.deepEqual(y, extras);
  assert.deepEqual(list, tests);
  assert.equal(new Set(list.map(t => t.code)).size, 63);
  assert.equal(list.reduce((s, t) => s+t.copies, 0), 79);
  let tight = 0;
  for (let start = 0; start < 15; start++) {
    for (let length = 1; length <= 15; length++) {
      const r = checkArc(start, length);
      const expected = passes(list, start, length);
      assert.deepEqual(r.pass, expected);
      assert.equal(r.passed, list.reduce((n, t, i) => n + (expected[i] ? t.copies : 0), 0));
      const bonus = length === 1 ? 0 : y.concat(y).slice(start, start+length).reduce((a,b)=>a+b);
      assert.equal(r.allowance, 6*(length-1) + bonus);
      assert.equal(r.spare, r.allowance - r.passed);
      const saving = start === 0 && length === 10 ? 9 : 0;
      assert.ok(r.spare >= saving);
      if (r.spare === saving) tight++;
    }
  }
  assert.equal(tight, 137);
  assert.deepEqual([0,1].map(i => {
    const {passed, allowance, spare} = checkArc(i,10);
    return [passed, allowance, spare];
  }), [[59,68,9],[65,66,1]]);
  assert.equal(6*(150-41) + 9*y.reduce((a,b)=>a+b) - 9, 789);
});

test("permuting tests preserves the count but moving one endpoint can break it", () => {
  const {list} = paper();
  const bill = qs => passes(qs, 2, 5).reduce((sum, yes, i) => sum+(yes ? qs[i].copies : 0), 0);
  const r = checkArc(2,5);
  assert.equal(bill(list.slice().reverse()), r.allowance);
  assert.equal(r.allowance, 30);
  assert.equal(list[0].code, "0127");
  list[0].corners[3] = 6;
  assert.equal(bill(list), 31);
});
