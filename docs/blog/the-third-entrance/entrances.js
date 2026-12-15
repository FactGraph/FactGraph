"use strict";

// A is the time both Sixth Avenue street elevators are down, B the part
// shared with Seventh. Both platform elevators worked throughout this block.
function december(a, b, access) {
  if (!Number.isInteger(a) || a < 0 || a > 37 ||
      !Number.isInteger(b) || b < 0 || b > Math.min(a, 20)) {
    throw new RangeError("Impossible December overlap");
  }
  const east = 37 - a;
  const alone = a - b;
  return { east, alone, none: b, available: east + (access ? alone : 0) };
}

function setup() {
  const el = id => document.getElementById(id);
  const both = el("both");
  const all = el("all");
  const access = el("access");
  const marks = Array.from({length: 37}, () =>
    el("strip").appendChild(document.createElement("i")));

  function draw() {
    const a = both.valueAsNumber;
    const max = Math.min(a, 20);
    const b = Math.min(all.valueAsNumber, max);
    all.max = max;
    all.value = b;
    all.disabled = max === 0;
    const state = december(a, b, access.checked);
    el("both-value").textContent = a;
    el("all-value").textContent = b;
    for (const key of ["east", "alone", "none", "available"]) {
      el(key).textContent = state[key];
    }
    marks.forEach((mark, i) => {
      mark.className = i < state.east ? "east" : i < 37 - b ? "alone" : "none";
    });
    const extra = state.alone;
    const duration = extra === 1 ? "1 minute" : extra + " minutes";
    el("explain").textContent = extra === 0
      ? "Whenever Seventh works in these minutes, the northeast elevator works too."
      : access.checked
        ? "Seventh Avenue adds " + duration + " beyond what the northeast corner covers."
        : "Only Seventh Avenue works for " + duration + ". You can’t get there in time.";
  }

  for (const control of [both, all, access]) control.addEventListener("input", draw);
  el("reset").addEventListener("click", () => {
    both.value = 20;
    all.max = 20;
    all.value = 20;
    access.checked = true;
    draw();
  });
  draw();
  el("try").hidden = false;
}

if (typeof module !== "undefined" && module.exports) module.exports = { december };
else setup();
