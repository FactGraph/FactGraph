"""Time a decision on offered questions. No responses enter. See budget.md."""

from collections import Counter
from fractions import Fraction
from itertools import combinations, product
import sys
from time import perf_counter

from choices import verdict
from design import collapse, menus, possible, rank, screen


def fits_pair(a, b):
    """Can positive prices give both signed differences nonnegative cost?"""
    # Look for a refutation. At what t in [0,1] is t*a + (1-t)*b <= 0?
    lo, hi = 0, 1
    for x, y in zip(a, b, strict=True):
        if x > 0 and y > 0:
            return True
        if x > 0:
            hi = min(hi, Fraction(-y, x-y))
        if y > 0:
            lo = max(lo, Fraction(y, y-x))
        if hi < lo:
            return True
    # Both endpoints must give zero vectors to avoid a strict refutation.
    return all(t*x + (1-t)*y == 0 for t in (lo, hi) for x, y in zip(a, b))


def separates_pair(rows):
    for pair in combinations(rows, 2):
        if rank(pair) < 2:
            continue
        for signs in product((1, -1), repeat=2):
            signed = tuple(tuple(s*x for x in row) for row, s in zip(pair, signs))
            if not fits_pair(*collapse(signed)) and fits_pair(*signed):
                return True
    return False


def quick(panels):
    candidates = [r for r in panels if rank(r) == 2]
    if 2*len(candidates) < len(panels):
        return "skip"
    lower = sum(map(separates_pair, candidates))
    return "score" if 2*lower >= len(panels) else "open"


def exact(panels):
    counts = Counter(len(screen(rows) or ()) for rows in panels)
    return "skip" if 2*counts[0] > len(panels) else "score"


def direct(panels):
    counts = Counter()
    for rows in panels:
        # All first offers by construction. Hold out every answer once.
        before, after = possible(collapse(rows)), possible(rows)
        bits = (1 << len(rows)) - 1
        for j in range(len(rows)):
            counts[verdict(before, bits, j), verdict(after, bits, j)] += 1
    return sum(counts.values())


def main(swiss, dutch):
    jobs = (quick, exact, direct)
    sources = {"Swiss": list(menus(swiss, True)), "Dutch": list(menus(dutch, False))}
    for i in range(3):
        for name, panels in sources.items():
            for job in jobs[i:] + jobs[:i]:
                start = perf_counter()
                result = job(panels)
                elapsed = perf_counter() - start
                print(i + 1, name, job.__name__, result, f"{elapsed:.6f}", flush=True)


if __name__ == "__main__":
    main(*sys.argv[1:])
