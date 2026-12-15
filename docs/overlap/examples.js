// Invent one complete assignment for a requested count. The calculation
// of the bounds is separate and can handle much larger inputs.
// See experiments/030-overlap/proof.md and gaps.md.
const Examples = (() => {
  "use strict";
  const rules = ["same", "varying", "extra"];
  const indices = n => Array.from({ length: n }, (_, i) => i);

  // Limit only the optional examples. Stay well inside Number precision.
  function fits({ n, rows }) {
    const cells = rows.length * rows[0].length;
    return n > 0n && n <= 200n && rows.length <= 24 && rows[0].length <= 24 &&
      n * BigInt(cells) <= 20000n;
  }

  // Each person gets one bit per cell, in row order. A 0 supplies a miss
  // to the row, a 1 a hit to the column. Call rows and columns lines.
  function layout(table) {
    const { n, rows } = table;
    const size = Number(n);
    const count = rows.flat().map(Number);
    const r = rows.length;
    const c = rows[0].length;
    const row = e => Math.floor(e / c);
    const col = e => r + e % c;
    const cells = indices(count.length);
    const lines = indices(r + c).map(i => {
      const bit = Number(i >= r);
      const edges = cells.filter(e => (bit ? col(e) : row(e)) === i);
      const capacity = e => bit ? count[e] : size - count[e];
      return { i, bit, edges, capacity, protected: edges.some(e => capacity(e) === size) };
    });
    function score(bits) {
      const covers = line => line.edges.some(e => bits[e] === line.bit);
      const same = !lines.slice(0, r).every(covers);
      const varying = same || lines.slice(r).every(covers);
      return { same, varying, extra: varying && !same };
    }
    return { size, r, c, count, row, col, lines, cells, score };
  }

  // Reserve k marks per line. No cell can supply more than k in total.
  // When a cell is full, try moving a reservation for its other line.
  function reserve(g, k) {
    const { lines, row, col } = g;
    const uses = lines.map(() => new Map());
    const used = (i, e) => uses[i].get(e) || 0;
    const add = (i, e, d) => uses[i].set(e, used(i, e) + d);
    for (const start of lines) {
      let left = k;
      while (left > 0) {
        const todo = [start.i];
        const path = new Map([[start.i, []]]);
        const room = new Map([[start.i, left]]);
        let placed = false;
        search: for (const i of todo) {
          for (const e of lines[i].edges) {
            const j = lines[i].bit ? row(e) : col(e);
            const available = Math.min(room.get(i), lines[i].capacity(e) - used(i, e));
            if (!available) continue;
            const free = k - used(i, e) - used(j, e);
            if (free) {
              const amount = Math.min(free, available);
              for (const [from, via, to] of path.get(i)) {
                add(from, via, amount);
                add(to, via, -amount);
              }
              add(i, e, amount);
              left -= amount;
              placed = true;
              break search;
            }
            if (!path.has(j) && used(j, e)) {
              todo.push(j);
              room.set(j, Math.min(available, used(j, e)));
              path.set(j, [...path.get(i), [i, e, j]]);
            }
          }
        }
        if (!placed) throw new Error("No space for a required mark.");
      }
    }
    return uses;
  }

  // Assign the marks to k distinct people at each line and to distinct
  // people within each cell. The two ends of a new edge may have different
  // people free. Exchange the two names along an alternating path first.
  function colour(g, k) {
    const uses = reserve(g, k);
    const start = g.lines.length;
    const slots = indices(start + g.count.length).map(() => Array(k).fill(-1));
    function put(i, j, p) {
      slots[i][p] = j;
      slots[j][p] = i;
    }
    for (const { i } of g.lines) {
      for (const [e, amount] of uses[i]) {
        const j = start + e;
        for (let left = amount; left > 0; left--) {
          let a = slots[i].indexOf(-1);
          const b = slots[j].indexOf(-1);
          if (a < 0 || b < 0) throw new Error("Too many reservations.");
          let u = i, old = b;
          const path = [];
          while (slots[u][old] !== -1) {
            const v = slots[u][old];
            slots[u][old] = slots[v][old] = -1;
            path.push([u, v, a]);
            [u, old, a] = [v, a, old];
          }
          for (const edge of path) put(...edge);
          put(i, j, b);
        }
      }
    }
    return slots.slice(start);
  }

  function endpoint(g, rule, high, k) {
    const { size, count, lines, cells, r } = g;
    const people = indices(size).map(() => new Uint8Array(count.length));
    if (rule !== "extra") {
      // Varying is the complement of same on the transpose of the misses.
      const dual = rule === "varying";
      const nested = high !== dual;
      let offset = 0;
      for (const line of dual ? lines.slice(r) : lines.slice(0, r)) {
        if (!nested) offset = 0;
        for (const e of line.edges) {
          const m = nested ? size - line.capacity(e) : line.capacity(e);
          for (let p = 0; p < size; p++) {
            const present = (p < m) === nested;
            people[(p + offset) % size][e] = Number(present !== dual);
          }
          if (!nested) offset += m;
        }
        if (nested) offset += Math.min(...line.edges.map(e => size - line.capacity(e)));
      }
      return people;
    }

    // A reservation is a required hit, a required miss or free (-1).
    const marks = cells.map(() => Array(size).fill(-1));
    if (high) {
      const assigned = colour(g, k);
      for (const e of cells) {
        assigned[e].forEach((i, p) => {
          if (i >= 0) marks[e][p] = lines[i].bit;
        });
      }
    } else {
      // Give disjoint groups of people a full row or an empty column.
      let p = 0;
      for (const line of lines) {
        const span = Math.min(...line.edges.map(e => size - line.capacity(e)));
        const end = Math.min(size, p + span);
        for (; p < end; p++) {
          for (const e of line.edges) marks[e][p] = 1 - line.bit;
        }
      }
    }
    for (const e of cells) {
      let left = count[e] - marks[e].filter(x => x === 1).length;
      marks[e].forEach((bit, p) => {
        if (bit < 0 && left > 0) {
          bit = 1;
          left--;
        }
        people[p][e] = Number(bit === 1);
      });
    }
    return people;
  }

  function exchange(a, b, e) {
    [a[e], b[e]] = [b[e], a[e]];
  }

  // All qualify, but we need one fewer. A line without a permanent mark
  // either has some spare marks or gets exactly one per person.
  function oneShort(g, people) {
    const open = g.lines.filter(line => !line.protected);
    const line = open.find(l => l.edges.reduce((s, e) => s + l.capacity(e), 0) > g.size);
    if (!line) {
      // All tight. Outside the exceptional square there is a mixed
      // border cell. Only the unprotected side can lose a person.
      for (const l of open) {
        for (const e of l.edges) {
          const other = l.bit ? g.row(e) : g.col(e);
          if (l.capacity(e) && g.lines[other].protected) {
            exchange(people.find(p => p[e]), people.find(p => !p[e]), e);
            return;
          }
        }
      }
      throw new Error("No exchange can leave one person out.");
    }

    const marks = p => line.edges.filter(e => p[e] === line.bit);
    const ok = p => g.score(p).extra;
    const a = people[0];
    const [e, ...rest] = marks(a);
    for (const f of rest) {
      const b = people.find(p => p[f] !== a[f]);
      exchange(a, b, f);
      if (!ok(b)) return;
    }
    // A depends on e. B can spare a mark on this line.
    const b = people.find(p => marks(p).length > 1);
    const c = b[e] !== a[e] ? b : people.find(p => p[e] !== a[e]);
    exchange(a, c, e);
    if (ok(c)) return;
    exchange(a, c, e);
    if (b !== c) {
      exchange(b, c, e);
      return;
    }
    // Both would fail at e. First give A a spare mark at f.
    exchange(b, a, marks(b)[0]);
    if (ok(a)) exchange(a, b, e);
  }

  // An exchange would take two people out. If someone else already
  // fails, at most two exchanges involving those three people suffice.
  function stepDown(g, people, a, b, e) {
    const ok = p => g.score(p).extra;
    const c = people.find(p => !ok(p));
    if (!c) return oneShort(g, people);
    for (const f of g.cells) {
      for (const [p, q] of [[a, c], [b, c], [a, b]]) {
        if (p[f] === q[f]) continue;
        exchange(p, q, f);
        if (+ok(a) + +ok(b) + +ok(c) === 1) return;
        if (p === a && q === b && f !== e && ok(a) && ok(b)) {
          exchange(a, b, e);
          if (ok(a) !== ok(b)) return;
          exchange(a, b, e);
        }
        exchange(p, q, f);
      }
    }
    throw new Error("Could not bridge a skipped count.");
  }

  // Transform a maximum into a minimum, one cell at a time. Only the
  // donor and recipient can change status at each step.
  function walk(g, rule, k, lo, hi) {
    if (k === lo) return endpoint(g, rule, false, lo);
    const people = endpoint(g, rule, true, hi);
    if (k === hi) return people;
    const end = endpoint(g, rule, false, lo);
    let current = hi;
    for (const e of g.cells) {
      const donors = people.filter((p, i) => p[e] > end[i][e]);
      const receivers = people.filter((p, i) => p[e] < end[i][e]);
      for (const a of donors) {
        const b = receivers.pop();
        const pair = () => Number(g.score(a)[rule]) + Number(g.score(b)[rule]);
        current -= pair();
        exchange(a, b, e);
        current += pair();
        if (current === k) return people;
        if (current < k) {
          exchange(a, b, e);
          stepDown(g, people, a, b, e);
          return people;
        }
      }
    }
    throw new Error("Could not reach the count.");
  }

  // Only the two user inputs and the requested outcome enter this call.
  // Recount the completed assignment before returning it.
  function make(calculator, population, text, rule, k) {
    const meta = calculator.parse(population, text);
    if (!fits(meta)) throw new RangeError("Group or table outside the example limits.");
    const limits = calculator.calculate(population, text);
    if (!rules.includes(rule) || !Number.isInteger(k)) throw new TypeError("Choose a rule and a whole number.");
    const [lo, hi] = limits[rule].map(Number);
    if (k < lo || k > hi || (rule === "extra" && BigInt(k) === limits.gap?.count)) {
      throw new RangeError("No arrangement fits that count.");
    }
    const g = layout(meta);
    const people = walk(g, rule, k, lo, hi);
    const records = people.map(bits => ({ bits, ...g.score(bits) }));
    for (const e of g.cells) {
      if (people.reduce((s, person) => s + person[e], 0) !== g.count[e]) {
        throw new Error("The example changed a cell total.");
      }
    }
    const totals = rules.map(key => records.filter(p => p[key]).length);
    if (totals[rules.indexOf(rule)] !== k || totals[0] + totals[2] !== totals[1]) {
      throw new Error("The example missed the requested outcome.");
    }
    // Show the requested group first. The numbers are local to this example.
    records.sort((a, b) => Number(b[rule]) - Number(a[rule]));
    return { r: g.r, c: g.c, records, totals };
  }

  function csv({ r, c, records }) {
    const header = ["fictional_person", ...rules];
    for (let i = 1; i <= r; i++) {
      for (let j = 1; j <= c; j++) header.push("r" + i + "c" + j);
    }
    const rows = records.map((p, i) => [i + 1, +p.same, +p.varying, +p.extra, ...p.bits].join(","));
    return [header.join(","), ...rows, ""].join("\r\n");
  }

  return { fits, make, csv };
})();

if (typeof module !== "undefined") module.exports = Examples;
