"""Can a single fitting price list do as well? See round 018, challenge.md."""
from collections import Counter
from fractions import Fraction
from math import comb, gcd
import json
import sys

from dutch import read
from rivals import price
from subsets import Fits, close_down, intersections
from transfer import PRICES, rankings, visible_sets


def guilders(v):
    """Primitive ray in guilder units, converted back to cents and scaled by 100."""
    t, p, c, x = v
    scale = gcd(t, p*100, c, x)
    return tuple(100*a // scale for a in v)


def signed(person):
    return [row if person.choices >> i & 1 else tuple(-x for x in row)
            for i, row in enumerate(person.rows)]


class Corners:
    """Only visible comparisons can create or exclude an extreme ray."""
    def __init__(self, rows):
        n = len(rows)
        self.full = (1 << n) - 1
        spans = [0] * (1 << n)
        ids = {}
        for v, used in intersections(rows):
            index = ids.setdefault(v, len(ids))
            spans[self.full ^ used] |= 1 << index
        # On complements this propagates triples to each superset of their rows.
        close_down(spans, n)
        self.spans = spans
        self.rays = list(ids)
        self.accept = [sum(1 << i for i, v in enumerate(ids) if price(row, v) >= 0)
                       for row in rows]

    def weights(self, visible):
        bits = self.spans[self.full ^ visible]
        while visible and bits:
            bit = visible & -visible
            bits &= self.accept[bit.bit_length() - 1]
            visible ^= bit
        cents = [0] * 4
        changed = [0] * 4
        while bits:
            bit = bits & -bits
            v = self.rays[bit.bit_length() - 1]
            for i, w in enumerate(guilders(v)):
                cents[i] += v[i]
                changed[i] += w
            bits ^= bit
        return tuple(cents), tuple(changed)


def predictions(rows, weights):
    """Return the correct and tied answers for this price list as separate masks."""
    correct = tied = 0
    for i, row in enumerate(rows):
        dot = price(row, weights)
        if dot > 0:
            correct |= 1 << i
        if dot == 0:
            tied |= 1 << i
    return correct, tied


def study(person, prices, k=8):
    rows = signed(person)
    n = len(rows)
    fits = Fits(person.rows, person.choices)
    corners = Corners(rows)
    feasible = set()
    for rule in PRICES:
        right, ties = predictions(rows, rule)
        feasible.add(right | ties)
    dominance = fits.calls(0)
    result = Counter()
    memo = {}
    for visible in visible_sets(n, k):
        hidden = fits.full ^ visible
        personal = max(prices, key=lambda h: (visible & h).bit_count())
        hit = visible & personal == visible
        fit = fits.details(visible)
        if hit and fit is None:
            raise ArithmeticError("A perfect list must fit")
        if fit is None:
            group = "no_fit"
            calls = correct = opened = 0
        else:
            calls, correct = fit[:2]
            opened = hidden ^ calls
            group = ("grid" if hit else
                     "ties" if any(visible & h == visible for h in feasible) else "outside")
        if hit or fit is None:
            cents = changed = personal
        else:
            weights = corners.weights(visible)
            if weights not in memo:
                outcomes = []
                for vector in weights:
                    if min(vector) <= 0:
                        raise ArithmeticError("Missing a positive price")
                    outcomes.append(predictions(rows, vector))
                memo[weights] = outcomes
            (a, b), (c, d) = memo[weights]
            if visible & ~(a | b) or visible & ~(c | d):
                raise ArithmeticError("A price list failed to fit its own replies")
            cents, changed = a | (b & personal), c | (d & personal)
        if calls & ((correct ^ cents) | (correct ^ changed)):
            raise ArithmeticError("A fitting list contradicted a forced price comparison")

        for key, mask in (("all", hidden), ("dominance", hidden & dominance),
                          ("called", calls), ("trade", calls & ~dominance),
                          ("open", opened), (group, hidden), (group + ".calls", calls)):
            result[key] += mask.bit_count()
            result[key + ".grid"] += (mask & personal).bit_count()
            result[key + ".common"] += (mask & prices[0]).bit_count()
            result[key + ".single"] += (mask & cents).bit_count()
            result[key + ".guilders"] += (mask & changed).bit_count()
            result[key + ".switched"] += (mask & (cents ^ changed)).bit_count()
        for name, chosen in (("single", cents), ("guilders", changed)):
            result[name + ".win"] += (opened & chosen & ~personal).bit_count()
            result[name + ".loss"] += (opened & ~chosen & personal).bit_count()

    denom = comb(n - 1, k)
    return Counter({key: Fraction(value, denom) for key, value in result.items()})


def evaluate(panels):
    totals = Counter()
    for person, prices in zip(panels, rankings(panels, PRICES), strict=True):
        if len(person.rows) >= 9:
            totals.update(study(person, prices))
    return totals


if __name__ == "__main__":
    print(json.dumps(evaluate(read(sys.argv[1])), default=str, indent=2, sort_keys=True))
