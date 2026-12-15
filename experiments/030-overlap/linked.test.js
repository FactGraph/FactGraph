const { test } = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const example = require("../../docs/blog/the-same-27/pairs.js");

const table = fs.readFileSync(path.join(__dirname, "counts.csv"), "utf8")
  .trim().split(/\r?\n/).map(row => row.split(","));
const expected = [...table.find(r => r[1] === "Pole_occipital").slice(3, 7),
  ...table.find(r => r[1] === "G_front_sup").slice(7)].map(Number);
const n = 73;
const sum = xs => xs.reduce((a, b) => a + b, 0);
const pairs = row => row.slice(0, 4).filter((hit, j) => hit && row[j + 4]).length;

// Each row has eight bits. Exhaust their 256 possibilities *without*
// assuming a particular arrangement, then add the inequalities by column.
function possible(t, m) {
  const [af, ao, al, ag, df, dob, dl, dg] = expected;
  const minPairs = af + ao + al + ag + df + dob + dl + dg - 4 * n;
  return minPairs <= n + 3 * m &&
    minPairs <= n + 2 * m + t &&
    t <= m + (n - af) + (n - ag) &&
    2 * m <= df + dob + dl + dg &&
    m <= df + dg - t + dl;
}

test("the five necessary bounds hold person by person", () => {
  for (let mask = 0; mask < 256; ++mask) {
    const row = Array.from({ length: 8 }, (_, j) => (mask >> j) & 1);
    const [af, , , ag, df, dob, dl, dg] = row;
    const p = pairs(row), t = df * dg, r = Number(p >= 2);
    assert.ok(p >= sum(row) - 4);
    assert.ok(p <= 1 + 3 * r);
    assert.ok(p <= 1 + 2 * r + t);
    assert.ok(t <= r + (1 - af) + (1 - ag));
    assert.ok(2 * r <= df + dob + dl + dg);
    assert.ok(r <= df + dg - t + dl);
  }
});

test("all linked headcounts have 73-row CSV witnesses, including the endpoints", () => {
  let checked = 0;
  for (let t = 0; t <= 27; ++t) {
    const [lo, hi] = example.limits(t);
    for (let m = 0; m <= n; ++m) {
      assert.equal(lo <= m && m <= hi, possible(t, m));
      if (!possible(t, m)) {
        assert.throws(() => example.make(t, m), RangeError);
        continue;
      }
      const rows = example.make(t, m);
      const [header, ...strings] = example.csv(rows).trim().split("\r\n");
      assert.equal(header, ["fictional_person", ...table[0].slice(3), "pairs", "repeated"].join(","));
      assert.equal(strings.length, n);
      const totals = new Array(8).fill(0);
      let common = 0, count = 0;
      for (const [i, s] of strings.entries()) {
        assert.match(s, /^\d+,(?:[01],){8}[0-4],[01]$/);
        const [id, ...values] = s.split(",").map(Number);
        assert.equal(id, i + 1);
        const row = values.slice(0, 8);
        assert.deepEqual(row, rows[i]);
        row.forEach((x, j) => { totals[j] += x; });
        assert.equal(row[4], Number(i < 27));
        assert.equal(row[7], Number(27 - t <= i && i < 54 - t));
        common += row[4] * row[7];
        const both = pairs(row);
        const repeats = Number(both >= 2);
        count += repeats;
        assert.deepEqual(values.slice(8), [both, repeats]);
      }
      assert.deepEqual(totals, expected);
      assert.equal(common, t);
      assert.equal(count, m);
      ++checked;
    }
  }
  assert.equal(checked, 1241);
});

test("reject undefined selections instead of silently clipping counts", () => {
  for (const t of [-1, 28, 0.5, "2", Infinity, NaN]) {
    assert.throws(() => example.limits(t), RangeError);
  }
  for (const m of [20.5, "21", Infinity, NaN]) {
    assert.throws(() => example.make(27, m), RangeError);
  }
});
