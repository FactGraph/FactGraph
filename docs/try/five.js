// This calculation belongs to the six published replies only.
// The graph gives us a set of names. The coefficients are extra evidence.
const sums = {
  ACD: [1, 4, 2],
  ACE: [1, 2, 2],
  BCD: [1, 3, 2],
  BCE: [1, 1, 2],
};

export function calculation(names) {
  const replies = names.map(name => /^([A-F])\. ([HXYL]+) beats ([HXYL]+)$/.exec(name))
    .filter(Boolean).sort((a,b) => a[1].localeCompare(b[1]));
  const key = replies.map(row => row[1]).join("");
  const copies = sums[key];
  const types = ["H", "X", "Y", "L"];
  if (!copies || names.length !== 4 ||
      !names.includes("Each type keeps one positive value and values add across people")) return null;

  const count = (side, type) => [...side].filter(letter => letter === type).length;
  const rows = replies.map(([, letter, preferred, other], i) => {
    const n = copies[i];
    const values = types.map(type =>
      n * (count(preferred, type) - count(other, type)));
    return { term: n === 1 ? letter : n + letter, values };
  });
  const total = types.map((_, i) => rows.reduce((sum, row) => sum + row.values[i], 0));
  if (total.join(",") !== "-1,0,0,5") return null;

  const details = document.createElement("details");
  details.className = "addition";
  const summary = document.createElement("summary");
  summary.textContent = "Add " + rows.map(row => row.term).join(" + ");
  const table = document.createElement("table");
  table.createCaption().textContent = "Count the preferred side as positive and the other as negative. A number before a reply tells you how many times to add it.";
  const head = table.createTHead().insertRow();
  for (const label of ["Reply", ...types]) {
    const th = document.createElement("th");
    th.scope = "col";
    th.textContent = label;
    head.append(th);
  }
  const body = table.createTBody();
  for (const {term, values} of [...rows, {term: "Sum", values: total}]) {
    const row = body.insertRow();
    const th = document.createElement("th");
    th.scope = "row";
    th.textContent = term;
    row.append(th);
    for (const value of values) row.insertCell().textContent = String(value);
  }
  const end = document.createElement("p");
  end.textContent = "X and Y cancel. Five Ls on the preferred side outweigh one H on the other.";
  details.append(summary, table, end);
  return details;
}
