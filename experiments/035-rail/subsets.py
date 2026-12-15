"""For each visible subset, classify every hidden pair at once. See dutch.md."""
from itertools import combinations
from math import gcd

from choices import det as det3


def det4(a, b, c, d):
    return sum((-1)**j * value * det3(b[:j]+b[j+1:], c[:j]+c[j+1:], d[:j]+d[j+1:])
               for j, value in enumerate(a) if value)


def intersections(rows):
    """A primitive ray and the comparisons used to locate it (axes are always given)."""
    dim = len(rows[0])
    if dim not in (4, 5) or any(len(row) != dim for row in rows):
        raise ValueError("Expected four or five attributes")
    axes = tuple(tuple(int(i == j) for i in range(dim)) for j in range(dim))
    planes = axes + tuple(rows)
    det = det3 if dim == 4 else det4
    for indices in combinations(range(len(planes)), dim - 1):
        block = [planes[i] for i in indices]
        ray = tuple((-1)**j * det(*(r[:j]+r[j+1:] for r in block)) for j in range(dim))
        if min(ray) < 0 < max(ray):
            continue
        divisor = gcd(*ray)
        if divisor:
            v = tuple(abs(x)//divisor for x in ray)
            yield v, sum(1 << (i - dim) for i in indices if i >= dim)


def directions(rows):
    """One primitive vector on each nonnegative intersection ray."""
    return dict.fromkeys(v for v, _ in intersections(rows))


def close_down(table, n):
    """At S, collect every witness available at any superset of S."""
    for i in range(n):
        step = 1 << i
        for base in range(0, 1 << n, 2 * step):
            for s in range(base, base + step):
                table[s] |= table[s + step]


class Fits:
    """The first n bits say the recorded choices can fit, the next n their opposites."""
    def __init__(self, rows, choices):
        n, dim = len(rows), len(rows[0])
        if not 1 <= n <= 19 or not 0 <= choices < 1 << n:
            raise ValueError("Expected one to nineteen Dutch rail pairs")
        signed = [row if choices >> i & 1 else tuple(-x for x in row)
                  for i, row in enumerate(rows)]
        table = [0] * (1 << n)
        for v in directions(signed):
            agree = oppose = 0
            for j, row in enumerate(signed):
                dot = sum(a*b for a, b in zip(row, v, strict=True))
                if dot >= 0:
                    agree |= 1 << j
                if dot <= 0:
                    oppose |= 1 << j
            # Give each coordinate a separate copy of the answer bits.
            pair = agree | (oppose << n)
            for j, x in enumerate(v):
                if x > 0:
                    table[agree] |= pair << (2*n*j)
        close_down(table, n)
        self.full = (1 << n) - 1
        for s, word in enumerate(table):
            # A different ray may supply positivity on each coordinate.
            # For a fixed answer their sum still satisfies every weak comparison.
            result = word & ((1 << (2*n)) - 1)
            for j in range(1, dim):
                result &= word >> (2*n*j)
            table[s] = result
        self.table = table
        self.n = n

    def read(self, visible):
        word = self.table[visible]
        same = word & self.full
        opposite = word >> self.n
        return same, opposite

    def calls(self, visible):
        same, opposite = self.read(visible)
        return (same ^ opposite) & ~visible

    def details(self, visible):
        right, wrong = self.read(visible)
        if not right | wrong:
            return None
        called = (right ^ wrong) & ~visible
        extra = called & ~self.calls(0)
        robust = called
        bits = visible
        while bits and (extra or robust):
            bit = bits & -bits
            extra &= ~self.calls(bit)
            robust &= self.calls(visible ^ bit)
            bits ^= bit
        return called, right & called, extra, robust
