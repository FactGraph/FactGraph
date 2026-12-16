"""Check corner groups by counting hits of integer lines.

All scales are chosen before the common bend. Choose the isolating
cuts last so that they exclude all other marks.
"""

from fractions import Fraction as F
import runpy
from pathlib import Path

core = runpy.run_path(str(Path(__file__).with_name("chains.py")))
six, group = core["six"], core["group"]


def pattern(b, level, extra):
    """Each chain is (L, left end, [groups], right end)."""
    g = F(1, 100*b)
    x = F(1, 2*b)
    a = x-2*g
    middle = [group(level, (2*i+1)*x, g) for i in range(b)]
    chains = [(level, a, middle, 1-a)]
    for h in extra:
        old = [0] + ordered(chains) + [1]
        delta = min(y-x for x, y in zip(old, old[1:]))/3
        centre = 3*delta/8
        g = delta/32
        for z in (centre, 1-centre):
            chains.append((h, z-2*g, [group(h, z, g)], z+2*g))
    return chains


def ordered(chains):
    return sorted(t for _, a, gs, z in chains for t in [a]+sum(gs, [])+[z])


def panels(chains, reverse=False):
    ts = ordered(chains)
    full = [0]+ts+[1]
    gap = min(q-p for p, q in zip(full, full[1:]))
    assert gap > 0 and ts == [1-t for t in reversed(ts)]
    six.epsilon = gap**2/10000
    eta = six.epsilon*gap**2/100
    links, low, shared, isolate = [], [], [], []
    for h, a, groups, z in chains:
        n = 2**h
        for j in range(n):
            chain = [a]+[g[n-1-j if (i%2 and reverse) else j]
                         for i, g in enumerate(groups)]+[z]
            links.extend(six.upper(p, q) for p, q in zip(chain, chain[1:]))
        local = [a]+sum(groups, [])+[z]

        def pay(t, copies):
            shared.extend([six.threshold(six.location(t)[0])]*copies)

        pay(local[1], n//2)
        pay(z, n//2)
        for j in range(len(groups)):
            for d in range(1, h+1):
                r = 2**d
                for i in range(1+j*n, 1+(j+1)*n, r):
                    cut = six.opposite(six.upper(local[i-1], local[i+r]))
                    low.extend([cut]*(r//2))
                    pay(local[i+r//2], r//2)
        for t in local:
            copies = n if t in (a, z) else 2
            isolate.extend([six.opposite(six.upper(t, t, eta))]*copies)
    side = [(1, 0, 0)]+[six.primitive(six.location(t)) for t in ts]

    def orbit(rows):
        return [six.rotate(row, i) for i in range(3) for row in rows]

    fixed = orbit(links+low+shared+isolate)
    layer = orbit([six.threshold(0), six.threshold(1-eta)])
    return orbit(side), fixed, layer


def removal(chains, tests, cuts, k):
    """Remove three cuts at the first original link on AB (page 31)."""
    _, a, groups, _ = chains[0]
    q, neighbour = groups[0][:2]
    shorter = cuts.copy()
    shorter.remove(six.upper(a, q))
    endpoints = [six.primitive(six.location(t)) for t in (a, q, neighbour)]
    left, right, wrong = endpoints

    def isolator(mark):
        # Identify an isolator by its hits at the marks alone.
        return next(u for u in shorter if six.dot(u, mark) > 0 and
                    all(p == mark or six.dot(u, p) <= 0 for p in tests))

    shorter.remove(isolator(left))
    assert all(six.depth(shorter, p) == k-1+(p == right) for p in tests)
    changed = shorter.copy()
    changed.remove(isolator(wrong))
    shorter.remove(isolator(right))
    assert len(shorter) == len(changed) == len(cuts)-3
    assert all(six.depth(shorter, p) == k-1 for p in tests)
    assert six.arrangement(tests, shorter)[1] == k-1
    # Same number of cuts. Spend the last isolator one mark too far.
    assert all(six.depth(changed, p) == k-1+(p == right)-(p == wrong) for p in tests)
    assert six.arrangement(tests, changed)[1] == k-2
    print(f"  Removing three cuts leaves {k-1} hits at every mark. "
          f"Using the next mark gives a minimum of {k-2}.", flush=True)


def examine(b, level, more, sweep=True, reverse=False):
    n = 2**level
    H = n//2
    q = H*level
    extra = sorted(list(range(1, level))+more, reverse=True)
    chains = pattern(b, level, extra)
    reserve = H+1
    tests, fixed, layer = panels(chains, reverse)
    cuts = fixed + layer*reserve
    k = H*((level+6)*b+2*level+10)+12*(n-2)+sum((j+14)*2**j for j in more)
    c = 3*k+3*b*q+6*(q-n+1)+sum(3*j*2**j for j in more)
    assert len(cuts) == c
    assert all(six.depth(cuts, p) == k for p in tests)
    assert all(any(six.dot(u, p)>0 for p in tests) for u in cuts)
    # With no extra copies, one less reserve layer fails between marks.
    x = F(3, 10*b)
    near = six.primitive((x,x,1-2*x))
    assert six.depth(cuts, near) == k+sum((j+2)*2**(j-1) for j in more)
    label = "reversed" if reverse else "ordinary"
    print(f"{label} b={b} L={level} extras={more} marks={len(tests)} depth={k} cuts={c}",
          flush=True)
    if sweep:
        vertices, depth = six.arrangement(tests, cuts)
        assert depth == k and not more
        removal(chains, tests, cuts, k)
        # Removing a six-cut layer costs two at each mark, three in the interior.
        short = fixed + layer*(reserve-1)
        assert all(six.depth(short, p) == k-2 for p in tests)
        assert six.depth(short, near) == k-3
        assert six.arrangement(tests, short)[1] == k-3
        print(f"  {vertices} vertices. One layer less gives {k-2} at the marks, "
              f"{k-3} inside.", flush=True)


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run without -O so the checks are active")
    examine(2, 2, [])
    examine(2, 2, [], reverse=True)
    examine(3, 2, [], False, True)
    examine(2, 3, [], False)
    examine(3, 2, [1], False)
