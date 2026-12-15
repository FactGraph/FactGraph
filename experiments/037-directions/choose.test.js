"use strict";

const {test} = require("node:test");
const assert = require("node:assert/strict");
const {readFileSync} = require("node:fs");
const {join} = require("node:path");
const {readTriples, separate, dots, lines, strip} =
  require("../../docs/blog/beyond-four-rays/choose.js");

const post = "docs/blog/beyond-four-rays/";
const paper = "papers/beyond-four/";
const get = name => readFileSync(join(__dirname,"../..",name));
const html = get(post+"index.html").toString();

test("the activity uses the paper's points, directions and PDF", () => {
  for (const name of ["points.csv","tests.csv","paper.pdf"]) {
    assert.deepEqual(get(post+name),get(paper+name));
  }
  assert.throws(() => readTriples("x,y,z\n1.1,2,3",1), /integer/);
  assert.throws(() => readTriples("x,y,z\n1,2,3",2), /list/);
});

test("every choice has exactly 309 partners, all 932 survivors strictly separated", () => {
  const read = name => get(paper+name+".csv").toString();
  const points = readTriples(read("points"),1242);
  const tests = readTriples(read("tests"),363);
  const ref = s => s.trim().split("\n").slice(1).map(row => row.split(",").map(BigInt));
  const expected = ref(read("points"));
  const directions = ref(read("tests"));
  const matrix = directions.map(([x,y,z]) =>
    expected.map(([a,b,c]) => x*a+y*b+z*c));
  for (const row of matrix) {
    assert.equal(row.filter(v => v > 0n).length,310);
    assert.ok(row.every(v => v !== 0n));
  }

  for (let id=1; id<=1242; id++) {
    const {test, w, taken, left, removed, best} = separate(points,tests,id);
    const index = matrix.findIndex(row => row[id-1] > 0n);
    assert.equal(test,index+1);
    assert.deepEqual(w,directions[index]);
    const scores = matrix[index];
    assert.equal(scores[id-1],removed);
    assert.equal(new Set([id,...taken,...left]).size,1242);
    assert.equal(taken.length,309);
    assert.equal(left.length,932);
    assert.ok(taken.every(p => scores[p-1] > 0n));
    assert.ok(left.every(p => scores[p-1] < 0n));
    assert.equal(best,left.map(p => scores[p-1]).reduce((a,b) => a>b?a:b));
  }
  const first = separate(points,tests,2);
  assert.deepEqual(first.w,[1n,0n,0n]);
  assert.equal(first.best,-27n);
  assert.ok(html.includes('id="remaining" d="'+dots(first.left)+'"'));
  assert.ok(html.includes('id="selected" d="'+dots(first.taken)+'"'));
  assert.throws(()=>separate(points,tests,0),/no such/);
  assert.throws(()=>separate(points,tests,1243),/no such/);
  const bad = points.slice();
  bad[0] = [0n,0n,0n];
  assert.throws(()=>separate(bad,tests,2),/boundary/);
});

test("at the crossing all thirteen clustered chords hit and the first eight even chords miss", () => {
  for (const even of [false,true]) {
    const hits = [];
    lines(even).forEach(({u,z,hit,top,bottom},j) => {
      const i = j+1;
      const v = even ? i/14 : 1-4**(-i);
      assert.equal(u,v);
      assert.ok(Math.abs(z - v*(4-v)) < 1e-12);
      const k = BigInt(i);
      const p = even ? k*(56n-k) : 3n*16n**k-2n*4n**k-1n;
      assert.equal(top,p);
      assert.equal(bottom,even?196n:16n**k);
      assert.equal(hit, !even || i>8);
      assert.equal(hit, z>2);
      if (hit) hits.push(i);
    });
    assert.equal(297+hits.length, even ? 302 : 310);
  }
  assert.equal(strip(false,1).z,39/16);
  assert.equal(strip(true,8).z,2-2/49);
  assert.equal(strip(true,9).z,423/196);
});
