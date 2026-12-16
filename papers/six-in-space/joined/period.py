"""Apply the ten choices in the paper. Only integer arithmetic is needed.

Give a depth of at least 4,800,511. Try the next depth too and
remove three cuts. With no argument check both sets of 77,824 cases.
"""

from sys import argv

FIRST = 4_800_512
STEP = 77_824
# First depth, groups per side, remaining binary places, fixed pairs in order.
PLAN = (
    (4800512, 59, 9, (12, 10)),
    (4812800, 59, 9, (12, 11)),
    (4825088, 59, 9, (12, 11, 10)),
    (4837376, 59, 0, (12, 11, 10, 9, 9)),
    (4848768, 59, 0, (12, 11, 10, 9, 9, 8, 8, 7, 7, 6)),
    (4858368, 59, 0, (12, 11, 10, 10, 9, 8, 8, 7)),
    (4865024, 59, 0, (12, 11, 10, 10, 9, 9, 8, 7)),
    (4868864, 59, 0, (12, 11, 10, 10, 9, 9, 8, 7, 7, 6, 6)),
    (4870912, 59, 0, (12, 11, 10, 10, 9, 9, 8, 8, 7, 6)),
    (4872192, 60, 8, (12, 9)),
)


def count(b, levels, triples):
    """Count the different kinds of cut, keeping all terms nonnegative."""
    n = 1 << 13
    links = (b+1)*n
    lower = b*(13*n//2)
    shared = lower+n
    isolators = 2*n*(b+1)
    reserve = (13+1)*n//2
    for i in levels:
        size = 1 << i
        w = (i+2)*size//2
        links += 4*size
        lower += i*size
        shared += 2*w
        isolators += 8*size
        reserve = max(w, reserve-w)
    hits = 3*links+shared+2*reserve+triples
    cuts = 3*(links+lower+shared+isolators+2*reserve+triples)
    assert cuts == 3*hits+3*lower
    return hits, cuts, reserve


def recipe(k):
    if k < FIRST:
        raise ValueError(f"Choose a depth of at least {FIRST:,}.")
    offset, r = divmod(k-FIRST, STEP)
    start, b, j, fixed = max(row for row in PLAN if row[0] <= FIRST+r)
    extra = FIRST+r-start
    levels = fixed
    if j:
        code, extra = divmod(extra, 24)
        assert code < 1 << j
        levels += tuple(i for i in range(j, 0, -1) if code & (1 << (i-1)))
    depth, cuts, reserve = count(b+offset, levels, extra)
    assert depth == k and cuts >= 5*k+4096*offset+8
    return cuts, b+offset, levels, reserve, extra


def earlier(k):
    """Page 31. Remove one link and one isolator at each endpoint."""
    if k < FIRST-1:
        raise ValueError(f"Choose a depth of at least {FIRST-1:,}.")
    cuts, b, levels, reserve, triples = recipe(k+1)
    cuts -= 3
    assert cuts >= 5*k+4096*((k+1-FIRST)//STEP)+10
    return cuts, b, levels, reserve, triples


def check():
    margins = [recipe(k)[0]-5*k for k in range(FIRST, FIRST+STEP)]
    assert min(margins) == 8
    assert [FIRST+i for i, m in enumerate(margins) if m == 8] == [4875263, 4878335]
    shifted = [earlier(k)[0]-5*k for k in range(FIRST-1, FIRST+STEP-1)]
    assert shifted == [m+2 for m in margins]
    assert earlier(4800511) == (24004605, 59, (12, 10), 22528, 0)
    assert earlier(4878335)[0] == 5*4878335+6146
    assert earlier(4878334)[0] == recipe(4878334)[0] == 5*4878334+10
    assert recipe(4800633) == (24005049, 59, (12, 10, 3, 1), 22505, 1)
    for start, b, _, fixed in PLAN:
        assert count(b, fixed, 0)[0] == start
        for k in (start, start+1, start+STEP-1):
            a = recipe(k)
            c = recipe(k+STEP)
            assert c == (a[0]+5*STEP+4096, a[1]+1, *a[2:])
    # A nearby count with all the same levels but in the wrong order.
    k = FIRST+STEP-1
    cuts, b, plan, _, t = recipe(k)
    assert cuts == 5*k+8 and t == 23
    assert count(b, tuple(reversed(plan)), t) == (4888573, 24422397, 28672)
    print(f"Checked {len(margins):,} depths. Smallest margin over five is {min(margins)}.")
    print(f"One depth earlier, removing three cuts gives a minimum margin of {min(shifted)}.")
    print(f"Reversing the order at {k:,} exceeds the depth budget.")


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run without -O so the checks are active")
    if len(argv) == 1:
        check()
    else:
        try:
            depth = int(argv[1])
            shifted = earlier(depth)
            direct = recipe(depth) if depth >= FIRST else None
        except ValueError as exc:
            raise SystemExit(str(exc)) from exc
        if direct is not None:
            print(f"The table clears five times the depth by {direct[0]-5*depth:,}.")
        print(f"Starting one depth higher and removing three cuts clears five times the depth by {shifted[0]-5*depth:,}.")
        if direct is None or direct[0] < shifted[0]:
            score, groups, pairs, spare, last = shifted
            print(f"Start at depth {depth+1:,}. Remove the link from the original left end on AB to the first label.")
            print("Remove one isolator at each endpoint of that link.")
        else:
            score, groups, pairs, spare, last = direct
            print("Use the table directly.")
        print(f"Depth {depth:,}. This rule forces at least {score:,} points.")
        print(f"Use {groups:,} groups per side. The levels in order are {pairs}.")
        unit = "triple" if last == 1 else "triples"
        print(f"Use {spare:,} reserve units and {last:,} {unit}.")
