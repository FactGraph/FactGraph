// No dependencies. In the browser and in node --test the same functions run.
const Overlap = (() => {
  "use strict";
  const min = (a, b) => a < b ? a : b;
  const max = (a, b) => a > b ? a : b;
  const sum = xs => xs.reduce((a, b) => a + b, 0n);

  // Counts from Cogitate Consortium, Table 23, CC BY 4.0. See index.html.
  const examples = {
    library: { people: 6, rows: [[1, 1], [3, 3]] },
    pair: { people: 73, rows: [[1, 1, 3, 2], [21, 10, 14, 13]] },
    marked: { people: 73, rows: [
      [4, 2, 3, 4], [1, 1, 3, 2], [6, 2, 3, 2], [5, 2, 4, 3],
      [17, 7, 10, 9], [9, 5, 3, 2], [13, 5, 9, 9], [21, 10, 14, 13],
      [11, 8, 12, 9], [6, 1, 2, 0], [3, 1, 0, 0], [5, 3, 5, 2],
      [9, 5, 3, 3], [5, 4, 3, 3], [7, 0, 0, 0], [17, 8, 2, 3], [9, 1, 1, 1]
    ] },
    ones: { people: 2, rows: [[1, 1], [1, 1]] },
    corners: { people: 2, rows: [[2, 0], [0, 2]] }
  };

  // Describe each person on the four lines of the fictional register.
  function classify([northMon, northTue, southMon, southTue]) {
    if ((northMon && northTue) || (southMon && southTue)) return "same";
    if ((northMon || southMon) && (northTue || southTue)) return "switch";
    return "other";
  }

  function parse(people, text) {
    if (!/^\d+$/.test(people.trim())) {
      throw new Error("Enter the group size as a whole number, zero or more.");
    }
    const n = BigInt(people.trim());
    const lines = text.replace(/\r\n?/g, "\n").replace(/\n+$/, "").split("\n");
    if (!text.trim()) throw new Error("Enter at least one row of counts.");
    let width;
    const rows = lines.map((line, i) => {
      // Keep missing fields in a paste from a spreadsheet. A blank is not zero.
      const entries = line.includes("\t") ? line.split("\t")
        : line.includes(",") ? line.split(",") : line.trim().split(/\s+/);
      if (width === undefined) width = entries.length;
      if (entries.length !== width) {
        throw new Error("Row " + (i + 1) + " needs the same number of entries as row 1.");
      }
      return entries.map((cell, j) => {
        const where = "Row " + (i + 1) + ", column " + (j + 1);
        if (!/^\d+$/.test(cell.trim())) {
          throw new Error(where + " needs a whole number, zero or more.");
        }
        const x = BigInt(cell.trim());
        if (x > n) throw new Error(where + " exceeds the group size.");
        return x;
      });
    });
    return { n, rows };
  }

  // For extra, the only possible interior hole is n - 1. Look for a
  // balanced square with the two required borders. An unrelated cell
  // anywhere outside those rows and columns can take any value.
  function exception(n, rows, cols, [lo, hi]) {
    if (lo >= n - 1n || hi < n) return null;
    const indices = (lines, absent) => lines.flatMap((line, i) => line.includes(absent) ? [] : [i]);
    const rs = indices(rows, 0n);
    const cs = indices(cols, n);
    if (rs.length !== 2 || cs.length !== 2) return null;
    if (rs.some(i => rows[i].some((x, j) => !cs.includes(j) && x !== n))) return null;
    if (cs.some(j => cols[j].some((x, i) => !rs.includes(i) && x !== 0n))) return null;
    const [[a, b], [c, d]] = rs.map(i => cs.map(j => rows[i][j]));
    if (a !== d || b !== c || a + b !== n) return null;
    return { count: n - 1n, rows: rs.map(i => i + 1), cols: cs.map(j => j + 1) };
  }

  // Exact integer arithmetic. The maximum for "extra" uses only the row and
  // column sums. See margins_iff in proof/Overlap.lean. The minimum needs
  // the individual cells too.
  function calculate(people, text) {
    const { n, rows } = parse(people, text);
    const cols = rows[0].map((_, j) => rows.map(row => row[j]));
    const totals = cols.map(sum);
    const rowSums = rows.map(sum);
    const full = rowSums.map(s => max(0n, s - BigInt(cols.length - 1) * n));
    const same = [full.reduce(max), min(n, sum(rows.map(row => row.reduce(min))))];
    const empty = cols.map(col => n - col.reduce(max));
    const varying = [max(0n, n - sum(empty)), min(n, totals.reduce(min))];
    const cover = sum(totals.map(t => min(n, t)));
    const largest = rowSums.reduce(max);
    const smallest = totals.reduce(min);
    const forced = sum(full);
    const extra = [max(0n, varying[0] - same[1]), min(n, min(cover - largest, smallest - forced))];
    const trace = {
      row: rowSums.indexOf(largest) + 1, col: totals.indexOf(smallest) + 1,
      cover, largest, smallest, forced, n
    };
    return { same, varying, extra, trace, gap: exception(n, rows, cols, extra) };
  }

  return { calculate, examples, classify, parse };
})();

if (typeof module !== "undefined") module.exports = Overlap;
