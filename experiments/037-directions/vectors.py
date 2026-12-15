"""Integer positive k-basis. Standard library except for the optional solver check."""

import argparse
from itertools import combinations
from math import comb


def build(n, p, k):
    """Return the rows and their deletion witnesses. Indices here start at zero."""
    if not (k >= 2 and n >= p >= k+1):
        raise ValueError("Expected k >= 2 and n >= p >= k + 1")
    s = n - p + k - 1
    rows = [tuple(int(i == j) for j in range(n)) for i in range(p)]
    witnesses = {}
    for subset in combinations(range(p), k-1):
        inside = subset + tuple(range(p, n))
        for j in inside:
            row = tuple(s if a == j else -1 if a in inside else -(s+2) for a in range(n))
            witness = tuple(int(a in inside) + int(a == j) for a in range(n))
            witnesses[witness] = subset + (len(rows),)
            rows.append(row)
    return tuple(rows), witnesses


def dot(row, z):
    return sum(x*y for x, y in zip(row, z, strict=True))


def hits(rows, z):
    return tuple(i for i, row in enumerate(rows) if dot(row, z) > 0)


def check(n, p, k, rows, witnesses):
    """Verify the entire positive list at each marked point. Coverage is separate."""
    s = n - p + k - 1
    count = p + s * comb(p, k-1)
    if len(rows) != count or len(set(rows)) != count or len(witnesses) != count - p:
        raise ArithmeticError("Wrong number of rows or witnesses")
    seen = set()
    for z, expected in witnesses.items():
        actual = hits(rows, z)
        if sum(z) != s+1 or len(actual) != k or actual != expected:
            raise ArithmeticError("Wrong witness or positive list")
        seen.update(actual)
    if seen != set(range(count)):
        raise ArithmeticError("Unchecked deletion")


def counterexample(rows, k):
    """Can a nonzero real direction have fewer than k positive products?"""
    import z3

    z = z3.RealVector("z", len(rows[0]))
    solver = z3.SolverFor("QF_LRA")
    # Any violating direction can be rescaled to satisfy this normalization.
    solver.add(z3.Or([z3.Or(a >= 1, a <= -1) for a in z]))
    solver.add(z3.AtMost(*[dot(v, z) > 0 for v in rows], k-1))
    result = solver.check()
    if result == z3.unknown:
        raise ArithmeticError(solver.reason_unknown())
    if result == z3.unsat:
        return None
    return tuple(solver.model().eval(t, model_completion=True).as_fraction() for t in z)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("n", type=int, help="dimension")
    parser.add_argument("p", type=int, help="core coordinates")
    parser.add_argument("k", type=int, help="required number of positive products")
    parser.add_argument("--list", action="store_true", help="print one integer row per line")
    parser.add_argument("--solver", action="store_true", help="also check coverage with Z3")
    args = parser.parse_args()
    rows, witnesses = build(args.n, args.p, args.k)
    check(args.n, args.p, args.k, rows, witnesses)
    if args.list:
        for v in rows:
            print(*v)
        return
    print(f"{len(rows)} distinct vectors. {len(witnesses)} test directions account for every deletion.")
    if args.solver:
        bad = counterexample(rows, args.k)
        if bad is not None:
            raise ArithmeticError(f"Coverage fails at {bad}")
        print("Z3 found no violating real direction (unsat).")
        # Positive control for the solver. A single deletion must admit a violation.
        bad = counterexample(rows[:-1], args.k)
        if bad is None or not any(bad) or len(hits(rows[:-1], bad)) >= args.k:
            raise ArithmeticError("Expected a verifiable counterexample after deleting one vector")
        print("Deleting the final vector gives a counterexample. Exact dot products confirm it.")


if __name__ == "__main__":
    main()
