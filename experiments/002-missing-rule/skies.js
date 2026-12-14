// Only this file knows how the measurements are generated. Reuse the
// instrument, observation budget and field selection from experiment 001.
const Skies = (() => {
  const node = typeof module !== "undefined";
  const instrument = node ? require("../001-lalande/rule") : FollowUp;
  const source = node ? require("../001-lalande/twins") : { randomStream, generate };
  const learner = node ? require("./learn") : MissingRule;
  const scaled = ([t, z]) => [t / instrument.defaults.timeScale, z / instrument.defaults.angleScale];
  const plus = (a, b) => a.map((x, i) => x + b[i]);
  const minus = instrument.subtract;
  const length = point => Math.hypot(...point);
  const scenes = ["repeat", "turn", "scattered", "known"];

  function batch(random, size, scene) {
    const rows = [], key = [];
    for (let i = 0; i < size; i++) {
      const world = source.generate(random);
      const roll = random();
      const angle = random() * 2 * Math.PI;
      // Independent fourth-night errors in units of 0.5 s and 5 arcseconds.
      const noise = () => 0.7 * Math.sqrt(-2 * Math.log(random())) * Math.cos(2 * Math.PI * random());
      const fourthError = [noise() * 0.5, noise() * 5];
      const { choice, rows: readings } = instrument.decide(world.seen);
      if (choice === null) continue;
      const first = world.seen.find(row => row.id === choice).first;
      const step = scaled(readings.find(row => row.id === choice).residual);
      const fixed = scaled(minus(world.observe(choice, "badSecondReading"), first));
      const moving = scaled(minus(world.observe(choice, "steadyMotion"), first));
      const shift = minus(moving, fixed).map(x => x / 2);
      const unusual = scene !== "known" && roll < 0.25 && choice === world.target;
      let later = roll < (scene === "known" ? 0.5 : 0.625) ? fixed : moving;
      if (unusual) {
        if (scene === "repeat") {
          later = scaled(minus(world.observe(choice, "badFirstReading"), first));
        } else {
          // The second step has a fixed or random direction relative to the
          // first. The transformation acts in instrument units.
          const a = scene === "turn" ? Math.PI / 2 : angle;
          const [x, y] = shift;
          const turn = [x * Math.cos(a) - y * Math.sin(a), x * Math.sin(a) + y * Math.cos(a)];
          later = plus(plus(fixed, shift), turn);
        }
      }
      rows.push({ step, later });
      key.push({ unusual, fourth: cause => scaled(minus(world.observe(choice, cause, fourthError), first)) });
    }
    return { rows, key, offered: size };
  }

  // Paired counterfactuals for a repeated position. The paths 0,d,d,d
  // (incorrect first entry) and 0,d,d,0 (constant second difference) have
  // identical first three readings. Select visits without using the answer key.
  function fourthNight(sample, decision) {
    if (!decision.rule) return null;
    const visits = [];
    sample.rows.forEach((row, i) => {
      if (learner.miss(row) <= decision.radius || learner.error(row, decision.rule) > decision.radius) return;
      // Compare the two proposed continuations of a repeat, in the frame
      // defined by the observed first step. Commit before reading the key.
      visits.push({ i, stationary: row.step, reversal: [0, 0] });
    });
    const tally = { visits: visits.length, eligible: 0, stationary: 0, reversal: 0 };
    for (const { i, stationary, reversal } of visits) {
      const { unusual, fourth } = sample.key[i];
      if (!unusual) continue;
      tally.eligible++;
      const nearer = (p, a, b) => length(minus(p, a)) < length(minus(p, b));
      if (nearer(fourth("badFirstReading"), stationary, reversal)) tally.stationary++;
      if (nearer(fourth("badSecondReading"), reversal, stationary)) tally.reversal++;
    }
    return tally;
  }

  function run(scene = "repeat", seed = 1795) {
    if (!scenes.includes(scene)) throw new Error("Unknown scene");
    if (!Number.isInteger(seed) || seed < 0 || seed > 0xffffffff) throw new Error("Use a 32-bit unsigned seed");
    const random = source.randomStream(seed);
    const reference = batch(random, 1600, "known");
    const radius = learner.calibrate(reference.rows);
    const search = batch(random, 400, scene);
    const proposal = learner.propose(search.rows, radius);
    const validation = batch(random, 400, scene);
    const decision = learner.check(validation.rows, proposal);
    const test = batch(random, 1000, scene);
    const scores = learner.count(test.rows, decision);
    // Same extra forecast budget, but simply guess the midpoint between
    // the old rules. Computed after the decision and never sent to the learner.
    const midpoint = learner.count(test.rows, { radius, rule: [1, 0] }).recovered;
    // Labels are used only to score the frozen rule.
    let planted = 0, genuine = 0;
    test.rows.forEach((r, i) => {
      if (!test.key[i].unusual) return;
      planted++;
      if (decision.rule && learner.miss(r) > radius && learner.error(r, decision.rule) <= radius) genuine++;
    });
    const fourth = scene === "repeat" ? fourthNight(test, decision) : null;
    // We thought of this family after seeing the scatter plot. Reserve new
    // skies for this comparison, without revising the original point scores.
    let ring = null;
    if (decision.status === "unresolved") {
      const circle = learner.fitCircle(search.rows, radius);
      if (circle) {
        const fresh = batch(source.randomStream((seed ^ 0x90b51a0c) >>> 0), 1000, scene);
        const score = learner.testCircle(fresh.rows, circle);
        if (score.total) ring = { circle, score, rows: fresh.rows };
      }
    }
    return { seed, scene, calibratedOn: reference.rows.length, proposal, decision,
      scores: { ...scores, offered: test.offered, planted, genuine, midpoint }, fourth,
      circle: ring?.circle, radialTest: ring?.score,
      points: { search: search.rows, validation: validation.rows, test: test.rows, fresh: ring?.rows } };
  }
  return { run, scenes };
})();
if (typeof module !== "undefined") module.exports = Skies;
