"use strict";

// Positions and multiplicities on page 9. Each code names the corners
// in cyclic order. Repeated tests carry their printed multiplicity.
const extras = [2, 1, 2, 1, 1, 1, 1, 2, 1, 2, 0, 1, 0, 1, 0];
const blocks = [
  { copies: 1, codes: `0127 0128 014C 014D 017E 0237 0346 0456 048B 0567 0ABC 1237 123B 125D 159D
      1789 1ABC 2349 234B 235D 235E 2457 2678 2679 26AE 2789 289A 2BDE 3459 345B
      345C 3569 37AE 3BCD 456C 456D 467A 467B 478B 4CDE 567D 589B 589C 5ABC 678D
      6BCD 7ABD 8CDE 9CDE` },
  { copies: 2, codes: `0129 019E 02AE 0678 0789 089A 0ACD 1239 1347 2568 79AE 9BCE` },
  { copies: 3, codes: `0ADE 9ABE` },
];

const tests = blocks.flatMap(({copies, codes}) => codes.split(/\s+/).map(code =>
  ({code, copies, corners: Array.from(code, c => parseInt(c, 15))})));
const nameAt = i => i.toString(15).toUpperCase();

function checkArc(start, size) {
  const selected = extras.map((_, i) => (i + 15 - start) % 15 < size);
  const add = size === 1 ? 0 : extras.reduce((n, y, i) => n + (selected[i] ? y : 0), 0);
  const base = 6 * (size - 1);
  const allowance = base + add;
  const pass = tests.map(({corners: [a, b, c, d]}) =>
    (selected[a] || selected[c]) && (selected[b] || selected[d]));
  const passed = tests.reduce((n, test, i) => n + (pass[i] ? test.copies : 0), 0);
  return {selected, base, add, allowance, pass, passed, spare: allowance - passed};
}

const gcd = (a, b) => b === 0 ? a : gcd(b, a % b);

function balance(counts) {
  const empty = counts.indexOf(10);
  if (empty >= 0) return {empty};
  const step = counts.map(n => n + 1);
  const product = step.reduce((a, b) => a / gcd(a, b) * b, 1);
  const weights = step.map(i => product / i);
  return {empty, step, product, weights, sum: weights.reduce((a, b) => a + b)};
}

if (typeof module !== "undefined" && module.exports) {
  module.exports = {balance, checkArc, tests, extras};
} else {
  init();
}

