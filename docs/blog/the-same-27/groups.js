// All names, marks and row numbers on this page are fictional.
(() => {
  "use strict";
  const id = name => document.getElementById(name);
  const svg = id("rings");
  const labels = ["No pairs", "One pair", "Two pairs", "Three pairs", "Four pairs"];
  const bars = labels.map(label => {
    const row = document.createElement("div");
    row.setAttribute("role", "listitem");
    const name = document.createElement("span");
    name.textContent = label;
    const track = document.createElement("span");
    const ink = document.createElement("span");
    const n = document.createElement("strong");
    track.append(ink);
    row.append(name, track, n);
    id("bars").append(row);
    return { ink, n };
  });

  // The inner and outer ticks at a given angle always refer to one person.
  function ticks(from, to, kind) {
    return Array.from({ length: 73 }, (_, i) => {
      const mark = document.createElementNS(svg.namespaceURI, "path");
      mark.setAttribute("transform", "rotate(" + (i - 21.5) * 360 / 73 + ")");
      mark.setAttribute("d", "M0 -" + from + "V-" + to);
      mark.setAttribute("class", kind);
      svg.append(mark);
      return mark;
    });
  }
  const inner = ticks(120, 137, "face");
  const outer = ticks(149, 166, "symbol");

  function records(rows) {
    const table = document.createDocumentFragment();
    for (const [i, row] of rows.entries()) {
      const line = document.createElement("tr");
      const number = document.createElement("th");
      number.scope = "row";
      number.textContent = i + 1;
      line.append(number);
      for (let j = 0; j < 4; ++j) {
        const cell = line.insertCell();
        const both = row[j] + 2 * row[j + 4];
        cell.textContent = ["·", "↑", "↓", "↑↓"][both];
        cell.setAttribute("aria-label", ["Neither", "Increase", "Decrease", "Pair"][both]);
        if (both === 3) cell.className = "pair";
      }
      line.insertCell().textContent = Pairs.count(row);
      table.append(line);
    }
    id("entries").tBodies[0].replaceChildren(table);
  }

  let current;
  function show(t, requested) {
    const [lo, hi] = Pairs.limits(t);
    const m = Math.min(hi, Math.max(lo, requested));
    current = Pairs.make(t, m);
    for (const [i, row] of current.entries()) {
      inner[i].classList.toggle("hit", row[4] === 1);
      outer[i].classList.toggle("hit", row[7] === 1);
    }
    id("shared").value = id("overlap").value = t;
    id("both").value = id("shared-value").value = t;
    id("repeat").min = lo;
    id("repeat").max = hi;
    id("repeat").value = id("repeat-value").value = m;
    id("few").textContent = "Fewest · " + lo;
    id("many").textContent = "Most · " + hi;
    id("permitted").textContent = "With " + t + " in both groups, between " +
      lo + " and " + hi + " people could have pairs more than once.";
    const histogram = [0, 0, 0, 0, 0];
    for (const row of current) ++histogram[Pairs.count(row)];
    bars.forEach(({ ink, n }, j) => {
      n.textContent = histogram[j];
      ink.style.width = (100 * histogram[j] / 73) + "%";
    });
    if (id("details").open) records(current);
    id("csv").download = "fictional-73-overlap-" + t + "-repeat-" + m + ".csv";
    id("csv").href = "data:text/csv;charset=utf-8," + encodeURIComponent(Pairs.csv(current));
    id("example-link").href = "#example/" + t + "/" + m;
  }

  const shared = () => id("shared").valueAsNumber;
  const repeat = () => id("repeat").valueAsNumber;
  for (const input of [id("overlap"), id("shared")]) {
    input.addEventListener("input", () => show(input.valueAsNumber, repeat()));
  }
  for (const button of document.querySelectorAll("[data-overlap]")) {
    button.addEventListener("click", () => show(Number(button.dataset.overlap), repeat()));
  }
  id("repeat").addEventListener("input", () => show(shared(), repeat()));
  id("few").addEventListener("click", () => show(shared(), Number(id("repeat").min)));
  id("many").addEventListener("click", () => show(shared(), Number(id("repeat").max)));
  id("details").addEventListener("toggle", () => {
    if (id("details").open) records(current);
  });

  function linked() {
    const match = /^#example\/(\d{1,2})\/(\d{1,2})$/.exec(location.hash);
    if (!match || Number(match[1]) > 27) return;
    const t = Number(match[1]), m = Number(match[2]);
    const [lo, hi] = Pairs.limits(t);
    if (m < lo || m > hi) return;
    show(t, m);
    id("try").scrollIntoView();
  }
  show(10, 6);
  id("wheel").hidden = id("try").hidden = false;
  linked();
  window.addEventListener("hashchange", linked);
})();
