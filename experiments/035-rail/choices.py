"""All possible answer sheets, using only integer arithmetic. See method.md."""

from dataclasses import dataclass
from functools import cache, reduce
from itertools import combinations
from math import gcd
from operator import and_


def det(a, b, c):
    return (a[0] * (b[1]*c[2] - b[2]*c[1])
            - a[1] * (b[0]*c[2] - b[2]*c[0])
            + a[2] * (b[0]*c[1] - b[1]*c[0]))


def corners(rows):
    """Candidates for a corner of any answer sheet in the closed simplex."""
    axes = tuple(tuple(int(i == j) for j in range(4)) for i in range(4))
    found = set()
    for planes in combinations(axes + tuple(rows), 3):
        v = tuple((-1)**j * det(*(a[:j] + a[j+1:] for a in planes)) for j in range(4))
        if max(v) > 0 and min(v) < 0:
            continue
        scale = gcd(*v)
        if scale:
            found.add(tuple(abs(x)//scale for x in v))
    return found


@cache
def answering_left(n):
    """Bit p of result[j] means sheet p chooses the first route at question j."""
    if not 0 <= n <= 19:
        raise ValueError("Expected at most nineteen questions")
    # Column j alternates runs of b zeroes and b ones, starting with zeroes
    # at the least significant end. The pair of runs repeats 2**n / (2*b) times.
    full = (1 << (1 << n)) - 1
    return tuple((full // ((1 << b) + 1)) << b for b in (1 << j for j in range(n)))


def sheets(rows):
    """Return bitsets for weak fits and for strict improvement at each question."""
    n = len(rows)
    if n > 9 or any(len(row) != 4 or not all(type(x) is int for x in row) for row in rows):
        raise ValueError("Expected up to nine comparisons of four integer differences")
    return ray_sheets(rows, corners(rows), 4)


def ray_sheets(rows, rays, dimensions):
    """Collect weak and strict fits from all corners in a given dimension."""
    n = len(rows)
    left = answering_left(n)
    all_sheets = (1 << (1 << n)) - 1
    positive = [0] * dimensions
    strict = [0] * n
    for v in rays:
        values = [sum(a*b for a, b in zip(row, v, strict=True)) for row in rows]
        compatible = all_sheets
        for column, value in zip(left, values, strict=True):
            if value > 0:
                compatible &= column
            if value < 0:
                compatible &= ~column
        # For any fixed sheet, add compatible rays to meet all required
        # strict inequalities at once. A ray with a tie helps on either side.
        for j, value in enumerate(v):
            if value:
                positive[j] |= compatible
        for j, value in enumerate(values):
            if value:
                strict[j] |= compatible
    weak = reduce(and_, positive)
    return weak, tuple(strict)


def projections(n, allowed):
    """Bit p of result[s] says a fit can agree with sheet p on subset s."""
    left = answering_left(n)
    full = (1 << n) - 1
    result = [0] * (full + 1)
    result[full] = allowed
    for s in reversed(range(full)):
        missing = full ^ s
        bit = missing & -missing  # one more known answer
        column = left[bit.bit_length() - 1]
        tighter = result[s | bit]
        # Forget that answer by also allowing each sheet with this bit flipped.
        result[s] = tighter | ((tighter & column) >> bit) | ((tighter & ~column) << bit)
    return result


@dataclass(frozen=True)
class Reading:
    verdict: str
    needed: int | None = None
    robust: bool = False


def verdict(allowed, p, j):
    same = bool(allowed & (1 << p))
    other = bool(allowed & (1 << (p ^ (1 << j))))
    if same and other:
        return "open"
    if same:
        return "right"
    if other:
        return "wrong"
    return "no fit"


@cache
def small_subsets(n, hidden):
    # Helly in dimension three. See method.md. Also used when there are
    # fewer than four questions in a synthetic example.
    visible = [i for i in range(n) if i != hidden]
    return tuple(sum(1 << i for i in indices) for size in range(4)
                 for indices in combinations(visible, size))


class Menu:
    def __init__(self, rows):
        self.n = len(rows)
        self.weak, improves = sheets(rows)
        self.extends = projections(self.n, self.weak)
        self.strict = []
        for j in range(self.n):
            # Demand strictly better on the visible questions only.
            fit = self.weak
            for i, better in enumerate(improves):
                if i != j:
                    fit &= better
            self.strict.append(fit)

    def read(self, p, j):
        result = verdict(self.weak, p, j)
        if result in ("no fit", "open"):
            return Reading(result)
        # Test the refuted completion, irrespective of which way the person chose.
        against = 1 << (p if result == "wrong" else p ^ (1 << j))
        needed = next(mask.bit_count() for mask in small_subsets(self.n, j)
                      if not self.extends[mask | (1 << j)] & against)
        full = (1 << self.n) - 1
        robust = all(not self.extends[full ^ (1 << i)] & against
                     for i in range(self.n) if i != j)
        return Reading(result, needed, robust)
