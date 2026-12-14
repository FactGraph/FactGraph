(() => {
  const get = id => document.getElementById(id);
  const graph = get("graph"), nodes = get("nodes"), inspector = get("inspector");
  const pct = x => x === null ? "—" : x > 0 && x < .0005 ? "<0.1%" :
    x > .9995 && x < 1 ? ">99.9%" : Number((x * 100).toFixed(1)) + "%";
  const bits = x => x === null ? "—" : x === 0 ? "0 bits" :
    x < .005 ? "<0.01 bits" : x.toFixed(2) + " bits";
  const escape = s => s.replaceAll("&", "&amp;").replaceAll("<", "&lt;").replaceAll('"', "&quot;");
  const label = x => escape(x.name || "Unnamed theory");
  const reading = e => e.value === null ? "Withheld" : e.choices[e.value ? 0 : 1];
  const edited = e => e.value !== null && e.value !== Orbits.historical(state.caseId, e.id);
  const cases = { mercury: Orbits.start(), uranus: Orbits.start("uranus") };
  let state = cases.mercury, result, selected = "gap", drag = null;
  const positions = new Map();
  const observation = id => result.measurements.find(e => e.id === id);
  const model = id => result.scores.find(s => s.id === id);
  const available = () => Object.values(Orbits.candidates)
    .filter(m => (m.id === "custom" || state.caseId === "mercury") && !model(m.id));
  const leaders = () => result.scores.filter(s => result.odds.best &&
    Math.abs(s.posterior - result.odds.best.posterior) < 1e-12);
  const dot = '<b class="dot" aria-label="Below cutoff"></b>';
  const jump = (id, text) => `<button class="label" data-go="${id}">${text}</button>`;
  function card(id, cls, contents) {
    return `<button type="button" data-node="${id}" aria-pressed="${id === selected}"
      class="node ${cls} ${id === selected ? 'selected' : ''}">${contents}</button>`;
  }
  function renderNode({ id, kind, value: x }) {
    if (kind === "observation") {
      const pending = x.value === null;
      const text = pending ? '<span class="full">Withheld · </span>' + bits(x.bits) : (edited(x) ? "What if · " : "") + reading(x);
      const warning = x.sharedMisses.length && pending ? '<small class="bad">All could fail</small>' : '';
      return card(id, pending ? "unknown" : "",
        `<strong>${label(x)}</strong><small>${text}</small>${warning}`);
    }
    if (kind === "model") {
      const weak = x.weak.length;
      return card(id, "", `<strong class="label">${weak ? dot : ""}${label(x)}</strong>
        <div class="meter"><i style="width:${100 * x.posterior}%"></i></div>
        <small class="split"><span>Posterior</span><em>${pct(x.posterior)}</em></small>`);
    }
    if (kind === "posterior") {
      const title = !x.best ? "No prediction" : leaders().length > 1 ? "Tied models" : label(x.best);
      return card(id, "output", `<span class="tag">Most likely</span><strong>${title}</strong>
        <span class="result">${pct(x.best?.posterior ?? null)}${leaders().length > 1 ? " each" : ""}</span>`);
    }
    const n = x.gaps.length, hasEvidence = result.measurements.some(e => e.value !== null);
    const status = !hasEvidence ? "No data" : n ? "Open gap" : "No gap";
    const detail = !hasEvidence ? "Withheld" : n ? (n > 1 ? n + " conflicts" : "1 conflict") :
      x.compatible.length + " of " + result.scores.length + " fit";
    return card(id, "output " + (n ? "alert" : hasEvidence ? "clear" : ""),
      `<span class="tag">Model check</span><strong>${status}</strong><span class="result">${detail}</span>`);
  }
  function renderGraph() {
    const focused = document.activeElement?.dataset.node;
    nodes.innerHTML = ["Evidence", "Explanations", "Conclusions"].map(name =>
      `<span class="column">${name}</span>`).join("") + result.nodes.map(renderNode).join("") +
      (available().length ? card("add", "add", "+ Add theory") : "");
    position();
    if (focused) node(focused)?.focus({ preventScroll: true });
  }
  const node = id => nodes.querySelector('[data-node="' + id + '"]');
  const limit = (x, min, max) => Math.max(min, Math.min(x, max));
  function place(el, x, y) {
    el.style.left = limit(x, 4, graph.clientWidth - el.offsetWidth - 4) + "px";
    el.style.top = limit(y, 28, graph.clientHeight - el.offsetHeight - 5) + "px";
  }
  function position() {
    const columns = [result.measurements.map(e => e.id), result.scores.map(m => m.id), ["odds", "gap"]];
    if (node("add")) columns[1].push("add");
    const h = node("shift").offsetHeight;
    const step = h + 15;
    const midSize = step * result.scores.length - 15 + (node("add") ? 57 : 0);
    const height = Math.max(window.innerWidth < 690 ? 360 : 416, midSize + 58);
    graph.style.height = height + "px";
    const w = graph.clientWidth, size = node("shift").offsetWidth;
    const margin = w * (window.innerWidth < 690 ? .018 : .038);
    const center = height / 2 + 15;
    columns.forEach((ids, i) => {
      const left = [margin, (w - size) / 2, w - size - margin][i];
      nodes.querySelectorAll(".column")[i].style.left = left + "px";
      const spacing = i === 0 ? (height - 64) / ids.length : i === 2 ? (height - 82) / 2 : step;
      ids.forEach((id, j) => {
        const el = node(id), pos = positions.get(id);
        const y = i === 1 ? center - midSize / 2 + j * step :
          center + (j - (ids.length - 1) / 2) * spacing - el.offsetHeight / 2;
        place(el, pos ? pos.x * w : left, pos ? pos.y * height : y);
      });
    });
    get("arrange").hidden = !positions.size;
    drawLinks();
  }
  function drawLinks() {
    const paths = [];
    for (const dest of result.nodes) {
      const refs = dest.kind === "model" ? result.measurements.map(e => e.id) : dest.dependencies;
      for (const src of refs) {
        const a = node(src), b = node(dest.id);
        const pending = !dest.dependencies.includes(src);
        const active = selected === src || selected === dest.id;
        const bad = dest.kind === "model" && dest.value.weak.includes(src);
        const right = a.offsetLeft < b.offsetLeft;
        const x = a.offsetLeft + (right ? a.offsetWidth : 0), y = a.offsetTop + a.offsetHeight / 2;
        const X = b.offsetLeft + (right ? 0 : b.offsetWidth), Y = b.offsetTop + b.offsetHeight / 2;
        const d = (X - x) * .52;
        const cls = "link " + (active ? "active" : "faint") + (pending ? " pending" : "") + (bad && active ? " bad" : "");
        const arrow = (right ? -1 : 1) * Math.min(5, Math.abs(d) / 2);
        paths.push({ active, path: `<path class="${cls}" d="M${x} ${y} C${x+d} ${y},${X-d} ${Y},${X} ${Y}"/>
          <path class="${cls}" d="M${X+arrow} ${Y-3} L${X} ${Y} L${X+arrow} ${Y+3}"/>` });
      }
    }
    get("links").innerHTML = paths.sort((a,b) => a.active - b.active).map(x => x.path).join("");
  }

  const head = (tag, title) => `<div class="tag">${tag}</div><h2>${title}</h2>`;
  function slider(key, title, value, max = 1000, min = 0) {
    return `<label class="range"><span class="split"><span>${title}</span>
      <output id="out-${key}">${format(key, value)}</output></span>
      <input type="range" data-key="${key}" min="${min}" max="${max}" value="${Math.round(value*1000)}"></label>`;
  }
  const format = (key, v) => key === "weight" ? v.toFixed(2) + "×" : pct(v);
  function addButtons() {
    const opts = available();
    const names = { relativity: "Add general relativity", local: "Add orbit correction", custom: "Create my own theory" };
    return opts.length ? `<div class="actions">${opts.map((m,i) =>
      `<button data-add="${m.id}" class="action ${i === 0 ? 'primary' : ''}">${names[m.id]}</button>`).join("")}</div>` : "";
  }
  function gapSummary() {
    const { gaps, compatible, cutoff } = result.gap;
    const inputs = result.measurements.filter(e => e.value !== null);
    if (!inputs.length) return head("Model check", "Nothing to check") +
      "<p>Choose an observation and set its value to use it in the model check.</p>";
    if (!gaps.length) {
      const list = compatible.map(id => `<div class="row">${jump(id, label(model(id)))}</div>`).join("");
      return head("Model check", "No open gap") + `<p>These models give each recorded outcome at least ${pct(cutoff)} probability. Passing this check doesn’t prove a theory.</p>` + list;
    }
    return head("Model check", "What’s missing?") +
      `<p>Every model puts at least one outcome below ${pct(cutoff)}. Here’s what each struggles to explain.</p>` +
      gaps.map((set, i) => `<section>${gaps.length > 1 ? '<h3>Conflict ' + (i+1) + '</h3>' : ''}
        ${set.map(id => {
          const e = observation(id);
          return `<div class="row"><strong>${label(e)} · ${reading(e)}</strong></div>` +
            result.scores.filter(m => m.weak.includes(id)).map(m =>
              `<div class="split row">${jump(m.id, label(m))}<b class="bad">${pct(m.likelihood[id])}</b></div>`).join("");
        }).join("")}</section>`).join("");
  }
  function suggestion() {
    const e = observation("light");
    if (e && e.value === null) {
      if (model("local") && model("relativity") &&
          result.measurements.filter(r => r.value !== null).every(r => model("local").yes[r.id] === model("relativity").yes[r.id])) {
        return `<p>The orbit correction and relativity agree on every observation in use. Their odds stay at the prior odds.</p>
          <button class="row" data-go="light">Test them with starlight →</button>`;
      }
      if (model("local") || model("relativity")) return `<p>Try adding the other explanation before you reveal the eclipse result.</p>`;
      if (observation("shift").value && observation("sighting").value === false && result.gap.gaps.length)
        return `<p>Can you explain the extra motion and still account for the failed search?</p>`;
      return "";
    }
    if (state.caseId === "uranus" && !edited(observation("sighting")) && observation("sighting").value)
      return `<p>The search turned up Neptune. Try withholding that observation to see what the orbit alone tells you.</p>`;
    return "";
  }
  function gapPanel() {
    return slider("cutoff", "Flag outcomes below", state.cutoff, 500, 1) +
      `<div class="rule" id="summary">${gapSummary()}</div>` +
      `<div id="suggestion">${suggestion()}</div>` + addButtons();
  }
  function modelSummary(m) {
    const rows = Object.entries(m.likelihood).map(([id, p]) =>
      `<div class="split row">${jump(id, label(observation(id)) + " · " + reading(observation(id)))}
        <b class="${m.weak.includes(id) ? 'bad' : ''}">${pct(p)}</b></div>`).join("");
    const fixes = m.bounds.map(b => positive[b.id] + (b.atLeast ? " ≥ " : " ≤ ") + pct(b.boundary));
    return `<div class="split row"><span>Prior → posterior</span><b>${pct(m.prior)} → ${pct(m.posterior)}</b></div>
      ${rows ? '<h3>Chance of each recorded outcome</h3>' + rows : ''}
      ${fixes.length ? '<p class="bad">To clear the cutoff, this model needs<br>' + fixes.join('<br>') + '</p>' : ''}`;
  }
  const positive = { shift: "Orbit discrepancy present", sighting: "Planet found", light: "Bending above 1.3″" };
  function modelPanel(m) {
    const custom = m.id === "custom";
    return head("Explanation", custom ? "Your theory" : label(m)) +
      (custom ? `<input id="name" type="text" aria-label="Theory name" maxlength="22" value="${label(m)}">` : "") +
      `<p>${m.note}</p>` +
      slider("weight", "Prior weight", m.weight, 5000, 10) +
      `<h3>Assumed chances if true</h3>` +
      result.measurements.map(e => slider(e.id, positive[e.id], m.yes[e.id])).join("") +
      `<div class="rule" id="summary">${modelSummary(m)}</div>` +
      `<div class="actions"><button class="action" data-go="gap">Check all models →</button>
        ${Orbits.candidates[m.id] ? '<button class="action" id="remove">Remove theory</button>' : ''}</div>`;
  }
  function evidencePanel(e) {
    const historical = Orbits.historical(state.caseId, e.id);
    const [source, url] = Orbits.sources[e.source];
    const action = e.id === "light" ? "Use 1919 result" : "Use historical result";
    const info = e.bits === 0 ? "<p>This test adds no information about which candidate is right.</p>" : "";
    const shared = e.sharedMisses.map(value =>
      `<p class="bad">Every candidate puts “${e.choices[value ? 0 : 1]}” below the ${pct(state.cutoff)} cutoff.</p>`).join("");
    const forecast = e.value === null ? "Before measuring" : "With this result withheld";
    return head("Evidence", label(e)) + `<p>${e.note}</p>
      <a class="fine" href="${url}" target="_blank" rel="noopener">${source} ↗</a>
      <div class="choices">${[true,false,null].map((v,i) =>
        `<button aria-pressed="${e.value === v}" data-value="${v}">${e.choices[i] ?? "Withhold"}</button>`).join("")}</div>
      ${e.value !== historical ? `<div class="actions"><button class="action primary" data-value="${historical}">${action}</button></div>` : ""}
      <h3 class="rule">${forecast}</h3>
      <div class="split row"><span>${positive[e.id]}</span><b>${pct(e.predictive)}</b></div>
      <div class="split row"><span>Expected information gain</span><b>${bits(e.bits)}</b></div>
      ${info}${shared}<h3>Chance of “${e.choices[0]}” by model</h3>
      ${result.scores.map(m => `<div class="split row">${jump(m.id, label(m))}<b>${pct(m.yes[e.id])}</b></div>`).join("")}
      <div class="actions"><button data-go="gap" class="action">Check all models →</button></div>`;
  }
  function oddsPanel() {
    const order = result.scores.slice().sort((a,b) => b.posterior - a.posterior);
    return head("Most likely", "Relative odds") +
      `<p>${result.odds.best ? "Only these candidates share the probability. A large share can still go to an explanation that fits poorly." :
        "Every model gives the evidence zero probability. The posterior is undefined. Change a prediction or withhold an observation."}</p>
      <h3>Prior → posterior</h3>
      ${order.map(m => `<div class="split row">${jump(m.id, label(m))}<b>${pct(m.prior)} → ${pct(m.posterior)}</b></div>`).join("")}
      ${suggestion()}
      <div class="actions"><button class="action" data-go="gap">Check all models →</button></div>`;
  }
  function renderPanel() {
    if (selected === "add") {
      inspector.innerHTML = head("New explanation", "What might fit?") +
        (state.caseId === "mercury" ? "<p>The orbit correction fixes Mercury by hand. General relativity also predicts how much starlight bends near the Sun. Give them both a chance before you reveal the eclipse result.</p>" : "") +
        "<p>You can also enter your own predictions and choose a prior weight.</p>" + addButtons();
    } else if (selected === "gap") inspector.innerHTML = gapPanel();
    else if (selected === "odds") inspector.innerHTML = oddsPanel();
    else if (observation(selected)) inspector.innerHTML = evidencePanel(observation(selected));
    else inspector.innerHTML = modelPanel(model(selected));
  }

  function render(id, scroll = false) {
    selected = id;
    result = Orbits.solve(state);
    document.querySelectorAll("[data-case]").forEach(b =>
      b.setAttribute("aria-pressed", b.dataset.case === state.caseId));
    renderGraph();
    renderPanel();
    if (scroll && window.innerWidth <= 960) inspector.scrollIntoView({ block: "nearest" });
  }
  function resetLayout() {
    positions.clear();
    position();
  }
  get("explain").onclick = () => get("method").showModal();
  get("arrange").onclick = resetLayout;
  get("reset").onclick = () => {
    positions.clear();
    state = cases[state.caseId] = Orbits.start(state.caseId);
    render("gap");
  };
  document.querySelectorAll("[data-case]").forEach(b => b.onclick = () => {
    positions.clear();
    state = cases[b.dataset.case];
    render("gap");
  });
  nodes.onclick = event => {
    const el = event.target.closest("[data-node]");
    if (!el || (drag?.moved && event.detail)) return;
    render(el.dataset.node, true);
    if (event.detail === 0) inspector.focus({preventScroll:true});
  };
  inspector.onclick = event => {
    const b = event.target.closest("button");
    if (!b) return;
    if (b.dataset.go) render(b.dataset.go, true);
    if (b.dataset.add) {
      Orbits.add(state, b.dataset.add);
      render(b.dataset.add === "custom" ? "custom" : "gap", true);
    }
    if (b.id === "remove") {
      state.models = state.models.filter(m => m.id !== selected);
      positions.delete(selected);
      render("gap", true);
    }
    if (b.dataset.value) {
      state.observations.find(e => e.id === selected).value = JSON.parse(b.dataset.value);
      render(selected, true);
    }
    if (event.detail === 0) inspector.focus({preventScroll:true});
  };
  inspector.oninput = event => {
    const el = event.target, key = el.dataset.key;
    const m = state.models.find(m => m.id === selected);
    if (el.id === "name") m.name = el.value;
    else if (key) {
      const v = Number(el.value) / 1000;
      if (key === "cutoff") state.cutoff = v;
      else if (key === "weight") m.weight = v;
      else m.yes[key] = v;
      get("out-" + key).textContent = format(key, v);
    } else return;
    result = Orbits.solve(state);
    renderGraph();
    get("summary").innerHTML = m ? modelSummary(model(selected)) : gapSummary();
    if (get("suggestion")) get("suggestion").innerHTML = suggestion();
  };
  nodes.onpointerdown = event => {
    drag = null;
    const el = event.target.closest("[data-node]");
    if (!el || el.dataset.node === "add" || event.button || window.innerWidth < 690) return;
    el.setPointerCapture(event.pointerId);
    drag = { el, x: event.clientX, y: event.clientY, left: el.offsetLeft, top: el.offsetTop, moved: false };
  };
  nodes.onpointermove = event => {
    if (!drag || !drag.el.hasPointerCapture(event.pointerId)) return;
    const dx = event.clientX - drag.x, dy = event.clientY - drag.y;
    if (!drag.moved && Math.hypot(dx, dy) < 4) return;
    drag.moved = true;
    const el = drag.el;
    el.classList.add("dragging");
    place(el, drag.left + dx, drag.top + dy);
    positions.set(el.dataset.node, { x: el.offsetLeft/graph.clientWidth, y: el.offsetTop/graph.clientHeight });
    drawLinks();
    get("arrange").hidden = false;
  };
  nodes.onlostpointercapture = () => drag?.el.classList.remove("dragging");
  render("gap");
  new ResizeObserver(() => position()).observe(get("viewport"));
})();
