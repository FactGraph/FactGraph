// Learner input is just { step: [x, y], later: [x, y] } in scaled instrument
// units. Both vectors start at the first observation. No simulator imports.
const MissingRule = (() => {
  const known = Object.freeze([Object.freeze([0, 0]), Object.freeze([2, 0])]);

  // Learn a scale and a turn. A rule [a,b] predicts a*d + b*perpendicular(d).
  function predict([x, y], [a, b]) {
    return [a * x - b * y, a * y + b * x];
  }

  function relative({ step: [x, y], later: [u, v] }) {
    const squared = x * x + y * y;
    if (!(squared > 0)) throw new Error("A nonzero first step is required");
    return [(x * u + y * v) / squared, (x * v - y * u) / squared];
  }

  function error(row, rule) {
    const [x, y] = predict(row.step, rule);
    return Math.hypot(row.later[0] - x, row.later[1] - y);
  }
  const miss = row => Math.min(...known.map(rule => error(row, rule)));

  // A separate reference batch defines the tolerance for both old and new
  // predictions. This radius stays fixed during discovery and evaluation.
  function calibrate(reference) {
    if (reference.length < 100) throw new Error("Need at least 100 reference cases");
    const errors = reference.map(miss).sort((a, b) => a - b);
    return errors[Math.ceil(0.99 * errors.length) - 1];
  }

  // Least squares for the two parameters. Longer steps have less relative
  // measurement noise and contribute more to the fit.
  function fit(rows) {
    let dot = 0, cross = 0, weight = 0;
    for (const { step: [x, y], later: [u, v] } of rows) {
      dot += x * u + y * v;
      cross += x * v - y * u;
      weight += x * x + y * y;
    }
    return [dot / weight, cross / weight];
  }

  // Every miss can propose a rule. Count how many other misses agree, then
  // refit just that group. Do not search again after seeing the next batch.
  function propose(rows, radius) {
    const misses = rows.filter(row => miss(row) > radius);
    let group = [];
    if (misses.length >= 8) {
      for (const row of misses) {
        const candidate = relative(row);
        const matches = misses.filter(r => error(r, candidate) <= radius);
        if (matches.length > group.length) group = matches;
      }
    }
    return Object.freeze({
      radius, total: rows.length, missed: misses.length, support: group.length,
      rule: group.length >= 8 ? Object.freeze(fit(group)) : null,
    });
  }

  function count(rows, { radius, rule }) {
    let missed = 0, recovered = 0;
    for (const row of rows) {
      if (miss(row) <= radius) continue;
      missed++;
      if (rule && error(row, rule) <= radius) recovered++;
    }
    return { total: rows.length, missed, recovered, remaining: missed - recovered };
  }

  // Engineering cutoffs for this toy trial, not statistical significance.
  // An extra forecast is useful only if many independent misses recur near it.
  function check(rows, proposal) {
    const result = count(rows, proposal);
    const minimum = Math.max(8, Math.ceil(0.05 * rows.length));
    const accepted = result.recovered >= minimum && 2 * result.recovered > result.missed;
    const status = accepted ? "recurring" : result.missed >= minimum ? "unresolved" : "quiet";
    return Object.freeze({ ...result, status, radius: proposal.radius,
      rule: accepted ? proposal.rule : null });
  }
  // Exploratory second pass. Fit x²+y² = 2*cx*x + 2*cy*y + constant
  // to the misses in first-step coordinates. The center is not prescribed.
  function fitCircle(rows, radius) {
    const outside = rows.filter(r => miss(r) > radius);
    if (outside.length < 8) return null;
    // A short step magnifies the same instrument error on the relative plot.
    // Undo that change of scale in the squared loss, as in the point fit.
    const points = outside.map(r => [...relative(r), Math.hypot(...r.step) ** 2]);
    const weight = points.reduce((s, p) => s + p[2], 0);
    const mean = axis => points.reduce((s, p) => s + p[axis] * p[2], 0) / weight;
    const mx = mean(0), my = mean(1);
    let xx = 0, yy = 0, xy = 0, xq = 0, yq = 0;
    for (const [a, b, w] of points) {
      const x = a - mx, y = b - my, q = x * x + y * y;
      xx += w * x * x;
      xy += w * x * y;
      yy += w * y * y;
      xq += w * x * q;
      yq += w * y * q;
    }
    const det = xx * yy - xy * xy;
    if (det <= 1e-9 * (xx + yy) ** 2) return null;
    const dx = (xq * yy - yq * xy) / (2 * det);
    const dy = (yq * xx - xq * xy) / (2 * det);
    const center = Object.freeze([mx + dx, my + dy]);
    const ratio = Math.sqrt((xx + yy) / weight + dx * dx + dy * dy);
    // A competing guess uses one absolute distance for every first step.
    const fixed = median(outside.map(r => error(r, center)));
    return Object.freeze({ center, ratio, fixed, radius, total: outside.length });
  }

  function median(values) {
    if (!values.length) return null;
    const sorted = [...values].sort((a, b) => a - b);
    const m = Math.floor(sorted.length / 2);
    return (sorted[m] + sorted[sorted.length - 1 - m]) / 2;
  }

  function testCircle(rows, circle) {
    const outside = rows.filter(r => miss(r) > circle.radius);
    const errors = outside.map(row => {
      const actual = error(row, circle.center);
      return [Math.abs(actual - circle.ratio * Math.hypot(...row.step)), Math.abs(actual - circle.fixed)];
    });
    return { total: outside.length, scaled: median(errors.map(e => e[0])), fixed: median(errors.map(e => e[1])) };
  }
  return { known, relative, predict, error, miss, calibrate, propose, check, count, fitCircle, testCircle };
})();
if (typeof module !== "undefined") module.exports = MissingRule;
