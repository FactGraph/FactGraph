const { run, scenes } = require("./skies");

function compare(runs, seed) {
  return scenes.map(scene => {
    const result = { scene, recurring: 0, unresolved: 0, quiet: 0,
      misses: 0, recovered: 0, midpoint: 0, other: 0, circleTests: 0, scaledWins: 0 };
    for (let n = 0; n < runs; n++) {
      const { decision, scores, radialTest } = run(scene, (seed + n) >>> 0);
      if (radialTest) {
        result.circleTests++;
        if (radialTest.scaled < radialTest.fixed) result.scaledWins++;
      }
      result[decision.status]++;
      result.misses += scores.missed;
      result.recovered += scores.recovered;
      result.midpoint += scores.midpoint;
      result.other += scores.recovered - scores.genuine;
    }
    return result;
  });
}

if (require.main === module) {
  const { values } = require("node:util").parseArgs({ options: {
    seed: { type: "string", default: "1795" },
    runs: { type: "string", default: "1" },
    json: { type: "boolean" },
  } });
  const seed = Number(values.seed), runs = Number(values.runs);
  if (!Number.isInteger(runs) || runs < 1 || runs > 10000) throw new Error("Use 1 to 10000 runs");
  const cases = scenes.map(scene => {
    const { points, ...summary } = run(scene, seed);
    return summary;
  });
  const aggregate = runs > 1 ? compare(runs, seed) : undefined;
  if (values.json) {
    console.log(JSON.stringify({ seed, runs, cases, aggregate }, null, 2));
  } else {
    console.log("Seed", seed, " /  1,000 new skies per scenario");
    console.table(cases.map(({ scene, decision, scores }) => ({
      scene, verdict: decision.status, rule: decision.rule?.map(x => x.toFixed(3)).join(", ") ?? "none",
      visits: scores.total, missed: scores.missed, recovered: scores.recovered,
      remaining: scores.remaining, midpoint: scores.midpoint,
    })));
    console.log("Fourth-night comparison on the repeated position", cases[0].fourth);
    for (const item of cases) {
      if (item.circle) console.log(item.scene, "circle fit and fresh radial errors", item.circle, item.radialTest);
    }
    if (aggregate) {
      console.log("Totals across", runs, "seeds per scenario. 'other' counts recovered misses outside the injected group.");
      console.table(aggregate);
    }
  }
}
module.exports = { compare };
