"""Cross-check all sheets using exact linear inequalities and direct Hamming distances."""

from hashlib import sha256
from io import BytesIO
from pathlib import Path
import sys

import rdata
import z3
import source
from tolerance import Result, records


def options(path):
    raw = Path(path).read_bytes()
    if sha256(raw).hexdigest() != source.SHA256:
        raise ValueError("Wrong file")
    tab = rdata.read_rda(BytesIO(raw))["apollo_swissRouteChoiceData"]
    fields = ["choice", "tt1", "tt2", "tc1", "tc2", "hw1", "hw2", "ch1", "ch2"]
    for _, person in tab.groupby("ID", observed=True):
        old, new, answers = [], [], 0
        for j, values in enumerate(person[fields].itertuples(index=False, name=None)):
            choice, a, b, c, d, e, f, g, h = map(int, values)
            first = int(not g) - int(not h)
            old.append((b-a, d-c, f-e, h-g))
            new.append((b-a, d-c, f-e, first, h-g-first))
            answers |= int(choice == 1) << j
        if len(old) != 9:
            raise ValueError("Expected nine pairs")
        yield old, new, answers


def feasible(rows):
    # Homogeneous inequalities let us scale strictly positive prices to at least 1.
    prices = z3.RealVector("amount", len(rows[0]))
    s = z3.SolverFor("QF_LRA")
    s.add(*[w >= 1 for w in prices])
    margins = [sum(a*b for a, b in zip(row, prices)) for row in rows]
    yes, no = [v >= 0 for v in margins], [v <= 0 for v in margins]
    family = set()

    def extend(j, prefix, conditions):
        if j == len(rows):
            family.add(prefix)
            return
        for answer in [True, False]:
            more = conditions + [(yes if answer else no)[j]]
            valid = s.check(*more)
            if valid == z3.unknown:
                raise ArithmeticError(s.reason_unknown())
            if valid == z3.sat:
                extend(j+1, prefix | (int(answer)<<j), more)

    extend(0, 0, [])
    return family


def details(n, a, b):
    if not (a and a <= b):
        raise ValueError("Broken inclusion")
    data = {}
    for w in b-a:
        changed = {z^w for z in a}
        d = min(mask.bit_count() for mask in changed)
        if d < 2:
            data[w] = Result(1, None, False)
            continue
        # Ask for two hits against every possible completion.
        sizes = [x.bit_count() for x in range(1 << n)
                 if all((x & m).bit_count() >= 2 for m in changed)]
        # On each side, at least one answer must differ from every old fit.
        disjoint = any(all(x & m and ~x & m for m in changed) for x in range(1 << n))
        data[w] = Result(d, min(sizes), disjoint)
    return data


def main(path):
    total = additions = 0
    for (old, new, p), (u, v, recorded, summary) in zip(options(path), records(path), strict=True):
        a, b = feasible(old), feasible(new)
        if (sum(1 << w for w in a), sum(1 << w for w in b), p) != (u, v, recorded):
            raise ArithmeticError("Disagreement on a feasible set or recorded answer")
        if details(len(old), a, b) != summary:
            raise ArithmeticError("Disagreement on correction distance, witness size or overlap")
        total += 1
        additions += len(summary)
    if total != 388:
        raise ValueError("Expected 388 menus")
    print(f"Both feasible sets and recorded answers agree on {total} menus.")
    print(f"All three checks agree on {additions} additional sheets.")


if __name__ == "__main__":
    main(sys.argv[1])
