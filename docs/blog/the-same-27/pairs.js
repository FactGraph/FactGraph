// Fictional arrangements for two rows of Supplementary Table 23.
// Proof and scope in experiments/030-overlap/linked.md.
const Pairs = (() => {
  "use strict";
  const people = Array.from({ length: 73 }, (_, i) => i);
  const categories = ["face", "object", "letter", "false_font"];
  const totals = [69, 69, 67, 69, 27, 30, 23, 27];
  const except = (a, b) => a.filter(i => !b.includes(i));

  function limits(t) {
    if (!Number.isInteger(t) || t < 0 || t > 27) throw new RangeError("Choose 0 to 27");
    return [Math.max(6, 8 - Math.floor(t / 2), t - 8), Math.min(53, 77 - t)];
  }

  // Leave the two sets of 27 in exactly these seats throughout.
  function groups(t) {
    return [people.slice(0, 27), people.slice(27 - t, 54 - t)];
  }

  // Start with sets of people who have both responses. Fill the unpaired
  // slots for one sign at a time. A single hit cannot create another pair.
  function complete(t, pairs) {
    const [faces, fonts] = groups(t);
    const fixed = [faces, null, null, fonts];
    const d = pairs.map((pair, j) => fixed[j] ||
      pair.concat(except(people, pair).slice(0, totals[4 + j] - pair.length)));
    const a = pairs.map((pair, j) =>
      pair.concat(except(people, d[j]).slice(0, totals[j] - pair.length)));
    return people.map(i => [...a, ...d].map(group => Number(group.includes(i))));
  }

  function split(faces, fonts) {
    const twice = faces.filter(i => fonts.includes(i));
    const once = except(faces, fonts).concat(except(fonts, faces));
    const none = except(people, faces.concat(fonts));
    return [twice, once, none];
  }

  function few(t, target) {
    const [faces, fonts] = groups(t);
    // Lose four hits in each. Put the two sets of four misses where they
    // leave the intersection as close to six as the two groups allow.
    const x = Math.max(t - 8, Math.min(t, 6));
    const lost = t - x;
    const [both] = split(faces, fonts);
    const keep = (a, b, miss) =>
      except(a, miss.concat(except(a, b).slice(0, 4 - miss.length)));
    const f = keep(faces, fonts, both.slice(0, Math.min(lost, 4)));
    const g = keep(fonts, faces, both.slice(4, lost));
    const [twice, once, none] = split(f, g);

    // Load as many as possible on those already qualifying, then choose
    // exactly the extra people needed. Everybody else gets at most one.
    const base = twice.concat(once.slice(0, target - x));
    const o = base.concat(none.slice(0, 26 - base.length));
    const l = base.concat(none.slice(26 - base.length)).slice(0, 17);
    return complete(t, [f, o, l, g]);
  }

  function many(t, target) {
    const [f, g] = groups(t);
    const [twice, once, none] = split(f, g);
    // One more pair suffices for each person in once. Give the rest of
    // the target two pairs apiece, then use spare places inside twice.
    const chosen = once.slice(0, target - t);
    const double = none.slice(0, target - t - chosen.length);
    const o = double.concat(chosen, twice).slice(0, 30);
    const l = double.concat(chosen.slice(30 - double.length), twice).slice(0, 23);
    return complete(t, [f, o, l, g]);
  }

  const paired = row => categories.map((_, j) => row[j] * row[j + 4]);
  const count = row => paired(row).reduce((sum, x) => sum + x, 0);
  const repeats = row => Number(count(row) >= 2);

  function make(t, target) {
    const [lo, hi] = limits(t);
    if (!Number.isInteger(target) || target < lo || target > hi) {
      throw new RangeError("Choose " + lo + " to " + hi);
    }
    const a = few(t, lo);
    if (target === lo) return a;
    const b = many(t, hi);
    // Each transfer affects one donor and one recipient. It can raise or
    // lower the repeat count by at most one, so we must visit the target.
    let m = a.reduce((sum, row) => sum + repeats(row), 0);
    for (let j = 0; j < totals.length; ++j) {
      const give = people.filter(i => a[i][j] > b[i][j]);
      const take = people.filter(i => a[i][j] < b[i][j]);
      for (const [k, i] of give.entries()) {
        const r = take[k];
        m -= repeats(a[i]) + repeats(a[r]);
        a[i][j] = 0;
        a[r][j] = 1;
        m += repeats(a[i]) + repeats(a[r]);
        if (m === target) return a;
      }
    }
    throw new Error("Endpoints did not bracket the requested count");
  }

  function csv(rows) {
    const fields = ["activation", "deactivation"].flatMap(sign =>
      categories.map(name => sign + "_" + name));
    const lines = [["fictional_person", ...fields, "pairs", "repeated"]];
    rows.forEach((row, i) => lines.push([i + 1, ...row, count(row), repeats(row)]));
    return lines.map(fields => fields.join(",") + "\r\n").join("");
  }
  return { limits, make, paired, count, repeats, csv };
})();

if (typeof module !== "undefined") module.exports = Pairs;
