"""An intentionally favourable case for pruning. See stress.md."""
from itertools import combinations, product
from math import comb
from time import perf_counter
from check import EMPTY, cuts, greedy, holds, leaves, lookup, tests, timed


def combine(pairs, old_first):
    current = (EMPTY,)
    peak = 0
    for pair in pairs:
        options = tuple(frozenset([i]) for i in pair)
        in_order = (current, options) if old_first else (options, current)
        expanded = tuple(e | f for e, f in product(*in_order))
        peak = max(peak, len(expanded))
        current = greedy(expanded, 2)
    return current, peak


def eight():
    # In each column select the first leaf in row 0 and three other rows.
    columns = [(0,) + t for t in combinations(range(1, 8), 3)]
    return tuple(frozenset(2*i + int(r not in c) for i, c in enumerate(columns))
                 for r in range(8))


def direct(pairs, lost):
    return all(a not in lost or b not in lost for a, b in pairs)


def control(pairs, rows):
    # Two columns now share a leaf. Rewriting an old summary can be wrong.
    rename = lambda x: 0 if x == 2 else x
    linked = tuple(tuple(map(rename, p)) for p in pairs)
    old = tuple(frozenset(map(rename, row)) for row in rows)
    allowed = tests(old, 2)
    missed = [sorted(t) for t in allowed if direct(linked, t) != holds(old, t)]
    assert missed and all(0 in t for t in missed)
    assert not direct(linked, {0, 3}) and direct(pairs, {0, 3})
    # Recompute with the shared name from the beginning.
    new, _ = combine(linked, True)
    assert leaves(old) == leaves(new) == frozenset(range(70)) - {2}
    assert all(direct(linked, t) == holds(new, t) for t in allowed)
    print(f"One shared leaf: {len(missed)} stale answers, e.g. {missed[0]}. "
          f"Recomputing gives {len(new)} rows and no mistakes.")


def study():
    pairs = tuple((2*i, 2*i+1) for i in range(35))
    start = perf_counter()
    rows = eight()
    print(f"Built {len(rows)} rows in {1000*(perf_counter()-start):.3f} ms.")
    assert all(all(len(row.intersection(pair)) == 1 for pair in pairs) for row in rows)
    assert leaves(rows) == frozenset(range(70))
    assert comb(6, 3) < 35 == comb(7, 3)
    allowed = tests(rows, 2)
    goal = [direct(pairs, t) for t in allowed]
    assert len(allowed) == 2486 and goal.count(False) == 35
    methods = [("eight", rows)]
    for old_first in (True, False):
        start = perf_counter()
        family, peak = combine(pairs, old_first)
        print(f"Old list first {old_first}: kept {len(family)}, peak {peak}, "
              f"{1000*(perf_counter()-start):.3f} ms to construct.")
        methods.append(("old" if old_first else "new", family))
    for label, family in methods:
        assert [holds(family, t) for t in allowed] == goal
        assert cuts(family, 2) == (EMPTY, set(map(frozenset, pairs)))
        # Every retained row is essential, even in the two longer lists.
        for i in range(len(family)):
            trial = family[:i]+family[i+1:]
            assert any(bit and not holds(trial, t) for t, bit in zip(allowed, goal))
        print(f"{label}: {timed(lambda: [holds(family,t) for t in allowed]):.3f} ms")
    summary = cuts(rows, 2)
    assert goal == [lookup(summary, t) for t in allowed]
    print(f"35 original checks: {timed(lambda: [direct(pairs,t) for t in allowed]):.3f} ms")
    print(f"35 forbidden pairs: {timed(lambda: [lookup(summary,t) for t in allowed]):.3f} ms")
    control(pairs, rows)

    # The same trap with only three checks. Select the rows with even parity.
    separate = ("Xa", "Yb", "Zc")
    four = tuple(map(frozenset, ["XYZ", "Xbc", "aYc", "abZ"]))
    assert all(holds(four, t) == direct(separate, t) for t in tests(four, 2))
    linked = ("Xa", "Xb", "Zc")
    edited = tuple(map(frozenset, ["XZ", "Xbc", "aXc", "abZ"]))
    assert direct(linked, "XZ") and not holds(edited, "XZ")
    rebuilt, _ = combine(linked, True)
    assert all(holds(rebuilt, t) == direct(linked, t) for t in tests(edited, 2))


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run with assertions on.")
    study()
