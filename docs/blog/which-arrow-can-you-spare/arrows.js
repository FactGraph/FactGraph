"use strict";

// Page 2 of the paper. Use the order in vectors.py, numbered from 1 for readers.
function construction() {
  const axes = Array.from({length:9}, (_, i) => i + 1);
  const core = axes.slice(0, 8);
  const rows = core.map(i => ({at: i, coefficients: axes.map(a => Number(a === i))}));
  for (const left of core) {
    for (const right of core) {
      if (right <= left) continue;
      const inside = [left, right, 9];
      for (const at of inside) {
        const coefficients = axes.map(a => a === at ? 3 : inside.includes(a) ? -1 : -5);
        rows.push({at, inside, coefficients});
      }
    }
  }
  return rows;
}

function products(rows, direction) {
  return rows.map(({coefficients}) =>
    coefficients.reduce((sum, value, i) => sum + value * direction[i], 0));
}

function remove(rows, number) {
  const selected = rows[number - 1];
  // For an axis, pick any pair containing it, and double the ninth coordinate.
  const {inside, at} = selected.inside ? selected :
    rows.find(row => row.at === 9 && row.inside.includes(number));
  const direction = Array.from({length:9}, (_, i) =>
    Number(inside.includes(i + 1)) + Number(at === i + 1));
  const scores = products(rows, direction);
  const hits = scores.flatMap((score, i) => score > 0 ? [i + 1] : []);
  const remaining = hits.filter(i => i !== number);
  if (hits.length !== 3 || remaining.length !== 2) {
    throw Error("The selected arrow needs a witness with exactly three hits.");
  }
  return {direction, scores, remaining};
}

function compass() {
  const dial = document.querySelector(".dial");
  const letters = [...dial.querySelectorAll("text")];
  const rays = dial.querySelectorAll(".ray");
  const cut = document.getElementById("cut");
  const restore = document.getElementById("restore");
  const caption = document.getElementById("seven");
  const controls = dial.querySelector(".letters");
  const buttons = letters.map((label, i) => {
    const button = document.createElement("button");
    button.type = "button";
    button.textContent = label.textContent;
    button.style.left = (50 + 100 * label.x.baseVal[0].value / 512) + "%";
    button.style.top = (50 + 100 * label.y.baseVal[0].value / 512) + "%";
    button.setAttribute("aria-label", "Remove arrow " + button.textContent);
    button.onclick = () => show(button.getAttribute("aria-pressed") === "true" ? -1 : i);
    const target = document.createElementNS("http://www.w3.org/2000/svg", "path");
    target.setAttribute("d", "M0 -42V-174");
    target.setAttribute("stroke", "transparent");
    target.setAttribute("stroke-width", "38");
    rays[i].append(target);
    rays[i].onclick = () => button.click();
    controls.append(button);
    return button;
  });

  function show(removed) {
    const centre = Math.max(removed, 0);
    const keep = [];
    cut.setAttribute("transform", rays[centre].getAttribute("transform"));
    buttons.forEach((button, i) => {
      const gap = Math.abs(i - centre);
      const hit = Math.min(gap, buttons.length - gap) <= 1 && removed !== i;
      if (hit) keep.push(button.textContent);
      button.setAttribute("aria-pressed", String(removed === i));
      for (const element of [button, rays[i]]) {
        element.classList.toggle("hit", hit);
        element.classList.toggle("removed", removed === i);
      }
    });
    restore.hidden = removed < 0;
    caption.textContent = removed < 0 ? "Choose a letter to remove an arrow." :
      "Without " + buttons[removed].textContent + ", only " + keep.join(" and ") + " point into gold.";
  }
  restore.onclick = () => {
    const current = controls.querySelector('[aria-pressed="true"]');
    show(-1);
    current.focus();
  };
  show(-1);
  dial.classList.add("ready");
}

