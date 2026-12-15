"""Ask only on disagreement, then measure what three kinds of check reveal."""

from collections import Counter
from fractions import Fraction
from math import comb
import json
import sys

from choices import answering_left, sheets
from source import panels


ORDERS = ("first", "even")
CHECKS = ("sheet", "independent", "half")


def interview(n, family, reply, order):
    """Return one proposed sheet and the set of positions actually asked."""
    if order not in ORDERS or not 1 <= n <= 9 or not 0 < family < (1 << (1 << n)):
        raise ValueError("Expected 1 to 9 positions, a nonempty family and a known order")
    columns = answering_left(n)
    asked = 0
    while family.bit_count() > 1:
        candidates = []
        for j, left in enumerate(columns):
            yes, no = family & left, family & ~left
            if yes and no:
                candidates.append((max(yes.bit_count(), no.bit_count()), j))
        j = candidates[0][1] if order == "first" else min(candidates)[1]
        asked |= 1 << j
        family &= columns[j] if reply(j) else ~columns[j]
    return family.bit_length() - 1, asked


def miss(m, h, check):
    """Probability of checking none of h positions among m skipped ones."""
    if check not in CHECKS or not 0 <= h <= m:
        raise ValueError("Unknown check or impossible counts")
    if check == "sheet":
        return Fraction(1, 2) if h else Fraction(1)
    if check == "independent":
        return Fraction(1, 2**h)
    return sum(Fraction(comb(m - h, k), comb(m, k))
               for k in (m//2, (m+1)//2)) / 2


def outcome(counts):
    guesses = sum(m*c for (m, h), c in counts.items())
    wrong = sum(h*c for (m, h), c in counts.items())
    result = {"skipped": guesses, "wrong": wrong, "people": sum(counts.values()),
              "people with errors": sum(c for (m, h), c in counts.items() if h),
              "skipped, wrong": {f"{m}, {h}": c for (m, h), c in sorted(counts.items())},
              "extra questions": str(Fraction(guesses, 2)),
              "errors seen directly": str(Fraction(wrong, 2))}
    for check in CHECKS:
        exposed = contacted = unflagged = Fraction(0)
        for (m, h), c in counts.items():
            escape = miss(m, h, check)
            exposed += c*(1 - escape)
            contacted += c*(1 - miss(m, m, check))
            unflagged += c*h*escape
        result[check] = {"contradictions": str(exposed), "asked again": str(contacted),
                         "errors on unflagged sheets": str(unflagged)}
    return result


def replay(dataset):
    counts = {order: Counter() for order in ORDERS}
    for rows, actual in dataset:
        n = len(rows)
        family, _ = sheets(rows)
        for order in ORDERS:
            guess, asked = interview(n, family, lambda j: actual & (1 << j), order)
            if (guess ^ actual) & asked:
                raise ValueError("Guess disagrees with a visible choice")
            counts[order][n - asked.bit_count(), (guess ^ actual).bit_count()] += 1
    return {k: outcome(v) for k, v in counts.items()}


if __name__ == "__main__":
    print(json.dumps(replay(panels(sys.argv[1])), indent=2, sort_keys=True))
