"""Check the proposed two-largest-gaps rule with exact signs in Q(√5)."""

from functools import cache
from itertools import combinations, permutations


# A pair (a, b) represents a + b√5. Denominators stay out of the comparisons.
def add(u, v):
    return u[0] + v[0], u[1] + v[1]


def neg(u):
    return -u[0], -u[1]


def mul(u, v):
    a, b = u
    c, d = v
    return a*c + 5*b*d, a*d + b*c


def sign(u):
    a, b = u
    if a*b >= 0:
        return (a+b > 0) - (a+b < 0)
    return ((a > 0) - (a < 0)) * (1 if a*a > 5*b*b else -1)


def before(left, right):
    # Compare fractions with strictly positive denominators.
    a, b = left
    c, d = right
    return sign(add(mul(a, d), neg(mul(b, c)))) < 0


def place(points):
    """Test all priority orders. Return one if it exists."""
    n = len(points)
    assert all(sign(add(y, neg(x))) > 0 for x, y in zip(points, points[1:]))

    def chord(a, b):
        # Chord of y=x². Return slope and intercept.
        return add(points[a], points[b]), neg(mul(points[a], points[b]))

    @cache
    def possible(i, seen):
        above = []
        below = []
        for a in range(i+1):
            for b in range(i+1, n):
                # The two highest priorities among the intervening gaps must miss.
                high = len(seen.intersection(range(a, b))) < 2
                (above if high else below).append(chord(a, b))
        lower = [(points[i], (1, 0))]
        upper = [(points[i+1], (1, 0))]
        for s, t in above:
            for u, v in below:
                # s x + t < u x + v
                num = add(v, neg(t))
                den = add(s, neg(u))
                if sign(den) > 0:
                    upper.append((num, den))
                elif sign(den) < 0:
                    lower.append((neg(num), neg(den)))
                elif sign(num) <= 0:
                    return False
        return all(before(a, b) for a in lower for b in upper)

    for order in permutations(range(1, n-2)):
        prior = (0, n-2) + order
        if all(possible(i, frozenset(prior[:j])) for j, i in enumerate(prior) if j >= 2):
            return order
    return None


def main():
    left = [(-5, 0), (0, -1), (10, -5), (-5, 2)]
    decagon = left + [(0, 0)] + [neg(p) for p in left[::-1]]
    assert place(decagon) is None
    print("Regular decagon: all 720 priority orders fail.")
    # Coordinates of the six markers are given in quarters.
    markers = [(-5, 19), (-3, 4), (-1, 74), (1, 3), (3, 6), (5, 28)]
    for i, (x, y) in enumerate(markers, start=1):
        assert sign(add((x, 0), neg(mul((4, 0), decagon[i])))) > 0
        assert sign(add(mul((4, 0), decagon[i+1]), (-x, 0))) > 0
        assert 4*y > x*x
    for i, j in combinations(range(9), 2):
        a, b = decagon[i], decagon[j]
        hits = []
        for x, y in markers:
            value = add(mul(add(a, b), (x, 0)), neg(mul(mul(a, b), (4, 0))))
            hits.append(sign(add(value, (-y, 0))))
        assert 0 not in hits
        assert hits.count(1) == max(0, j-i-2)
    print("The six markers meet every chord count strictly.")
    for sub in combinations(decagon, 6):
        assert place(sub) is not None
    print("Control: all 84 six-point subchains admit an order.")


if __name__ == "__main__":
    main()
