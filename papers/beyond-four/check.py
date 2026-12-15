"""Direct check of an irreducible set of 1,242 integer points.

Coordinates and the 363 test directions come from the polygon. Verification
below uses only the lists of integer triples, with zero as the target.
"""

from collections import Counter
from fractions import Fraction
from math import gcd

from pathlib import Path


def products(v, vectors):
    a, b, c = v
    return (a*x + b*y + c*z for x, y, z in vectors)


def reduce_vector(v):
    d = gcd(*v)
    return tuple(a//d for a in v)


def triples(name):
    data = Path(__file__).with_name(name).read_text(encoding="ascii").splitlines()
    assert data[0] == "x,y,z"
    return [tuple(int(x) for x in row.split(",")) for row in data[1:]]


def plane(v):
    # A basis for the plane perpendicular to v.
    a, b, c = v
    if a:
        return (b, -a, 0), (c, 0, -a)
    if b:
        return (1, 0, 0), (0, c, -b)
    assert c
    return (1, 0, 0), (0, 1, 0)


def great_circle(v, weights):
    """Least strict count on the two opposite sweeps u + t w, plus ±w."""
    u, w = plane(v)
    forward = backward = 0
    north = south = 0
    events = {}
    for mult, a, b in zip(weights.values(), products(u, weights), products(w, weights)):
        if b == 0:
            if a > 0:
                forward += mult
            if a < 0:
                backward += mult
            continue
        t = Fraction(-a, b)
        leave, enter = events.get(t, (0, 0))
        if b < 0:
            leave += mult
            south += mult
        else:
            enter += mult
            north += mult
        events[t] = leave, enter

    # At t approaching negative infinity, all terms with b < 0 are positive.
    forward += south
    backward += north
    least = min(south, north)
    for t in sorted(events):
        leave, enter = events[t]
        forward -= leave
        backward -= enter
        least = min(least, forward, backward)
        forward += enter
        backward += leave
    return least


def verify(points, tests, k):
    assert len(points) == 1242 and len(tests) == 363
    assert all(len(p) == 3 for p in points + tests)
    assert len(set(points)) == len(points)
    assert all(any(v) for v in points)
    witnessed = set()
    for v in tests:
        vals = list(products(v, points))
        assert 0 not in vals
        live = {i for i, x in enumerate(vals) if x > 0}
        assert len(live) == k
        witnessed.update(live)
    assert len(witnessed) == len(points)
    print(len(witnessed), "points required by", len(tests), "directions", flush=True)

    # The least count occurs on some boundary. From any direction with
    # no zero products, walk towards its opposite up to the first zero.
    # That can lose hits and cannot gain one. Positive scalings coincide
    # on every sweep, so keep their multiplicities.
    weights = Counter(reduce_vector(p) for p in points)
    assert all(weights[p] == weights[p[1:] + p[:1]] for p in weights)
    # Check the cyclic symmetry before using it to save two sweeps in three.
    cases = [p for p in weights if p == min(p, p[1:] + p[:1], p[2:] + p[:2])]
    least = min(great_circle(p, weights) for p in cases)
    print(len(weights), "rays,", len(cases), "circles up to rotation. Minimum", least)
    assert least == k


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run without -O to enable the checks.")
    verify(triples("points.csv"), triples("tests.csv"), 310)
