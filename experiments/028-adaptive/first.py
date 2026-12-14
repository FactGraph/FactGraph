"""A shortcut can make a conversation longer. Check against all 113 changes."""

from collections import Counter
from functools import cache
from itertools import islice, product
import json
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "026-recheck"))
from checklist import FILE, PAD, SCALE, read, review  # noqa: E402
from families import check  # noqa: E402

A, B = "1997bq", "2009dc"
LINE = {A: 124, B: 300}
GROUPS = json.loads((HERE / "groups.json").read_bytes())


def safe(card, fixed):
    """Universal upper bounds plus a checked counterexample for every other case."""
    gap, a0, a1, b0, b1 = card["start"]

    def most(score):
        total = 0
        for n, _, _, g, a, b in card["changes"]:
            v = score(g, a, b)
            total += fixed[n] * v if n in fixed else max(0, v)
        return total

    # If 152 can win, the actual gap is nonpositive. Subtract it for
    # a tighter upper bound, including the allowance for both numbers.
    upper = {
        A: max(
            a0 - gap + most(lambda g, a, b: a - g) + 2 * PAD, a1 + most(lambda g, a, b: a) + PAD
        ),
        B: max(b0, b1) + most(lambda g, a, b: b) + PAD,
    }
    guaranteed = {name for name, limit in upper.items() if limit < -3 * SCALE}
    for name in LINE.keys() - guaranteed:
        for k in range(3):
            chosen = [
                n for n, _, _, g, a, b in card["changes"] if fixed.get(n, (a, a - g, b)[k] > 0)
            ]
            out = review(card, use=chosen)
            if LINE[name] not in out["flagged"] + out["open"]:
                break
        else:
            raise ValueError(f"inconclusive bound on {name}, {fixed}")
    return guaranteed


def verify_groups(card):
    lines = GROUPS["lines"]
    check(
        len(lines) == len(set(lines)) == 7 and set(lines) <= {r[0] for r in card["changes"]},
        "invalid lines",
    )
    counts = Counter()
    policies = {key: {} for key in ("exception", "shortcut")}
    for bits in product((0, 1), repeat=len(lines)):
        fixed = dict(zip(lines, bits))
        allowed = safe(card, fixed)
        counts[tuple(sorted(allowed))] += 1
        signature = "".join(map(str, bits))
        for key, policy in policies.items():
            choices = set()
            for pattern, flag in GROUPS["common"] + GROUPS[key]:
                check(len(pattern) == len(bits) and set(pattern) <= set("01?"), "invalid pattern")
                if all(v in ("?", bit) for v, bit in zip(pattern, signature)):
                    choices.add(flag)
            check(len(choices) == 1 and choices <= allowed, f"unsupported {key} on {signature}")
            policy[signature] = choices.pop()
            if key == "shortcut" and fixed[167]:
                check(policy[signature] == B, "shortcut broken")
    check(counts == {(A,): 24, (B,): 82, (A, B): 22}, f"unexpected counts {counts}")
    differences = [s for s, x in policies["exception"].items() if policies["shortcut"][s] != x]
    check(differences == ["0100010"], f"unexpected differences {differences}")
    return policies


def only_shortcut(card):
    check(dict(card["targets"]).items() >= {(v, k) for k, v in LINE.items()}, "wrong target")
    decisive = [
        (n, bit, name)
        for n, *_ in card["changes"]
        for bit in (0, 1)
        for name in safe(card, {n: bit})
    ]
    check(decisive == [(167, 1, B)], f"unexpected shortcuts {decisive}")
    return decisive


def five_after_no(card):
    """Keep a completion clearing each name after fixing 167 to original."""
    gap, a0, a1, b0, b1 = card["start"]
    rows = [r for r in card["changes"] if r[0] != 167]
    check(len(rows) == 112 and all(a and b for *_, a, b in rows), "check effects")
    pos_a = sum(max(a, 0) for *_, a, b in rows)
    pos_b = sum(max(b, 0) for *_, a, b in rows)
    check(max(a0, a1) + pos_a + PAD < 0 and max(b0, b1) + pos_b + PAD < 0, "upper tail")
    budget_a = min(a0, a1) + pos_a + 3 * SCALE - PAD
    budget_b = b0 + pos_b + 3 * SCALE - PAD  # force grid point 152 for B
    gap += sum(g for *_, g, a, b in rows if b > 0)

    # Each completion starts with every positive effect on its own row.
    # For an opposite-sign question we must give up one of the two gains.
    costs = sorted(
        ((abs(a), abs(b), g if a > 0 else -g) for *_, g, a, b in rows if a * b < 0), reverse=True
    )
    changes = sorted((d for _, _, d in costs), reverse=True)
    check(len(costs) == 50, "unexpected number of disagreements")
    check(gap + sum(max(0, d) for d in changes[:2]) + PAD < 0, "two answers can move grid")

    # The two completions agree here. At least m of these five lines are
    # still free if m out of the five answers have cost B something.
    backups = [r for r in rows if r[0] in (123, 755, 773, 693, 329)]
    check(
        len(backups) == 5 and all(a * b > 0 and b * g > 0 for *_, g, a, b in backups),
        "changing a backup must lower the gap",
    )
    drops = sorted(abs(g) for *_, g, a, b in backups)
    reserve = sum(abs(b) for *_, b in backups)
    for m in range(6):
        check(gap + sum(changes[:m]) + PAD < sum(drops[:m]), f"grid not secured for {m}")
    check(
        (budget_a, budget_b, gap, reserve) == (20264045, 11112777, -5032017, 368574),
        "different margins",
    )

    moves = [(1 << i, x, y, d) for i, (x, y, d) in enumerate(costs)]
    by_b = sorted(moves, key=lambda r: -r[2])
    priority = sorted(moves, key=lambda r: -min(r[1] * budget_b, r[2] * budget_a))

    def possible(mask, left, a, b, g):
        if a > budget_a or b > budget_b - (reserve if g + PAD >= 0 else 0):
            return False
        if not left:
            return True
        # Answer all further questions by paying on one side. If B pays,
        # allow the full reserve regardless of where the final gap lands.
        if a + sum(islice((x for bit, x, _, _ in moves if mask & bit), left)) <= budget_a:
            return True
        if b + sum(islice((y for bit, _, y, _ in by_b if mask & bit), left)) <= budget_b - reserve:
            return True
        return respond(mask, left, a, b, g)

    @cache
    def respond(mask, left, a, b, g):
        return all(
            possible(mask ^ bit, left - 1, a + x, b, g)
            or possible(mask ^ bit, left - 1, a, b + y, g + d)
            for bit, x, y, d in priority
            if mask & bit
        )

    check(possible((1 << len(moves)) - 1, 5, 0, 0, gap), "inconclusive lower bound")
    respond.cache_clear()


if __name__ == "__main__":
    data = read(FILE.read_bytes())
    print("Only decisive single reply", only_shortcut(data))
    for label, policy in verify_groups(data).items():
        print(label, dict(Counter(policy.values())))
    five_after_no(data)
    print("With 167 original, even five more replies can leave both names unsafe.")
