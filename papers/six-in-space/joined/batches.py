"""Check the scores using batches of up to 2**L+1 units of depth.

Run without arguments for the controls, or give a depth K >= 1536.
This code uses only the standard library. Lean proves the general bounds.
"""

from pathlib import Path
from runpy import run_path
from sys import argv

original = run_path(str(Path(__file__).with_name("check.py")))
count, band, threshold = (original[n] for n in ("count", "band", "threshold"))


def extra(level, r):
    """Additional cuts beyond the three per spare unit of depth."""
    size = 2**level+1
    whole, tail = divmod(r, size)
    return whole*(size-2)+max(tail-2, 0)


def three(k):
    for score, level, b, a, r in original["three"](k):
        yield score+extra(level, r), level, b, a, r


def partitions(level, upto):
    """Choose the last batch each time, trying every permissible size."""
    table = [0]
    sizes = [0, 3]+[4*j-2 for j in range(2, 2**level+2)]
    for r in range(1, upto+1):
        table.append(max(table[r-j]+sizes[j] for j in range(1, min(r+1, len(sizes)))))
    assert all(c == 3*r+extra(level, r) for r, c in enumerate(table))
    return table


def enumerate_all(start, stop):
    """Use the separate counts of cuts. Try every level, width and copy count."""
    best = [0]*(stop+1)
    for level in range(1, stop.bit_length()+1):
        if count(level, 2)[0] > stop:
            break
        tail = partitions(level, stop)
        b = 2
        while True:
            depth, value = count(level, b)
            if depth > stop:
                break
            for a in range(1, stop//depth+1):
                used = a*depth
                for k in range(max(start, used), stop+1):
                    best[k] = max(best[k], a*value+tail[k-used])
            b += 1
    for k in range(start, stop+1):
        assert best[k] == max(three(k))[0], k


def checks():
    if not __debug__:
        raise RuntimeError("The checks require Python assertions")
    enumerate_all(1536, 2048)
    enumerate_all(4016, 4016)
    enumerate_all(4160, 4160)
    print("Full enumeration agrees with the three trials at 515 depths.")
    for k, level, score, loss in [(1536, 4, 6268, 70), (4016, 5, 17088, 200),
                                  (4160, 6, 17664, 10)]:
        rows = list(three(k))
        assert band(k) == 3 and max(rows)[:2] == (score, level)
        assert score-max(v for v, other, *_ in rows if other != level) == loss
        print(f"K={k}  L={level}  score={score}  omission loses {loss}")

    for k, margin in [(5828607, -77843), (5828608, 4096), (5830656, 2046),
                      (5832701, 1), (5832702, 0), (7307263, -19),
                      (7307264, 81920), (8630271, 69617), (8630272, 151552)]:
        score, level, b, _, r = max(three(k))
        depth, value = count(level, b)
        assert k == depth+r and score == value+3*r+extra(level, r)
        assert score == 5*k+margin
        print(f"K={k}  L={level}  b={b}  r={r}  score minus 5K = {margin:+d}")

    for m in [3, 7, 11, 12, 16, 20, 21, 51, 120, 249, 1000]:
        for k in [threshold(m), threshold(m)+1, threshold(m+1)-1]:
            assert band(k) == m
            d = 6*k-max(three(k))[0]
            assert (m+5)*d < 18*k < (m+9)*d
            x = k.bit_length()-1
            z = x.bit_length()-1
            if x >= 32:
                assert -252*k < x*x*d-(18*x+54*z)*k < 108*k
    print("The band boundaries and both error estimates agree.")


if __name__ == "__main__":
    if len(argv) == 1:
        checks()
    elif len(argv) == 2 and argv[1].isdecimal() and int(argv[1]) >= 1536:
        k = int(argv[1])
        rows = list(three(k))
        print(f"Depth {k}. Band {band(k)}. One copy with batches.")
        for score, level, b, _, r in rows:
            print(f"L={level}  b={b}  r={r}  bonus={extra(level, r)}  score={score}")
        print(f"The construction gives F_{k} >= {max(rows)[0]}.")
    else:
        raise SystemExit("Usage: python3 -B batches.py [integer depth of at least 1536]")
