const { test } = require("node:test");
const assert = require("node:assert/strict");
const { readFileSync } = require("node:fs");
const { join } = require("node:path");
const { calculate, examples, classify } = require("../../docs/overlap/limits");

function limits({ people, rows }) {
  const { same, varying, extra } = calculate(String(people), rows.map(row => row.join(" ")).join("\n"));
  return [same, varying, extra].map(arr => arr.map(Number));
}

test("both study presets reproduce the activation counts in the CSV", () => {
  const lines = readFileSync(join(__dirname, "counts.csv"), "utf8").trim().split("\n");
  const rows = lines.slice(1).map(line => line.split(","));
  const hits = row => row.slice(3, 7).map(Number);
  const labels = ["G_and_S_cingul-Mid-Ant", "G_front_middle"];
  const pair = labels.map(label => hits(rows.find(row => row[1] === label)));
  const marked = rows.filter(row => row[2].includes("d")).map(hits);
  assert.deepEqual(examples.pair, { people: 73, rows: pair });
  assert.deepEqual(examples.marked, { people: 73, rows: marked });
  assert.deepEqual(limits(examples.pair), [[0, 11], [0, 11], [0, 7]]);
  assert.deepEqual(limits(examples.marked), [[0, 50], [0, 65], [0, 65]]);
});

const count = x => x ? 1 + count(x & (x - 1)) : 0;

// Every assignment of the n people to each cell. Intersect the person
// masks within rows and union them within columns. No formula for bounds.
function brute(n, r, c, choices) {
  const seen = new Map();
  const cells = [];
  function visit(index) {
    if (index < r * c) {
      for (const mask of choices[index]) {
        cells[index] = mask;
        visit(index + 1);
      }
      return;
    }
    const all = (1 << n) - 1;
    const union = Array(c).fill(0);
    let same = 0;
    for (let i = 0; i < r; i++) {
      let intersection = all;
      for (let j = 0; j < c; j++) {
        const mask = cells[i * c + j];
        intersection &= mask;
        union[j] |= mask;
      }
      same |= intersection;
    }
    const varying = union.reduce((a, b) => a & b);
    const key = cells.map(count).join(",");
    if (!seen.has(key)) seen.set(key, [new Set(), new Set(), new Set()]);
    const result = seen.get(key);
    [same, varying, varying & ~same].forEach((mask, i) => result[i].add(count(mask)));
    if (r === 2 && c === 2) {
      for (let p = 1; p <= all; p *= 2) {
        const rule = p & same ? "same" : p & varying ? "switch" : "other";
        assert.equal(classify(cells.map(m => m & p)), rule);
      }
    }
  }
  visit(0);
  for (const [key, result] of seen) {
    const entries = key.split(",").map(Number);
    const rows = Array.from({ length: r }, (_, i) => entries.slice(i * c, (i + 1) * c));
    assert.deepEqual(limits({ people: n, rows }),
      result.map(group => [Math.min(...group), Math.max(...group)]), key);
  }
  return seen;
}

test("every assignment of visits at the library", () => {
  const masks = Array.from({ length: 64 }, (_, mask) => mask);
  const choices = examples.library.rows.flat().map(total => masks.filter(m => count(m) === total));
  assert.equal(choices.reduce((n, c) => n * c.length, 1), 14400);
  assert.deepEqual(brute(6, 2, 2, choices).get("1,1,3,3")[2], new Set([0, 1, 2]));
  assert.deepEqual(limits(examples.library), [[0, 4], [0, 4], [0, 2]]);
});

test("small tables agree with enumeration even when an intermediate number is impossible", () => {
  for (const [n, r, c] of [[0, 1, 3], [3, 2, 1], [2, 2, 2], [3, 2, 3], [3, 3, 2]]) {
    const choices = Array(r * c).fill(Array.from({ length: 1 << n }, (_, i) => i));
    const seen = brute(n, r, c, choices);
    assert.equal(seen.size, (n + 1) ** (r * c));
    if (n === 2) assert.deepEqual(seen.get("1,1,1,1")[2], new Set([0, 2]));
  }
  assert.deepEqual(limits(examples.ones)[2], [0, 2]);
  assert.deepEqual(limits(examples.corners)[2], [2, 2]);
});

test("handles counts beyond floating point precision and a pasted spreadsheet", () => {
  const n = "9007199254740993";
  assert.deepEqual(calculate(n, n + ",0\n0," + n).extra, [BigInt(n), BigInt(n)]);
  const example = calculate(" 6 ", "1  1\n3 3");
  for (const text of ["1\t1\r\n3\t3\r\n", "1, 1\n3,3", "01 1\n3 03"]) {
    assert.deepEqual(calculate("6", text), example);
  }
  assert.deepEqual(example.trace, { row: 2, col: 1, cover: 8n, largest: 6n,
    smallest: 4n, forced: 0n, n: 6n });
});

test("a blank cell, an invalid group size or a fractional count stops the calculation", () => {
  for (const n of ["", "-1", "2.5", "1e9", "0x10"]) assert.throws(() => calculate(n, "1"), /group size/);
  for (const t of ["", "  ", "\n", "1, ", "1,,2", "\t1", "1\t", "1\t\t2", "1\n2 3",
    "1\n\n2", "1.0", "2e1", "-2", "3/4", "1,three", "4"]) assert.throws(() => calculate("3", t));
});
