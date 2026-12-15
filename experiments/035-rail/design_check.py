"""Alternative linear programs for round 021. Optional Z3 check on the same inputs."""

from collections import Counter
from itertools import permutations
import sys

import z3

from choices import verdict
import design
import source


def sat(solver, *assumptions):
    result = solver.check(*assumptions)
    if result == z3.unknown:
        raise ArithmeticError(solver.reason_unknown())
    return result == z3.sat


def dot(a, b):
    return sum(x*y for x, y in zip(a, b, strict=True))


def shortest(rows):
    """Search answers and a proof of incompatibility together. No rank shortcut."""
    solver = z3.SolverFor("QF_LRA")
    prices = z3.Reals("time fare other first more")
    solver.add(*[x > 0 for x in prices])
    multipliers = z3.RealVector("m", len(rows))
    for a, row in zip(multipliers, rows, strict=True):
        gain = dot(prices, row)
        # Sign selects the reply. Zero ignores this comparison.
        solver.add(z3.Implies(a > 0, gain >= 0), z3.Implies(a < 0, gain <= 0))
    costs = [(*r[:-2], sum(r[-2:])) for r in rows]
    totals = [dot(col, multipliers) for col in zip(*costs)]
    solver.add(*[x <= 0 for x in totals], sum(totals) < 0)
    if not sat(solver):
        return 0
    used = sum(z3.If(a == 0, 0, 1) for a in multipliers)
    return next(k for k in range(1, len(rows)+1) if sat(solver, used <= k))


def model(rows, bits):
    v = z3.RealVector("w", len(rows[0]))
    s = z3.SolverFor("QF_LRA")
    s.add(*[x > 0 for x in v])
    signed = [(1 if bits >> j & 1 else -1) * dot(row, v) for j, row in enumerate(rows)]
    return s, signed


def check_sheet(rows, bits, complete):
    s, signed = model(rows, bits)
    fits = design.possible(rows)
    yes = [x >= 0 for x in signed]
    if sat(s, *yes) != bool(fits >> bits & 1):
        raise ArithmeticError("Full reply disagreement")
    if complete:
        for j, x in enumerate(signed):
            pair = sat(s, *yes), sat(s, *yes[:j], *yes[j+1:], x <= 0)
            outcome = {(True, True): "open", (False, False): "no fit",
                       (True, False): "right", (False, True): "wrong"}[pair]
            if verdict(fits, bits, j) != outcome:
                raise ArithmeticError("Prediction disagreement")
    return bool(fits >> bits & 1)


def permute(rows):
    """Rebuild each allocation by permuting labels on unit gaps."""
    where = [i for i, row in enumerate(rows) if abs(row[3])+abs(row[4]) == 1]
    labels = [int(rows[i][4] != 0) for i in where]
    for choice in set(permutations(labels)):
        new = list(rows)
        for i, label in zip(where, choice):
            x = sum(rows[i][3:])
            new[i] = rows[i][:3] + (x*(1-label), x*label)
        yield tuple(new)


def main(swiss, dutch):
    panels = list(design.menus(swiss, True))
    for name, offers in (("Dutch", design.menus(dutch, False)), ("Swiss", panels)):
        sizes = Counter()
        for rows in offers:
            length = shortest(rows)
            if length != len(design.screen(rows) or ()):
                raise ArithmeticError("Minimum number of separating answers disagrees")
            sizes[length] += 1
        print(name, sorted(sizes.items()))
    trials = 0
    for rows, (flat, bits) in zip(panels, source.panels(swiss), strict=True):
        before = check_sheet(flat, bits, True)
        check_sheet(rows, bits, True)
        if not before:
            independent = list(permute(rows))
            if Counter(independent) != Counter(design.placements(rows)):
                raise ArithmeticError("Different shuffles")
            for shuffled in independent:
                check_sheet(shuffled, bits, False)
                trials += 1
    print("Both models agree with direct checks of all Swiss holdouts.")
    print(trials, "placements checked.")


if __name__ == "__main__":
    main(*sys.argv[1:])
