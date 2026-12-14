"""How many individual correction choices have to travel with one decision?"""

import argparse
from functools import cache
from itertools import combinations, islice

from checklist import FILE, PAD, SCALE, read
from families import check

A, B = 124, 300  # 1997bq and 2009dc
# A question is (line, if left original, if corrected). A leaf names a flag.
TREE = (
    616,
    (
        711,
        (
            670,
            (166, (721, (167, A, B), (618, A, B)), (167, A, B)),
            (167, (618, A, (721, A, B)), B),
        ),
        (167, (618, A, B), B),
    ),
    (167, (618, (711, A, (670, (166, B, A), B)), B), B),
)


def branches(tree=TREE, path=()):
    if tree in (A, B):
        yield dict(path), tree
        return
    n, off, on = tree
    check(n not in dict(path), "repeated question")
    yield from branches(off, path + ((n, False),))
    yield from branches(on, path + ((n, True),))


def verify_tree(card):
    gap, a0, a1, b0, b1 = card["start"]
    lines, depth, worst = set(), 0, None
    for fixed, answer in branches():
        lines.update(fixed)
        depth = max(depth, len(fixed))

        def maximum(start, term):
            value = start
            for n, _, _, g, a, b in card["changes"]:
                x = term(g, a, b)
                value += x * fixed[n] if n in fixed else max(0, x)
            return value

        if answer == A:
            # If 152 wins, the true score gap g is nonpositive. Subtract
            # it before maximising. Pay the allowance for both quantities.
            first = maximum(a0 - gap + 2 * PAD, lambda g, a, b: a - g)
            second = maximum(a1 + PAD, lambda g, a, b: a)
            limit = max(first, second)
        else:
            limit = maximum(max(b0, b1) + PAD, lambda g, a, b: b)
        check(limit < -3 * SCALE, f"unsafe answer on {fixed}")
        worst = limit if worst is None else max(worst, limit)
    check(lines <= {r[0] for r in card["changes"]}, "unsupported question")
    return sorted(lines), depth, worst / SCALE


class Adversary:
    """Keep two completions of the same transcript, each clearing a different row."""

    def __init__(self, card):
        gap, a0, a1, b0, b1 = card["start"]
        rows = card["changes"]
        # Start each completion with every helpful change, none of the rest.
        # A query where they agree can always be answered that way.
        pa = sum(max(0, a) for *_, a, b in rows)
        pb = sum(max(0, b) for *_, a, b in rows)
        check(
            max(a0, a1) + pa + PAD < 0 and max(b0, b1) + pb + PAD < 0,
            "also check the positive threshold",
        )
        check(all(a and b for *_, a, b in rows), "check zero effects")
        self.costs = sorted(
            ((abs(a), abs(b)) for *_, a, b in rows if a * b < 0), reverse=True
        )
        self.a = min(a0, a1) + pa + 3 * SCALE - PAD
        self.b = min(b0, b1) + pb + 3 * SCALE - PAD
        # With at most two answers that cost B, its completion still picks 152.
        gap += sum(g for *_, g, a, b in rows if b > 0)
        moves = [g if a > 0 else -g for *_, g, a, b in rows if a * b < 0]
        check(gap + sum(sorted([0, 0] + moves)[-2:]) + PAD < 0, "grid may move")
        self.two = b0 + pb + 3 * SCALE - PAD

    def six_fixed(self):
        # It suffices to check sets closed upwards under pairwise dominance.
        # Replacing a question by a stronger one can only raise both costs.
        stronger = [
            {j for j, (_, y) in enumerate(self.costs[:i]) if y >= b}
            for i, (_, b) in enumerate(self.costs)
        ]

        def hardest(selected, first):
            if len(selected) == 6:
                yield selected
                return
            for i in range(first, len(stronger)):
                if stronger[i] <= selected:
                    yield from hardest(selected | {i}, i + 1)

        count = 0
        for group in hardest(set(), 0):
            count += 1
            check(
                any(
                    sum(self.costs[j][1] for j in pay_b)
                    <= (self.two if n <= 2 else self.b)
                    and sum(self.costs[j][0] for j in group - set(pay_b)) <= self.a
                    for n in range(7)
                    for pay_b in combinations(group, n)
                ),
                "inconclusive fixed lower bound",
            )
        return count

    def five_adaptive(self):
        # A bit marks an unasked question. Do not discard dominated questions
        # here. A tree can use the stronger questions on different branches.
        moves = [(1 << i, a, b) for i, (a, b) in enumerate(self.costs)]
        by_b = sorted(moves, key=lambda x: -x[2])

        def survives(mask, left, a, b, n):
            if a > self.a or b > (self.two if n <= 2 else self.b):
                return False
            if not left:
                return True
            # Can we answer all remaining questions by paying on just one side?
            worst_a = sum(islice((x for m, x, _ in moves if m & mask), left))
            if a + worst_a <= self.a:
                return True
            worst_b = sum(islice((y for m, _, y in by_b if m & mask), left))
            if b + worst_b <= self.b:
                return True
            return respond(mask, left, a, b, n)

        @cache
        def respond(mask, left, a, b, n):
            return all(
                survives(mask ^ bit, left - 1, a + x, b, n)
                or survives(mask ^ bit, left - 1, a, b + y, n + 1)
                for bit, x, y in moves
                if mask & bit
            )

        check(
            survives((1 << len(moves)) - 1, 5, 0, 0, 0),
            "inconclusive adaptive lower bound",
        )
        respond.cache_clear()


def next_step(replies):
    tree = TREE
    for reply in replies.lower():
        if tree in (A, B) or reply not in "yn":
            raise ValueError("give one y or n for each question up to the decision")
        tree = tree[1 + (reply == "y")]
    return ("flag", tree) if tree in (A, B) else ("ask", tree[0])


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--answers", help="y for corrected or n for original, in order")
    args = p.parse_args()
    data = read(FILE.read_bytes())
    fixed, depth, limit = verify_tree(data)
    if args.answers is not None:
        try:
            what, n = next_step(args.answers)
        except ValueError as e:
            p.error(str(e))
        if what == "flag":
            print(f"The fit must flag {dict(data['targets'])[n]} on line {n}.")
        else:
            name = next(row[1] for row in data["changes"] if row[0] == n)
            print(f"Did you apply the correction on line {n} ({name})?")
    else:
        game = Adversary(data)
        groups = game.six_fixed()
        game.five_adaptive()
        print("One shortest fixed form", *fixed)
        print("Hardest sets of six checked", groups)
        print("Shortest worst case when asking one by one", depth)
        print("Upper bound on the chosen residual", limit)
