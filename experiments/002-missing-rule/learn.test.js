const test = require("node:test");
const assert = require("node:assert/strict");
const learner = require("./learn");
const { run } = require("./skies");
const { compare } = require("./run");

function close(actual, expected, tolerance = 1e-9) {
  assert.ok(Math.abs(actual - expected) < tolerance, actual + " differs from " + expected);
}

test("the learner starts with only the two original predictions", () => {
  const row = { step: [8, -2], later: [8, -2] };
  assert.equal(learner.known.length, 2);
  assert.deepEqual(learner.known.map(r => learner.predict(row.step, r)), [[0, 0], [16, -4]]);
  assert.ok(learner.miss(row) > 8);
  assert.throws(() => learner.relative({ step: [0, 0], later: [1, 1] }));
});

test("relative coordinates remove the scale of the first step and orientation", () => {
  for (const step of [[10, 1], [-4, -12], [0, 3]]) {
    const later = learner.predict(step, [-0.485, 1.7]);
    const [a, b] = learner.relative({ step, later });
    close(a, -0.485);
    close(b, 1.7);
  }
});

test("the reference radius comes from known misses and is frozen", () => {
  const rows = Array.from({ length: 100 }, (_, i) => ({ step: [10, 0], later: [0, i + 1] }));
  assert.equal(learner.calibrate(rows), 99);
  assert.throws(() => learner.calibrate([]));
});

test("find an arbitrary oblique rule using unlabeled inputs only", () => {
  const rows = Array.from({ length: 80 }, (_, i) => {
    const x = i + 7, y = 33 - i;
    const later = i % 4 ? [2 * x, 2 * y] : [0.626 * x + 1.31 * y, 0.626 * y - 1.31 * x];
    return Object.freeze({ step: [x, y], later,
      get cause() { throw new Error("Labels are private"); } });
  });
  const proposal = learner.propose(rows.slice(0, 40), 0.5);
  close(proposal.rule[0], 0.626);
  close(proposal.rule[1], -1.31);
  const result = learner.check(rows.slice(40), proposal);
  assert.equal(result.status, "recurring");
  assert.equal(result.recovered, 10);
  assert.ok(Object.isFrozen(result.rule));
});

test("a persuasive cluster cannot survive a different validation batch", () => {
  const cases = y => Array.from({ length: 100 }, () => ({ step: [10, 0], later: [10, y] }));
  const proposal = learner.propose(cases(10), 2);
  const outcome = learner.check(cases(-10), proposal);
  assert.equal(outcome.status, "unresolved");
  assert.equal(outcome.rule, null);
  assert.equal(learner.count(cases(10), outcome).recovered, 0);
  assert.deepEqual(proposal.rule, [1, 1]);
});

test("the repeated position and a turn give different predictions", () => {
  const repeat = run("repeat");
  const turn = run("turn");
  for (const result of [repeat, turn]) {
    const { points, proposal, decision, scores } = result;
    assert.equal(decision.status, "recurring");
    assert.equal(scores.offered, 1000);
    assert.ok(scores.total < scores.offered);
    assert.equal(scores.missed, scores.remaining + scores.recovered);
    assert.ok(scores.recovered >= scores.genuine);
    assert.ok(scores.genuine > 0.7 * scores.planted);
    assert.deepEqual(proposal, learner.propose(points.search, proposal.radius));
    assert.deepEqual(decision, learner.check(points.validation, proposal));
    assert.equal(learner.count(points.test, decision).recovered, scores.recovered);
    assert.deepEqual(Object.keys(points.test[0]).sort(), ["later", "step"]);
    close(decision.rule[0], 1, 0.15);
  }
  close(repeat.decision.rule[1], 0, 0.15);
  close(turn.decision.rule[1], 1, 0.15);
  assert.ok(turn.scores.recovered > turn.scores.midpoint * 5);
  assert.equal(turn.fourth, null);
});

test("fit an off-center circle without access to the simulator", () => {
  const rows = Array.from({ length: 40 }, (_, i) => {
    const phase = i * Math.PI / 20;
    const step = [11 + i, 8];
    const later = learner.predict(step, [-2 + 0.8 * Math.cos(phase), 3 + 0.8 * Math.sin(phase)]);
    return { step, later };
  });
  const circle = learner.fitCircle(rows, 0.1);
  close(circle.center[0], -2);
  close(circle.center[1], 3);
  close(circle.ratio, 0.8);
  const fresh = [{ step: [0, 25], later: [-75, -30] }];
  close(learner.testCircle(fresh, circle).scaled, 0);
  assert.equal(learner.fitCircle(rows.slice(0, 7), 0.1), null);
  const line = rows.map((r, i) => ({ step: [1, 0], later: [i, 3] }));
  assert.equal(learner.fitCircle(line, 0.1), null);
});

test("a radial prediction can succeed while every extra point fails validation", () => {
  const { circle, radialTest, points, decision } = run("scattered");
  assert.equal(decision.rule, null);
  assert.deepEqual(circle, learner.fitCircle(points.search, decision.radius));
  assert.deepEqual(radialTest, learner.testCircle(points.fresh, circle));
  assert.notDeepEqual(points.fresh[0], points.test[0]);
  assert.ok(radialTest.scaled < radialTest.fixed);
  assert.equal(run("known").circle, undefined);
});

test("a fourth measurement separates two paths that agree on nights one to three", () => {
  const { fourth, scores } = run("repeat");
  assert.equal(fourth.visits, scores.recovered);
  assert.equal(fourth.eligible, scores.genuine);
  for (const hits of [fourth.stationary, fourth.reversal]) {
    assert.ok(hits > 0.9 * fourth.eligible && hits <= fourth.eligible);
  }
});

test("distinguish lack of evidence from frequent unexplained misses", () => {
  assert.equal(run("known").decision.status, "quiet");
  assert.equal(run("scattered").decision.status, "unresolved");
  assert.equal(run("scattered").scores.recovered, 0);
  assert.throws(() => run("invented"));
  assert.throws(() => run("known", -1));
});

test("seeds are repeatable and all scenarios see the same first steps", () => {
  const first = run("repeat", 937);
  assert.deepEqual(run("repeat", 937), first);
  assert.notDeepEqual(run("repeat", 938).points.test, first.points.test);
  const other = run("turn", 937);
  for (const part of ["search", "validation", "test"]) {
    assert.deepEqual(first.points[part].map(row => row.step), other.points[part].map(row => row.step));
  }
  for (const row of compare(2, 937)) assert.equal(row.recurring + row.unresolved + row.quiet, 2);
});
