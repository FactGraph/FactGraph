"use strict";

const {test} = require("node:test");
const assert = require("node:assert/strict");
const {readFileSync} = require("node:fs");
const {join} = require("node:path");
const base = join(__dirname, "../../docs/blog/the-missing-pair");
const {choose, fullTeams, ordersOf, winner} = require(join(base, "pairs.js"));
const html = readFileSync(join(base, "index.html"), "utf8");
const teams = [...html.matchAll(/<div class="team[ "][\s\S]*?<\/div>/g)].map(row =>
  [...row[0].matchAll(/class="player[^"]*">([A-Z])</g)].map(found => found[1]).join(""));
const pairs = ["AB", "AC", "AD", "BC", "BD", "CD"];
const names = "ABCDEFGHIJKLMNOP";

test("the printed teams are the six long sides on page 2", () => {
  assert.equal(teams.length, 6);
  assert.equal([...new Set(teams.join(""))].sort().join(""), names);
  teams.forEach((team, i) => {
    assert.equal(new Set(team).size, 4);
    assert.equal(team.length, 4);
    assert.equal(team.slice(0, 2), pairs[5 - i]);
    assert.equal(team.slice(2), names.slice(4 + 2*i, 6 + 2*i));
  });
});

test("all 120 absences leave a full team, and each row is necessary", () => {
  const tally = {};
  let attempts = 0;
  for (let i = 0; i < names.length; i++) {
    for (const b of names.slice(i + 1)) {
      const out = [names[i], b];
      const remain = fullTeams(teams, out);
      const expected = teams.map((_, j) => j + 1).filter(j =>
        ![...teams[j - 1]].some(x => out.includes(x)));
      assert.deepEqual(remain, expected);
      assert.deepEqual(fullTeams(teams, [b, names[i]]), expected);
      assert.ok(remain.length > 0);
      if (remain.length === 1) assert.equal(pairs[remain[0] - 1], out.join(""));
      tally[remain.length] = (tally[remain.length] || 0) + 1;
      attempts++;
    }
  }
  assert.equal(attempts, 120);
  assert.deepEqual(tally, {1:6, 2:24, 3:24, 4:60, 5:6});
  pairs.forEach((ab, i) => {
    assert.deepEqual(fullTeams(teams, [...ab]), [i+1]);
    assert.equal(fullTeams(teams.filter((_, j) => j !== i), [...ab]).length, 0);
  });
});

test("a second tap restores a player and a third pick displaces the oldest", () => {
  assert.deepEqual(choose(["A", "B"], "A"), ["B"]);
  assert.deepEqual(choose(["A", "B"], "D"), ["B", "D"]);
  assert.deepEqual(choose(["B"], "B"), []);
});

test("each order has exactly the team whose two regulars arrive last", () => {
  const orders = ordersOf("ABCD");
  assert.equal(orders.length, 24);
  assert.equal(new Set(orders).size, 24);
  for (let removed = -1; removed < 6; removed++) {
    let unused = 0;
    for (const order of orders) {
      assert.equal([...order].sort().join(""), "ABCD");
      const index = teams.findIndex(t => t.includes(order[2]) && t.includes(order[3]));
      const found = winner(teams, pairs, order, removed);
      assert.equal(found, index === removed ? -1 : index);
      if (found < 0) unused++;
    }
    assert.equal(unused, removed < 0 ? 0 : 4);
  }
});

test("two missing exchanges can use one order, even with unrelated letters", () => {
  const list = ["B", "A"], codes = ["AC", "BC"];
  for (const order of ordersOf("ABC")) {
    const expected = order[2] === "C" ? -1 : order[2] === "B" ? 0 : 1;
    assert.equal(winner(list, codes, "E" + order + "D", -1), expected);
  }
});

test("the exact example agrees with the kernel-checked numbers and the downloadable PDF", () => {
  const paper = join(__dirname, "../../papers/set-pairs");
  const lean = readFileSync(join(paper, "lean/Threshold.lean"), "utf8");
  const n = 40000n, s = (n+2n)/3n, p = n+2n-s;
  const size = p + s*p*(p-1n)/2n;
  assert.ok(lean.includes("lower 40000 2 = " + size));
  assert.ok(html.includes(size.toLocaleString("en-US")));
  const cutoff = lean.match(/sphereCutoff 2 = (\d+)/)[1];
  assert.equal(Number(cutoff).toExponential(2), "9.26e+27");
  assert.ok(html.includes("9.26 × 10<sup>27</sup>"));
  assert.deepEqual(readFileSync(join(base, "paper.pdf")), readFileSync(join(paper, "paper.pdf")));
});