function init() {
  const el = id => document.getElementById(id);
  const text = (id, value) => { el(id).textContent = value; };
  const keys = [...document.querySelectorAll(".ray-key")];
  const rows = [...document.querySelectorAll(".ray")];
  const rays = "ABCD";
  const stack = Array(9).fill(0);

  function updateBalance() {
    const counts = keys.map((_, i) => stack.filter(k => k === i).length);
    const {empty, step, weights, product, sum} = balance(counts);
    const full = stack.length === 10;
    text("gone", stack.length + " of 40 erased");
    el("undo").disabled = stack.length === 0;
    el("clear").disabled = stack.length === 0;
    el("nine").disabled = counts[0] === 9 && stack.length === 9;
    keys.forEach((key, i) => {
      key.setAttribute("aria-label", "Erase nearest on " + rays[i] + ". " + (10 - counts[i]) + " left.");
      key.setAttribute("aria-disabled", String(full));
      key.disabled = false;
      rows[i].querySelectorAll(".bead").forEach((circle, j) => {
        circle.classList.toggle("erased", j < counts[i]);
        circle.classList.toggle("chosen", empty < 0 && j === counts[i]);
      });
    });
    el("balance").classList.toggle("lost", empty >= 0);
    el("multipliers").replaceChildren();
    el("multipliers").closest("table").hidden = empty >= 0;
    text("ray-help", full ? "Ten erased. Undo a move or restore all forty." :
      "Choose a letter to erase the nearest point on that ray.");
    const action = empty < 0 ? "Check the weights" : "See why";
    el("show-weights").firstChild.nodeValue = action + " ";
    text("weight-status", el("gone").textContent + ". " + (empty < 0 ?
      "Still in balance. Steps " + step.join(", ") + ". Weights " + weights.join(", ") + "." :
      "No balance. Ray " + rays[empty] + " is empty."));
    if (empty >= 0) {
      text("equation", "No points left on " + rays[empty] + ".");
      text("balance-result", "You broke the balance.");
      text("measure-title", "Ray " + rays[empty] + " is empty");
      text("measure-reason", empty === 3 ?
        "Every point left moves right, forward or up. None moves the other way." :
        "Only D moves " + ["left","back","down"][empty] + ". With no point on " + rays[empty] +
        " to cancel that move, D needs weight zero. The two remaining directions cannot cancel each other.");
      return;
    }
    text("balance-result", "Still in balance.");
    text("equation", weights.map((w, i) => w + " × " + (step[i] === 1 ? "" : step[i]) + rays[i]).join(" + "));
    text("measure-title", "Your four points");
    weights.forEach((w, i) => {
      const tr = document.createElement("tr");
      [rays[i], step[i], w, product].forEach((v, j) => {
        const td = document.createElement(j ? "td" : "th");
        if (!j) td.scope = "row";
        td.textContent = v;
        tr.append(td);
      });
      el("multipliers").append(tr);
    });
    text("measure-reason", "Each direction contributes " + product + (product === 1 ? " unit." : " units.") +
      " Divide the weights by " + sum + " so they add up to one. Give every other point weight zero.");
  }

  keys.forEach((key, i) => key.addEventListener("click", () => {
    if (stack.length < 10) { stack.push(i); updateBalance(); }
  }));
  el("undo").addEventListener("click", () => { stack.pop(); updateBalance(); });
  el("clear").addEventListener("click", () => { stack.length = 0; updateBalance(); });
  el("nine").addEventListener("click", () => { stack.length = 9; stack.fill(0); updateBalance(); });
  updateBalance();

  // A regular polygon makes the endpoint count easy to see. Its shape
  // has no role in the test. We never test a line’s distance to the centre.
  const xy = (i, r = 146) => {
    const a = i * 2 * Math.PI / 15;
    return [190 + r * Math.sin(a), 190 - r * Math.cos(a)];
  };
  function svg(parent, tag, attributes) {
    const node = document.createElementNS("http://www.w3.org/2000/svg", tag);
    for (const [key, value] of Object.entries(attributes)) node.setAttribute(key, value);
    parent.append(node);
    return node;
  }
  svg(el("framework"), "polygon", {points: extras.map((_, i) => xy(i).join(",")).join(" ")});
  const dots = extras.map((_, i) => {
    const [cx, cy] = xy(i), [x, y] = xy(i, 174);
    const group = svg(el("vertices"), "g", {});
    svg(group, "circle", {cx, cy, r:12, class:"end"});
    svg(group, "circle", {cx, cy, r:6.5, class:"dot"});
    svg(group, "text", {x, y:y + 6.5, "text-anchor":"middle"}).textContent = nameAt(i);
    return group;
  });
  let start = 0, test = tests.findIndex(t => t.code === "0ABC");
  const codes = tests.map(({code, copies}, i) => {
    if (i === 0 || copies !== tests[i - 1].copies) {
      const p = document.createElement("p");
      p.textContent = ["", "Count once", "Count twice", "Count three times"][copies];
      el("test-list").append(p);
    }
    const button = document.createElement("button");
    button.type = "button";
    button.textContent = code;
    button.addEventListener("click", () => {
      test = i;
      updateArc();
      el("ring").focus({preventScroll:true});
      el("ring").scrollIntoView({block:"start"});
    });
    el("test-list").append(button);
    return button;
  });

  function updateArc() {
    const size = el("length").valueAsNumber;
    const result = checkArc(start, size);
    const {selected, passed, spare, allowance, base, add} = result;
    const {code, corners, copies} = tests[test];
    const [a, b, c, d] = corners;
    const verdict = result.pass[test] ? "Pass" : "Miss";
    dots.forEach((node, i) => {
      node.classList.toggle("inside", selected[i]);
      node.classList.toggle("corner", corners.includes(i));
    });
    const points = Array.from({length: size}, (_, j) => xy(start + j).join(","));
    el("arc-outline").setAttribute("d", "M" + points.join(" L") + (size === 15 ? " Z" : ""));
    function draw(id, i, j) {
      const line = el(id);
      const [x1, y1] = xy(i), [x2, y2] = xy(j);
      for (const [key, value] of Object.entries({x1, y1, x2, y2})) line.setAttribute(key, value);
      line.classList.toggle("miss", !selected[i] && !selected[j]);
    }
    draw("diagonal1", a, c);
    draw("diagonal2", b, d);
    const label = nameAt(start);
    const hits = [a, b, c, d].filter(i => selected[i]).map(nameAt);
    text("diagram-title", "Arc from " + label + " of length " + size + ". Corners hit in test " +
      code + (hits.length ? " are " + hits.join(", ") : " are none") + ".");
    text("start", label);
    text("size", size);
    text("test-label", "Test " + code + (copies > 1 ? " × " + copies : ""));
    text("tested", verdict);
    el("tested").classList.toggle("miss", !result.pass[test]);
    const unmarked = [[a, c], [b, d]].filter(([i, j]) => !selected[i] && !selected[j]);
    text("why-test", unmarked.length === 2 ? "The arc misses all four ends." :
      unmarked.length ? "Both ends of " + unmarked[0].map(nameAt).join("–") +
      " lie outside the arc." : "The arc reaches an end of each diagonal.");
    text("allowance", base + " + " + add + " = " + allowance);
    text("passes", passed + " of 79");
    text("spare", spare);
    text("why-spare", size !== 10 ? "Only the chosen ten-corner arc has to leave nine unused." :
      start === 0 ? "The chosen arc has nine to spare." :
      "Still ten corners. This start leaves " + spare + " to spare.");
    el("original").disabled = start === 0 && size === 10;
    codes.forEach((button, i) => {
      button.classList.toggle("miss", !result.pass[i]);
      button.setAttribute("aria-pressed", String(i === test));
      button.setAttribute("aria-label", "Test " + tests[i].code.split("").join(" ") +
        ", counted " + ["", "once", "twice", "three times"][tests[i].copies] +
        (result.pass[i] ? ", pass" : ", miss"));
    });
    text("missed", (79 - passed) + " missed out of 79, counting repeats.");
    text("arc-status", "Start " + label + ". Length " + size + ". " + passed +
      " passed. Allowance " + allowance + ". " + spare + " left. Test " + code + ". " +
      verdict + ". " + el("why-test").textContent);
  }
  function shift(id, action) {
    el(id).addEventListener("click", () => { action(); updateArc(); });
  }
  shift("next-start", () => { start = (start + 1) % 15; });
  shift("previous-start", () => { start = (start + 14) % 15; });
  shift("next-test", () => { test = (test + 1) % tests.length; });
  shift("previous-test", () => { test = (test + tests.length - 1) % tests.length; });
  shift("original", () => { start = 0; el("length").value = "10"; });
  el("length").addEventListener("input", updateArc);
  updateArc();
  document.querySelectorAll("[data-js]").forEach(node => { node.hidden = false; });
}
