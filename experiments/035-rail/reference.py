"""Optional independent feasibility checks with Z3. Compare every recorded holdout."""

from itertools import combinations
import sys

import z3

from choices import Menu, Reading, verdict
from source import panels


def decision(pair):
    return {(True, True): "open", (True, False): "right",
            (False, True): "wrong", (False, False): "no fit"}[pair]


def verify(rows, pattern):
    variables = z3.Reals("time fare interval changes")
    solver = z3.SolverFor("QF_LRA")
    solver.add(sum(variables) == 1, *[w > 0 for w in variables])
    # Positive margin means the recorded route wins. Zero allows either reply.
    margins = []
    for i, row in enumerate(rows):
        total = sum(x*w for x, w in zip(row, variables, strict=True))
        margins.append(total if (pattern >> i) % 2 else -total)
    yes = [v >= 0 for v in margins]
    no = [v <= 0 for v in margins]
    strict = [v > 0 for v in margins]

    def feasible(indices, conditions, question):
        outcome = solver.check(question, *(conditions[i] for i in indices))
        if outcome == z3.unknown:
            raise RuntimeError(solver.reason_unknown())
        return outcome == z3.sat

    menu = Menu(rows)
    for j in range(len(rows)):
        known = [i for i in range(len(rows)) if i != j]
        possible = tuple(feasible(known, yes, q) for q in (yes[j], no[j]))
        label = decision(possible)
        expected = Reading(label)
        if label in ("right", "wrong"):
            against = no[j] if possible[0] else yes[j]
            needed = next(size for size in range(len(known) + 1)
                          if any(not feasible(subset, yes, against)
                                 for subset in combinations(known, size)))
            robust = all(not feasible(subset, yes, against)
                         for subset in combinations(known, len(known)-1))
            expected = Reading(label, needed, robust)
        if menu.read(pattern, j) != expected:
            raise ValueError("Weak fit, justification size or withdrawal test disagrees")
        stronger = tuple(feasible(known, strict, q) for q in (yes[j], no[j]))
        if verdict(menu.strict[j], pattern, j) != decision(stronger):
            raise ValueError("Strict test disagrees")


if __name__ == "__main__":
    count = 0
    for pairs, marks in panels(sys.argv[1]):
        verify(pairs, marks)
        count += len(pairs)
    print(f"Z3 {z3.get_version_string()} agreed on {count} held-out choices.")
