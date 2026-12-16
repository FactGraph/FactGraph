"""Check the 21 test points and the open half-planes in the worked example.

The chart A+B+C=1 is represented by integer triples with positive sum.
The sign of a dot product tests a cut, including on its boundary.
No dependencies outside the Python standard library are needed.
"""

from fractions import Fraction as F
from math import gcd, lcm


def primitive(v):
    scale = lcm(*(x.denominator for x in v))
    row = tuple(int(scale*x) for x in v)
    g = gcd(*row)
    return tuple(x // g for x in row) if g else row


def dot(u, v):
    a, b, c = u
    x, y, z = v
    return a*x + b*y + c*z


def cross(u, v):
    a, b, c = u
    x, y, z = v
    return b*z-c*y, c*x-a*z, a*y-b*x


def rotate(row, turns):
    return row[-turns:] + row[:-turns]


def opposite(row):
    return tuple(-x for x in row)


def arrangement(polygon, cuts):
    """Find the minimum depth, including the polygon boundary and all ties.

    In each relatively open cell, every cut that hits a vertex of
    the closure also hits the entire cell. The polygon is bounded.
    """
    sides = [cross(x, y) for x, y in zip(polygon, polygon[1:] + polygon[:1])]
    for side in sides:
        values = [dot(side, x) for x in polygon]
        assert min(values) == 0 and values.count(0) == 2
    lines = sorted(set(primitive(row) for row in cuts + sides))
    vertices = set()
    for i, u in enumerate(lines):
        for v in lines[:i]:
            w = cross(u, v)
            if sum(w) == 0:
                continue
            if sum(w) < 0:
                w = opposite(w)
            if all(dot(side, w) >= 0 for side in sides):
                vertices.add(primitive(w))
    assert vertices.issuperset(polygon)
    return len(vertices), min(depth(cuts, p) for p in vertices)


def depth(cuts, p):
    return sum(dot(row, p) > 0 for row in cuts)


# One block per side. Two successive splits give four labels.
g = F(1, 100)
d = g**2 / 1000
z = d**2 / 1000
epsilon = z**2 / 1000
half = F(1, 2)
params = [half+x for x in (-2*g, -d-z, -d+z, d-z, d+z, 2*g)]
weights = (2, 1, 2, 1, 2)


def sag(t):
    return epsilon*t*(1-t)


def location(t, y=0):
    c = epsilon*y-sag(t)
    return (1-t-c/2, t-c/2, c)


def threshold(a):
    """The first coordinate is strictly greater than a."""
    return primitive((1-a, -a, -a))


def upper(x, y, offset=0):
    """C + secant(x,y,t) > offset. Here t = B + C/2."""
    left = epsilon*x*y
    right = epsilon*(1-x)*(1-y)
    return primitive((left-offset, right-offset, 1+(left+right)/2-offset))


def example():
    side = [(1, 0, 0)] + [primitive(location(t)) for t in params]
    tests = [rotate(p, turn) for turn in range(3) for p in side]

    local = []
    for t in params[1:5]:
        local.extend([upper(params[0], t), upper(t, params[5])])
    for i, j in [(0, 3), (2, 5), (0, 5), (0, 5)]:
        local.append(opposite(upper(params[i], params[j])))

    shared = []
    for t, weight in zip(params[1:], weights):
        shared.extend([threshold(location(t)[0])] * weight)
    inward = [threshold(0)] * 8
    # Use tiny cuts to isolate the marked vertices.
    eta = epsilon * z**2 / 100
    singles = [threshold(1-eta)] * 8
    for i, t in enumerate(params):
        singles.extend([opposite(upper(t, t, eta))] * (4 if i in (0, 5) else 2))
    group = local + shared + inward + singles
    cuts = [rotate(row, turn) for turn in range(3) for row in group]
    return tests, cuts, local, shared


def check():
    if not __debug__:
        raise RuntimeError("Run without -O so the checks are active")
    tests, cuts, local, shared = example()
    assert len(tests) == len(set(tests)) == 21 and len(cuts) == 156
    assert all(depth(cuts, p) == 48 for p in tests)
    assert all(any(dot(cut, p) > 0 for p in tests) for cut in cuts)
    vertices, minimum = arrangement(tests, cuts)
    assert (vertices, minimum) == (330, 48)
    print(f"21 marked vertices, 156 cuts, {vertices} intersections, minimum {minimum}.")
    # A positive rescaling and a different order preserve the result.
    same = [tuple(7*x for x in row) for row in reversed(cuts)]
    assert arrangement(tests, same) == (vertices, minimum)

    for i in (1, 2, 3):
        a, b = params[i:i+2]
        # First try the midpoint at squared gap height. Two lower
        # cuts extend to the outer labels in the middle example.
        midpoint = primitive(location((a+b)/2, (b-a)**2))
        assert depth(cuts, midpoint) == (50 if i == 2 else 48)
        # The lines through (left, b) and (a, right) cross here.
        left, right = params[0], params[-1]
        t = (a*right-left*b)/(a+right-left-b)
        y = (t-left)*(b-t)
        assert a < t < b and y == (t-a)*(right-t)
        w = weights[i]
        point = location(t, y)
        p = primitive(point)
        # Strict membership in the polygon is an independent check.
        assert all(dot(cross(x, y), p) > 0 for x, y in zip(tests, tests[1:] + tests[:1]))
        assert dot(upper(left, b), p) == dot(upper(a, right), p) == 0
        assert depth(local[:8], p) == 4 and depth(local[8:], p) == 4-w
        assert depth(shared, p) + depth(shared, (p[1], p[0], p[2])) == 8+w
        assert depth(cuts, p) == 48

        # Both the endpoint and its reflection start on the line.
        # Each goes from zero to a negative value and keeps a score of zero.
        u = location(b)[0]
        v = point[0]
        end = location(a)[0]
        assert u < v < end
        old = threshold(u)
        index = cuts.index(old)
        assert cuts.count(old) == w
        assert dot(old, p) > 0

        for shifted in (v, (v+end)/2):
            new = threshold(shifted)
            assert (dot(new, p) == 0 if shifted == v else dot(new, p) < 0)
            assert all((dot(old, x) > 0) == (dot(new, x) > 0) for x in tests)
            assert sum(dot(old, x) == 0 and dot(new, x) < 0 for x in tests) == 2
            changed = cuts.copy()
            changed[index] = new
            assert all(depth(changed, x) == 48 for x in tests)
            assert depth(changed, p) == 47
            assert arrangement(tests, changed)[1] == 47

        # Cross the lower endpoint, or land on the upper endpoint. In
        # either case exactly the predicted mark and its mirror change.
        below = (u+location(params[i+2])[0])/2
        for shifted, param, score in [(below, b, 49), (end, a, 47)]:
            first, second, third = primitive(location(param))
            expected = {(first, second, third), (first, third, second)}
            changed = cuts.copy()
            changed[index] = threshold(shifted)
            assert {x for x in tests if depth(changed, x) != 48} == expected
            assert all(depth(changed, x) == score for x in expected)
        print(f"Gap {i} to {i+1} needs {w}. Shift one cut. All marks keep 48, minimum 47.")


if __name__ == "__main__":
    check()
