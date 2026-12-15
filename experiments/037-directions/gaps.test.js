"use strict";
const {test} = require("node:test");
const assert = require("node:assert/strict");
const {readFileSync} = require("node:fs");
const {join} = require("node:path");
const {polygon,bound} = require("../../docs/blog/between-the-marks/gaps.js");
const {reference} = require("./gaps.cjs");

const read = file => readFileSync(join(__dirname,"../..",file));
const book = "papers/six-in-space/";
const note = "docs/blog/between-the-marks/";
const sum = row => row.reduce((x,y) => x+y,0);

test("the two PDFs and the paper's marked incidence table agree with the note", () => {
  assert.deepEqual(read(book+"paper.pdf"),read(note+"paper.pdf"));
  const {marks} = reference();
  assert.equal(marks.length,21);
  assert.equal(marks[0].length,156);
  assert.ok(marks.every(row => sum(row)===48));
  assert.ok(marks[0].every((_,j) => marks.some(row => row[j])));
  const {original} = polygon();
  assert.deepEqual(original,marks);
});

test("moving one copy through or past each crossing changes only that hit", () => {
  const {marks,gaps} = reference();
  const {inspect} = polygon();
  for (let i=1; i<=3; i++) {
    const {moved,variants} = gaps[i-1];
    for (const stage of [0,1,2]) {
      const r = inspect(i,stage);
      assert.equal(r.moved,moved);
      assert.deepEqual(r.table,marks);
      assert.equal(r.exact,21);
      assert.equal(r.answers,3276);
      assert.equal(r.changed,0);
      assert.equal(r.ties,stage ? 0 : 2);
      assert.deepEqual(r.atX,variants[stage]);
      assert.equal(sum(r.atX),stage ? 47 : 48);
      assert.equal(r.xHits,sum(r.atX));
      const w = i===2 ? 2 : 1;
      assert.deepEqual(r.blocks,[8-w,16,8+w-(stage?1:0),16,0]);
      const expected = [...variants[0]];
      if (stage) expected[moved]=0;
      assert.deepEqual(r.atX,expected);
    }
  }
  assert.throws(() => inspect(0,1),RangeError);
  assert.throws(() => inspect(2,3),RangeError);
});

test("the paper's simplified formula at all 128 levels and the first crossing of five", () => {
  for (let i=1; i<=128; i++) {
    const l = BigInt(i);
    const {depth,forced,ratio,beatsFive} = bound(i);
    const denom = l*l+16n*l+4n;
    const numer = 3n*(denom+l*l);
    assert.equal(depth,denom << (l-1n));
    assert.equal(forced,numer << (l-1n));
    assert.equal(denom*forced,numer*depth);
    assert.equal(beatsFive,i>=33);
    assert.match(ratio,/^[3-5]\.\d{3}$/);
    const diff = BigInt(ratio.replace(".",""))*denom-1000n*numer;
    assert.ok(-denom < 2n*diff && 2n*diff <= denom);
  }
  for (const x of [0,1.5,129,NaN]) assert.throws(()=>bound(x),RangeError);
});

test("adding groups moves the threshold while the number of levels stays fixed", () => {
  for (let i=1; i<=128; i++) for (const more of [2,3]) {
    const {depth,forced,beatsFive,equal} = bound(i,more);
    const l=BigInt(i), b=l+BigInt(more), h=2n**(l-1n);
    const gap=h*((l-28n)*b-4n*l-8n);
    assert.equal(forced-5n*depth,gap);
    assert.equal(equal,gap===0n);
    assert.equal(beatsFive,gap>0n);
  }
  assert.ok(bound(32,2).equal);
  assert.ok(bound(32,3).beatsFive);
  assert.throws(()=>bound(32,20),RangeError);
});
