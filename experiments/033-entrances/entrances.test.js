"use strict";
const { test } = require("node:test");
const assert = require("node:assert/strict");
const { readFileSync } = require("node:fs");
const { join } = require("node:path");
const { december } = require("../../docs/blog/the-third-entrance/entrances.js");

const [fields, ...blocks] = readFileSync(join(__dirname, "minutes.csv"), "utf8").trim()
  .split(/\r?\n/).map(line => line.split(","));
const rows = blocks.filter(r => r[0] === "12" && r[1] === "PM");
assert.equal(rows.length, 1);
const down = Object.fromEntries(fields.map((name, i) => [name, Number(rows[0][i])]));
const { EL611: east, EL612: west, EL615: seventh } = down;

test("the diagram quotes December PM and both platform elevators had zero downtime", () => {
  const article = readFileSync(join(__dirname, "../../docs/blog/the-third-entrance/index.html"), "utf8");
  for (const lift of fields.slice(3)) {
    const match = article.match(new RegExp('<text id="' + lift + '"[^>]*>([0-9]+)</text>'));
    assert.equal(match?.[1], String(down[lift]), lift);
  }
  assert.equal(down.EL609 + down.EL610, 0);
  assert.deepEqual([down.minutes, east, west, seventh], [7440, 96, 37, 20]);
});

test("every setting has a calendar that works with or without access to Seventh", () => {
  let settings = 0;
  for (let a = 0; a <= west; a++) {
    for (let b = 0; b <= Math.min(a, seventh); b++) {
      // Lose the first b minutes on all three routes. Fill out the east
      // outage past the end of the west outage. Place the rest of Seventh's
      // at the far end of the month, away from both.
      const lost = [0, 0, 0];
      const count = { east: 0, alone: 0, none: 0 };
      let withAccess = 0, without = 0;
      for (let i = 0; i < down.minutes; i++) {
        const nw = i >= west;
        const ne = i >= a && (i < west || i >= west + east - a);
        const other = i >= b && i < down.minutes - (seventh - b);
        lost[0] += !ne;
        lost[1] += !nw;
        lost[2] += !other;
        if (nw) continue;
        if (ne) count.east++;
        else if (other) count.alone++;
        else count.none++;
        if (ne || other) withAccess++;
        if (ne) without++;
      }
      assert.deepEqual(lost, [east, west, seventh]);
      assert.deepEqual(december(a, b, true), { ...count, available: withAccess });
      assert.deepEqual(december(a, b, false), { ...count, available: without });
      settings++;
    }
  }
  assert.equal(settings, 588);
});

test("reject impossible overlaps", () => {
  for (const [a, b] of [[-1, 0], [38, 0], [37, 21], [3, 4], [4, -1], [4, 2.5], [NaN, 0]]) {
    assert.throws(() => december(a, b, true), RangeError);
  }
});
