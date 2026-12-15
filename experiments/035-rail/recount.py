"""An optional second calculation, starting from the journal release alone."""
from collections import Counter, defaultdict
from fractions import Fraction
from itertools import combinations, permutations
from math import comb
import json
from pathlib import Path
import sys

from archive import journal
from dutch_check import completions


def recount(records):
    import numpy as np

    people = defaultdict(list)
    for person, _, chosen, *pair in records:
        people[person].append((pair[:4], pair[4:], {3: 0, 4: 1}[chosen]))

    # Journal order throughout. Score the two costs directly. B is 1.
    grid = np.array([[1, minute, change, step]
                     for minute in [3, 6, 12, 24, 48, 96, 192]
                     for step in [75, 150, 300, 600, 1200]
                     for change in [25, 50, 100, 200, 400, 800, 1600, 3200]])
    scores, priority, paper, questions = [], [], [], []
    for panel in people.values():
        trains = np.array([task[:2] for task in panel])
        choices = np.array([task[2] for task in panel])
        questions.append((trains, choices))
        selected = []
        for order in permutations((1, 0, 3, 2)):
            selected.append([tuple(b[list(order)]) < tuple(a[list(order)]) for a, b in trains])
        priority.append(np.array(selected) == choices)

        def hits(prices):
            a, b = (trains @ prices.T).transpose(1, 2, 0)
            return np.where(a == b, selected[0], b < a) == choices

        scores.append(hits(grid))
        paper.append(hits(np.array([[149, 2870, 32600, 94600]]))[0])

    def other_panels(matrices, index):
        return sum(matrix.sum(axis=1) for i, matrix in enumerate(matrices) if i != index)

    aggregate = Counter()
    for index, (trains, choices) in enumerate(questions):
        n = len(choices)
        if n < 9:
            continue
        elsewhere = other_panels(scores, index)
        common = scores[index][elsewhere.argmax()]
        order = priority[index][other_panels(priority, index).argmax()]

        # Cost(A) - cost(B) is nonnegative when B is preferred.
        rows = (trains[:, 0] - trains[:, 1]).tolist()
        sheet = sum(int(x) << j for j, x in enumerate(choices))
        good, flips = completions(rows, sheet)

        def unpack(data):
            return np.unpackbits(np.frombuffer(data, "u1"), bitorder="little").astype(bool)

        usable = unpack(good)
        alt = np.stack([unpack(data) for data in flips])
        masks = (1 << np.array(list(combinations(range(n), 8)))).sum(axis=1)
        bits = 1 << np.arange(n)
        count = Counter()
        for start in range(0, len(masks), 2048):
            m = masks[start:start+2048]
            visible = m[:, None] & bits != 0
            seen = usable[m[:, None] | bits]
            reverse = alt[:, m].T
            called = ~visible & (seen != reverse)
            blocked = ~visible & ~usable[m, None]
            if np.any((~visible & ~seen & ~reverse) != blocked):
                raise ArithmeticError("No completion of a fitting record")

            # Count hits for every list. One visible hit beats the whole population.
            hits_on_eight = visible.astype("int32") @ scores[index].T
            winners = (hits_on_eight * (len(records)+1) + elsewhere).argmax(axis=1)
            personal = scores[index][winners]
            count["no_fit"] += int(blocked.sum())
            count["called.right"] += int((called & seen).sum())
            for key, mask in (("all", ~visible), ("called", called)):
                count[key] += int(mask.sum())
                for name, rule in (("prices", common), ("personal", personal),
                                   ("order", order), ("published", paper[index])):
                    count[key + "." + name] += int((mask & rule).sum())
        for key, value in count.items():
            aggregate[key] += Fraction(value, comb(n-1, 8))
    return aggregate


if __name__ == "__main__":
    actual = recount(journal(sys.argv[1]))
    expected = json.loads(Path(__file__).with_name("dutch.json").read_text())["eight"]
    if len(actual) != 12 or any(value != Fraction(expected[key]) for key, value in actual.items()):
        raise ArithmeticError("Journal recount differs from the main scores")
    print("All twelve totals agree exactly.")
