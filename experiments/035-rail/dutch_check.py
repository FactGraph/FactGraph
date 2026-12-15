"""Optional second calculation for every hidden pair and every visible subset."""
from collections import Counter
from functools import cache
import sys

from dutch import read
from subsets import Fits


def down(mask):
    """Bit s of the result is one exactly when s is a subset of mask."""
    result = 1
    while mask:
        lowest = mask & -mask
        result |= result << lowest
        mask -= lowest
    return result


def completions(rows, choices):
    """Use exact rational feasibility and prune regions with a common contradiction."""
    import z3

    n = len(rows)
    w = z3.Reals("time price comfort change")
    solver = z3.SolverFor("QF_LRA")
    solver.add(*[x > 0 for x in w], sum(w) == 1)
    # A fresh name for each recorded choice, even for repeated comparisons.
    labels = [z3.Bool(f"answer_{i}") for i in range(n)]
    index = {name: i for i, name in enumerate(labels)}
    margins = []
    for i, row in enumerate(rows):
        value = sum(x * y for x, y in zip(row, w, strict=True))
        margin = value if (choices >> i) & 1 else -value
        margins.append(margin)
        solver.add(z3.Implies(labels[i], margin >= 0))

    def explore(flipped):
        @cache
        def visit(mask):
            active = [label for i, label in enumerate(labels) if mask >> i & 1]
            result = solver.check(*active)
            if result == z3.sat:
                return down(mask)
            if result != z3.unsat:
                raise ArithmeticError(solver.reason_unknown())
            # Every feasible subset must remove a member of this conflict.
            core = [index[label] for label in solver.unsat_core()]
            allowed = 0
            for j in core:
                allowed |= visit(mask ^ (1 << j))
            return allowed

        full = (1 << n) - 1
        solver.push()
        if flipped is not None:
            full ^= 1 << flipped
            solver.add(margins[flipped] <= 0)
        valid = visit(full)
        solver.pop()
        visit.cache_clear()
        return valid.to_bytes(((1 << n) + 7) // 8, "little")

    return explore(None), [explore(j) for j in range(n)]


def bit(data, k):
    return data[k // 8] >> (k % 8) & 1


def check(person):
    used = {i for row in person.split for i in (2, 3) if row[i]}
    if len(used) != 1 or any((t, p, c + d, x) != plain for plain, (t, p, c, d, x)
                             in zip(person.rows, person.split, strict=True)):
        raise ValueError("The comfort changes no longer use one step per person")
    fits = Fits(person.rows, person.choices)
    if fits.table != Fits(person.split, person.choices).table:
        raise ValueError("Separate comfort costs changed a possible answer")
    same, flips = completions(person.rows, person.choices)
    for s, word in enumerate(fits.table):
        if bool(word) != bool(bit(same, s)):
            raise ValueError("Inconsistent assessment of a visible set")
    for j, flip in enumerate(flips):
        target = 1 << j
        for low in range(0, fits.full + 1, 2 * target):
            for s in range(low, low + target):
                word = fits.table[s]
                if (word >> j & 1) != bit(same, s | target):
                    raise ValueError("Disagreement on recorded answer")
                if (word >> (j + fits.n) & 1) != bit(flip, s):
                    raise ValueError("Disagreement on alternative")
    return next(iter(used)), fits.n * (1 << (fits.n - 1))


if __name__ == "__main__":
    counts = Counter()
    cases = 0
    for panel in read(sys.argv[1]):
        step, number = check(panel)
        counts[step] += 1
        cases += number
    print(f"Checked {cases} pairs of answers across all possible subsets.")
    print(f"First step only {counts[2]}, second step only {counts[3]}.")
