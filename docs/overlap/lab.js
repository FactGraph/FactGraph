(() => {
  "use strict";
  const byId = id => document.getElementById(id);
  const patterns = {
    start: [[1], [2], [2, 3, 4], [3, 4, 5]],
    reveal: [[1], [2], [2, 3, 4], [1, 3, 4]],
    four: [[1], [1], [2, 3, 4], [2, 3, 4]],
    none: [[1], [4], [1, 2, 3], [4, 5, 6]]
  };
  const members = [1, 2, 3, 4, 5, 6];
  const labels = ["North on Monday", "North on Tuesday", "South on Monday", "South on Tuesday"];
  const visits = byId("visits");
  const instruction = byId("instruction");
  const startText = instruction.textContent;
  const history = [];
  let plan = patterns.start;
  let picked = null;

  function cell(row, member) {
    const button = document.createElement("button");
    button.type = "button";
    button.addEventListener("click", () => choose(row, member));
    button.addEventListener("keydown", event => {
      const moves = {
        ArrowRight: [0, 1], ArrowLeft: [0, -1], ArrowUp: [-1, 0], ArrowDown: [1, 0]
      };
      if (event.key === "Escape") {
        picked = null;
        draw("Cancelled.");
      } else if (Object.hasOwn(moves, event.key)) {
        event.preventDefault();
        const [y, x] = moves[event.key];
        buttons[row + y]?.[member - 1 + x]?.focus();
      }
    });
    return button;
  }

  const buttons = [...visits.tBodies[0].rows].map((tr, i) => members.map(m => {
    const button = cell(i, m);
    tr.insertCell().append(button);
    return button;
  }));
  const outcomes = members.map(() => visits.tFoot.rows[0].insertCell());

  function draw(message) {
    let same = 0;
    let switched = 0;
    for (const member of members) {
      const hits = plan.map(line => line.includes(member));
      const kind = Overlap.classify(hits);
      if (kind === "same") same++;
      if (kind === "switch") switched++;
      hits.forEach((hit, i) => {
        const button = buttons[i][member - 1];
        const selected = picked?.row === i && picked.member === member;
        const available = picked?.row === i && !hit;
        button.classList.toggle("picked", selected);
        button.classList.toggle("available", available);
        button.setAttribute("aria-pressed", String(hit));
        const action = selected ? "Selected. Press to cancel." : hit ? "Visit. Press to move."
          : available ? "Empty. Press to move here." : "Empty.";
        button.setAttribute("aria-label", labels[i] + ", member " + member + ". " + action);
      });
      const td = outcomes[member - 1];
      td.className = kind;
      td.textContent = { same: "✓", switch: "⇄", other: "·" }[kind];
      td.setAttribute("aria-label", {
        same: "Same branch", switch: "Had to switch", other: "Fewer than two days"
      }[kind]);
    }
    byId("both").textContent = same + switched;
    byId("regular").textContent = same;
    byId("changed").textContent = switched;
    byId("undo").disabled = !history.length && !picked;
    instruction.textContent = picked
      ? labels[picked.row] + ". Choose an empty circle in this row or press the selected visit again to cancel."
      : startText;
    byId("spoken").textContent = picked ? instruction.textContent :
      message + " " + (same + switched) + " visited both days. " + same +
        " returned to the same branch. " + switched + " had to switch.";
  }

  function replace(next, message) {
    history.push(plan);
    plan = next;
    picked = null;
    draw(message);
  }

  function choose(row, member) {
    if (plan[row].includes(member)) {
      picked = picked?.row === row && picked.member === member ? null : { row, member };
      draw("Selection cleared.");
    } else if (picked?.row === row) {
      const next = plan.map((line, i) => i !== row ? line :
        line.map(m => m === picked.member ? member : m));
      replace(next, "Moved the visit at " + labels[row] + " to member " + member + ".");
    } else {
      const prompt = picked ? "Choose an empty circle for " + labels[picked.row] + "." :
        "Start with a filled circle. That’s a visit you can move.";
      byId("spoken").textContent = instruction.textContent = prompt;
    }
  }

  byId("undo").addEventListener("click", () => {
    if (!picked && history.length) plan = history.pop();
    picked = null;
    draw("Undone.");
  });
  byId("reset").addEventListener("click", () => {
    plan = patterns.start;
    history.length = 0;
    picked = null;
    byId("answer").open = false;
    draw("Reset.");
  });
  for (const name of ["reveal", "four", "none"]) {
    byId(name).addEventListener("click", () => {
      replace(patterns[name], "Showing an example.");
      byId("answer").open = true;
      const view = byId("register").getBoundingClientRect();
      if (view.top < 0 || view.bottom > innerHeight) {
        byId("register").scrollIntoView({ block: "start" });
      }
    });
  }
  draw("");
  byId("register").hidden = false;

  const form = document.querySelector("form");
  const people = byId("population");
  const counts = byId("counts");
  const source = {
    library: "Each row is a branch. The columns are Monday and Tuesday. A hit is a visit.",
    pair: "Two regions from Table 23. A hit means activation. The columns are faces, objects, letters and false fonts.",
    marked: "All 17 regions marked d in Table 23. A hit means activation. The columns are faces, objects, letters and false fonts.",
    ones: "Two people. All four cells have one hit each.",
    corners: "Two people. Only the opposite corners have hits."
  };
  const wording = {
    library: ["Returned to the same branch", "Visited both days", "Visited both days and had to switch"],
    study: ["One region responded to all four categories", "Each category got a response somewhere",
      "All four got a response, but it took several regions"],
    other: ["One row covers every column", "Every column has a hit somewhere",
      "Every column has a hit, but it takes several rows"]
  };
  const presets = document.querySelectorAll("[data-example]");
  const setPreset = key => {
    for (const button of presets) button.setAttribute("aria-pressed", String(button.dataset.example === key));
    byId("context").textContent = source[key] || "Each person can have one hit per cell.";
    const kind = key === "pair" || key === "marked" ? "study" : key === "library" ? key : "other";
    wording[kind].forEach((text, i) => {
      byId("results").tBodies[0].rows[i].cells[0].textContent = text;
    });
  };

  function invalidate() {
    byId("computed").hidden = true;
    byId("err").textContent = "";
    byId("pending").hidden = false;
    byId("announced").textContent = "";
    counts.removeAttribute("aria-invalid");
    people.removeAttribute("aria-invalid");
  }

  function show() {
    invalidate();
    let result;
    try {
      result = Overlap.calculate(people.value, counts.value);
    } catch (error) {
      byId("pending").hidden = true;
      byId("err").textContent = error.message;
      const field = /^\d+$/.test(people.value.trim()) ? counts : people;
      field.setAttribute("aria-invalid", "true");
      field.focus();
      return false;
    }
    const { same, varying, extra, trace: t } = result;
    const answers = [same, varying, extra];
    const readout = [];
    const body = byId("results").tBodies[0];
    answers.forEach(([lo, hi], i) => {
      const cells = body.rows[i].cells;
      cells[1].textContent = lo;
      cells[2].textContent = hi;
      readout.push(cells[0].textContent + ". Fewest " + lo + ". Most " + hi + ".");
    });
    const parts = [
      "The whole group contains " + t.n + (t.n === 1n ? " person." : " people."),
      "Add the column totals after capping each at the group size. Subtract the largest row total (row " +
        t.row + "). This leaves " + t.cover + " − " + t.largest + " = " + (t.cover - t.largest) + ".",
      "Take the smallest column total (column " + t.col + "). Subtract the hits already needed for full rows. This leaves " +
        t.smallest + " − " + t.forced + " = " + (t.smallest - t.forced) + "."
    ];
    parts.forEach((text, i) => { byId("calculation").children[i].textContent = text; });
    byId("computed").hidden = false;
    byId("pending").hidden = true;
    byId("announced").textContent = readout.join(" ");
    return true;
  }

  function loadExample(key) {
    const example = Overlap.examples[key];
    people.value = String(example.people);
    const width = Math.max(...example.rows.flat().map(cell => String(cell).length));
    counts.value = example.rows.map(row => row.map(x => String(x).padStart(width)).join("  ")).join("\n");
    counts.rows = Math.min(8, Math.max(4, example.rows.length));
    setPreset(key);
    show();
  }

  for (const button of presets) {
    button.addEventListener("click", () => {
      loadExample(button.dataset.example);
      if (!form.contains(button)) byId("calculator").scrollIntoView({ block: "start" });
    });
  }
  form.addEventListener("input", () => {
    invalidate();
    setPreset("");
  });
  form.addEventListener("submit", event => {
    event.preventDefault();
    if (show() && byId("results").getBoundingClientRect().bottom > innerHeight) {
      byId("result-title").scrollIntoView({ block: "start" });
    }
  });
  loadExample("library");
  document.querySelector(".calculator").hidden = false;
  document.querySelectorAll(".variants").forEach(group => { group.hidden = false; });
})();
