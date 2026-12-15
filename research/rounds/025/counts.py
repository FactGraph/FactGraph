"""Verify the crossing bounds with integers. No solver, packages or files needed."""

from itertools import combinations

# m: (price per extra vertex, additional price per non-singleton, templates).
# A template gives the four clockwise gaps and how often to use every rotation.
RULES = {
    5: (3, 0, [(1, 1, 1, 2, 1)]),
    6: (3, 0, [(1, 1, 1, 3, 1)]),
    7: (2, 0, [(1, 1, 2, 3, 1)]),
    8: (2, 0, [(1, 1, 2, 4, 1)]),
    9: (7, 0, [
        (1, 1, 2, 5, 1),
        (1, 1, 3, 4, 1),
        (1, 2, 3, 3, 1),
        (1, 2, 4, 2, 1),
    ]),
    10: (5, 0, [(1, 1, 4, 4, 2), (1, 2, 5, 2, 1)]),
    11: (11, 0, [
        (1, 1, 2, 7, 2),
        (1, 1, 4, 5, 2),
        (1, 2, 5, 3, 2),
        (1, 3, 4, 3, 1),
    ]),
    12: (3, 0, [(1, 1, 3, 7, 1), (1, 2, 5, 4, 1)]),
    13: (7, 1, [(1, 1, 3, 8, 2), (1, 1, 5, 6, 1), (1, 2, 6, 4, 2)]),
    14: (19, 3, [
        (1, 1, 3, 9, 1),
        (1, 1, 4, 8, 2),
        (1, 1, 5, 7, 4),
        (1, 1, 6, 6, 2),
        (1, 2, 8, 3, 3),
        (1, 2, 9, 2, 1),
        (2, 3, 5, 4, 1),
    ]),
    15: (17, 4, [
        (1, 1, 3, 10, 1),
        (1, 1, 4, 9, 2),
        (1, 1, 5, 8, 3),
        (1, 1, 6, 7, 3),
        (1, 2, 9, 3, 2),
        (1, 2, 10, 2, 1),
        (2, 3, 6, 4, 1),
    ]),
    16: (13, 9, [
        (1, 1, 2, 12, 2),
        (1, 1, 3, 11, 2),
        (1, 1, 4, 10, 2),
        (1, 1, 5, 9, 2),
        (1, 1, 6, 8, 2),
        (1, 1, 7, 7, 1),
    ]),
    17: (7, 5, [
        (1, 1, 2, 13, 1),
        (1, 1, 3, 12, 1),
        (1, 1, 4, 11, 1),
        (1, 1, 5, 10, 1),
        (1, 1, 6, 9, 1),
        (1, 1, 7, 8, 1),
    ]),
    18: (6, 3, [
        (1, 1, 3, 13, 1),
        (1, 1, 4, 12, 1),
        (1, 1, 7, 9, 2),
        (1, 2, 10, 5, 1),
    ]),
    19: (8, 6, [
        (1, 1, 2, 15, 1),
        (1, 1, 3, 14, 1),
        (1, 1, 4, 13, 1),
        (1, 1, 5, 12, 1),
        (1, 1, 6, 11, 1),
        (1, 1, 7, 10, 1),
        (1, 1, 8, 9, 1),
    ]),
}


def vertices(m, gaps, start):
    a, b, c, d = gaps
    assert min(gaps) > 0 and a + b + c + d == m
    return tuple((start + h) % m for h in (0, a, a + b, a + b + c))


def eligible(arc, corners):
    a, b, c, d = corners
    return (a in arc or c in arc) and (b in arc or d in arc)


def cost(m, templates, s):
    # Rotating all templates lets us fix the first vertex of the arc.
    arc = range(s)
    return sum(
        copies * eligible(arc, vertices(m, gaps, start))
        for *gaps, copies in templates
        for start in range(m)
    )


def via_gaps(gaps, s):
    return sum(min(gaps[i - 1], max(0, s - g)) for i, g in enumerate(gaps))


def verify(m, rule):
    d, h, templates = rule
    assert 0 <= h < d and all(t[-1] > 0 for t in templates)
    events = m * sum(t[-1] for t in templates)
    for s in range(1, m + 1):
        cap = d * (s - 1) + h * (s > 1)
        observed = cost(m, templates, s)
        assert observed <= cap, (m, s, observed, cap)
        assert observed == sum(w * via_gaps(g, s) for *g, w in templates)

    # If the number of sides is >= 4k+1 the surplus of required incidences
    # over the maximum allowed is at least slope*k + intercept.
    slope = events - d * (m - 4) - 4 * h
    intercept = d + (m - 1) * h
    assert intercept > 0
    if m <= 12:
        assert slope >= 0
    else:
        assert slope * 9 + intercept > 0
    return events, slope, intercept


def obstruction():
    # Counts of arcs starting at EACH vertex. Only the two-segment test applies.
    m = 13
    lengths = {1: 11, 2: 4, 3: 4, 4: 4, 6: 3, 8: 4}
    arcs = [
        ({(start + j) % m for j in range(s)}, copies)
        for s, copies in lengths.items()
        for start in range(m)
    ]
    k = 97
    assert all(sum(num for arc, num in arcs if i in arc) == k for i in range(m))
    total = sum(num for _, num in arcs)
    assert total == 390 and total > 4 * k
    scores = {
        q: sum(num for arc, num in arcs if eligible(arc, q))
        for q in combinations(range(m), 4)
    }
    assert len(scores) == 715 and min(scores.values()) == k
    # Both of these arcs pass the endpoint check. The line 2--11 separates
    # their open caps. A crossing cannot actually lie in both.
    q = (0, 1, 3, 9)
    near = {12, 0, 1}
    far = set(range(3, 11))
    assert scores[q] == k and eligible(near, q) and eligible(far, q)
    assert sum(num for arc, num in arcs if arc == near) == 4
    assert sum(num for arc, num in arcs if arc == far) == 4
    # One crossing can lose several pairs of supports at once.
    # In each pair two unused vertices give a separating chord.
    q = (0, 3, 6, 9)
    assert scores[q] == k
    left = {(a, s): count for a in range(m) for s, count in lengths.items()}
    lost = 0
    for start, first, second in [(0, 5, 6), (6, 12, 11), (3, 8, 9)]:
        for other, num in [(first, 3), (second, 1)]:
            a = (start, 4)
            b = (other, 6)
            for key in (a, b):
                r, s = key
                arc = {(r + j) % m for j in range(s)}
                assert eligible(arc, q)
                assert left[key] >= num
                left[key] -= num
            gap = (other - start) % m
            assert 4 < gap and gap + 6 < m
            lost += num
    assert scores[q] - lost == 85
    return scores


def main():
    if not __debug__:
        raise RuntimeError("Run Python without -O so all checks are active.")
    assert set(RULES) == set(range(5, 2 * 9 + 2))
    print(" m   events  slope   constant")
    for m, rule in RULES.items():
        n, slope, intercept = verify(m, rule)
        print(f"{m:2} {n:8} {slope:6} {intercept:10}")
    for m in range(16, 20):
        ts = [(1, 1, i, m - 2 - i, 1) for i in range(2, m - 3)]
        e, slope, intercept = verify(m, (m - 3, m - 7, ts))
        assert e == m * (m - 5)
        assert 9 * slope + intercept == m * m - 25 * m + 148
    scores = obstruction()
    print(f"390 arcs at depth 97 pass all {len(scores)} crossing counts.")


if __name__ == "__main__":
    main()
