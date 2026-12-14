// The scorer sees the same two nights in three possible worlds.
// Each world offers one independently calibrated reading on the third night.
const { defaults, decide, predict, distance, subtract } =
  typeof module === "undefined" ? FollowUp : require("./rule");

function randomStream(seed) {
  let state = seed >>> 0;
  return () => {
    state = (Math.imul(1664525, state) + 1013904223) >>> 0;
    return (state + 0.5) / 4294967296;
  };
}

function generate(random) {
  const uniform = (low, high) => low + random() * (high - low);
  const normal = () => Math.sqrt(-2 * Math.log(random())) * Math.cos(2 * Math.PI * random());
  const noise = () => [normal() * 0.35, normal() * 3.5];
  const add = (a, b) => a.map((x, i) => x + b[i]);
  const drift = [uniform(-3, 3), uniform(-20, 20)];
  const target = Math.floor(4 * random());
  const direction = uniform(0, 2 * Math.PI);
  const size = uniform(1, 30);
  const shift = [0.5 * size * Math.cos(direction), 5 * size * Math.sin(direction)];
  const fields = Array.from({ length: 4 }, (_, id) => {
    const base = [uniform(40000, 60000), uniform(190000, 230000)];
    return {
      id, base, first: add(base, noise()), second: add(add(base, drift), noise()),
      later: add(base, noise()),
    };
  });
  const control = fields.map(({ id, first, second }) => ({ id, first, second }));
  const seen = control.map(row => row.id === target ?
    { ...row, second: add(row.second, shift) } : row);
  // With a bad first reading the true fixed position was base + shift.
  // Couple measurement noise across worlds. Only the third reading differs.
  // An optional fresh instrument error permits another calibrated visit
  // without changing the original random stream or the first three nights.
  function observe(id, cause, freshError) {
    const next = freshError ? add(fields[id].base, freshError) : fields[id].later;
    if (id !== target || cause === "badSecondReading") return next;
    if (cause === "badFirstReading") return add(next, shift);
    if (cause === "steadyMotion") return add(add(next, shift), shift);
    throw new Error("Unknown simulated cause");
  }
  return { seen, control, target, observe };
}

function forecast(input, choice, settings = defaults) {
  if (choice === null) return null;
  const { rows } = decide(input, settings);
  const offsets = predict(rows.find(r => r.id === choice).residual);
  const first = input.find(r => r.id === choice).first;
  return {
    id: choice, offsets,
    evaluate(next) {
      const observed = subtract(next, first);
      const moving = distance(subtract(observed, offsets.steadyMotion), settings);
      const badSecond = distance(subtract(observed, offsets.badSecondReading), settings);
      const badFirst = distance(subtract(observed, offsets.badFirstReading), settings);
      const possible = [moving, badSecond, badFirst];
      const best = Math.min(...possible);
      const closest = possible.filter(d => Math.abs(d - best) < 1e-9).length > 1
        ? "tie" : ["steadyMotion", "badSecondReading", "badFirstReading"][possible.indexOf(best)];
      return { observed, closest, callsMotion: closest === "steadyMotion",
        twoModelMotion: moving < badSecond };
    },
  };
}

function benchmark(count = 1000, seed = 1795, options = {}) {
  const settings = { ...defaults, ...options };
  const random = randomStream(seed);
  const results = {
    count, seed, chosen: 0, targetChosen: 0, controlChosen: 0,
    motionConfirmed: 0, errorCalledMotion: 0, controlCalledMotion: 0,
    badFirstCalledMotion: 0, badFirstCalledMotionWithTwoModels: 0,
    motionConfirmedWithTwoModels: 0,
    randomHits: 0, rawHits: 0, rawControlChosen: 0, forcedHits: 0,
  };
  function select(input) {
    const { rows, choice } = decide(input, settings);
    const raw = rows.map(r => ({ id: r.id, size: distance(r.raw, settings) }))
      .sort((a, b) => b.size - a.size)[0];
    const forced = rows.sort((a, b) => b.score - a.score)[0].id;
    return { raw: raw.size >= settings.threshold ? raw.id : null,
      forced, plan: forecast(input, choice, settings) };
  }
  for (let i = 0; i < count; i++) {
    const { seen, control, target, observe } = generate(random);
    // Commit predictions before revealing the third measurement.
    const { plan: choice, raw, forced } = select(seen);
    const { plan: clean, raw: rawControl } = select(control);
    if (raw === target) results.rawHits++;
    if (rawControl !== null) results.rawControlChosen++;
    if (forced === target) results.forcedHits++;
    if (Math.floor(random() * seen.length) === target) results.randomHits++;
    if (clean) {
      results.controlChosen++;
      if (clean.evaluate(observe(clean.id, "badSecondReading")).callsMotion) results.controlCalledMotion++;
    }
    if (!choice) continue;
    results.chosen++;
    if (choice.id === target) {
      results.targetChosen++;
      const moving = choice.evaluate(observe(choice.id, "steadyMotion"));
      if (moving.callsMotion) results.motionConfirmed++;
      if (moving.twoModelMotion) results.motionConfirmedWithTwoModels++;
    }
    if (choice.evaluate(observe(choice.id, "badSecondReading")).callsMotion) results.errorCalledMotion++;
    const badFirst = choice.evaluate(observe(choice.id, "badFirstReading"));
    if (badFirst.callsMotion) results.badFirstCalledMotion++;
    if (badFirst.twoModelMotion) results.badFirstCalledMotionWithTwoModels++;
  }
  return results;
}

if (typeof module !== "undefined") module.exports = { benchmark, generate, randomStream, forecast };
