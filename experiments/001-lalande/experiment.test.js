const test = require("node:test");
const assert = require("node:assert/strict");
const book = require("./observations");
const { decide, predict, sky } = require("./rule");
const { generate, benchmark, randomStream, forecast } = require("./twins");
const { separation } = require("./orbit");

function near(a, b, tolerance = 1e-7) {
  assert.ok(Math.abs(a - b) < tolerance, a + " differs from " + b);
}

test("middle wire and zenith distances retain their separate units", () => {
  const pairs = book.evidence();
  assert.equal(pairs.length, 4);
  assert.deepEqual(pairs[2].first, [14 * 3600 + 11 * 60 + 36.5, 60 * 3600 + 8 * 60 + 17]);
  const { rows, drift, choice } = decide(pairs);
  assert.equal(choice, "C");
  assert.deepEqual(rows[2].raw, [-13, -58]);
  near(drift[0], -0.865);
  near(drift[1], 2);
  const [west, north] = sky(rows[2].residual, pairs[2].first[1]);
  near(west, 178.5, 0.1);
  near(north, 60);
  near(Math.hypot(west, north), 188.3, 0.1);
  assert.ok(rows.filter(r => r.id !== "C").every(r => r.score < 1.2));
});

test("the omission removes evidence and a flag restores a reason to check only", () => {
  const omit = decide(book.evidence("omit"));
  const marked = decide(book.evidence("marked"));
  assert.equal(omit.choice, null);
  assert.equal(marked.choice, "C");
  assert.equal(marked.reason, "check doubt mark");
  for (const run of [omit, marked]) {
    assert.deepEqual(run.rows.map(r => r.id), ["A", "B", "C", "D"]);
    const row = run.rows.find(r => r.id === "C");
    assert.equal(row.score, null);
    assert.equal(predict(row.residual), null);
    near(run.drift[0], -0.68);
  }
  assert.deepEqual(marked.drift, omit.drift);
  assert.equal(decide(book.evidence()).reason, "displacement");
});

test("labels, order, and a common clock and circle shift cannot identify the target", () => {
  const pairs = book.evidence().map(({ first, second }, i) => ({
    id: i * 7, first, second: [second[0] + 240, second[1] - 137],
  })).reverse();
  assert.equal(decide(pairs).choice, 14);
  const baseline = decide(book.evidence());
  for (const row of decide(pairs).rows) near(row.score, baseline.rows[row.id / 7].score);
});

test("either channel alone warrants a check in the historical example", () => {
  assert.equal(decide(book.evidence(), { timeScale: 1e6 }).choice, "C");
  assert.equal(decide(book.evidence(), { angleScale: 1e6 }).choice, "C");
  assert.equal(decide(book.evidence(), { threshold: 30 }).choice, null);
  assert.throws(() => decide([], { angleScale: 0 }));
});

test("pass when calibration is impossible or when candidates tie", () => {
  const sample = [-12, 0, 12].map((dt, id) => ({ id, first: [0, 0], second: [dt, 0] }));
  assert.equal(decide(sample).reason, "tie");
  assert.equal(decide(sample.slice(1)).choice, null);
  assert.equal(decide([]).choice, null);
  assert.equal(decide(sample.map(row => ({ ...row, second: [42, 11] }))).choice, null);
});

test("predictions disagree before the third observation", () => {
  const ids = [0, 1, 2, 3];
  const sample = ids.map(id => ({ id, first: [20, 20], second: id ? [20, 20] : [30, 20] }));
  const plan = forecast(sample, decide(sample).choice);
  assert.equal(plan.id, 0);
  assert.deepEqual(plan.offsets, {
    steadyMotion: [20, 0], badFirstReading: [10, 0], badSecondReading: [0, 0],
  });
  assert.equal(plan.evaluate([40, 20]).callsMotion, true);
  assert.equal(plan.evaluate([20, 20]).callsMotion, false);
  const trap = plan.evaluate([31, 20]);
  assert.equal(trap.twoModelMotion, true);
  assert.equal(trap.closest, "badFirstReading");
  assert.equal(plan.evaluate([35, 20]).closest, "tie");
});

test("only the injected field distinguishes each pair of worlds", () => {
  const random = randomStream(482);
  for (let j = 0; j < 100; j++) {
    const { seen, target, observe } = generate(random);
    const before = structuredClone(seen);
    for (const { id } of seen) {
      const moving = observe(id, "steadyMotion");
      const fixed = observe(id, "badSecondReading");
      const other = observe(id, "badFirstReading");
      if (target === id) assert.notDeepEqual(moving, fixed);
      else assert.deepEqual(moving, fixed);
      for (let i = 0; i < 2; i++) near(other[i], (moving[i] + fixed[i]) / 2);
    }
    assert.deepEqual(seen, before);
  }
});

test("paired benchmark repeats and raising the cutoff only reduces visits", () => {
  const normal = benchmark(250);
  assert.deepEqual(benchmark(250), normal);
  const strict = benchmark(250, 1795, { threshold: 10 });
  assert.ok(strict.chosen < normal.chosen);
  assert.ok(normal.motionConfirmed <= normal.targetChosen);
  assert.ok(normal.chosen <= normal.count);
  assert.ok(normal.targetChosen <= normal.forcedHits);
  assert.ok(normal.controlChosen <= normal.rawControlChosen);
  assert.ok(normal.targetChosen > normal.randomHits);
  assert.ok(normal.badFirstCalledMotion < normal.badFirstCalledMotionWithTwoModels);
});

test("unseen model check gives the approximate angular scale and is symmetric", () => {
  near(separation(8, 8), 0);
  near(separation(8, 10), separation(10, 8));
  near(separation(8, 10), 189, 1);
  near(separation(10, 12), 187, 1);
});
