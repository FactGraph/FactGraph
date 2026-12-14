(() => {
  const el = id => document.getElementById(id);
  const write = (id, text) => { el(id).textContent = text; };
  let seed = 1795, stage = 0, trial, guess = null, toRule;
  function choose(x, y) {
    const clamp = (n, low, high) => Math.round(Math.max(low, Math.min(high, n)) * 100) / 100;
    guess = [clamp(x, -0.7, 2.7), clamp(y, -1.2, 1.2)];
    plot();
  }
  el("plot").onclick = event => {
    if (stage !== 0) return;
    if (!event.detail) return choose(1, 0);
    const box = el("plot").getBoundingClientRect();
    choose(...toRule(event.clientX - box.left, event.clientY - box.top));
  };
  el("plot").onkeydown = event => {
    if (stage !== 0) return;
    const moves = { ArrowLeft: [-1,0], ArrowRight: [1,0], ArrowDown: [0,-1], ArrowUp: [0,1] };
    if (event.key === "Enter" || event.key === " ") {
      event.preventDefault();
      if (!guess) choose(1, 0);
    } else if (Object.hasOwn(moves, event.key)) {
      event.preventDefault();
      const [x, y] = guess ?? [1, 0];
      const [dx, dy] = moves[event.key];
      choose(x + dx / 10, y + dy / 10);
    }
  };
  el("clear").onclick = () => { guess = null; plot(); el("plot").focus(); };

  function plot() {
    const { proposal, decision, points } = trial;
    const rows = [points.search, points.validation, points.test, points.fresh][stage];
    const circle = stage === 3 && trial.circle;
    const target = el("plot");
    if (stage === 0) {
      target.setAttribute("role", "button");
      target.setAttribute("aria-label", "Place your prediction. Enter starts at the center. Use arrow keys to move.");
      target.tabIndex = 0;
    } else {
      for (const attr of ["role", "aria-label", "tabindex"]) target.removeAttribute(attr);
    }
    el("pick").hidden = stage === 3 || (stage > 0 && !guess);
    el("clear").hidden = stage !== 0 || !guess;
    if (!rows) return paths();
    const rule = stage === 0 ? null : stage === 1 ? proposal.rule : decision.rule;
    const data = rows.map(row => {
      const [x, y] = MissingRule.relative(row);
      const old = MissingRule.miss(row) <= proposal.radius;
      const hit = rule && MissingRule.error(row, rule) <= proposal.radius;
      return { x, y, kind: old ? "ordinary" : hit ? "recovered" : "miss" };
    });
    const w = el("plot").clientWidth;
    const dx = Math.max(1.8, circle ? Math.abs(circle.center[0] - 1) + circle.ratio + 0.1 : 0,
      ...data.map(d => Math.abs(d.x - 1) + 0.1));
    const dy = Math.max(1.3, circle ? Math.abs(circle.center[1]) + circle.ratio + 0.1 : 0,
      ...data.map(d => Math.abs(d.y) + 0.1));
    const scale = Math.min((w - 34) / (2 * dx), 180 / dy);
    const h = Math.ceil(2 * dy * scale + 76);
    const X = x => w / 2 + (x - 1) * scale;
    const Y = y => h / 2 - y * scale - 5;
    toRule = (x, y) => [(x - w / 2) / scale + 1, (h / 2 - 5 - y) / scale];
    let ink = "";
    for (const y of [-1, 0, 1]) {
      ink += `<line x1="20" x2="${w - 6}" y1="${Y(y)}" y2="${Y(y)}" class="${y ? "grid" : "axis"}"/>
        <text x="14" y="${Y(y) + 4}" text-anchor="end">${y}</text>`;
    }
    for (const x of [0, 1, 2]) {
      ink += `<line x1="${X(x)}" x2="${X(x)}" y1="21" y2="${h - 42}" class="grid"/>
        <text x="${X(x)}" y="${h - 26}" text-anchor="middle">${x}</text>`;
    }
    ink += `<text x="${w / 2}" y="${h - 6}" text-anchor="middle">Along the first step</text>
      <text x="2" y="13">Sideways</text>`;
    for (const { x, y, kind } of data) {
      const cx = X(x), cy = Y(y);
      if (kind === "ordinary") ink += `<circle class="ordinary" cx="${cx}" cy="${cy}" r="2.3"/>`;
      if (kind === "miss") ink += `<path class="miss" d="M${cx} ${cy - 3.5}l3.5 3.5 -3.5 3.5 -3.5 -3.5Z"/>`;
      if (kind === "recovered") ink += `<rect class="recovered" x="${cx - 2.5}" y="${cy - 2.5}" width="5" height="5"/>`;
    }
    for (const [x, y] of MissingRule.known.concat(rule ? [rule] : [])) {
      ink += `<circle cx="${X(x)}" cy="${Y(y)}" r="10" fill="none" stroke="white" stroke-width="4"/>
        <circle cx="${X(x)}" cy="${Y(y)}" r="10" fill="none" stroke="#202723" stroke-width="1.6"/>`;
    }
    if (circle) {
      const cx = X(circle.center[0]), cy = Y(circle.center[1]);
      ink += '<circle cx="' + cx + '" cy="' + cy + '" r="' + (circle.ratio * scale) +
        '" fill="none" stroke="#286c5d" stroke-width="2" stroke-dasharray="6 3"/>';
      ink += '<circle cx="' + cx + '" cy="' + cy + '" r="4" class="recovered"/>';
    }
    if (guess && !circle) {
      const x = X(guess[0]), y = Y(guess[1]);
      ink += '<circle cx="' + x + '" cy="' + y + '" r="15" fill="none" stroke="#374f98" stroke-width="2" stroke-dasharray="5 3"/>';
      const user = MissingRule.count(rows, { rule: guess, radius: proposal.radius });
      const pair = guess.map(v => v.toFixed(2)).join(", ");
      write("guess", "Your guess (" + pair + ") covers " + user.recovered + " of " + user.missed + " misses.");
    } else {
      write("guess", "Tap the plot or use the arrow keys to try a prediction.");
    }
    const num = kind => data.filter(p => p.kind === kind).length;
    const legend = `<span><b>●</b>Familiar ${num("ordinary")}</span><span><b class="failed">◆</b>Misses ${num("miss")}</span>`
      + (rule ? `<span><b class="found">■</b>${stage === 1 ? "Proposed" : "New"} rule ${num("recovered")}</span>` : "")
      + "<span><b>○</b>Predictions</span>"
      + (circle ? '<span><b class="found">┄</b>Fitted circle</span>' : "");
    paint(w, h, ink, legend, "Third positions measured from the first sighting in units of the first step.");
  }

  function paths() {
    const w = el("plot").clientWidth;
    const X = i => 30 + i * (w - 60) / 3;
    let ink = "";
    for (let i = 0; i < 4; i++) {
      ink += `<line x1="${X(i)}" x2="${X(i)}" y1="32" y2="227" class="grid"/>
        <text x="${X(i)}" y="251" text-anchor="middle">Night ${i + 1}</text>`;
    }
    ink += `<path d="M${X(0)} 209 L${X(1)} 59 H${X(2)}" stroke="#364039" fill="none" stroke-width="2"/>
      <path d="M${X(2)} 59 H${X(3)}" stroke="#286c5d" stroke-width="2"/>
      <path d="M${X(2)} 59 L${X(3)} 209" stroke="#b74825" stroke-dasharray="6 3" stroke-width="2"/>`;
    for (const [i, y, color] of [[0,209,"#364039"],[1,59,"#364039"],[2,59,"#364039"],[3,59,"#286c5d"],[3,209,"#b74825"]]) {
      ink += `<circle cx="${X(i)}" cy="${y}" r="5" fill="${color}"/>`;
    }
    paint(w, 270, ink,
      '<span>● Shared readings</span><span><b class="found">━</b>Fixed star</span><span><b class="failed">┄</b>Reversal</span>',
      "Idealized recorded positions. Both paths start at zero and repeat one twice. On night four they predict one or zero.");
  }

  function paint(w, h, ink, legend, title) {
    el("plot").innerHTML = `<svg viewBox="0 0 ${w} ${h}" role="img"><title>${title}</title>${ink}</svg>`;
    el("key").innerHTML = legend;
  }

  function narrate(label, title, body, detail, next) {
    write("stage", label + " / Seed " + seed);
    write("headline", title);
    write("finding", body);
    write("hint", detail);
    write("advance", next);
    el("back").hidden = stage === 0;
    plot();
  }

  function render() {
    const { proposal: p, decision: d, scores: s, fourth } = trial;
    if (stage === 0) {
      return narrate("Search", `${p.missed} misses in ${p.total} visits`,
        "Every dot shows a third sighting. The first two sightings line up at 0 and 1. A recording error on night two predicts 0. Steady motion predicts 2.",
        "The diamonds fall too far from both predictions. Where would you put a third circle?", "Look for a rule");
    }
    if (stage === 1) {
      const title = { recurring: "The pattern held up", unresolved: "The misses disagree", quiet: "Few surprises" }[d.status];
      const rule = p.rule
        ? "FactGraph predicts " + p.rule[0].toFixed(2) + " steps along the original direction" +
          (Math.abs(p.rule[1]) < 0.005 ? " and almost no sideways movement."
            : " and " + Math.abs(p.rule[1]).toFixed(2) + " steps " + (p.rule[1] < 0 ? "below" : "above") + " the axis.")
        : "Too few misses agreed on where to look. The learner kept the original two predictions.";
      const check = p.rule
        ? `On a fresh sample, the rule covered ${d.recovered} of ${d.missed} misses. ${d.rule ? "It earned a place in the final test." : "That fell short. The learner discarded it."}`
        : `In the next batch, ${d.missed} of ${d.total} observations fell outside both predictions.`;
      return narrate("Validation", title, rule, check, "Test on 1,000 skies");
    }
    if (stage === 2) {
      const results = d.rule ? `The extra prediction covered ${s.recovered} of the ${s.missed} misses. Always guessing the halfway point would have covered ${s.midpoint}.`
        : `The learner added no rule. Of ${s.total} visits, ${s.missed} still fell outside both predictions.`;
      const meaning = {
        repeat: "A bad first reading would explain the cluster near 1. An object slowing to a stop and turning back could give us the very same readings.",
        turn: "The simulator sometimes turned the second step through 90°. The sideways offset gave that turn away.",
        scattered: "The simulator picked a fresh angle for each unusual case. What do the misses have in common?",
        known: "We used only the two familiar causes. Ordinary measurement noise can still produce misses.",
      }[trial.scene];
      return narrate("Final test", `${s.remaining} misses in ${s.total} visits`, results, meaning,
        fourth ? "Observe night four" : trial.circle ? "Test the distance" : "Try the next sky");
    }
    if (trial.circle) {
      const { center, ratio } = trial.circle;
      const { total, scaled, fixed } = trial.radialTest;
      return narrate("Fresh sample", "A distance without a direction",
        "We supplied a circle as another possibility. FactGraph placed its center at (" +
        center.map(n => n.toFixed(2)).join(", ") + ") and fitted a radius of " + ratio.toFixed(2) + " first steps.",
        "Among " + total + " new misses, the median error in distance was " + scaled.toFixed(2) +
        " instrument units. Guessing one fixed distance for every object gave " + fixed.toFixed(2) + ".",
        "Try the next sky");
    }
    narrate("Night four", "Two histories diverge",
      "These idealized paths give the same three readings. A fixed star should stay at 1. An object with constant acceleration through a reversal should return to 0.",
      `In ${fourth.eligible} matching simulated cases out of ${fourth.visits} visits, a noisy fourth reading picked the right prediction ${fourth.stationary} times for a fixed star and ${fourth.reversal} times for a reversal. We supplied both stories.`,
      "Try the next sky");
  }

  function restart(scene) {
    trial = Skies.run(scene, seed);
    stage = 0;
    guess = null;
    for (const button of el("skies").children) button.setAttribute("aria-pressed", button.dataset.sky === scene);
    write("calibration", `We start with two predictions. A reference batch of ${trial.calibratedOn} visits contains only those familiar causes. We set a tolerance that covers 99% of those readings and keep it fixed.`);
    render();
  }
  for (const button of el("skies").children) button.onclick = () => restart(button.dataset.sky);
  el("seed").onclick = () => { seed = (seed + 1) >>> 0; restart(trial.scene); };
  el("back").onclick = () => { stage = Math.max(0, stage - 1); render(); };
  el("advance").onclick = () => {
    if (stage === (trial.fourth || trial.circle ? 3 : 2)) {
      restart(Skies.scenes[(Skies.scenes.indexOf(trial.scene) + 1) % Skies.scenes.length]);
    } else {
      stage++;
      render();
    }
  };
  window.addEventListener("resize", plot);
  restart("repeat");
})();
