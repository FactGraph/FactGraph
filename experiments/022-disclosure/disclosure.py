"""Check how many whole-draft answers the single-choice counts disclose."""

import argparse
from collections import Counter
from functools import cache
from itertools import combinations, product
import json
from math import comb, prod
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "020-packages"))
import table  # noqa: E402
sys.path.pop(0)

PARTIES = table.PARTIES
DRAFTS = dict(enumerate(table.coherent_menu(), 1))
ALL = set(DRAFTS)
ACCEPT = {p: {i for i, d in DRAFTS.items() if table.party_passes(p, d, "allowed")}
          for p in PARTIES}
DEAL, = set.intersection(*ACCEPT.values())

COLUMNS = {}
for key, labels in zip(table.SLOTS, (
    ("require", "silent", "ban"), ("summary", "no_summary"), ("joint", "no_joint"),
    ("peer", "no_peer"), ("day30", "day60", "undated"),
), strict=True):
    for value, name in zip(table.DOMAINS[key], labels, strict=True):
        COLUMNS[name] = {i for i, d in DRAFTS.items() if d[key] == value}
COLUMNS["total"] = ALL

# A shortest set of questions. A different set leaves more positions open.
NINE = {
    "Arden": {"joint": 1, "day60": -2},
    "Breva": {"silent": 1, "day30": -2},
    "Corva": {"require": 2, "no_joint": -1, "peer": 1},
    "Dalen": {"ban": -2, "peer": 1},
}
ELEVEN = {
    **NINE,
    "Arden": {"no_joint": -1, "day30": 1, "undated": 1},
    "Dalen": {"require": 1, "silent": 1, "no_peer": -1},
}
TEN = {**NINE, "Dalen": ELEVEN["Dalen"]}
# Strict signs on every draft recover all four lists.
FIFTEEN = {
    "Arden": {"total": 1, "joint": 2, "peer": -2, "day60": -4},
    "Breva": {"total": 1, "require": -2, "day30": -2},
    "Corva": {"total": -3, "require": 4, "summary": 2, "peer": 2},
    "Dalen": {"total": 1, "ban": -4, "summary": -2, "peer": 2},
}


def require(test, reason):
    if not test:
        raise ValueError(reason)


def distinct(pairs):
    require(len(pairs) == len(dict(pairs)), "duplicate JSON key")
    return dict(pairs)


def read():
    return json.loads((HERE / "checks.json").read_text(), object_pairs_hook=distinct)


def counts(drafts, questions):
    return {q: len(drafts & COLUMNS[q]) for q in questions}


def exposed(party, weights):
    """Any list matching the counts earns the same sum. If it attains the
    maximum, every positive draft is in and every negative draft is out."""
    require(weights and weights.keys() <= COLUMNS.keys(), "bad question")
    require(all(type(v) is int for v in weights.values()), "bad coefficient")
    replies = counts(ACCEPT[party], weights)
    total = sum(weights[q] * n for q, n in replies.items())
    score = {i: sum(w for q, w in weights.items() if i in COLUMNS[q]) for i in ALL}
    require(any(score.values()), "all scores are zero")
    require(total == sum(max(0, v) for v in score.values()), "maximum not attained")
    return {i for i in ALL if score[i]}


def switchable(party, questions):
    """A sufficient test for an answer to remain unknown. Toggle a draft
    nobody counted, or swap one yes and one no in exactly the same counts."""
    groups = {}
    for i in ALL:
        pattern = tuple(q for q in questions if i in COLUMNS[q])
        groups.setdefault(pattern, set()).add(i)
    free = set()
    for pattern, group in groups.items():
        if not pattern or (group & ACCEPT[party] and group - ACCEPT[party]):
            free.update(group)
    return free


def exact(party, weights):
    """Check both bounds on disclosure for a particular set of replies."""
    known = exposed(party, weights)
    require(DEAL in known, "no proof for the common draft")
    require(switchable(party, weights) == ALL - known, "open positions not verified")
    return len(known)


def compatible(party, weights):
    """Return the number of whole lists and which answers can change.
    First fix the signs. In each remaining group, all drafts enter the
    same counts. Choosing k of n drafts takes k from each of those counts
    and represents C(n,k) lists."""
    free = ALL - exposed(party, weights)
    groups = {}
    for i in sorted(free):
        pattern = tuple(i in COLUMNS[q] for q in weights)
        groups.setdefault(pattern, set()).add(i)
    order = sorted(groups, key=sum, reverse=True)

    @cache
    def fill(g, need):
        if g == len(order):
            return int(not any(need)), frozenset()
        pattern = order[g]
        group = groups[pattern]
        n = len(group)
        ways = 0
        can_change = set()
        for k in range(n + 1):
            left = tuple(r - k * hit for r, hit in zip(need, pattern))
            if min(left) < 0:
                break
            sub, unknown = fill(g + 1, left)
            if sub:
                ways += comb(n, k) * sub
                can_change.update(unknown)
                if k:
                    can_change.update(group - ACCEPT[party])
                if k < n:
                    can_change.update(group & ACCEPT[party])
        return ways, frozenset(can_change)

    return fill(0, tuple(counts(ACCEPT[party] & free, weights).values()))


def illustrate(selection):
    """Check the exact counts for one selection and show the actual replies."""
    require(selection.keys() == ACCEPT.keys(), "missing delegation")
    yes = no = 0
    lists = 1
    replies = {}
    for party, weights in selection.items():
        n = exact(party, weights)
        passes = len(ACCEPT[party] & exposed(party, weights))
        yes += passes
        no += n - passes
        number, unknown = compatible(party, weights)
        require(len(ALL) - len(unknown) == n, "inconsistent open positions")
        lists *= number
        replies[party] = counts(ACCEPT[party], weights)
    return dict(replies=replies, questions=sum(map(len, selection.values())),
                yes=yes, no=no, positions=yes + no, profiles=lists)


