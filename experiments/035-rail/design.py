"""Can the questions distinguish a first change from later changes? See design.md."""

from collections import Counter
from fractions import Fraction
from hashlib import sha256
from io import BytesIO
from itertools import combinations, product
from pathlib import Path

from choices import answering_left, ray_sheets, verdict
import dutch
import source
from subsets import directions


def separate(left, right):
    """Three ordinary costs, then first change and additional changes."""
    def expand(t, fare, other, changes):
        return t, fare, other, min(changes, 1), max(0, changes-1)

    if any(v < 0 or int(v) != v for v in (*left, *right)):
        raise ValueError("Expected nonnegative whole levels")
    return tuple(int(b) - int(a) for a, b in zip(expand(*left), expand(*right)))


def menus(path, swiss):
    """Group offered comparisons by respondent. Never select a response field."""
    import rdata

    spec = source if swiss else dutch
    raw = Path(path).read_bytes()
    if sha256(raw).hexdigest() != spec.SHA256:
        raise ValueError(f"Wrong release. See {spec.SOURCE}")
    table = rdata.read_rda(BytesIO(raw))["apollo_swissRouteChoiceData" if swiss else "Train"]
    columns = [term + suffix for suffix in ("12" if swiss else ("_A", "_B"))
               for term in spec.ATTRIBUTES]
    key = "ID" if swiss else "id"
    groups = table.groupby(key, observed=True)
    if (len(table), len(groups)) != ((3492, 388) if swiss else (2929, 235)):
        raise ValueError("Check question and interview counts")
    if table[[key, *columns]].isna().any().any():
        raise ValueError("Missing question field")
    for _, group in groups:
        items = group[columns].itertuples(index=False, name=None)
        yield tuple(separate(row[:4], row[4:]) for row in items)


def collapse(rows):
    return tuple((*r[:3], r[3]+r[4]) for r in rows)


def rank(rows):
    """Dimension spanned by the two change columns."""
    pairs = set(row[-2:] for row in rows) - {(0, 0)}
    if not pairs:
        return 0
    return 2 if any(a*d != b*c for (a, b), (c, d) in combinations(pairs, 2)) else 1


def possible(rows):
    return ray_sheets(rows, directions(rows), len(rows[0]))[0]


def separating_answers(n, old, new):
    """Return a shortest tuple of (zero-based question, chose left), or None."""
    if old & ~new:
        raise ValueError("The larger model lost an answer sheet")
    if new == old:
        return None
    left = answering_left(n)
    full = (1 << (1 << n)) - 1
    # The smaller model has four prices, hence dimension three after normalising.
    for size in range(1, min(4, n) + 1):
        for questions in combinations(range(n), size):
            for replies in product((False, True), repeat=size):
                match = full
                for i, reply in zip(questions, replies):
                    match &= left[i] if reply else ~left[i]
                if match & new and not match & old:
                    return tuple(zip(questions, replies))
    raise ArithmeticError("No witness in four questions")


def screen(rows):
    if not 1 <= len(rows) <= 19 or any(
        len(row) != 5 or row[3]*row[4] < 0 or abs(row[3]) > 1 or
        any(type(x) is not int for x in row) for row in rows
    ):
        raise ValueError("Expected one to nineteen comparisons with ordered changes")
    if rank(rows) < 2:
        return None
    return separating_answers(len(rows), possible(collapse(rows)), possible(rows))


def placements(rows):
    """Reassign first/extra among one-change questions. Keep signs and counts."""
    unit = [j for j, r in enumerate(rows) if abs(r[3]+r[4]) == 1]
    count = sum(rows[j][3] != 0 for j in unit)
    for first in combinations(unit, count):
        trial = list(rows)
        for j in unit:
            *rest, a, b = rows[j]
            trial[j] = (*rest, a+b, 0) if j in first else (*rest, 0, a+b)
        yield tuple(trial)


def distribution(chances):
    """Exact law of the number of newly fitted sheets in independent shuffles."""
    law = [Fraction(1)]
    for p in chances:
        more = [Fraction(0)] * (len(law)+1)
        for i, q in enumerate(law):
            more[i] += q*(1-p)
            more[i+1] += q*p
        law = more
    return law


def replay(menus_and_answers):
    moves, totals = Counter(), Counter()
    chances = []
    for rows, flat, answers in menus_and_answers:
        if collapse(rows) != flat:
            raise ValueError("Questions don't match the response file")
        old, new = possible(flat), possible(rows)
        if old & ~new:
            raise ArithmeticError("Missing old fit")
        for j in range(len(rows)):
            moves[verdict(old, answers, j), verdict(new, answers, j)] += 1
        if old >> answers & 1:
            totals["already fit"] += 1
            continue
        observed = new >> answers & 1
        trials = list(placements(rows))
        hits = sum(possible(t) >> answers & 1 for t in trials)
        chance = Fraction(hits, len(trials))
        chances.append(chance)
        totals["placements"] += len(trials)
        totals["new fits"] += observed
        totals["always"] += chance == 1
        totals["never"] += chance == 0
        totals["real wins"] += observed*(1-chance)
        totals["shuffle wins"] += (1-observed)*chance
    law = distribution(chances)
    totals["shuffle mean"] = sum(chances)
    totals["tail"] = sum(law[totals["new fits"]:])
    return totals, moves


def main(swiss_path, dutch_path):
    interviews = list(menus(swiss_path, True))
    for name, panels in [("Dutch", menus(dutch_path, False)), ("Swiss", interviews)]:
        counts = Counter((rank(rows), len(screen(rows) or ())) for rows in panels)
        print(name, "(rank, shortest), zero means impossible", sorted(counts.items()))
    data = ((rows, flat, bits) for rows, (flat, bits) in
            zip(interviews, source.panels(swiss_path), strict=True))
    totals, moves = replay(data)
    for key, value in sorted(totals.items()):
        print(key, value)
    for key, value in sorted(moves.items()):
        print(*key, value)


if __name__ == "__main__":
    import sys

    main(*sys.argv[1:])
