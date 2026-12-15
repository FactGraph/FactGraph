"""Verify a multiple cover of a convex polygon with integer determinants.

Each pair (i, j) means the open side through vertices i and j containing
the vertices strictly between them in forward cyclic order.
"""

from collections import Counter
from fractions import Fraction
from math import gcd, lcm
from pathlib import Path


def integer_point(point):
    d = lcm(*(x.denominator for x in point))
    return tuple(int(x * d) for x in point)


def polygon(b, n, even=False):
    # Walk from A to B, then rotate twice. Each point is a positive
    # multiple of its representative in the plane A+B+C=1.
    sigma = Fraction(2, 9*b)
    eps = sigma / (10 * 4**n)
    u = [1 - Fraction(1, 4**i) for i in range(n+1)] + [1]
    if even:
        u = [Fraction(i, n+1) for i in range(n+2)]
    side = [(1, 0, 0)]
    for j in range(b):
        for x in u + [4-y for y in reversed(u)]:
            t = Fraction(2*j+1, 2*b) + sigma*(x-2)
            h = eps * t * (1-t)
            side.append(integer_point((1-t+h/2, t+h/2, -h)))
    return side + [(z, x, y) for x, y, z in side] + [(y, z, x) for x, y, z in side]


def arcs(b, n):
    size = 2*n+4
    side = 1 + size*b
    for o in (0, side, 2*side):
        for _ in range(n):
            yield o+2*side, o+side            # inward
            yield o-1, o+1                    # isolate the corner
        for j in range(b):
            l = o+1+size*j
            r = l+size-1
            for i in range(l, r+1):
                yield i-1, i+1                # isolate a test
            yield l+n+1, l                    # complement of D
            yield r, r-n-1                    # complement of D'
            for i in range(1, n+1):
                yield r-i, l+i                # complement of P
                yield l+i-1, r-n-1            # N
                yield l+n+1, r-i+1            # N'
                for p in (l+i+1, r-i):        # two far endpoints
                    yield 2*o-p, p            # through both bows


def normal(x, y):
    a, b, c = x
    d, e, f = y
    return b*f-c*e, c*d-a*f, a*e-b*d


def products(v, points):
    a, b, c = v
    return [a*x + b*y + c*z for x, y, z in points]


def coordinates(even=False):
    tests = polygon(4, 13, even)
    points = []
    for r, (i, j) in enumerate(arcs(4, 13), 1):
        v = normal(tests[j % len(tests)], tests[i % len(tests)])
        d = gcd(*v)
        points.append(tuple(r * (10**10 * (a//d) - 1) for a in v))
    return points, tests


def csv_text(vectors):
    return "x,y,z\n" + "".join(f"{x},{y},{z}\n" for x, y, z in vectors)


def along(u, v, rows):
    """Minimum strictly inside the chord uv. Use homogeneous coordinates."""
    # The ray (1-t)u + t v sweeps the whole segment in the chart.
    # Count immediately past u. A cut vanishing all along uv never hits.
    count = 0
    events = {}
    for mult, values in rows.values():
        a, c = values[u], values[v]
        if a > 0 or (a == 0 and c > 0):
            count += mult
        if a*c < 0:
            t = Fraction(a, a-c)
            leaving, entering = events.get(t, (0, 0))
            if a > 0:
                leaving += mult
            else:
                entering += mult
            events[t] = leaving, entering
    least = count
    for t in sorted(events):
        # Simultaneous zeros all miss. Removing departures first matters.
        leaving, entering = events[t]
        count -= leaving
        least = min(count, least)
        count += entering
    return least


def verify(b, n, even=False):
    points = polygon(b, n, even)
    m = len(points)
    k = 5*b*n + 2*n + 6*b
    for i in range(m):
        edge = products(normal(points[i-1], points[i]), points)
        assert min(edge) == 0 and edge.count(0) == 2
    copies = Counter((i % m, j % m) for i, j in arcs(b, n))
    rows = {}
    depth = [0] * m
    price = 0
    for (i, j), mult in copies.items():
        values = products(normal(points[j], points[i]), points)
        rows[i, j] = mult, values
        size = 0
        for s, val in enumerate(values):
            assert (val > 0) == (0 < (s-i) % m < (j-i) % m)
            if val > 0:
                size += 1
                depth[s] += mult
        assert size > 0
        price += mult * (size-1)
    assert set(depth) == {k}
    assert m*k-price == sum(copies.values()) == 21*b*n + 6*n + 18*b

    # Every open cell has at least the hits at any vertex of its closure.
    least = min(along(i, j, rows) for i, j in rows)
    # The two openings through the centre of the first block.
    a = normal(points[1], points[n+3])
    c = normal(points[n+2], points[2*n+4])
    w = normal(a, c)
    assert sum(w)
    if sum(w) < 0:
        w = tuple(-x for x in w)
    middle = sum(mult for (i, j), mult in copies.items()
                 if products(normal(points[j], points[i]), [w])[0] > 0)
    if (b, n) == (4, 13):
        # The open caps miss by equality. Test this very direction again
        # after the shift, where a zero would survive as a nonnegative hit.
        crossing = tuple(t//gcd(*w) for t in w)
        assert crossing == (21917218111595, 3131031158891, -214)
        vectors, tests = coordinates(even)
        assert tests == points
        scores = products(crossing, vectors)
        assert 0 not in scores and sum(s > 0 for s in scores) == middle
        assert sum(s < 0 for s in scores) == (940 if even else 932)
    return m, sum(copies.values()), price, k, least, middle


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run without -O to enable the checks.")
    for name, vectors in zip(("points.csv", "tests.csv"), coordinates()):
        assert csv_text(vectors) == Path(__file__).with_name(name).read_text(encoding="ascii")
    print("spacing  vertices  cuts  price  vertex-depth  least-on-chords  centre")
    for name, even, expected in (("cluster", False, 310), ("even", True, 302)):
        result = verify(4, 13, even)
        print(name, *result)
        assert result == (363, 1242, 111288, 310, expected, expected)
