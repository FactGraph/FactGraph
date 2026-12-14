(() => {
  const el = id => document.getElementById(id);
  const label = id => typeof id === "number" ? "ABCD"[id] : id;
  const arc = point => Math.hypot(...point).toFixed(1) + "″";
  const cell = values => "<tr>" + values.map(v => "<td>" + v + "</td>").join("") + "</tr>";
  const text = (id, value) => { el(id).textContent = value; };
  const contexts = {
    both: "Compare the two positions in each field. All four plots use the same scale.",
    omit: "One reading from May 8 is missing. Only three fields can be compared.",
    marked: "The same reading is missing. Two dots mark a surviving entry as doubtful.",
    sim: "Three simulated worlds have identical records so far. Check the same field in all three.",
  };
  let mode = "both";
  let round = 0;
  let world, pairs, decision, selected, plots, radius;
  const isSim = () => mode === "sim";
  const dot = (p, r, fill, stroke) =>
    `<circle cx="${100 + p[0] * 88 / radius}" cy="${100 - p[1] * 88 / radius}" r="${r}" fill="${fill}" stroke="${stroke}" stroke-width="1.7"/>`;

  function dial(shift) {
    const ticks = Array.from({ length: 72 }, (_, n) =>
      `<line x1="100" y1="6" x2="100" y2="${n % 6 ? 9 : 14}" transform="rotate(${n * 5} 100 100)"/>`).join("");
    const reading = shift ? dot([0, 0], 7, "none", "#464c49") + dot(shift, 4, "#226452", "#226452")
      : '<text x="100" y="106" text-anchor="middle" font-size="17" fill="#575c59">One sighting</text>';
    return `<svg viewBox="0 0 200 200" aria-hidden="true">
      <circle cx="100" cy="100" r="98" fill="#f6f5ef" stroke="#848980"/>
      <g stroke="#93988c" stroke-width="0.9">${ticks}</g>
      <g fill="none" stroke="#d6d7cd">
        <circle cx="100" cy="100" r="44"/><circle cx="100" cy="100" r="73"/>
        <path d="M17 100h60m46 0h60M100 17v60m0 46v60"/>
      </g>${reading}</svg>`;
  }

  function choose(id) {
    selected = id;
    for (const [index, button] of [...el("fields").children].entries()) {
      button.setAttribute("aria-pressed", pairs[index].id === id);
    }
    el("observe").disabled = false;
    text("observe", isSim() ? "Observe " + label(id) : "Check " + id + " against history");
  }

  function render(nextMode) {
    mode = nextMode;
    world = isSim() ? generate(randomStream(1795 + ++round)) : null;
    pairs = world ? world.seen : Lalande.evidence(mode);
    decision = FollowUp.decide(pairs);
    selected = null;
    el("editions").hidden = el("sourceRows").hidden = isSim();
    for (const button of el("editions").children) button.setAttribute("aria-pressed", button.dataset.mode === mode);
    el("skip").hidden = false;
    el("result").replaceChildren();
    text("first", isSim() ? "Night 1" : "May 8");
    text("second", isSim() ? "Night 2" : "May 10");
    text("place", isSim() ? "Simulation / " + round : "Paris / May 1795");
    text("change", isSim() ? "Back to 1795" : "Try a simulation");
    text("context", contexts[mode]);
    text("observe", "Choose an object");
    el("observe").disabled = true;
    plots = decision.rows.map((row, i) => row.residual && FollowUp.sky(row.residual, pairs[i].first[1]));
    radius = Math.max(220, ...plots.map(p => p ? Math.ceil(Math.hypot(...p) / 20) * 20 : 0));
    text("scale", "Radius " + radius + "″");
    el("fields").replaceChildren();
    el("readings").replaceChildren();
    decision.rows.forEach((row, i) => {
      const button = document.createElement("button");
      const name = label(row.id);
      const value = plots[i] ? arc(plots[i]) : row.doubt ? "·· Doubtful" : "Unknown";
      button.className = "field";
      button.setAttribute("aria-pressed", "false");
      button.setAttribute("aria-label", name + ", " + value.replace("″", " arcseconds"));
      button.innerHTML = `<strong>${name}</strong>${dial(plots[i])}<span class="amount">${value}</span>`;
      button.onclick = () => choose(row.id);
      el("fields").append(button);
      el("readings").insertAdjacentHTML("beforeend", cell([name, row.raw?.[0].toFixed(2) ?? "?", row.raw?.[1].toFixed(1) ?? "?", row.score?.toFixed(2) ?? "?"]));
    });
    text("drift", `Across complete pairs, the median clock change was ${decision.drift[0].toFixed(3)} s. The median change in zenith distance was ${decision.drift[1].toFixed(1)}″.`);
    el("raw").innerHTML = isSim() ? "" : Lalande.rows
      .filter(([id, date]) => date.endsWith("10") || pairs.find(p => p.id === id).first)
      .map(([id, date, time, zd]) => cell([id, +date.slice(-2), time + (mode === "marked" && id === "C" ? " ··" : ""), zd])).join("");
  }

  function revealHistory() {
    const c = decision.rows.find(row => row.id === "C");
    const who = selected === null ? "You passed." : `You chose ${selected} (${Lalande.names[selected]}).`;
    const result = c.residual
      ? `C shifted ${arc(plots[decision.rows.indexOf(c)])}. A modern orbit model gives roughly ${Math.round(OrbitCheck.separation(8, 10))}″ over those two days. A recording error could still produce the same two entries.`
      : c.doubt ? "The mark preserved a reason to check C. One sighting still gives us no estimate of motion."
        : "Without the first reading there is no way to measure the shift of C. The other three scores fell below the cutoff.";
    return `<p>${who} The object later identified as Neptune was C. ${result}</p>
      <p>These four pairs come from a later reconstruction. They tell us little about the odds of finding C among thousands of stars.</p>`;
  }

  function revealTwins() {
    const target = label(world.target);
    if (selected === null) return `<p>You passed. The worlds differ at ${target}. We skipped the third observation.</p>`;
    const plan = forecast(pairs, selected);
    const zd = pairs.find(p => p.id === selected).first[1];
    const positions = { steadyMotion: "Motion", badFirstReading: "Error on night 1",
      badSecondReading: "Error on night 2", tie: "Tie" };
    const outcome = cause => {
      const result = plan.evaluate(world.observe(selected, cause));
      return cell([positions[cause], arc(FollowUp.sky(result.observed, zd)), positions[result.closest]]);
    };
    const why = selected === world.target ? "You checked the field where the worlds differ."
      : `The difference was in ${target}. All three worlds have a fixed star at ${label(selected)}.`;
    const predicted = key => arc(FollowUp.sky(plan.offsets[key], zd));
    return `<p>${why} For ${label(selected)}, steady motion predicts ${predicted("steadyMotion")} from the first reading. An error on night one predicts ${predicted("badFirstReading")}. An error on night two predicts 0″.</p>
      <table><thead><tr><th>Cause at ${target}</th><th>Night 3 shift at ${label(selected)}</th><th>Closest prediction at ${label(selected)}</th></tr></thead>
      <tbody>${Object.keys(plan.offsets).map(outcome).join("")}</tbody></table>
      <p>The rule compares both components of the shift. A fixed star with ordinary noise can resemble any of these predictions when the shifts are small.</p>`;
  }

  function reveal() {
    const { choice, reason } = decision;
    const headline = choice === null ? "FactGraph passed" : "FactGraph chose " + label(choice);
    const note = reason === "check doubt mark" ? " for the doubt mark" : "";
    el("result").innerHTML = `<h2>${headline}${note}</h2>` + (isSim() ? revealTwins() : revealHistory());
    for (const button of el("fields").children) {
      button.disabled = true;
      if (selected === null) button.setAttribute("aria-pressed", "false");
    }
    el("skip").hidden = true;
    el("observe").disabled = false;
    text("observe", isSim() ? "New simulation" : "Try again");
    el("observe").focus({ preventScroll: true });
    el("result").scrollIntoView({ block: "nearest" });
  }
  const counts = new Map();
  function updateCutoff() {
    const threshold = Number(el("cutoff").value);
    if (!counts.has(threshold)) counts.set(threshold, benchmark(1000, 1795, { threshold }));
    const stats = counts.get(threshold);
    text("cutoffValue", threshold);
    el("counts").innerHTML = [
      ["Visits in each version", stats.chosen, stats.chosen],
      ["Moving objects identified", stats.motionConfirmedWithTwoModels, stats.motionConfirmed],
      ["First-night errors mistaken for motion", stats.badFirstCalledMotionWithTwoModels, stats.badFirstCalledMotion],
      ["Visits to quiet controls", stats.controlChosen, stats.controlChosen],
    ].map(cell).join("");
  }
  el("sensitivity").ontoggle = () => { if (el("sensitivity").open) updateCutoff(); };
  el("cutoff").oninput = updateCutoff;
  for (const [key, url] of Object.entries(Lalande.source)) el(key).href = url;
  el("observe").onclick = () => el("skip").hidden ? render(mode) : reveal();
  el("skip").onclick = () => { selected = null; reveal(); };
  el("change").onclick = () => render(isSim() ? "both" : "sim");
  for (const button of el("editions").children) button.onclick = () => render(button.dataset.mode);
  render("both");
})();
