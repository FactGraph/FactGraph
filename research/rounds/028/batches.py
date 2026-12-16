"""Extra layers on exactly the marks used by the joined construction.

Use only the standard library and exact integers or fractions. Mutate the
additional upper chord while preserving every answer at a mark.
"""

from itertools import combinations
from pathlib import Path
import runpy

joined = runpy.run_path(str(Path(__file__).with_name("chains.py")))
trial, crossing, six = (joined[name] for name in ("trial", "crossing", "six"))


def strip(marks, ts, n, left, right):
    """The pair p_i,q_i, with their left and right extensions below."""
    s = len(left)
    a, d = ts[0], ts[2*n+1]
    p = [ts[1+i] for i in left]
    q = [ts[n+1+i] for i in right]
    assert len(q) == s and p == sorted(set(p)) and q == sorted(set(q))
    upper = [six.upper(x, y) for x, y in zip(p, q)]
    lower = [six.opposite(six.upper(x, y)) for x, y in zip([a]+p, q+[d])]
    single = [six.opposite(six.upper(x, x, six.epsilon**3/100)) for x in p+q]
    extra = six.upper(ts[1], ts[2*n])
    rules = upper+lower+single+[extra]
    assert len(rules) == 4*s+2
    assert all(six.depth(rules, m) == s+1 for m in marks)
    assert all(any(six.dot(rule, m) > 0 for m in marks) for rule in rules)
    assert six.arrangement(marks, rules)[1] == s+1

    # The two extreme lower chords cross. The extra upper chord hits
    # there, but the longer chord through a and d misses strictly.
    _, x = crossing(marks, a, p[-1], q[0], d)
    wide = six.upper(a, d)
    u, v = six.dot(extra, x), six.dot(wide, x)
    assert u > 0 > v
    assert six.depth(upper, x) == s and six.depth(lower+single, x) == 0
    changed = six.primitive(tuple(u*w-v*h for w, h in zip(wide, extra)))
    assert six.dot(changed, x) == 0
    assert all((six.dot(changed, m) > 0) == (six.dot(extra, m) > 0) for m in marks)
    assert six.arrangement(marks, rules[:-1]+[changed])[1] == s
    return rules, rules[:-1]+[changed], x


def choices(n):
    for s in range(1, n+1):
        if n <= 4:
            for a in combinations(range(n), s):
                for b in combinations(range(n), s):
                    yield a, b
        else:
            # Keep opposite ends. Neither end is mandatory.
            yield range(s), range(n-s, n)
            if s < n:
                yield range(n-s, n), range(s)


def check(b, level):
    marks, cuts, k, ts, *_ = trial(b, level, False)
    n = 2**level
    count = 0
    for p, q in choices(n):
        rules, moved, x = strip(marks, ts, n, p, q)
        count += 1
        if (b, level, len(p)) == (2, 1, 2):
            assert (len(marks), len(cuts), k) == (21, 84, 26)
            assert len(cuts+rules) == 94
            assert all(six.depth(cuts+moved, m) == 29 for m in marks)
            assert six.depth(cuts+rules, x) == six.arrangement(marks, cuts+rules)[1] == 29
            assert six.depth(cuts+moved, x) == six.arrangement(marks, cuts+moved)[1] == 28
            print("94 cuts. All 21 marked depths stay at 29. The minimum drops to 28.")
    assert count == {2: 5, 4: 69, 8: 15}[n]
    print(f"b={b} L={level}. Tested {count} selections and {count} rotations.", flush=True)


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run without -O to enable the checks")
    for config in [(2, 1), (2, 2), (3, 2), (2, 3)]:
        check(*config)
