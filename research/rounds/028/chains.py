"""Test the two kinds of crossings between adjacent groups in chains.md.

Use exact arithmetic and the sixth paper's coordinate convention. Each run
tries ordinary and reversed pairings. The first also rotates one lower cut.
"""

import importlib.util
from fractions import Fraction as F
from pathlib import Path

library = Path(__file__).resolve().parents[3] / "papers/six-in-space/check.py"
spec = importlib.util.spec_from_file_location("six", library)
six = importlib.util.module_from_spec(spec)
spec.loader.exec_module(six)


def group(level, centre, gap):
    if level == 0:
        return [centre]
    step = gap**2 / 1000
    return (group(level-1, centre-step, step) +
            group(level-1, centre+step, step))


def trial(b, level, twist):
    n = 2**level
    q = level*n//2
    d = q+n//2
    k = 3*n*(b+1)+b*q+n+2*d
    count = 3*k+3*b*q
    gap = F(1, 100*b)
    centres = [F(2*j+1, 2*b) for j in range(b)]
    blocks = [group(level, c, gap) for c in centres]
    left = centres[0]-2*gap
    right = 1-left
    params = [left]+sum(blocks, [])+[right]
    bend = gap
    for _ in range(level+1):
        bend = bend**2 / 1000
    six.epsilon = bend
    loc = six.location

    # Reverse alternate groups on the second run. No lower cut moves.
    up = []
    for j in range(n):
        chain = [left]+[u[n-j-1 if twist and i%2 else j]
                        for i, u in enumerate(blocks)]+[right]
        up.extend(six.upper(x, y) for x, y in zip(chain, chain[1:]))

    lower = []
    shared = [six.threshold(loc(params[1])[0])]*(n//2)
    shared.extend([six.threshold(loc(right)[0])]*(n//2))
    for j in range(b):
        for step in range(1, level+1):
            r = 2**step
            for start in range(j*n+1, (j+1)*n+1, r):
                chord = six.upper(params[start-1], params[start+r])
                lower.extend([six.opposite(chord)]*(r//2))
                shared.extend([six.threshold(loc(params[start+r//2])[0])]*(r//2))

    side = [(1, 0, 0)]+[six.primitive(loc(t)) for t in params]
    tests = [six.rotate(p, i) for i in range(3) for p in side]
    eta = bend**3/100
    singles = [six.threshold(1-eta)]*d
    for i, t in enumerate(params):
        copies = n if i in (0, len(params)-1) else 2
        singles.extend([six.opposite(six.upper(t, t, eta))]*copies)
    layer = up+lower+shared+[six.threshold(0)]*d+singles
    cuts = [six.rotate(row, i) for i in range(3) for row in layer]
    assert len(set(tests)) == 3*(b*n+3)
    assert (len(up), len(lower), len(shared), len(cuts)) == (n*(b+1), b*q, b*q+n, count)
    assert all(six.depth(cuts, p) == k for p in tests)
    assert all(any(six.dot(z, p)>0 for p in tests) for z in cuts)
    return tests, cuts, k, params, up, lower


def crossing(tests, u, p, q, v):
    """Chords uq and pv cross above the gap pq."""
    t = (p*v-u*q)/(p+v-u-q)
    y = (t-u)*(q-t)
    assert p < t < q and y == (t-p)*(v-t)
    x = six.primitive(six.location(t, y))
    assert all(six.dot(six.cross(r, s), x) > 0
               for r, s in zip(tests, tests[1:]+tests[:1]))
    assert six.dot(six.upper(u, q), x) == six.dot(six.upper(p, v), x) == 0
    return t, x


def layer(tests, cuts, k):
    """Three more cuts raise the depth by one. Check a shift invisible at the marks."""
    # All three coordinates of each marked direction sum to a positive integer.
    # f = 1-A is (B+C) in normalized coordinates.
    marks = [(F(b+c, a+b+c), F(b, a+b+c)) for a, b, c in tests[1:]]
    e = F(1, 10)
    assert all(f > e and (b <= 0 or b > e*f) for f, b in marks)
    x = six.primitive((1-e, 0, e))
    u = six.primitive((e, e-1, e-1))
    v = six.primitive((-e*e/2, 1-e*e/2, -e*e/2))
    w = six.primitive((0, e-1, e))
    shifted = six.primitive((-e**2, e-1-e**2, e-e**2))
    assert all(six.depth([u, v, w], p) == 1 for p in tests)
    assert all((six.dot(w, p)>0) == (six.dot(shifted, p)>0) for p in tests)
    assert six.depth(cuts, x) == k
    assert six.dot(u, x) == six.dot(shifted, x) == 0
    assert six.dot(v, x) < 0 < six.dot(w, x)
    assert six.arrangement(tests, cuts+[u, v, w])[1] == k+1
    assert six.arrangement(tests, cuts+[u, v, shifted])[1] == k
    print(f"Three new cuts give minimum {k+1}. The shift lowers it to {k}.")


def check(b, level, twist):
    n = 2**level
    tests, cuts, k, params, up, lower = trial(b, level, twist)
    vertices, result = six.arrangement(tests, cuts)
    assert result == k
    if (b, level, twist) == (2, 1, False):
        layer(tests, cuts, k)
    for j in range(1, b):
        a, first = params[(j-1)*n:(j-1)*n+2]
        p, q = params[j*n:j*n+2]
        last, d = params[(j+1)*n:(j+1)*n+2]

        # Both whole-group lower cuts miss by equality.
        _, x = crossing(tests, a, p, q, d)
        assert six.depth(lower, x) == 0
        assert six.depth(up, x) == len(up)
        assert six.depth(cuts, x) == k
        if twist:
            continue

        # Now the two outermost links miss by equality. Both whole
        # groups are needed. Rotate just one copy of the left cut.
        t, w = crossing(tests, first, p, q, last)
        assert six.depth(lower, w) == n
        assert six.depth(up, w) == len(up)-n
        assert six.depth(cuts, w) == k
        old = six.opposite(six.upper(a, q))
        new = six.opposite(six.upper(a, t))
        assert six.dot(old, w) > 0 > six.dot(new, w)
        assert cuts.count(old) == n//2
        changed = cuts.copy()
        changed[cuts.index(old)] = new
        assert all((six.dot(old, v)>0) == (six.dot(new, v)>0) for v in tests)
        assert six.depth(changed, w) == k-1
        assert six.arrangement(tests, changed)[1] == k-1
    kind = "reversed" if twist else "ordered"
    print(f"b={b} L={level} {kind}: {len(tests)} marks, {len(cuts)} cuts, "
          f"{vertices} vertices, minimum {k}", flush=True)


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run without -O so the checks are active")
    for b, level in [(2, 1), (2, 2), (3, 2), (4, 2), (2, 3)]:
        check(b, level, False)
        check(b, level, True)
