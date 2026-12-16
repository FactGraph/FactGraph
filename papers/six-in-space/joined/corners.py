"""Check the greedy rule on page 23. For pages 28–29 use period.py. Run without -O.

An integer argument K prints the best result among a few choices.
This is a lower bound. We have no optimality theorem for these choices.
"""

from sys import argv


def start(level, b):
    return (1 << (level-1))*((level+6)*b+2*level+34)-24


def price(j):
    return (j+14) << j


def fill(level, spare):
    """Buy extra pairs in decreasing order. Use fresh, closer marks each time."""
    for j in range(level-1, 0, -1):
        count, spare = divmod(spare, price(j))
        if count:
            yield j, count
    yield 0, spare


def tally(level, b, more, omit=0):
    """Directly count the six kinds of cut on each side and check the reserve."""
    assert 0 <= omit < level and b >= 2
    n = 2**level
    q = n*level//2
    links = (b+1)*n
    lower = b*q
    shared = lower+n
    singles = 2*b*n+2*n
    shortage = q+n//2
    for j in range(level-1, omit, -1):
        t = 2**j
        w = j*t//2+t
        for _ in range(1+more.get(j, 0)):
            shortage = max(w, shortage-w)
            links += 4*t
            lower += j*t
            shared += 2*w
            singles += 8*t
    reserve = n//2+(omit+1)*2**omit
    assert 0 <= shortage <= reserve
    left = more.get(0, 0)
    depth = 3*links+shared+2*reserve+left
    cuts = 3*(links+lower+shared+singles+2*reserve+left)
    assert cuts == 3*depth+3*lower
    return depth, cuts


def greedy(level, b, spare):
    assert 0 <= spare < (level+6)*2**(level-1)
    extra = dict(fill(level, spare))
    assert extra[0] < 30 and all(c <= 2 for j, c in extra.items() if j)
    k, score = tally(level, b, extra)
    assert k == start(level, b)+spare
    assert 6*k-score <= (18*b+282)*2**(level-1)-159
    return score, extra


def trials(k):
    for level in range(1, k.bit_length()+1):
        if start(level, 2) > k:
            break
        groups, spare = divmod(k-start(level, 2), (level+6)*2**(level-1))
        score, extra = greedy(level, groups+2, spare)
        yield score, level, groups+2, extra


def check():
    for level in range(1, 20):
        for b in (2, 3, 54, 68):
            k, score = tally(level, b, {})
            assert k == start(level, b)
            assert 6*k-score == (18*b+114)*2**(level-1)-78
            greedy(level, b, (level+6)*2**(level-1)-1)
    for m, k, gain in [(0, 4448232, 54), (8, 4442112, 1536), (9, 4435968, 0)]:
        assert tally(13, 54, {}, m) == (k, 5*k+gain)
        print(f"Stop with {m} levels unused. Depth {k}, gain {gain}.")
    assert tally(2, 2, {}) == (84, 282)
    assert start(13, 68) == 5537768
    base = tally(13, 68, {})[1]
    loss, at = max((2*r-3*sum((j << j)*c for j, c in fill(13, r)), r)
                   for r in range(77824))
    assert (loss, at) == (55638, 77823)
    assert base-5*5537768-loss == 1760
    assert greedy(13, 67, at)[0] == 5*(5537768-1)-2336
    print(f"The worst remainder is {at}. It costs {loss} against five per unit.")
    print("At b=68 the minimum margin is 1760. At b=67 this rule can fail.")
    for x in [32, 37, 63, 64, 90, 192, 500, 1000]:
        for k in [1 << x, (2 << x)-1]:
            z = x.bit_length()-1
            level = x-2*z-5
            groups, spare = divmod(k-start(level, 2), (level+6) << (level-1))
            score, _ = greedy(level, groups+2, spare)
            assert x*x*(6*k-score) <= (18*x+36*z+90)*k


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run without -O so the checks are active")
    if len(argv) == 1:
        check()
    else:
        depth = int(argv[1])
        if depth < start(1, 2):
            raise SystemExit(f"Choose a depth of at least {start(1, 2)}.")
        score, level, b, extras = max(trials(depth))
        print(f"The greedy rule gives {score} at depth {depth}. Margin over five is {score-5*depth}.")
        if depth >= 4800512 and score <= 5*depth:
            print(f"For the stronger guarantee run python3 period.py {depth}.")
        print(f"L={level} b={b}. Unused depth filled by triples: {extras.pop(0)}.")
        print(f"Additional pairs by level {extras}")
