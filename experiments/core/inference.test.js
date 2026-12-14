const { test } = require("node:test");
const assert = require("node:assert/strict");
const { run } = require("./inference");
const O = require("../003-orbits/cases");

const close = (x, y) => assert.ok(Math.abs(x - y) < 1e-11, x + " differs from " + y);
const coin = (value = null) => ({
  observations: [{id: "heads", value}],
  models: [
    {id: "twoHeads", weight: 1, yes: {heads: 1}},
    {id: "twoTails", weight: 1, yes: {heads: 0}},
  ],
});
test("a deterministic coin toss can identify a model in one bit", () => {
  const r = run(coin());
  close(r.next.bits, 1);
  close(r.next.predictive, .5);
  assert.deepEqual(run(coin(false)).odds.posterior, [0, 1]);
  assert.deepEqual(run(coin(true)).measurements[0].without, [.5, .5]);
});
test("one observation, even if cited twice or recorded as missing, counts once", () => {
  const s = coin(true);
  s.models[0].yes.heads = .75;
  s.models[1].yes.heads = .25;
  s.observations.push({id:"heads", value:true}, {id:"heads", value:null});
  close(run(s).odds.posterior[0], .75);
  s.observations.push({id:"heads", value:false});
  assert.throws(() => run(s), /Contradictory/);
});
test("malformed inputs throw rather than silently scoring", () => {
  const s = coin();
  s.models[0].yes.heads = NaN;
  assert.throws(() => run(s), /probability/);
  assert.throws(() => run({...coin(), cutoff: -1}), /probability/);
  assert.throws(() => run({...coin(), models: []}), /models/);
  s.models[0].id = "gap";
  assert.throws(() => run(s), /collision/);
});
test("impossible evidence has undefined posterior, but its own held-out forecast is available", () => {
  const s = coin(true);
  s.models[0].yes.heads = 0;
  const r = run(s);
  assert.equal(r.odds.posterior, null);
  assert.equal(r.odds.best, null);
  assert.equal(r.measurements[0].predictive, 0);
  assert.deepEqual(r.gap.gaps, [["heads"]]);
});
test("likelihood products below machine precision retain relative weights", () => {
  const observations = Array.from({length: 25}, (_,i) => ({id: String(i), value:true}));
  const yes = Object.fromEntries(observations.map(e => [e.id, 1e-30]));
  const models = [1,3].map(weight => ({id:"m" + weight, weight, yes}));
  close(run({observations, models, cutoff:0}).odds.posterior[0], .25);
});
test("cutoff is strict and symmetric for positive and negative results", () => {
  const s = coin(false);
  s.models[0].yes.heads = .8;
  s.cutoff = .2;
  assert.deepEqual(run(s).scores[0].weak, []);
  s.observations[0].value = true;
  s.models[0].yes.heads = .2;
  assert.deepEqual(run(s).scores[0].weak, []);
});
test("minimal conflicts match brute force over all 3×3 patterns of failures", () => {
  const observations = ["A", "B", "C"].map(id => ({id, value:true}));
  const canonical = list => list.map(x => [...x].sort().join("")).sort();
  for (let mask = 0; mask < 512; mask++) {
    const models = [0,1,2].map(i => ({id:"m"+i, weight:1, yes:Object.fromEntries(
      observations.map(({id},j) => [id, (mask >> (i*3+j)) & 1]))}));
    const fails = ids => models.every(m => ids.some(id => m.yes[id] === 0));
    const subsets = Array.from({length:8}, (_,i) => observations
      .filter((e,j) => (i >> j) & 1).map(e => e.id));
    const expected = subsets.filter(ids => fails(ids) && ids.every(id => !fails(ids.filter(x => x !== id))));
    assert.deepEqual(canonical(run({observations,models}).gap.gaps), canonical(expected));
  }
});
test("Mercury has a 10:1 favourite and an irreducible two-observation gap", () => {
  const s = O.start();
  const r = O.solve(s);
  assert.equal(r.odds.best.id, "planet");
  close(r.odds.best.posterior, 10/11);
  assert.deepEqual(r.gap.gaps, [["shift","sighting"]]);
  assert.deepEqual(r.scores[1].bounds, [{id:"sighting", atLeast:false, boundary:.95}]);
  assert.deepEqual(r.nodes.find(n => n.id === "planet").dependencies, ["shift","sighting"]);
  for (let i = 0; i < 2; i++) {
    const t = O.start();
    t.observations[i].value = null;
    assert.deepEqual(O.solve(t).gap.gaps, []);
  }
});
test("the gap is independent of prior weight and sensitive to detection assumptions", () => {
  const s = O.start();
  s.models[0].weight = 20;
  assert.equal(O.solve(s).odds.best.id, "standard");
  assert.equal(O.solve(s).gap.gaps.length, 1);
  s.models[1].yes.sighting = .95;
  assert.deepEqual(O.solve(s).gap.compatible, ["planet"]);
});
test("finding Neptune changes the fit with the same starting models", () => {
  const r = O.solve(O.start("uranus"));
  assert.deepEqual(r.gap.gaps, []);
  assert.deepEqual(r.gap.compatible, ["planet"]);
  assert.ok(r.odds.best.posterior > .999);
});
test("a zero-bit test can independently flag every model without altering their odds", () => {
  const s = O.start();
  const before = O.solve(s);
  assert.equal(before.measurements[2].bits, 0);
  assert.deepEqual(before.measurements[2].sharedMisses, [true]);
  s.observations[2].value = true;
  const after = O.solve(s);
  assert.deepEqual(after.gap.gaps, [["light"], ["shift","sighting"]]);
  close(after.odds.best.posterior, before.odds.best.posterior);
  close(after.measurements[2].predictive, .04);
});
test("matching predictions preserve prior odds until the eclipse", () => {
  const s = O.start();
  O.add(s, "local");
  O.add(s, "relativity");
  const r = O.solve(s);
  assert.equal(r.next.id, "light");
  assert.ok(r.next.bits > .73 && r.next.bits < .75);
  assert.deepEqual(r.gap.compatible, ["local","relativity"]);
  close(r.scores[2].posterior, r.scores[3].posterior);
  s.models[2].weight = 2;
  const weighted = O.solve(s);
  close(weighted.scores[2].posterior / weighted.scores[3].posterior, 2);
  s.observations[2].value = true;
  const observed = O.solve(s);
  close(observed.scores[3].posterior / observed.scores[2].posterior, .95 / (.04 * 2));
  assert.deepEqual(observed.gap.compatible, ["relativity"]);
  assert.equal(observed.next, null);
  assert.throws(() => O.add(s, "local"), /candidate/);
});
