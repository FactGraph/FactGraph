"""Optional independent check via Z3. Only the counts enter the constraints."""

from random import Random
import subprocess

from gaps import possible
from overlap import Table


def queries(table):
    """For each k, make exactly the first k people qualify.

    Any qualifying subset of that size can be relabelled as this prefix.
    There is one Boolean per person and cell. No flow or bounds enter.
    """
    n = table.n
    r, c = len(table.rows), len(table.rows[0])
    yield "(reset)"
    yield "(set-logic QF_FD)"
    for i, row in enumerate(table.rows):
        for j, count in enumerate(row):
            variables = [f"x{i}_{j}_{p}" for p in range(n)]
            for name in variables:
                yield f"(declare-const {name} Bool)"
            for op in ("at-least", "at-most"):
                yield f"(assert ((_ {op} {count}) {' '.join(variables)}))"
    for p in range(n):
        cols = ["(or " + " ".join(f"x{i}_{j}_{p}" for i in range(r)) + ")"
                for j in range(c)]
        rows = ["(and " + " ".join(f"x{i}_{j}_{p}" for j in range(c)) + ")"
                for i in range(r)]
        yield f"(define-fun good{p} () Bool (and {' '.join(cols)} (not (or {' '.join(rows)}))))"
    for k in range(n + 1):
        yield "(push 1)"
        for p in range(n):
            value = f"good{p}" if p < k else f"(not good{p})"
            yield f"(assert {value})"
        yield "(check-sat)"
        yield "(pop 1)"


def examples():
    rng = Random(73065)
    for n in range(2, 7):
        for _ in range(20):
            r, c = rng.randint(2, 5), rng.randint(2, 5)
            yield Table(n, [[rng.randint(0, n) for _ in range(c)] for _ in range(r)])
        # A balanced square and a one-count perturbation. Randomise the
        # remaining block, which can also affect what's possible.
        for size in range(2, 6):
            a = rng.randint(1, n - 1)
            for delta in (0, 1):
                rows = [[a + delta, n - a] + [n] * (size - 2),
                        [n - a, a] + [n] * (size - 2)]
                rows += [[0, 0] + [rng.randint(0, n) for _ in range(size - 2)]
                         for _ in range(size - 2)]
                yield Table(n, rows)


def main():
    tables = list(examples())
    text = "\n".join(line for table in tables for line in queries(table)) + "\n"
    replies = subprocess.run(["z3", "-in"], input=text, text=True, check=True,
                             stdout=subprocess.PIPE).stdout.splitlines()
    if any(reply not in ("sat", "unsat") for reply in replies):
        raise ValueError("Z3 did not return a decision for every case")
    if len(replies) != sum(t.n + 1 for t in tables):
        raise ValueError("wrong number of Z3 replies")
    it = iter(replies)
    gaps = 0
    for table in tables:
        found = [k for k in range(table.n + 1) if next(it) == "sat"]
        expected = [k for k in range(table.n + 1) if possible(table, "extra", k)]
        if found != expected:
            raise AssertionError((table, found, expected))
        gaps += len(found) != max(found) - min(found) + 1
    print(f"Z3 matched {len(replies)} decisions on {len(tables)} tables, {gaps} with a gap.")


if __name__ == "__main__":
    main()
