"use strict";

// A_i is the ith unit vector. B_ij puts 2 at i and −1 at j.
// Matches the labels on page 11. We keep every calculation integral.
const axes = [1, 2, 3, 4];
const cards = new Map();
const recipes = [];
for (const i of axes) {
  for (const j of axes) {
    if (i === j) {
      cards.set("A" + i, axes.map(a => Number(a === i)));
    } else {
      cards.set("B" + i + j, axes.map(a => a === i ? 2 : a === j ? -1 : -4));
    }
    if (i < j) {
      const units = axes.filter(a => a !== i && a !== j).map(a => "A" + a);
      recipes.push([...units, "B" + i + j, "B" + j + i]);
    }
  }
}

const coefficients = [9, 9, 1, 1];

function dot(u, v) {
  return u.reduce((sum, a, i) => sum + a * v[i], 0);
}

// Each failure needs a separating score. Losing the six rows alone
// would leave open all other choices of weights.
function explain(out, at = 0) {
  const choices = recipes.filter(row => row.every(name => !out.includes(name)));
  if (choices.length) {
    const index = at % choices.length;
    const use = choices[index];
    const sum = axes.map(i => dot(coefficients, use.map(name => cards.get(name)[i-1])));
    return {count: choices.length, use, index, sum};
  }
  const b = out.find(name => name.startsWith("B"));
  const score = axes.map(i => Number(out.includes("A" + i)) + Number(b?.[1] === String(i)));
  const values = Array.from(cards, ([name, v]) => [name, dot(score, v)]);
  const best = Math.max(...values.filter(([name]) => !out.includes(name)).map(([, s]) => s));
  return {count: 0, score, values, best, target: score.reduce((a, c) => a + c)};
}

function play() {
  const find = id => document.getElementById(id);
  const buttons = new Map();
  const out = ["A1"];
  let at = 0;
  const reset = find("clear");
  const next = find("next");
  const label = name => name[0] + name.slice(1).replace(/\d/g, d => "₀₁₂₃₄"[d]);
  const number = x => String(x).replace("-", "−");
  const describe = names => names.map(label).join(", ");

  for (const tile of find("cards").children) {
    const name = tile.dataset.name;
    const button = document.createElement("button");
    button.type = "button";
    button.setAttribute("aria-label", "Cross out " + name + ". Coordinates " + cards.get(name).join(", "));
    button.append(...tile.childNodes);
    tile.append(button);
    buttons.set(name, button);
    button.addEventListener("click", () => {
      const i = out.indexOf(name);
      if (i !== -1) out.splice(i, 1);
      else {
        if (out.length === 3) out.shift();
        out.push(name);
      }
      at = 0;
      show();
    });
  }

  function show() {
    const answer = explain(out, at);
    const n = answer.count;
    for (const [name, button] of buttons) {
      const used = answer.use?.indexOf(name) ?? -1;
      button.setAttribute("aria-pressed", String(out.includes(name)));
      button.parentElement.classList.toggle("out", out.includes(name));
      button.parentElement.classList.toggle("used", used >= 0);
      button.querySelector(".factor").textContent = used < 0 ? "" : "×" + coefficients[used];
    }
    reset.disabled = !out.length;
    next.disabled = n <= 1;
    find("progress").textContent = out.length + " of 3 out";
    find("prompt").textContent = out.length === 3 ? "Next pick replaces the first." : "Cross out up to three cards.";
    find("verdict").textContent = n === 0 ? "No average works." :
      n === 1 ? "One combination still works." : n + " of 6 combinations work.";
    find("gone").textContent = out.length ? describe(out) + (out.length === 1 ? " is out." : " are out.") : "All sixteen cards are in play.";
    find("jump").firstChild.nodeValue = n ? "Check the sum " : "Check the proof ";
    find("check-title").textContent = n ? "Check the four columns" : "Can different weights help?";
    find("survival").hidden = !n;
    find("separation").hidden = !!n;
    if (n) {
      const rows = find("terms").rows;
      answer.use.forEach((name, i) => {
        const data = [label(name), ...cards.get(name).map(number), "×" + coefficients[i]];
        data.forEach((text, j) => rows[i].cells[j].textContent = text);
      });
      answer.sum.forEach((value, j) => find("sum").cells[j+1].textContent = number(value));
      find("live").textContent = "Use " + answer.use.slice(0, 2).map(label).join(" and ") + " nine times each and " +
        answer.use.slice(2).map(label).join(" and ") + " once each.";
    } else {
      const score = answer.score.flatMap((m, i) => m ? [(m === 1 ? "" : m) + "v" + "₁₂₃₄"[i]] : []).join(" + ");
      find("formula").textContent = score;
      find("largest").textContent = number(answer.best);
      find("target").textContent = answer.target + "/20";
      find("scores").replaceChildren(...answer.values.map(([name, points]) => {
        const cell = document.createElement("span");
        const amount = document.createElement("b");
        amount.textContent = number(points);
        if (out.includes(name)) cell.className = "removed";
        cell.append(label(name) + " ", amount);
        return cell;
      }));
      find("live").textContent = "On " + score + " the best remaining card scores " + number(answer.best) +
        ". We need " + answer.target + "/20.";
    }
  }

  reset.addEventListener("click", () => { out.length = 0; at = 0; show(); });
  next.addEventListener("click", () => { at++; show(); });
  find("break").addEventListener("click", () => { out.splice(0, out.length, "A1", "A2", "B12"); at = 0; show(); });
  show();
  for (const el of document.querySelectorAll("[data-interactive]")) el.hidden = false;
}

if (typeof module !== "undefined" && module.exports) {
  module.exports = {cards, recipes, coefficients, explain};
} else {
  play();
}
