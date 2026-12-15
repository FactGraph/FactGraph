"use strict";

(() => {
  const prices = [1, 2, 3, 4, 5, 6];
  const mira = p => p !== 1;
  const ben = p => p === 6;
  const price = p => p + (p === 1 ? " franc" : " francs");
  const answer = yes => yes ? "Yes" : "No";
  const el = id => document.getElementById(id);
  const starters = Array.from(document.querySelectorAll("[data-first]"));
  let first, checked;
  const probes = prices.map(p => {
    const b = document.createElement("button");
    b.type = "button";
    b.textContent = p;
    b.setAttribute("aria-label", "Check " + price(p));
    b.addEventListener("click", () => hear(first, p));
    document.querySelector(".fares").append(b);
    return b;
  });

  function row(name, reply) {
    const tr = el(name);
    while (tr.cells.length > 1) tr.deleteCell(-1);
    for (const p of prices) {
      const td = tr.insertCell();
      td.textContent = answer(reply(p));
      td.classList.toggle("wrong", reply(p) !== mira(first));
    }
  }

  function hear(start, probe) {
    first = start;
    checked = probe;
    const one = first === 1;
    for (const b of starters) b.setAttribute("aria-pressed", +b.dataset.first === first);
    el("heard").textContent = one
      ? "Mira says no. Your rule tells you to put down no at every higher price."
      : "Mira says yes. Your rule tells you to put down yes at every lower price.";
    el("second").hidden = false;
    for (const [i, button] of probes.entries()) {
      button.hidden = i + 1 === first;
      button.setAttribute("aria-pressed", i + 1 === checked);
    }
    el("compare").hidden = !checked;
    if (!checked) {
      el("reply").textContent = "";
      return;
    }
    const missed = mira(checked) !== mira(first);
    el("reply").textContent = "At " + price(checked) + ", Mira says " +
      answer(mira(checked)).toLowerCase() + ". " + (missed
        ? "That breaks the rule. Here are all her answers and another passenger’s."
        : "That fits the rule. But look at one franc.");
    row("filled", () => mira(first));
    row("mira", mira);
    row("ben", ben);
    el("difference").textContent = one
      ? "Starting at one franc, you’d miss five answers for Mira and one for Ben. Both said no to one franc."
      : "Starting at six francs, you’d miss one answer for Mira and five for Ben. Both said yes to six francs.";
    el("reverse").textContent = "Start with " + price(7 - first) + " instead";
  }
  starters.forEach(b => b.addEventListener("click", () => hear(+b.dataset.first, null)));
  el("reverse").addEventListener("click", () => {
    // A replay of the first interview, keeping a legal follow-up.
    const next = 7 - first;
    hear(next, next === checked ? first : checked);
  });
  el("interview").hidden = false;

  // Only invented replies are used here. The worker reads the same graph
  // format as /try/. It sends no replies to a server.
  const work = el("workbench");
  const out = el("explain");
  const edit = work.querySelector(".edit");
  let values = prices.map(mira);
  let worker;
  let requested = 0;
  const buttons = prices.map((p, i) => {
    const b = document.createElement("button");
    b.type = "button";
    const count = document.createElement("span");
    count.textContent = p;
    const value = document.createElement("b");
    b.append(count, value);
    b.addEventListener("click", () => {
      values[i] = !values[i];
      recalculate();
    });
    edit.append(b);
    return b;
  });

  function documentText() {
    const claim = "No single price fits";
    const lines = ["claim | " + claim, ...prices.map(p => "observation | " + p)];
    for (const lo of prices) {
      for (const hi of prices) {
        if (lo < hi && !values[lo - 1] && values[hi - 1]) {
          const pair = lo + " ; " + hi;
          lines.push("conflict | " + lo + " below " + hi + " | " + pair);
          lines.push("support | " + claim + " | " + pair);
        }
      }
    }
    return lines.join("\n");
  }
  function render(s) {
    if (!s.nogoods.length) {
      out.textContent = "One price for a minute could explain all six answers.";
      return;
    }
    const pairs = s.nogoods.length;
    const lead = document.createElement("p");
    lead.textContent = (pairs === 1 ? "One conflicting pair." : pairs + " conflicting pairs.") +
      " Each line shows a set of replies you could put aside to make the rest fit. Prices are in francs.";
    const list = document.createElement("ul");
    for (const group of s.repairs) {
      const item = document.createElement("li");
      item.textContent = group.join(", ");
      list.append(item);
    }
    out.replaceChildren(lead, list);
  }
  function failed() {
    out.textContent = "The reader couldn’t check these replies. Reload the page to try again.";
    worker?.terminate();
    worker = undefined;
    requested = 0;
  }
  function recalculate() {
    buttons.forEach((b, i) => {
      const v = answer(values[i]);
      b.lastChild.textContent = v;
      b.setAttribute("aria-label", price(i + 1) + ", " + v + ". Change to " + answer(!values[i]));
      b.dataset.value = v;
    });
    out.textContent = "Checking the six replies…";
    try {
      if (!worker) {
        worker = new Worker("../../try/reader.js");
        worker.onerror = failed;
        worker.onmessage = ({data}) => {
          if (data.started) return;
          if (--requested !== 0) return;
          if (data.reading) render(data.reading.snapshot);
          else failed();
        };
      }
      requested++;
      worker.postMessage(documentText());
    } catch {
      failed();
    }
  }
  for (const b of work.querySelectorAll("[data-reset]")) {
    b.addEventListener("click", () => {
      values = prices.map(b.dataset.reset === "mira" ? mira : ben);
      recalculate();
    });
  }
  work.addEventListener("toggle", () => {
    if (work.open && !worker) recalculate();
  });
  work.hidden = false;
})();