function tryDirection(rows, raw) {
  // Two commas must not silently insert a zero.
  const cells = raw.trim().replaceAll("−", "-").split(/\s*,\s*|\s+/);
  if (cells.length !== 9 || cells.some(c => !/^[+-]?[0-9]{1,3}$/.test(c))) {
    return {error:"Use nine whole numbers from −999 to 999."};
  }
  const z = cells.map(Number);
  if (z.every(x => x === 0)) return {error:"The zero vector has no direction. Change at least one number."};
  const scores = products(rows, z);
  return {
    hits:scores.flatMap((s, i) => s > 0 ? [i+1] : []),
    zero:scores.filter(s => s === 0).length,
    negative:scores.filter(s => s < 0).length,
  };
}

function challenge(rows) {
  const input = document.getElementById("try-vector");
  const output = document.getElementById("answer");
  const list = document.getElementById("positive");
  function calculate() {
    const result = tryDirection(rows, input.value);
    input.setAttribute("aria-invalid", String(!!result.error));
    if (result.error) {
      output.textContent = result.error;
      list.textContent = "";
      return;
    }
    const {hits, zero, negative} = result;
    output.textContent = hits.length + " positive, " + zero + " zero and " + negative + " negative.";
    list.textContent = "Arrows with a positive score\n" + hits.join(", ");
  }
  input.oninput = calculate;
  document.querySelectorAll("[data-direction]").forEach(button => {
    button.onclick = () => {
      input.value = button.dataset.direction;
      calculate();
    };
  });
  calculate();
  document.getElementById("challenge").hidden = false;
}

function experiment() {
  const get = id => document.getElementById(id);
  const rows = construction();
  const signed = value => String(value).replace("-", "−");
  const values = vector => vector.map(signed).join(" ");
  const controls = [], entries = [];
  rows.forEach(({coefficients}, i) => {
    const label = document.createElement("label");
    const input = document.createElement("input");
    input.type = "radio";
    input.name = "arrow";
    input.value = String(i + 1);
    input.autocomplete = "off";
    input.onchange = () => display(i + 1);
    const text = document.createElement("span");
    text.textContent = input.value;
    label.append(input, text);
    get(i < 8 ? "core" : "blocks").append(label);
    controls.push(input);

    const tr = document.createElement("tr");
    const name = document.createElement("th");
    name.scope = "row";
    tr.append(name, document.createElement("td"), document.createElement("td"));
    tr.cells[1].textContent = values(coefficients);
    get("products").append(tr);
    entries.push(tr);
  });

  function display(number) {
    const {direction, scores, remaining} = remove(rows, number);
    const [a, b] = remaining;
    const dot = i => scores[i - 1];
    controls.forEach((input, i) => {
      const kept = remaining.includes(i + 1);
      const gone = number === i + 1;
      const label = "Arrow " + (i + 1);
      input.setAttribute("aria-label", label + (kept ? ", still positive" : gone ? ", removed" : ""));
      input.parentElement.classList.toggle("positive", kept);
      const row = entries[i];
      row.className = kept ? "positive" : gone ? "removed" : "";
      row.cells[0].textContent = (i + 1) + (gone ? " out" : "");
      row.cells[2].textContent = signed(scores[i]);
    });
    get("prompt").textContent = "Without arrow " + number + ", face this way";
    get("vector").textContent = "(" + direction.join(", ") + ")";
    get("conclusion").textContent = "Only two hits. Arrow " + a + " scores " + dot(a)
      + " and arrow " + b + " scores " + dot(b) + ".";
    get("sample").textContent = "Arrow " + number + " would score " + dot(number)
      + ". Of the 91 left, " + scores.filter(x => x === 0).length + " score zero and "
      + scores.filter(x => x < 0).length + " score below zero.";
    get("products").closest(".sums").scrollTop = 0;
  }

  controls[10].checked = true;
  display(11);
  get("experiment").hidden = false;
  challenge(rows);
}

if (typeof module !== "undefined") module.exports = {construction, remove, tryDirection};
if (typeof document !== "undefined") {
  compass();
  experiment();
}
