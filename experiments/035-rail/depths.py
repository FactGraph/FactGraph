"""Possible saving over a coin per person, using the menu alone."""

from collections import Counter
from functools import cache
import json
import sys

from choices import answering_left, sheets
from source import panels


def depths(n, family):
    """Maximum degree, minimax depth and worst depth under even splitting."""
    if not 1 <= n <= 9 or not 0 < family < (1 << (1 << n)):
        raise ValueError("Expected 1 to 9 positions and a nonempty family")
    left = answering_left(n)
    degree = max(sum((family >> (x ^ (1 << j))) & 1 for j in range(n))
                 for x in range(1 << n) if (family >> x) & 1)

    @cache
    def visit(mask):
        if mask.bit_count() == 1:
            return 0, 0
        size, best, even = mask.bit_count(), n, n
        for column in left:
            a, b = mask & column, mask & ~column
            if a and b:
                ha, ea = visit(a)
                hb, eb = visit(b)
                best = min(best, 1 + max(ha, hb))
                larger = max(a.bit_count(), b.bit_count())
                if larger < size:
                    size, even = larger, 1 + max(ea, eb)
        return best, even

    best, even = visit(family)
    visit.cache_clear()
    if not degree <= best <= even <= n:
        raise AssertionError("Inconsistent depth bounds")
    return degree, best, even


def replay(dataset):
    counts = Counter(depths(len(rows), sheets(rows)[0]) for rows, _ in dataset)
    return {f"{d} {h} {e}": v for (d, h, e), v in sorted(counts.items())}


if __name__ == "__main__":
    print(json.dumps(replay(panels(sys.argv[1])), indent=2))
