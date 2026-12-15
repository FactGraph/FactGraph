"""Exact checks for the two tables in fans.md. Run with Python 3."""

from fractions import Fraction as F
from itertools import combinations

T = (0, 1, 2, 3, 4, 16, 17, 18, 19, 20)
PLUS = ("05", "15", "25", "47", "48", "49")
MINUS = ("04", "18", "27", "36", "59")
# Each row is (8 x, 64 h) for the point (x, x^2 + h).
LOW = ((12, 112), (20, 1920), (25, 115), (116, 4288),
       (132, 416), (143, 123), (151, 131))


def gaps(i, chords):
    return sorted(((T[i]-T[a])*(T[b]-T[i]) for a,b in map(indices, chords)
                   if a < i < b), reverse=True)


def indices(code):
    return int(code[0]), int(code[1])


def cost(chords):
    return sum(b-a-2 for a,b in map(indices, chords))


def tables():
    assert cost(PLUS) == 12 and cost(MINUS) == 13
    for i in range(len(T)):
        high, low = gaps(i, PLUS), gaps(i, MINUS)
        assert len(high) == len(low)
        assert all(15*a >= 16*b for a,b in zip(high, low))
        print(i, high, low)
    for i,(x,h) in enumerate(LOW, start=1):
        assert 8*T[i] < x < 8*T[i+1] and h > 0
    for i,row in enumerate(("3549678", "5-49678", "--59678", "--7-689",
                            "----789", "-----89", "------9")):
        first = "".join(next((str(j) for j in range(i+1,10)
                              if (x-8*T[i])*(8*T[j]-x)>h), "-") for x,h in LOW)
        assert first == row, (i,first)
    for i,j in combinations(range(len(T)), 2):
        diffs = [(x-8*T[i])*(8*T[j]-x)-h for x,h in LOW]
        assert 0 not in diffs
        assert sum(v > 0 for v in diffs) == max(0, j-i-2), (i,j)


def strict(ts, marks):
    """All markers are above the chain and below the closing side.
    Check every chord by looking at the side below its line.
    """
    m = len(ts)
    if len(marks) != m-4 or ts != sorted(set(ts)):
        return False
    for i,j in combinations(range(m), 2):
        below = 0
        for x,h in marks:
            delta = (x-ts[i])*(ts[j]-x)-h
            if not delta:
                return False
            below += delta > 0
        if below != min(m-4, max(0, j-i-2)):
            return False
    return True


def split(ts, marks, pos, ten=False, scale=F(1,1000)):
    c = ts[pos]
    a, b = c-ts[pos-1], ts[pos+1]-c
    e = min(a,b)*scale
    if ten:
        assert all(abs(t-c) >= 100*(a+b) for j,t in enumerate(ts)
                   if abs(j-pos) >= 2)
        e = min(e, min(a,b)/20000)
        u, v = a/(2*(a+b)), b/(2*(a+b))
        wings = [(u, a*(F(39,2)-u)), (20-v, b*(F(39,2)-v))]
        template = T
    else:
        x = a/(a+b)
        h = a*b/(a+b)
        top = [2*h]
        if pos >= 2:
            top.append((c-ts[pos-2])*(1-x))
        if pos+2 < len(ts):
            top.append((ts[pos+2]-c)*x)
        wings = [(x, (h+min(top))/2)]
        template = (0,1)
    # The proof allows any sufficiently small scale. Try exact rational ones.
    # Take progressively smaller powers when fresh vertices sit close together.
    jump = 1
    while True:
        trial = ts[:pos] + [c+e*t for t in template] + ts[pos+1:]
        new = marks + [(c+e*x,e*h) for x,h in wings]
        if ten:
            new += [(c+e*x/8,e*e*h/64) for x,h in LOW]
        if strict(trial, new):
            return trial, new
        if jump > 63:
            raise ValueError("no scale found in the trial range")
        e /= 10**jump
        jump += 2


def build(blocks):
    assert blocks >= 2
    ts, marks = list(map(F, range(4))), []
    for _ in range(blocks-2):
        ts, marks = split(ts, marks, 1)
    # Space out the helper insertions so adjacent triples can have different scales.
    centers = ts[1:-1]
    for r in range(3):
        for c in centers[r::3]:
            i = ts.index(c)
            ts, marks = split(ts, marks, i, scale=F(1,10000))
            ts, marks = split(ts, marks, i)
    for i in range(blocks-1,-1,-1):
        ts, marks = split(ts, marks, 3*i+2, ten=True)
    assert len(ts) == 12*blocks+2 and strict(ts, marks)
    for k in range(blocks):
        j = 12*k+2
        v = ts[j:j+10]
        step = v[1]-v[0]
        assert v == [v[0]+step*t for t in T]
        for ext in ts[:j]+ts[j+10:]:
            assert abs(ext-v[0]) >= 10000*step
            for i in range(1,9):
                def heights(chords):
                    result = []
                    for a,b in map(indices, chords):
                        if a < i < b:
                            result.append((v[i]-v[a])*(v[b]-v[i])
                                          / ((ext-v[a])*(ext-v[b])))
                    return sorted(result)
                assert all(a>b for a,b in zip(heights(PLUS), heights(MINUS)))
    assert strict(ts, marks[::-1])
    # Move one marker beyond chord 36 of the first block.
    c, e = ts[2], ts[3]-ts[2]
    changed = list(marks)
    j = changed.index((c+e*132/8,e*e*416/64))
    changed[j] = c+e*132/8, e*e*433/64
    assert not strict(ts, changed)
    return ts, marks


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Please leave Python assertions enabled.")
    tables()
    for k in (2,3):
        t, points = build(k)
        print(len(t), "vertices,", len(points), "markers, at least", k, "fans")
