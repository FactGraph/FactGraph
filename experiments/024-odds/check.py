"""Check the calendars and river drafts before certifying the policies at all odds."""

import argparse
from fractions import Fraction
from math import lcm
from pathlib import Path
import re
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "023-calendar"))
import prove
sys.path.pop(0)

from prove import days, natural, positions, read, require

PRIOR = [(1, 1), (1, 4), (1, 3), (3, 1), (4, 1)]
FIVE = {"AD": 2, "BD": 1, "CD": 1, "AB": 1, "C only": 3}
NESTED = {"AD": 3, "ABD": 2, "ABCD": 1, "ABC": 1, "BC": 2, "C only": 3}


def schedule(weights):
    return [(name, "D" in name, weight, set(name.split()[0]) & set(days.USABLE))
            for name, weight in weights.items()]


def models(calendar, chair):
    yield calendar["five"], "D", days.USABLE, schedule(FIVE)
    yield calendar["nested"], "D", days.USABLE, schedule(NESTED)
    for key, ad in [("original", 1), ("weighted", 8)]:
        weights = dict.fromkeys(days.EXACT_TWO, 1)
        weights["AD"] = ad
        yield calendar[key], "D", days.USABLE, schedule(weights)
    require(len(chair) == 4, "missing negotiation policies")
    views, table, _ = positions.expected_inputs(0)
    menu = tuple(positions.OFFERS.values())
    for i, fact in enumerate((*menu, prove.FLEXIBLE, prove.FLEXIBLE)):
        rows = []
        for k, (name,) in enumerate(views):
            offers = {d for d in menu if table[d][k] == "supported"}
            holds = offers == set(menu) if fact == prove.FLEXIBLE else fact in offers
            rows.append((name, holds, 2 if i == 3 and menu[0] not in offers else 1, offers))
        yield chair[i], fact, menu, rows


def flatten(policy, fact, menu, expected):
    """Check state labels, supports, weights and disjoint, decreasing bands."""
    require(policy["fact"] == fact, "wrong fact")
    require(re.fullmatch("[a-f0-9]{64}", policy["comparison_sha256"]), "missing digest")
    index = {name: (holds, w, choices) for name, holds, w, choices in expected}
    require(len(index) == len(expected), "indistinguishable input rows")
    used, rows = set(), []
    last = None
    for band in policy["bands"]:
        require(band["rows"], "empty band")
        p, q = 0, 0
        spoken = set()
        for row in band["rows"]:
            require(len(row["view"]) == 1 and row["view"][0] in index, "unknown or repeated view")
            holds, w, choices = index.pop(row["view"][0])
            tickets = row["tickets"]
            require(row["holds"] is holds and natural(row["weight"]) == w, "wrong fact or weight")
            require(choices == tickets.keys() and choices <= set(menu), "wrong choices")
            active = {d for d, n in tickets.items() if natural(n)}
            require(active, "empty lottery")
            spoken |= active
            p += w if holds else 0
            q += 0 if holds else w
            rows.append(row)
        require(used.isdisjoint(spoken) and sorted(spoken) == band["offers"], "wrong band of replies")
        used |= spoken
        require((p, q) == (natural(band["true_weight"]), natural(band["false_weight"])), "bad band weight")
        require(last is None or last[0] * q > p * last[1], "bands out of order")
        last = (p, q)
    require(not index, "missing row")
    P = sum(r["weight"] for r in rows if r["holds"])
    Q = sum(r["weight"] for r in rows if not r["holds"])
    require((P, Q) == (natural(policy["true_weight"]), natural(policy["false_weight"])), "wrong totals")
    return rows, P, Q


def chances(rows, P, Q, menu):
    """Compute the two conditional distributions one row at a time."""
    def mass(offer, side):
        return sum((Fraction(r["tickets"].get(offer, 0) * r["weight"],
                             sum(r["tickets"].values()) * (P if side else Q))
                    for r in rows if r["holds"] is side), Fraction(0))

    return {d: (mass(d, True), mass(d, False)) for d in menu}

