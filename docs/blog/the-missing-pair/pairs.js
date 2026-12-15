"use strict";

// The printed roster supplies the data, including when the script is disabled.
function choose(out, name) {
  if (out.includes(name)) return out.filter(x => x !== name);
  return [...out.slice(-1), name];
}

function fullTeams(teams, out) {
  return teams.flatMap((team, i) => out.some(x => team.includes(x)) ? [] : [i + 1]);
}

function ordersOf(letters) {
  if (!letters.length) return [""];
  return [...letters].flatMap(x => ordersOf(letters.replace(x, "")).map(tail => x + tail));
}

// Restrict each race to the short side and the members of its own team.
// In this illustration all six races use the same four regulars.
function winner(teams, pairs, order, removed) {
  return pairs.findIndex((pair, i) => {
    if (i === removed) return false;
    const race = [...order].filter(x => pair.includes(x) || teams[i].includes(x));
    return race.slice(0, pair.length).every(x => pair.includes(x));
  });
}

function roster() {
  const rows = [...document.querySelectorAll(".team")];
  const teams = rows.map(row =>
    [...row.querySelectorAll(".player")].map(item => item.textContent).join(""));
  const reset = document.querySelector("#reset");
  const score = document.querySelector("#left");
  const buttons = [];
  let out = ["A"];

  function paint() {
    const full = fullTeams(teams, out);
    rows.forEach((row, i) => {
      row.classList.toggle("short", !full.includes(i + 1));
      row.setAttribute("aria-label", "Team " + (i + 1) + (full.includes(i + 1) ? ", full" : ", short"));
    });
    buttons.forEach(button => {
      const picked = out.includes(button.textContent);
      button.setAttribute("aria-pressed", String(picked));
      button.classList.toggle("out", picked);
    });
    const message = out.length === 2 ? out.join(" and ") + " sit out." :
      out.length ? out[0] + " sits out." : "Everyone plays.";
    const count = document.createElement("strong");
    count.textContent = full.length === 1 ? "Only team " + full[0] + " is full." : full.length + " full teams.";
    score.replaceChildren(message + " ", count);
    reset.disabled = !out.length;
  }

  for (const item of document.querySelectorAll(".team .player")) {
    const button = document.createElement("button");
    button.type = "button";
    button.className = "player";
    button.textContent = item.textContent;
    button.setAttribute("aria-label", "Sit out " + button.textContent);
    button.addEventListener("click", () => {
      out = choose(out, button.textContent);
      paint();
    });
    item.replaceWith(button);
    buttons.push(button);
  }
  reset.hidden = false;
  reset.addEventListener("click", () => {
    out = [];
    paint();
  });
  document.querySelector("#how").textContent =
    "Tap a letter to toggle it. A third pick replaces the first.";
  paint();
  return teams;
}

function shuffle(teams) {
  const regulars = "ABCD";
  const pairs = teams.map(s => [...regulars].filter(x => !s.includes(x)).join(""));
  const picks = document.querySelector("#picks");
  const grid = document.querySelector("#orders");
  const claim = document.querySelector("#claim");
  const restore = document.querySelector("#restore");
  const cells = ordersOf(regulars).map(order => {
    const cell = document.createElement("div");
    const label = document.createElement("span");
    const lead = document.createElement("b");
    lead.textContent = order.slice(0, 2);
    label.append(lead, order.slice(2));
    const result = document.createElement("span");
    result.className = "win";
    cell.append(label, result);
    grid.append(cell);
    return {order, cell, result};
  });

  let removed = 0;
  function paint() {
    const lost = [];
    for (const {order, cell, result} of cells) {
      const index = winner(teams, pairs, order, removed);
      result.textContent = index < 0 ? "–" : String(index + 1);
      cell.classList.toggle("unused", index < 0);
      if (index < 0) lost.push(order);
    }
    [...picks.children].forEach((button, i) => button.setAttribute("aria-pressed", String(removed === i)));
    restore.disabled = removed < 0;
    const count = document.createElement("strong");
    count.textContent = (cells.length - lost.length) + " of " + cells.length + " orders have a winner.";
    claim.replaceChildren(count);
    if (lost.length) {
      const list = document.createElement("span");
      list.className = "sr";
      list.textContent = " No winner for " + lost.map(t => [...t].join(" ")).join(", ") + ".";
      claim.append(list);
    }
  }

  pairs.forEach((pair, i) => {
    const button = document.createElement("button");
    button.type = "button";
    button.setAttribute("aria-label", "Leave out team " + (i + 1) + ", pair " + [...pair].join(" "));
    const pairName = document.createElement("strong");
    pairName.textContent = pair;
    button.append(String(i + 1), pairName);
    button.addEventListener("click", () => {
      removed = removed === i ? -1 : i;
      paint();
    });
    picks.append(button);
  });
  restore.addEventListener("click", () => {
    removed = -1;
    paint();
  });
  paint();
  document.querySelector("#shuffle").hidden = false;
}

if (typeof module !== "undefined" && module.exports) {
  module.exports = {choose, fullTeams, ordersOf, winner};
} else {
  shuffle(roster());
}
