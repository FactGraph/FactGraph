// A finite set of mutually exclusive models. Each predicts binary readings.
// Distinct observation IDs are conditionally independent GIVEN a model.
// A second citation of a measurement is not a second observation.
const FactGraph = (() => {
  function probability(x) {
    if (!Number.isFinite(x) || x < 0 || x > 1) throw Error("Expected a probability");
    return x;
  }
  const sum = xs => xs.reduce((a, b) => a + b, 0);
  function normalize(logs) {
    const high = Math.max(...logs);
    if (high === -Infinity) return null;
    const scaled = logs.map(x => Math.exp(x - high));
    const total = sum(scaled);
    return scaled.map(x => x / total);
  }
  const entropy = p => p === 0 || p === 1 ? 0 :
    -p * Math.log2(p) - (1 - p) * Math.log2(1 - p);

  function unique(rows) {
    if (rows.some(row => !row.id || typeof row.id !== "string")) throw Error("Missing ID");
    return new Set(rows.map(row => row.id)).size === rows.length;
  }

  // A conflict is a set of observations for which every available model
  // assigns less than the cutoff to at least one reported outcome.
  // Enumerate the inclusion-minimal hitting sets of the failure lists.
  function conflicts(scores) {
    const failures = scores.map(s => s.weak);
    if (failures.some(group => !group.length)) return [];
    let sets = [[]];
    for (const group of failures) {
      const next = sets.flatMap(set => group.some(id => set.includes(id))
        ? [set] : group.map(id => [...set, id]));
      sets = [];
      for (const set of next.sort((a, b) => a.length - b.length)) {
        if (!sets.some(old => old.every(id => set.includes(id)))) sets.push(set);
      }
    }
    return sets;
  }

  function run({ observations, models, cutoff = 0.05 }) {
    probability(cutoff);
    if (!models.length || !unique(models)) throw Error("Supply distinct models");
    const sources = new Map();
    for (const row of observations) {
      if (![null, true, false].includes(row.value)) throw Error("Expected yes, no or unknown");
      const old = sources.get(row.id);
      if (old && old.value !== null && row.value !== null && old.value !== row.value)
        throw Error("Contradictory reports for the same observation");
      if (!old || row.value !== null) sources.set(row.id, row);
    }
    const inputs = [...sources.values()];
    if (!unique([...inputs, ...models, { id: "odds" }, { id: "gap" }])) throw Error("Node ID collision");
    const evidence = inputs.filter(e => e.value !== null);
    const prior = normalize(models.map(m => {
      if (!Number.isFinite(m.weight) || m.weight <= 0) throw Error("Prior weights must be positive");
      return Math.log(m.weight);
    }));
    const scores = models.map((m, i) => {
      for (const e of inputs) probability(m.yes[e.id]);
      const likelihood = Object.fromEntries(evidence.map(e =>
        [e.id, e.value ? m.yes[e.id] : 1 - m.yes[e.id]]));
      // Compare before complementing to avoid 1 - .8 < .2 at the boundary.
      const weak = evidence.filter(e => e.value ? m.yes[e.id] < cutoff :
        m.yes[e.id] > 1 - cutoff).map(e => e.id);
      // Closest per-entry changes needed to clear this diagnostic. These
      // bounds do not estimate the likelihoods or change the model.
      const bounds = evidence.filter(e => weak.includes(e.id)).map(e => ({
        id: e.id, atLeast: e.value, boundary: e.value ? cutoff : 1 - cutoff,
      }));
      return { ...m, prior: prior[i], likelihood, logFit: sum(Object.values(likelihood).map(Math.log)),
        weak, bounds };
    });
    const condition = subset => normalize(scores.map(s =>
      Math.log(s.weight) + sum(subset.map(e => Math.log(s.likelihood[e.id])))));
    const posterior = condition(evidence);
    scores.forEach((s, i) => { s.posterior = posterior ? posterior[i] : null; });
    const measurements = inputs.map(row => {
      // A reading never predicts itself. Withhold it even if it was observed.
      const weights = row.value === null ? posterior : condition(evidence.filter(e => e.id !== row.id));
      // Even a reading with zero discriminatory power can falsify a shared
      // deterministic prediction, or flag every model at the chosen cutoff.
      const sharedMisses = [true, false].filter(value => scores.every(s =>
        value ? s.yes[row.id] < cutoff : s.yes[row.id] > 1 - cutoff));
      if (!weights) return { ...row, without: null, predictive: null, bits: null, sharedMisses };
      const average = f => sum(scores.map((s, i) => weights[i] * f(s.yes[row.id])));
      const predictive = Math.max(0, Math.min(1, average(p => p)));
      // Mutual information between this measurement and model identity.
      const gain = entropy(predictive) - average(entropy);
      const bits = gain < 1e-12 ? 0 : gain;
      return { ...row, without: weights, predictive, bits, sharedMisses };
    });
    const next = measurements.filter(e => e.value === null && e.bits > 1e-12)
      .sort((a, b) => b.bits - a.bits)[0] ?? null;
    const gaps = conflicts(scores);
    const best = posterior ? scores.reduce((a, b) => a.posterior >= b.posterior ? a : b) : null;
    const odds = { id: "odds", best, posterior };
    const gap = { id: "gap", gaps, cutoff, compatible: scores.filter(s => !s.weak.length).map(s => s.id) };
    const result = (value, kind, dependencies) => ({ id: value.id, kind, dependencies, value });
    const ids = scores.map(s => s.id);
    const nodes = [
      ...measurements.map(e => result(e, "observation", [])),
      ...scores.map(m => result(m, "model", evidence.map(e => e.id))),
      result(odds, "posterior", ids), result(gap, "conflict", ids),
    ];
    return { measurements, scores, odds, gap, next, nodes };
  }
  return { run };
})();
if (typeof module !== "undefined") module.exports = FactGraph;
