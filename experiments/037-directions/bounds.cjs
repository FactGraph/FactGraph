// Expected routes in the reader. No graph or DOM input.
"use strict";
const premises = [
  "The better tilt saves at least half the boundary cases (p. 6)",
  "We can put all witnesses on one side with at most 54 on the boundary (p. 6)",
  "A minimal triple cover in eight dimensions needs at most 144 half-spaces (pp. 4–5)",
  "Every interior witness keeps its arrow necessary on the same slice (p. 6)",
  "Our 92 arrows give at least three hits in every direction (p. 3)",
  "The deletion argument on page 3 is valid",
  "The browser check used the right arrows and arithmetic",
  "Page 3 supplies a direction for each deletion",
  "We checked all 92 deletions and saw just two hits each time",
];
const claims = [
  "At most 171 arrows can all be necessary",
  "At most 198 arrows can all be necessary",
  "We can make 92 arrows necessary",
  "Each deletion leaves just two hits in some direction",
  "The exact maximum is 92",
];

function expected(mask) {
  const on = premises.map((_, i) => Boolean(mask & (1 << i)));
  const [tilt, side, cover, slice, all, algebra, arithmetic, rule, trial] = on;
  const upper = side && cover && slice ? 144 + (tilt ? 27 : 54) : null;
  const lower = all && ((algebra && rule) || (arithmetic && trial)) ? 92 : null;
  const routes = lists => lists.filter(indices => indices.every(i => on[i]))
    .map(indices => indices.map(i => premises[i]).sort().join("|")).sort();
  return {on, lower, upper, routes: [
    routes([[0, 1, 2, 3]]),
    routes([[1, 2, 3]]),
    routes([[4, 5, 7], [4, 6, 8]]),
    routes([[5, 7], [6, 8]]),
    []
  ]};
}

module.exports = { claims, premises, expected };
