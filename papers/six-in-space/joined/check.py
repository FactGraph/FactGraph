"""Check scores from the joined construction and full-side padding.

No arguments runs the controls in the paper. With one depth K >= 216000,
print all four candidates. This computes a lower bound on F_K.
"""

from sys import argv


def threshold(level):
    return 2**(level-1) * (level+8)**3


def band(k):
    if k < 216_000:
        raise ValueError("the four-level theorem starts at depth 216000")
    low, high = 7, k.bit_length()+1
    while high > low+1:
        i = (low+high)//2
        if threshold(i) <= k:
            low = i
        else:
            high = i
    return low


def four(k):
    """Yield (score, level, groups, copies, remainder)."""
    m = band(k)
    for level in range(m+1, m+5):
        h = 2**(level-1)
        b = (k//h - 2*level - 10)//(level+6)
        used = h*((level+6)*b + 2*level + 10)
        r = k-used
        assert b >= 2 and 0 <= r < h*(level+6)
        yield 3*used + 3*b*h*level + r, level, b, 1, r


def count(level, b):
    """Recount the actual kinds of cuts, independently of the short formula."""
    n = 2**level
    q = sum((n//2**j)*2**(j-1) for j in range(1, level+1))
    links = n*(b+1)
    shared = b*q+n
    inward = q+n//2
    depth = 3*links + shared + 2*inward
    isolates = 2*n*b + 2*n + inward
    total = 3*(links + b*q + shared + inward + isolates)
    return depth, total


def scan(k):
    """All levels and all widths, with no use of the four-level theorem.

    For each width, the most copies that fit win since a copy scores more
    than its depth. Until that quotient changes, only the last width can
    win. Its extra cuts more than pay for the lost padding. Find the last width
    from two direct counts. Check the quotient there and one step beyond.
    """
    top = 0
    winners = set()
    for level in range(1, k.bit_length()+1):
        initial, value = count(level, 2)
        third, larger = count(level, 3)
        step = third-initial
        assert value > initial and larger-value > step > 0
        b = 2
        while True:
            depth, _ = count(level, b)
            if depth > k:
                break
            a = k//depth
            b = 2+(k//a-initial)//step
            depth, value = count(level, b)
            copies, r = divmod(k, depth)
            assert copies == a and k//(depth+step) < a
            result = a*value+r
            if result > top:
                top = result
                winners.clear()
            if result == top:
                winners.add((result, level, b, a, r))
            b += 1
    return winners


def brute(k):
    """Small control that tries each copy and group count separately."""
    top = 0
    winners = set()
    for level in range(1, k.bit_length()+1):
        b = 2
        while True:
            depth, value = count(level, b)
            if depth > k:
                break
            for a in range(1, k//depth+1):
                r = k-a*depth
                result = a*value+r
                if result > top:
                    top = result
                    winners.clear()
                if result == top:
                    winners.add((result, level, b, a, r))
            b += 1
    return winners


def checks():
    if not __debug__:
        raise RuntimeError("the checks require Python assertions")
    # An exact local tie. Absorbing an extra copy at L=8 leaves the same
    # score. Here a different level gives a better score than either.
    k, e = count(8, 2)
    m, f = count(8, 5)
    assert 2*e == f+(2*k-m) == 53760
    assert max(scan(2*k))[0] == 60928
    for k in [26, 59, 60, 76, 136, 1024, 13824, 216000]:
        assert scan(k) == brute(k)
    print("The two counts agree at eight depths including 216000.")

    # A failed shortcut. Each of the four possible omissions loses a
    # different depth even in the first band.
    for k, level, b, r, value in [
            (226000, 8, 124, 464, 1058000), (326000, 9, 83, 112, 1551472),
            (483000, 10, 57, 696, 2323128), (521000, 11, 28, 808, 2507560)]:
        actual = list(four(k))
        assert band(k) == 7
        assert scan(k) == {(value, level, b, 1, r)} == {max(actual)}
        second = max(v for v, i, *_ in actual if i != level)
        assert second < value
        print(f"K={k}  L={level}  b={b}  r={r}  score={value}  omission loses {value-second}")

    for k, extra in [(5828607, -172028), (5828608, 4096), (5829631, 4),
                     (5829632, 0), (11587583, -8188), (11587584, 307200)]:
        row = max(four(k))
        assert row in scan(k) and row[0] == 5*k+extra, (k, row)
        print(f"K={k}  best score minus 5K = {extra:+d}")

    for m in [7, 8, 13, 18, 20, 21]:
        for k in [threshold(m), threshold(m)+1, threshold(m+1)-1]:
            assert band(k) == m
            row = max(four(k))
            assert row in scan(k)
            d = 6*k-row[0]
            assert (m+5)*d < 18*k < (m+10)*d
            x = k.bit_length()-1
            z = x.bit_length()-1
            if x >= 32:
                assert -252*k < x*x*d-(18*x+54*z)*k < 108*k
    print("Checked the band boundaries and both error estimates.")


if __name__ == "__main__":
    if len(argv) == 1:
        checks()
    elif len(argv) == 2 and argv[1].isdecimal() and int(argv[1]) >= 216000:
        k = int(argv[1])
        rows = list(four(k))
        print(f"Depth {k}. Band {band(k)}. One copy and full-side padding.")
        for value, level, b, a, r in rows:
            print(f"L={level}  b={b}  r={r}  score={value}")
        print(f"The construction gives F_{k} >= {max(rows)[0]}.")
    else:
        raise SystemExit("Usage: python3 -B check.py [integer depth of at least 216000]")
