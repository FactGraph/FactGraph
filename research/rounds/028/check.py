"""Exact 71-gon. Run with python3 -B check.py. Only the standard library is used."""

from collections import Counter
from fractions import Fraction
from itertools import accumulate, combinations

# The four end gaps of the two blocks have exponents 94 and 96.
BLOCK = (94, 0, 54, 1, 75, 0, 55, 1, 85, 0, 54, 1, 76, 0, 55, 1,
         90, 0, 54, 1, 75, 0, 55, 1, 87, 0, 54, 1, 76, 0, 55, 1, 96)
GAPS = tuple(1 << e for e in (99, *BLOCK, 97, *BLOCK, 99))
T = tuple(accumulate(GAPS, initial=0))
V = (*((t, t * t, 1) for t in T), (0, 1, 0))
M = len(V)
N = 32


def require(value, detail):
    if not value:
        raise ValueError(detail)


def height(a, b, x, z):
    return (T[a] + T[b]) * x - T[a] * T[b] * z


def markers(break_ties=True):
    """Take the midpoint between the two extreme required heights."""
    for i in range(1, len(GAPS) - 1):
        g = GAPS[i]
        left = next(j for j in reversed(range(i)) if GAPS[j] > g)
        # Rank equal gaps by position. The later gap ranks higher.
        def higher(j):
            return GAPS[j] > g or (break_ties and GAPS[j] == g and j > i)

        right = next(j for j in range(i + 1, len(GAPS)) if GAPS[j] >= g)
        z = GAPS[left] + GAPS[right]
        x = T[i] * z + g * GAPS[left]
        low, high = [], []
        for a in range(i + 1):
            for b in range(i + 1, len(T)):
                bigger = sum(higher(j) for j in range(a, b))
                (low if bigger < 2 else high).append(height(a, b, x, z))
        bottom, top = max(low), min(high)
        require(bottom < top, ("no room", i))
        yield (2 * x, bottom + top, 2 * z)


def diagonal_counts(points):
    count = 0
    for a, b in combinations(range(M), 2):
        d = b - a
        if d == 1 or d == M - 1:
            continue
        if b == M - 1:
            signs = [x - T[a] * z for x, y, z in points]
        else:
            signs = [height(a, b, x, z) - y for x, y, z in points]
        hits = sum(v > 0 for v in signs), sum(v < 0 for v in signs)
        require(hits == (d - 2, M - d - 2), ("diagonal", a, b, hits))
        count += 1
    return count


def tests(start):
    end = start + N + 1
    for j in range(start + 1, end):
        yield (start, j, -1, 1)
        yield (j, end, -1, 1)
    for r in (2, 4, 8, 16, 32):
        for a in range(start, start + N, r):
            yield (a, a + r + 1, 1, r // 2)


def values(point, cuts):
    x, y, z = point
    return [sign * (height(a, b, x, z) - y) for a, b, sign, _ in cuts]


def segment(u, v, weights):
    """Minimum strict depth in the open segment. End vertices cost zero mass."""
    # Parameterize by positive lambda in u + lambda v.
    depth = 0
    inwards, outwards = Counter(), Counter()
    for a, b, w in zip(u, v, weights):
        if a > 0 or (a == 0 and b > 0):
            depth += w
        if a * b < 0:
            changes = outwards if a > 0 else inwards
            changes[Fraction(-a, b)] += w
    minimum = depth
    for t in sorted(inwards.keys() | outwards.keys()):
        depth -= outwards[t]
        minimum = min(minimum, depth)
        depth += inwards[t]
    return minimum


def block(start, points):
    cuts = list(tests(start))
    weights = [w for _, _, _, w in cuts]
    table = [values(p, cuts) for p in V]
    hits = [sum(entry > 0 for entry in column) for column in zip(*table)]
    require(min(hits) >= 1, "empty test")
    price = sum((h - 1) * w for h, w in zip(hits, weights))
    inside = range(start, start + N + 2)
    depths = [segment(table[i], table[j], weights)
              for i, j in combinations(range(M), 2)
              if i not in inside or j not in inside]
    # Deliberately try the false extension to unrestricted placements.
    bad = [i for i, p in enumerate(points, 1)
           if sum(w for v, w in zip(values(p, cuts), weights) if v > 0) < 2 * N]
    require((price, min(depths)) == (4272, 64), (start, price, min(depths)))
    require(bad, "the unrestricted placement must break the proposed extension")
    print(f"Block {start}..{inside.stop - 1}, {len(depths)} segments, "
          f"price {price}, minimum {min(depths)}, ratio {Fraction(price, min(depths))}")
    print(f"{len(bad)} unrestricted markers below depth 64, first in gap {bad[0]}")
    # The top interval pays for points near a numbered vertex. Remove one copy.
    weights[-1] -= 1
    require(segment(table[start + 1], table[-1], weights) == 63, "missing top copy")


def controls(points):
    # Leave one test as another enters. At equality neither open side counts.
    require(segment((1, -1), (-1, 1), (1, 1)) == 0, "simultaneous events")
    # Positive homogeneous rescaling preserves all sides.
    scaled = [tuple(k * v for v in p) for k, p in enumerate(points, 1)]
    require(diagonal_counts(scaled) == 2414, "rescaling")
    # Hold horizontal positions fixed and treat tied gaps as equal in height selection.
    try:
        diagonal_counts(list(markers(break_ties=False)))
    except ValueError as error:
        require(error.args[0] == ("diagonal", 1, 68, (64, 3)), error)
    else:
        raise ValueError("failed to catch missing tie rule")


def main():
    points = list(markers())
    require((M, len(points)) == (71, 67), "size")
    # Each marker lies above its chain edge, in the polygon.
    for i, (x, y, z) in enumerate(points, 1):
        require(z > 0 and T[i] * z < x < T[i + 1] * z
                and height(i, i + 1, x, z) < y, ("outside", i))
    print(f"{M} vertices, {len(points)} markers, {diagonal_counts(points)} diagonals")
    for start in (1, 35):
        block(start, points)
    controls(points)


if __name__ == "__main__":
    main()
