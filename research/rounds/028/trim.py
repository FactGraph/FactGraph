"""Test three ways to remove cuts from the joined example.

The tests keep the lines fixed. Run with the unmodified chains.py and
the sixth paper's integer arrangement checker.
"""

import runpy
from pathlib import Path

core = runpy.run_path(str(Path(__file__).with_name("chains.py")))
six, trial = core["six"], core["trial"]


def single(b, h):
    marks, cuts, k, ts, links, _ = trial(b, h, False)
    assert [i for i, p in enumerate(marks) if six.dot(links[0], p) <= 0] == [1, 2]
    cuts.remove(links[0])
    assert [i for i, p in enumerate(marks) if six.depth(cuts, p) == k] == [1, 2]
    for t in ts[:2]:
        cuts.remove(six.opposite(six.upper(t, t, six.epsilon**3/100)))
    assert all(six.depth(cuts, p) == k-1 for p in marks)
    assert six.arrangement(marks, cuts)[1] == k-1
    print(f"one link, b={b} L={h}, {len(cuts)} cuts at depth {k-1}")


def price(h, t):
    return sum(2**(j-1)*(t//2**j) for j in range(1, h+1))


def trim(b, h, t, facing=False):
    """Check every mark. Also sweep the smaller polygons at full capacity."""
    marks, cuts, k, _, _, _ = trial(b, h, True)
    n = 2**h
    assert 0 < t < n//2
    # Each side starts with the corner and the outside end.
    removed = {2+i*n+j for i in range(b) for j in range(n)
               if (j < t and (i > 0 or not facing))
               or (j >= n-t and (i < b-1 or not facing))}
    kept = [p for i, p in enumerate(marks) if i % (b*n+3) not in removed]
    capacity = 3*(b-1)*t
    forced = [c for c in cuts if all(six.dot(c, p) > 0 for p in kept)]
    void = [c for c in cuts if all(six.dot(c, p) <= 0 for p in kept)]
    assert len(forced) == capacity
    assert len(void) == 6*(b-int(facing))*(2*t+price(h, t))
    for d in sorted({0, 1, capacity//2, capacity}):
        left = cuts.copy()
        for c in void + forced[:d]:
            left.remove(c)
        assert len(left) == len(cuts)-d-len(void)
        assert all(six.depth(left, q) == k-d for q in kept)
        if h == 2 and d == capacity:
            assert six.arrangement(kept, left)[1] == k-d
    print(f"b={b} L={h} trim={t} facing={facing} marks={len(kept)} "
          f"void={len(void)} universal={capacity}")


def charge(x, outside):
    if x < 2:
        return -2*x
    m = x-2
    return price(13, m)-m-3 if outside else 2*price(13, m)-2


def staggered():
    """The endpoints and internal gaps can use different trim widths."""
    maxima = [max(charge(t, outside) for t in range(limit+1))
              for limit, outside in [(2049, True), (33, False), (17, False)]]
    assert maxima == [7169, 96, 32]
    assert 4096*(88-72)-sum(a*b for a, b in zip([6, 221, 40], maxima)) == 26
    assert 6*2049+221*33+40*17 == 20267
    assert 77824*88+147456-20267 == 6975701
    assert charge(5, False) == 0 and charge(17, True) == -1
    assert 4435968-5*159-17*42 == 4434459


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run without -O so the checks are active")
    single(2, 1)
    single(3, 2)
    for b, h in [(2, 2), (3, 2), (2, 3)]:
        for t in range(1, 2**(h-1)):
            trim(b, h, t)
            trim(b, h, t, True)
    staggered()
