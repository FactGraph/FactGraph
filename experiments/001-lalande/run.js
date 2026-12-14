const book = require("./observations");
const { decide, sky, predict } = require("./rule");
const { benchmark } = require("./twins");

function replay(mode) {
  const evidence = book.evidence(mode);
  const decision = decide(evidence);
  const measurements = decision.rows.map(row => {
    const pair = evidence.find(p => p.id === row.id);
    const shift = row.residual && sky(row.residual, pair.first[1]);
    return { ...row, skyWestNorthArcsec: shift, predictions: predict(row.residual) };
  });
  return { mode, evidence, ...decision, rows: measurements };
}

const runs = ["both", "omit", "marked"].map(replay);
const trials = [3, 5, 10].map(threshold => ({ threshold, ...benchmark(1000, 1795, { threshold }) }));
// Keep the answer and modern elements outside the policy.
const { separation } = require("./orbit");
const check = { names: book.names, modelArcsecMay8To10: separation(8, 10),
  modelArcsecMay10To12: separation(10, 12) };

if (process.argv.includes("--json")) {
  console.log(JSON.stringify({ sources: book.source, runs, trials, check }, null, 2));
} else {
  console.log("Paris, May 1795   /   One follow-up");
  for (const run of runs) {
    console.log(run.mode.padEnd(9), run.choice ?? "pass", "(" + run.reason + ")");
  }
  console.table(runs[0].rows.map(row => ({
    field: row.id,
    clockShiftSeconds: +row.residual[0].toFixed(3),
    zenithShiftArcsec: row.residual[1],
    skyShiftArcsec: +Math.hypot(...row.skyWestNorthArcsec).toFixed(1),
    score: +row.score.toFixed(2),
    identity: check.names[row.id],
  })));
  console.log("Modern model, rounded two-day motion in arcseconds");
  console.log("May 8 to 10", Math.round(check.modelArcsecMay8To10),
    " / May 10 to 12", Math.round(check.modelArcsecMay10To12));
  console.log("1,000 simulated sets per scenario, seed 1795");
  console.table(trials.map(t => ({
    cutoff: t.threshold, visits: t.chosen, quietVisits: t.controlChosen,
    foundWith2: t.motionConfirmedWithTwoModels, foundWith3: t.motionConfirmed,
    falseMotionOnBadFirstWith2: t.badFirstCalledMotionWithTwoModels,
    falseMotionOnBadFirstWith3: t.badFirstCalledMotion,
  })));
}
