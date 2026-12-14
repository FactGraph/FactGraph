"""Which whole draft can a chair offer after one more answer?"""

from collections import Counter, defaultdict
from itertools import combinations, product

from menu import DOMAINS, MENU, SLOTS, table

# The other three positions stay as in 020. Only Arden's answers change.
YES, OMIT = "included", "omitted"
TOTAL = 25
COUNTS = {
    "M": {"mandated": 8, "omitted": 9, "prohibited": 8},
    "Q": {YES: 19, OMIT: 6},
    "R": {YES: 12, OMIT: 13},
    "V": {YES: 6, OMIT: 19},
    "D": {"Day 30": 12, "Day 60": 1, OMIT: 12},
}
WITH = (OMIT, YES, YES, YES, OMIT)
WITHOUT = (OMIT, YES, OMIT, YES, OMIT)
OFFERS = {WITH: "With joint review", WITHOUT: "Without joint review"}


def matches(s):
    return len(s) == TOTAL and all(Counter(d[i] for d in s) == COUNTS[k]
                                   for i, k in enumerate(SLOTS))


def positions():
    """Enumerate all lists with these counts. No use of Arden's old rule."""
    # 24 early or undated, at most 6 with peer review. Only 18 have no
    # peer review, so all 18 must be present. They use up all six drafts
    # without a summary. The one late draft cannot have peer review.
    fixed = {d for d in MENU if d[4] != "Day 60" and d[3] == OMIT}
    if (len(fixed) != TOTAL - COUNTS["D"]["Day 60"] - COUNTS["V"][YES]
            or sum(d[1] == OMIT for d in fixed) != COUNTS["Q"][OMIT]):
        raise ValueError("counts no longer force the 18 drafts")
    peer = [d for d in MENU if d[4] != "Day 60" and d[3] == YES and d[1] == YES]
    late = [d for d in MENU if d[4] == "Day 60" and d[3] == OMIT and d[1] == YES]
    answers = []
    for chosen in combinations(peer, COUNTS["V"][YES]):
        for extra in combinations(late, COUNTS["D"]["Day 60"]):
            candidate = fixed.union(chosen, extra)
            if matches(candidate):
                answers.append(candidate)
    return sorted(answers, key=sorted)


def common(arden):
    return {d for d in arden if all(
        table.party_passes(name, dict(zip(SLOTS, d)), "allowed")
        for name in ("Breva", "Corva", "Dalen")
    )}


def cells(states, query):
    """For each answer, keep every list that could have produced that answer."""
    groups = defaultdict(list)
    for state in states:
        reply = sum(all(d[i] == v for i, v in query) for d in state)
        groups[reply].append(state)
    return dict(groups)


def questions(states, width):
    """Return all the questions of a given width that guarantee a choice."""
    for keys in combinations(range(len(SLOTS)), width):
        for values in product(*(DOMAINS[SLOTS[k]] for k in keys)):
            query = tuple(zip(keys, values))
            groups = cells(states, query)
            choices = {r: set.intersection(*(common(s) for s in group))
                       for r, group in groups.items()}
            if all(choices.values()):
                yield query, {r: (len(groups[r]), choices[r]) for r in groups}


def expected_inputs(index, lists=None):
    """Independently derive the rows that the Lean bridge will check."""
    if lists is None:
        lists = positions()
    views = [[f"Arden list {i}"] for i in range(1, len(lists) + 1)]
    accepted = list(map(common, lists))
    if not all(s and s <= OFFERS.keys() for s in accepted):
        raise ValueError("the two offers do not cover these lists")
    offers = {name: ["supported" if draft in s else "refuted" for s in accepted]
              for draft, name in OFFERS.items()}
    if index == 0:
        return views, offers, []
    if index not in (1, 2, 3):
        raise ValueError("unlisted question")
    draft = WITH if index == 1 else WITHOUT
    name = OFFERS[draft]
    rows = [["yes" if draft in accepted_set else "no"] for accepted_set in accepted]
    if index == 3:
        name += ", answer optional"
        for row in rows:
            row.append("silent")
    return views, offers, [(name, rows)]


def main():
    states = positions()
    print(f"{len(states)} possible lists for Arden")
    tally = Counter(tuple(OFFERS[d] for d in OFFERS if d in common(s)) for s in states)
    for options, n in sorted(tally.items()):
        print(" ", n, "   ", "Either draft" if len(options) == 2 else options[0])
    for width in range(1, 4):
        found = list(questions(states, width))
        unit = "slot" if width == 1 else "slots"
        print(f"Decisive questions fixing {width} {unit}    {len(found)}")
        for query, outcomes in found:
            print(" ", ", ".join(f"{SLOTS[k]} = {v}" for k, v in query))
            for reply, (n, options) in sorted(outcomes.items()):
                label = "list" if n == 1 else "lists"
                print(f"    Reply {reply}    {n} possible {label}    " + " or ".join(map(OFFERS.get, options)))


if __name__ == "__main__":
    main()