def encode(policy, fact, menu, expected):
    rows, P, Q = flatten(policy, fact, menu, expected)
    cols = chances(rows, P, Q, menu)
    for band in policy["bands"]:
        for d in band["offers"]:
            p, q = cols[d]
            require(p * P * band["false_weight"] == q * Q * band["true_weight"],
                    "one band gives different likelihood ratios")
    # Clear fractions exactly. Multiplying all weights by the same
    # factor preserves both conditional distributions, and multiplies
    # the equal-prior ticket scale by its square.
    factor = lcm(*(sum(r["tickets"].values()) for r in rows))
    scale = natural(P * Q * factor**2)
    table = []
    event = set()
    for r in rows:
        tickets = r["tickets"]
        multiple = (Q if r["holds"] else P) * r["weight"] * factor**2 // sum(tickets.values())
        table.append({"holds": r["holds"], "weight": natural(r["weight"] * factor),
                      "tickets": {d: natural(n * multiple) for d, n in tickets.items()}})
        if r["holds"] and any(n and cols[d][0] > cols[d][1] for d, n in tickets.items()):
            event.update(tickets)
    gap = sum(max(p - q, 0) for p, q in cols.values()) * scale
    require(gap.denominator == 1, "non-integral certificate")
    return {"rows": table, "event": sorted(event), "scale": scale, "gap": gap.numerator}


def accuracy(cols, a, b):
    return sum(max(a*p, b*q) for p, q in cols.values()) / (a+b)


def generate(calendar, chair):
    cases = list(models(calendar, chair))
    proof = (prove.ROOT / "proof/Announcement.lean").read_text()
    proof += "\n" + (prove.ROOT / "proof/Odds.lean").read_text()
    proof += "\nopen Announcement Odds\nset_option maxRecDepth 8192\nset_option maxHeartbeats 5000000\n"
    for i, case in enumerate(cases):
        report = encode(*case)
        proof += prove.instance(i, report, case[2])
        proof += f"""
theorem odds{i} : Best s{i} t{i} :=
  every_prior _ _ report{i}.1.2.2.2.1 (by decide +kernel)
#print axioms odds{i}
"""
    require(len(cases) == 8, "expected eight policies")
    cols = chances(*flatten(*cases[0]), days.USABLE)
    require(len(calendar["guesses"]) == len(PRIOR), "missing scores")
    for (a, b), (n, d) in zip(PRIOR, calendar["guesses"]):
        require(Fraction(natural(n), natural(d)) == accuracy(cols, a, b), "wrong score")
    # A policy that passes the earlier check and fails the new one.
    # Fix q at 1/4 explicitly so a change in how a flow breaks ties
    # cannot remove the contrast.
    even = calendar["even"]
    prove.validate(even, "D", days.USABLE, schedule(FIVE))
    require(even["comparison_sha256"] == calendar["five"]["comparison_sha256"],
            "changed comparison for the tie")
    fixed = []
    for name, holds, weight, allowed in schedule(FIVE):
        tickets = {"A": 1, "B": 3} if name == "AB" else {next(iter(allowed)): 4 * weight}
        fixed.append({"holds": holds, "weight": weight, "tickets": tickets})
    proof += prove.instance(8, {"rows": fixed, "scale": 16, "gap": 8, "event": ["A", "B"]},
                            days.USABLE)
    proof += """
theorem tie : ordered s8 t8 = false := by decide +kernel
#print axioms tie
"""
    return proof


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--emit", action="store_true", help="print the Lean source without checking it")
    args = parser.parse_args()
    code = generate(read("calendar", "--odds"), read("chair", "--odds"))
    if args.emit:
        print(code)
        return
    names = {"tie", "Odds.best_guess", "Odds.every_prior", "Odds.accuracy_bound"}
    prove.check(code, names | {f"odds{i}" for i in range(8)}, count=9)
    print("Verified eight policies at every prior probability of the stated fact.")


if __name__ == "__main__":
    main()
