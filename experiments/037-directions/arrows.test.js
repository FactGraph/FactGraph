"use strict";

const { test } = require("node:test");
const assert = require("node:assert/strict");
const { execFileSync } = require("node:child_process");
const { readFileSync } = require("node:fs");
const { join } = require("node:path");
const page = join(__dirname, "../../docs/blog/which-arrow-can-you-spare");
const { construction, remove, tryDirection } = require(join(page, "arrows.js"));
const rows = construction();
const article = readFileSync(join(page, "index.html"), "utf8");

test("arrows 1–92 follow the Python list, down to the coefficient signs", () => {
  const printed = execFileSync("python3", ["-B", join(__dirname, "vectors.py"), "9", "8", "3", "--list"],
    {encoding: "utf8"});
  const vectors = printed.trim().split("\n").map(line => line.split(" ").map(Number));
  assert.equal(vectors.length, 92);
  assert.deepEqual(rows.map(row => row.coefficients), vectors);
});

test("every removal leaves just two positive dot products on the stated plane", () => {
  const witnesses = new Set();
  for (let i = 1; i <= 92; ++i) {
    const {direction, scores, remaining} = remove(rows, i);
    assert.deepEqual([...direction].sort(), [0,0,0,0,0,0,1,1,2]);
    const twice = direction.indexOf(2);
    const [x, y] = direction.flatMap((value, j) => value === 1 ? [j] : []);
    const expected = rows.map(({coefficients:v}) => v[x] + v[y] + 2 * v[twice]);
    assert.deepEqual(scores, expected);
    assert.ok(expected[i-1] > 0);
    assert.deepEqual(expected.flatMap((value, j) => value > 0 && j+1 !== i ? [j+1] : []), remaining);
    assert.equal(remaining.length, 2);
    if (i > 8) witnesses.add(direction.join());
  }
  assert.equal(witnesses.size, 84);
});

test("arrow 11 has the worked scores and exact zeros never count", () => {
  const {direction, scores, remaining} = remove(rows, 11);
  assert.deepEqual(direction, [1,1,0,0,0,0,0,0,2]);
  assert.deepEqual(remaining, [1,2]);
  assert.deepEqual(scores.slice(8, 11), [0,0,4]);
  assert.ok(scores.slice(11).every(s => s <= 0));
  assert.ok(article.includes("(" + direction.join(", ") + ")"));
  assert.ok(article.includes("−1 − 1 + 6 = 4"));
  const wrong = [...rows];
  wrong[10] = {...rows[10], coefficients: rows[10].coefficients.map(x => -x)};
  assert.throws(() => remove(wrong, 11), /three hits/);
});

test("readers get the same PDF as the one next to the source and Lean files", () => {
  const paper = readFileSync(join(__dirname, "../../papers/positive-k-bases/paper.pdf"));
  assert.equal(paper.subarray(0, 5).toString(), "%PDF-");
  assert.deepEqual(readFileSync(join(page, "paper.pdf")), paper);
  for (const link of ["paper.pdf", "paper.pdf#page=3", "paper.pdf#page=4", "paper.pdf#page=8"]) {
    assert.ok(article.includes('href="' + link + '"'), link);
  }
});

test("a reader can try either side, exact ties and the zero-vector exception", () => {
  const z = tryDirection(rows, "1, 1, 0, 0, 0, 0, 0, 0, 2");
  assert.deepEqual(z, {hits:[1,2,11], zero:20, negative:69});
  assert.deepEqual(tryDirection(rows, "499 499 0 0 0 0 0 0 998"), z);
  const front = tryDirection(rows, "0 0 0 0 0 0 0 0 1");
  const back = tryDirection(rows, "0,0 0 0,0 0 0 0 −1");
  assert.equal(front.hits.length, 28);
  assert.equal(back.hits.length, 56);
  assert.equal(new Set([...front.hits, ...back.hits]).size, 84);
  assert.match(tryDirection(rows, "0 0 0 0 0 0 0 0 -0").error, /zero vector/);
  for (const input of ["1,,0,0,0,0,0,0,1", "0 0 0 1", "0 1 2 3 4 5 6 7 8 9",
                       "0 1 2 3 4 5 6 7 .5", "0 1 2 3 4 5 6 7 1000"]) {
    assert.ok(tryDirection(rows, input).error, input);
  }
});

test("the note keeps the first paper’s bounds separate from the team count", () => {
  const source = name => readFileSync(join(__dirname, "../../papers/positive-k-bases", name), "utf8");
  const n = 9, k = 3, p = 8;
  const pairs = m => m * (m-1) / 2;
  const low = p + (n - p + 2) * pairs(p);
  const N = n + 2*(k-1);
  const affine = Math.max(...Array.from({length:N+1}, (_, x) => x * pairs(N-x)));
  const high = affine + n*k;
  assert.equal(low, rows.length);
  const [original, update] = article.split('<p id="team-bound">');
  assert.ok(original.includes("first paper put the nine-dimensional maximum between " +
    low + " and " + high + "."));
  const teams = Math.max(...Array.from({length:n+3}, (_, x) => x + (n+2-x) * pairs(x)));
  const now = teams + n*k;
  const paragraph = update.split("</p>")[0];
  assert.ok(paragraph.includes("bring " + high + " down to <strong>" + now + "</strong>"));
  assert.ok(paragraph.includes("allows " + affine + " arrows for witnesses on one slice and " + n*k));
  assert.ok(paragraph.includes("cuts the first allowance to " + teams + "."));
  assert.ok(paragraph.includes("<strong>" + low + " and " + now + "</strong>"));
  const later = source("../two-deletions/lean/Threefold.lean");
  assert.ok(later.includes("theorem nine_strict {D : Finset (Fin 9 → ℝ)} (h : Directions.minimal 3 D) :\n" +
    "    D.card ≤ " + now + " := by"));
  assert.ok(source("paper.tex").includes("9 & 3 & 3 & 8 & $" + low + "$ to $" + affine +
    "$ & $" + low + "$ to $" + high + "$"));
  assert.ok(source("lean/Blocks.lean").includes("(Fin 9 → ℝ), D.card = " + low + " ∧ minimal 3 D"));
  assert.ok(source("lean/Hemisphere.lean").includes("(h : minimal 3 D) : D.card ≤ " + high + " := by"));
});

test("the reader keeps coverage separate from 92 successful removals under all 512 settings", () => {
  const { claims, premises, expected } = require("./bounds.cjs");
  const site = join(__dirname, "../../docs/try");
  const { read } = require(join(site, "reader.js"));
  const program = new WebAssembly.Module(readFileSync(join(site, "reader.wasm")));
  const graph = readFileSync(join(site, "arrows.graph"), "utf8");
  for (let mask = 0; mask < 1 << premises.length; mask++) {
    const want = expected(mask);
    const doc = graph + premises.flatMap((p,i) => want.on[i] ? [] : ["without | " + p]).join("\n");
    const { reading, error } = read(program, doc);
    assert.equal(error, undefined);
    const result = reading.snapshot;
    assert.deepEqual(result.leaves.map(l => l.name), premises);
    assert.deepEqual(result.claims.map(c => c.name), claims);
    result.claims.forEach((c, i) => {
      assert.equal(c.status, want.routes[i].length ? "supported" : "open");
      assert.deepEqual(c.support.map(s => [...s].sort().join("|")).sort(), want.routes[i]);
    });
  }
});
