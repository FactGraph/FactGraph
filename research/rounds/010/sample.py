"""Optional replay of the first search for counterexamples. See results.md."""

from itertools import combinations_with_replacement
from math import prod
from random import Random

import z3

CASES = ((3, 2), (4, 2), (5, 3), (7, 2), (7, 4))


def pool(n, k):
    baskets = [tuple(items.count(i) for i in range(n)) for size in range(1, k + 1)
               for items in combinations_with_replacement(range(n), size)]
    rows = set()
    for a in baskets:
        for b in baskets:
            row = tuple(s - t for s, t in zip(a, b))
            if min(row) < 0 < max(row):
                rows.add(row)
    return sorted(rows)


def feasible(solver, constraints):
    solver.reset()
    solver.add(*constraints)
    result = solver.check()
    if result == z3.unknown:
        raise RuntimeError(solver.reason_unknown())
    return result == z3.sat


def search(n, k):
    rng = Random(42)
    solver = z3.SolverFor("QF_LRA")
    x = [z3.Real(f"w_{i}") for i in range(n)]
    h, low = x[:2]
    rows = pool(n, k)
    forms = {a: z3.Sum([c * v for c, v in zip(a, x) if c]) for a in rows}
    inconsistent = finite = priority = 0
    for _ in range(400):
        m = rng.randint(1, n + 1)
        chosen = rng.sample(rows, m)
        strict = [rng.random() < 0.75 for _ in chosen]
        replies = list(zip((forms[r] for r in chosen), strict))
        fit = [low == 1, *(v > 0 for v in x),
               *(f > 0 if s else f == 0 for f, s in replies)]
        tier = [h == 1, low == 0, *(v >= 0 for v in x),
                *(f >= 0 if s else f == 0 for f, s in replies)]
        allowed = feasible(solver, tier)
        if not feasible(solver, fit):
            inconsistent += 1
            continue
        big = feasible(solver, [*fit, h > k ** min(m, n - 1)])
        if big != allowed:
            raise ValueError((chosen, strict, "ceiling"))
        if big:
            priority += 1
            continue
        finite += 1
        widths = [max(sum(max(c, 0) for c in r), sum(max(-c, 0) for c in r))
                  for r in chosen]
        ceiling = prod(sorted(widths, reverse=True)[:n-1])
        if feasible(solver, [*fit, h > ceiling]):
            raise ValueError((chosen, strict, "individual widths"))
    return inconsistent, finite, priority


if __name__ == "__main__":
    results = [search(n, k) for n, k in CASES]
    print("types size inconsistent finite priority")
    for params, counts in zip(CASES, results):
        print(*params, *counts)
    totals = tuple(map(sum, zip(*results)))
    print("total", *totals)
    if totals != (479, 419, 1102):
        raise SystemExit("The sampled totals changed.")