def counterexample(party, changed):
    """Change just one list. Return all the counts that survive no deal."""
    require(changed and len(changed) == len(set(changed)), "duplicate or empty change")
    require(all(type(i) is int and i in ALL for i in changed), "bad draft number")
    other = ACCEPT[party] ^ set(changed)
    require(not other.intersection(*(ACCEPT[p] for p in PARTIES if p != party)),
            "the proposed counterexample has a common draft")
    return {q for q, group in COLUMNS.items() if len(group & other) == len(group & ACCEPT[party])}


def audit_party(party, record):
    """Try all 8,192 subsets of this delegation's 13 possible questions.
    If the other three keep their original lists, can this party alone
    undo the deal? Otherwise, how many answers can we already read off?"""
    changes = [counterexample(party, flip) for flip in record["flip"]]
    bounds = [(w, exposed(party, w)) for w in record["weights"]]
    floor = {}
    shortest = []
    for k in range(len(COLUMNS) + 1):
        for q in combinations(COLUMNS, k):
            asked = set(q)
            if any(asked <= same for same in changes):
                continue
            known = set().union(*(s for w, s in bounds if w.keys() <= asked))
            require(known, f"unverified case {party} {q}")
            floor[k] = min(floor.get(k, len(ALL)), len(known))
            if k == min(floor):
                # Only claim sufficiency for the shortest sets, and show
                # exactly which replies they force.
                require(DEAL in known and switchable(party, q) == ALL - known,
                        f"incomplete proof for {party} {q}")
                shortest.append((q, len(known)))
    require(floor, f"no evidence for {party}")
    return floor, shortest


def audit(records):
    require(set(records) == set(PARTIES), "expected the four delegations")
    floors, shortest = zip(*(audit_party(p, records[p]) for p in PARTIES))
    # Any sufficient selection survives all four counterexample tests.
    # Each bound applies to a different delegation, so they add.
    bounds = {}
    for sizes in product(*floors):
        known = sum(f[k] for f, k in zip(floors, sizes))
        n = sum(sizes)
        bounds[n] = min(known, bounds.get(n, known))
    if not bounds:
        raise ValueError("no selections")
    # Every sufficient selection contains at least one of the checked
    # rows for each party. Extra counts can only remove compatible lists.
    maxima = []
    for p in PARTIES:
        best = {}
        for w in records[p]["weights"]:
            n, _ = compatible(p, w)
            best[len(w)] = max(best.get(len(w), 0), n)
        maxima.append(best)
    ceilings = {}
    for lengths in product(*maxima):
        n = prod(m[k] for m, k in zip(maxima, lengths))
        ceilings[sum(lengths)] = max(ceilings.get(sum(lengths), 0), n)

    for selection in (NINE, TEN, ELEVEN):
        e = illustrate(selection)
        k = e["questions"]
        require(min(v for j, v in bounds.items() if j <= k) == e["positions"],
                "unproved disclosure minimum")
        require(max(v for j, v in ceilings.items() if j <= k) == e["profiles"],
                "unproved maximum number of possible lists")
    require(min(bounds) == 9 and min(bounds.values()) == bounds[11]
            and max(ceilings.values()) == ceilings[11], "unproved global limits")
    return bounds, list(product(*shortest))


def full():
    """No smaller selection can disclose every position. A smaller set
    of questions leaves at least the uncertainty of any extension."""
    for p, weights in FIFTEEN.items():
        for q in combinations(COLUMNS, len(weights) - 1):
            require(switchable(p, q), f"no free draft found for {p} {q}")
    example = illustrate(FIFTEEN)
    require(example["profiles"] == 1, "incomplete reconstruction")
    return example


def follow_up():
    """The chair knows three counts for Arden and does not know the
    total. A zero weight adds a question without assuming any new sign."""
    weights = ELEVEN["Arden"]
    result = {}
    for q in ("peer", "no_peer"):
        n, unknown = compatible("Arden", {**weights, q: 0})
        result[q] = dict(reply=len(ACCEPT["Arden"] & COLUMNS[q]),
                         lists=n, fixed=len(ALL) - len(unknown))
    return result


def report():
    _, shortest = audit(read())
    sizes = Counter(sum(n for _, n in choice) for choice in shortest)
    return dict(draft=DEAL, terms=DRAFTS[DEAL], follow_up=follow_up(),
                shortest_by_disclosure=dict(sorted(sizes.items())),
                selections=[illustrate(s) for s in (NINE, TEN, ELEVEN)] + [full()])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--json", action="store_true", help="show the questions and replies")
    mode.add_argument("--menu", action="store_true", help="show the draft numbers in checks.json")
    args = parser.parse_args()
    if args.menu:
        print("   ", *table.SLOTS, sep=" | ")
        for i, draft in DRAFTS.items():
            print(f"{i:3}", *(draft[k] for k in table.SLOTS), sep=" | ")
        return
    data = report()
    if args.json:
        print(json.dumps(data, indent=2))
        return
    print(f"Each selection forces the four delegations to let draft {DEAL} pass.")
    print("Replies   Yes   No   Fixed       Compatible combinations of lists")
    for e in data["selections"]:
        print(f"{e['questions']:7} {e['yes']:5} {e['no']:4} {e['positions']:7} {e['profiles']:39,}")
    print("One more count for Arden after the eleven replies")
    for q, label in (("peer", "With"), ("no_peer", "Without")):
        e = data["follow_up"][q]
        print(f"{label} peer review   {e['reply']:2} drafts   {e['lists']:7,} lists   {e['fixed']} fixed")
    print("Use --json to see which counts each selection asks for.")


if __name__ == "__main__":
    main()
