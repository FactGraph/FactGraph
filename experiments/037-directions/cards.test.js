"use strict";

const {readFileSync} = require("node:fs");
const {join} = require("node:path");
const {test} = require("node:test");
const assert = require("node:assert/strict");
const {cards, recipes, coefficients, explain} = require("../../docs/blog/take-away-any-two/cards.js");

function* subsets(n, source = [...cards.keys()]) {
  if (n === 0) yield [];
  else {
    for (const [i, first] of source.entries()) {
      for (const rest of subsets(n-1, source.slice(i+1))) yield [first, ...rest];
    }
  }
}

test("the sixteen distinct cards on page 11", () => {
  assert.equal(new Set([...cards.values()].map(String)).size, 16);
  for (const [name, vector] of cards) {
    const unit = name.startsWith("A");
    assert.equal(vector.indexOf(unit ? 1 : 2)+1, Number(name[1]));
    if (!unit) assert.equal(vector.indexOf(-1)+1, Number(name[2]));
    assert.deepEqual([...vector].sort((x, y) => x-y), unit ? [0,0,0,1] : [-4,-4,-1,2]);
  }
  assert.equal(recipes.length, 6);
  assert.equal(new Set(recipes.map(r => r.slice().sort().join())).size, 6);
  assert.deepEqual(coefficients, [9,9,1,1]);
});

test("each available row gives the target after any two or fewer removals", () => {
  let cases = 0;
  for (const n of [0, 1, 2]) {
    for (const out of subsets(n)) {
      const {count} = explain(out);
      const used = new Set();
      for (let i = 0; i < count; i++) {
        const {use, sum} = explain(out, i);
        assert.ok(use.every(name => !out.includes(name)));
        assert.deepEqual(sum, [1,1,1,1]);
        assert.deepEqual(use.map(n => n[0]), ["A","A","B","B"]);
        assert.equal(new Set(use).size, 4);
        used.add(use.join());
      }
      assert.ok(count > 0);
      assert.equal(used.size, count);
      if (n === 2) cases++;
    }
  }
  assert.equal(cases, 120);
  assert.deepEqual(explain(["A1","B12"], 0).use, ["A2","A4","B13","B31"]);
  assert.deepEqual(explain(["A1","B12"], 1).use, ["A2","A3","B14","B41"]);
});

test("every triple has a surviving row or a strict separation from every remaining card", () => {
  const defeats = new Map([...cards.keys()].map(id => [id, 0]));
  let triples = 0, threeUnits = 0, twoUnits = 0;
  for (const out of subsets(3)) {
    triples++;
    const result = explain(out);
    assert.deepEqual(explain(out.slice().reverse()), result);
    if (result.count) {
      assert.deepEqual(result.sum, [1,1,1,1]);
      assert.ok(result.use.every(name => !out.includes(name)));
      continue;
    }
    for (const name of out) defeats.set(name, defeats.get(name)+1);
    const {score, target, best, values} = result;
    assert.equal(target, 3);
    assert.equal(best, 0);
    assert.equal(score.reduce((x,y) => x+y), target);
    assert.equal(values.length, 16);
    for (const [name, v] of cards) {
      const total = v[0]*score[0] + v[1]*score[1] + v[2]*score[2] + v[3]*score[3];
      assert.equal(new Map(values).get(name), total);
      assert.equal(20*total > target, out.includes(name));
    }
    const b = out.filter(x => x[0] === "B");
    if (!b.length) threeUnits++;
    else {
      twoUnits++;
      assert.deepEqual(out.slice().sort(), ["A"+b[0][1], "A"+b[0][2], b[0]].sort());
    }
  }
  assert.deepEqual([triples, threeUnits, twoUnits], [560, 4, 12]);
  // Every possible first omission has a defeating reply. For a B it's unique.
  for (const [name, number] of defeats) assert.equal(number, name[0] === "A" ? 9 : 1);
});

test("the downloadable PDF matches the preprint and the table follows the formula", () => {
  const site = join(__dirname, "../../docs/blog/take-away-any-two");
  const paper = join(__dirname, "../../papers/two-deletions");
  assert.deepEqual(readFileSync(join(site, "paper.pdf")), readFileSync(join(paper, "paper.pdf")));
  const source = readFileSync(join(site, "index.html"), "utf8");
  const table = source.split('<table class="answers"')[1].split("</table>")[0];
  const entries = [...table.matchAll(/<td>(\d+)<\/td>/g)].map(m => Number(m[1]));
  assert.equal(entries.length, 12);
  for (const d of [1,2,3,4,5,6]) {
    const s = Math.floor((d+2)/3), p = d+2-s;
    assert.equal(entries[d-1], d);
    assert.equal(entries[5+d], Math.max(3*(d+1), p+s*p*(p-1)/2));
  }
});
