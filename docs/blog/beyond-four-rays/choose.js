"use strict";

// Coordinates exceed the safe integer range even in the second row.
function readTriples(text, count) {
  const [header,...rows] = text.trim().split(/\r?\n/);
  if (header !== "x,y,z" || rows.length !== count) throw Error("unexpected list");
  return rows.map(line => {
    if (!/^-?\d+,-?\d+,-?\d+$/.test(line)) throw Error("expected integer coordinates");
    return line.split(",").map(BigInt);
  });
}

function dot([x,y,z], [a,b,c]) {
  return a*x + b*y + c*z;
}

function separate(points, tests, id) {
  const taken = [], left = [];
  const point = points[id-1];
  if (!point) throw Error("no such point");
  const test = tests.findIndex(w => dot(w, point) > 0n);
  if (test < 0) throw Error("no direction found");
  const w = tests[test];
  let best;
  points.forEach((p, i) => {
    const score = dot(w,p);
    if (score === 0n) throw Error("point on boundary");
    if (i+1 === id) return;
    if (score > 0n) taken.push(i+1);
    else {
      left.push(i+1);
      if (best === undefined || score > best) best = score;
    }
  });
  if (taken.length !== 309 || left.length !== 932) throw Error("wrong partition");
  return {taken, left, test: test+1, w, best, removed: dot(w,point)};
}

function position(id) {
  const i = id-1;
  return [7.5+(i%46)*15,7.5+Math.floor(i/46)*15];
}

function dots(ids) {
  return ids.map(i => "M"+position(i).join(" ")+"h.01").join("");
}

function strip(even, i) {
  // The chord joining (u,u(4-u)) to its reflection has constant height.
  // A point exactly on that chord misses the open lower side.
  const d = even ? 14n : 4n**BigInt(i);
  const a = even ? BigInt(i) : d-1n;
  const top = a*(4n*d-a), bottom = d*d;
  // Only the plotted positions are rounded to floating point.
  return {u:Number(a)/Number(d), z:Number(top)/Number(bottom), hit:top>2n*bottom, top, bottom};
}

function lines(even) {
  return Array.from({length:13}, (_,i) => strip(even,i+1));
}

function drawField(points, tests) {
  const el = id => document.getElementById(id);
  const grid = el("dots");
  const field = el("field");
  const input = el("choose");
  const play = el("take");
  let id = 2, group;
  const fmt = n => n.toLocaleString("en-US");

  function show(gone) {
    field.classList.toggle("gone", gone);
    play.textContent = gone ? "Restore the 309" : "Remove the 309";
    el("verdict").textContent = gone ?
      "All 932 survivors score below zero." :
      "I can take the 309 gold dots.";
    el("cut-name").textContent = group.test === 1 ?
      "Test 1 uses just the first coordinate." : "Test "+group.test+" separates your point from the survivors.";
    el("outcome").textContent = gone ?
      "No weighted average of them can score zero." :
      "They score above zero along with point "+fmt(id)+".";
    grid.setAttribute("aria-label","Point "+id+" is set aside. "+
      (gone ? "The other 309 points above zero are gone." : "309 more points score above zero.")+
      " 932 points score below zero.");
  }

  function select(next) {
    id = next;
    group = separate(points,tests,id);
    input.value = id;
    el("chosen").textContent = fmt(id);
    el("remaining").setAttribute("d",dots(group.left));
    el("selected").setAttribute("d",dots(group.taken));
    el("ring").setAttribute("transform","translate("+position(id).join(" ")+")");
    el("row-id").textContent = fmt(id);
    el("direction").textContent = "("+group.w.join(", ")+")";
    el("test-id").textContent = group.test;
    el("best").textContent = group.best;
    el("this-score").textContent = group.removed;
    el("indexes").textContent = group.taken.join(", ");
    show(false);
  }

  function enter() {
    const next = input.valueAsNumber;
    if (input.validity.valid && Number.isInteger(next) && next !== id) select(next);
  }

  input.addEventListener("input", enter);
  input.addEventListener("change", () => { enter(); input.value = id; });
  input.addEventListener("keydown", e => {
    if (e.key === "Enter") { e.preventDefault(); enter(); input.value = id; input.select(); }
  });
  el("prev").addEventListener("click", () => select(id === 1 ? points.length : id-1));
  el("next").addEventListener("click", () => select(id === points.length ? 1 : id+1));
  el("reset").addEventListener("click", () => select(2));
  grid.addEventListener("click", event => {
    const p = grid.createSVGPoint();
    p.x = event.clientX;
    p.y = event.clientY;
    const {x,y} = p.matrixTransform(grid.getScreenCTM().inverse());
    if (x>=0 && x<690 && y>=0 && y<405) select(1+Math.floor(y/15)*46+Math.floor(x/15));
  });
  play.addEventListener("click", () => show(!field.classList.contains("gone")));
  select(id);
  for (const part of document.querySelectorAll("[data-points]")) part.hidden = false;
  field.dataset.ready = "true";
}

function drawCrossing() {
  const el = id => document.getElementById(id);
  const strips = [...document.querySelectorAll("#horizontals line")];
  const tags = [...document.querySelectorAll("#bands span")];
  function paint(even) {
    const rows = lines(even);
    const hits = rows.filter(r => r.hit).length;
    el("even").setAttribute("aria-pressed",String(even));
    el("cluster").setAttribute("aria-pressed",String(!even));
    rows.forEach(({u,z,hit}, i) => {
      const line = strips[i];
      line.setAttribute("x1",30+150*u);
      line.setAttribute("x2",630-150*u);
      line.setAttribute("y1",340-80*z);
      line.setAttribute("y2",340-80*z);
      line.classList.toggle("loss",!hit);
      tags[i].classList.toggle("loss",!hit);
      tags[i].textContent = hit ? "✓" : "×";
    });
    el("count").textContent = hits+" of 13";
    el("total").textContent = 297+hits;
    el("explain").textContent = even ?
      "Eight chords slipped below the crossing. Every vertex still has 310 hits." :
      "All thirteen chords are above the crossing. Some are so close they look like one line.";
  }
  el("even").addEventListener("click", () => paint(true));
  el("cluster").addEventListener("click", () => paint(false));
  el("spacing").hidden = false;
  paint(false);
}

if (typeof module !== "undefined" && module.exports) {
  module.exports = {readTriples, dot, separate, dots, lines, strip};
} else {
  drawCrossing();
  async function load(name, n) {
    const response = await fetch(name+".csv");
    if (!response.ok) throw Error("data unavailable");
    return readTriples(await response.text(),n);
  }
  Promise.all([load("points",1242),load("tests",363)]).then(([p,w]) => drawField(p,w))
    .catch(() => { document.getElementById("unavailable").hidden = false; });
}
