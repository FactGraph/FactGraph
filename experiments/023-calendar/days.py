"""Can the team book a day and leave both answers about D possible?"""

import argparse
from itertools import combinations, product
import json

DAYS = ("A", "B", "C", "D")
USABLE = ("A", "B", "C")
EXACT_TWO = tuple("".join(p) for p in combinations(DAYS, 2))
CONTROL = tuple(
    "".join(s) for k in (1, 2) for s in combinations(DAYS, k)
    if any(d in s for d in USABLE)
)


def hides_d(pool):
    """Private here means neither availability nor unavailability on D follows."""
    return any("D" in s for s in pool) and any("D" not in s for s in pool)


def forced_usable(pool):
    return [d for d in USABLE if all(d in s for s in pool)]


def all_rules(schedules=EXACT_TWO):
    choices = [[d for d in USABLE if d in s] for s in schedules]
    return [dict(zip(schedules, pick)) for pick in product(*choices)]


def keeps_private(rule, schedules=EXACT_TWO):
    by_day = {}
    for s in schedules:
        by_day.setdefault(rule[s], []).append(s)
    return all(hides_d(group) for group in by_day.values())


def pair_reveals(rule1, rule2, schedules=EXACT_TWO):
    groups = {}
    for s in schedules:
        groups.setdefault(f"{rule1[s]},{rule2[s]}", []).append(s)
    leaked = sum(len(g) for g in groups.values() if not hides_d(g))
    return {"groups": groups, "leaked_schedules": leaked, "total": len(schedules)}


def fixed_questions(schedules=EXACT_TWO):
    valid = []
    for k in range(len(DAYS) + 1):
        for qs in combinations(DAYS, k):
            cells = {}
            for s in schedules:
                cells.setdefault(tuple(d in s for d in qs), []).append(s)
            if all(forced_usable(c) and hides_d(c) for c in cells.values()):
                valid.append(list(qs))
    return valid


def adaptive_tree(schedules=EXACT_TWO):
    pool = tuple(schedules)
    if not hides_d(pool):
        return None
    usable = forced_usable(pool)
    if usable:
        return {"book": usable[0], "possible": list(pool)}
    for d in DAYS:
        yes = tuple(s for s in pool if d in s)
        no = tuple(s for s in pool if d not in s)
        if yes and no:
            yt, nt = adaptive_tree(yes), adaptive_tree(no)
            if yt is not None and nt is not None:
                return {"ask": d, "yes": yt, "no": nt}
    return None


def analyze(schedules):
    rules = [{"choices": r, "private": keeps_private(r, schedules)} for r in all_rules(schedules)]
    return {
        "schedules": list(schedules),
        "rules": rules,
        "private_rule_count": sum(r["private"] for r in rules),
        "fixed_question_sets": fixed_questions(schedules),
        "adaptive_tree": adaptive_tree(schedules),
    }


def observer_views(schedules=EXACT_TWO):
    rules = all_rules(schedules)
    overall_private = [r for r in rules if keeps_private(r, schedules)]
    out = {}
    for label, want_a in (("A_unavailable", False), ("A_available", True)):
        sub = tuple(s for s in schedules if ("A" in s) is want_a)
        out[label] = {
            "schedules": list(sub),
            "private_rule_count": sum(keeps_private(r, sub) for r in rules),
            "overall_private_surviving": sum(keeps_private(r, sub) for r in overall_private),
            "fixed_question_sets": fixed_questions(sub),
            "adaptive_works": adaptive_tree(sub) is not None,
        }
    return out


def summary():
    exact = analyze(EXACT_TWO)
    r1, r2 = [r["choices"] for r in exact["rules"] if r["private"]]
    return {
        "exact_two": exact,
        "two_private_rules_combined": pair_reveals(r1, r2, EXACT_TWO),
        "control_at_most_two": analyze(CONTROL),
        "observer_on_exact_two": observer_views(EXACT_TWO),
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()
    data = summary()
    if args.json:
        print(json.dumps(data, indent=2))
        return
    print("Private means D could still be free or busy.")
    ex, ct, cb = data["exact_two"], data["control_at_most_two"], data["two_private_rules_combined"]
    print(f"Exact two ({len(EXACT_TWO)}): {ex['private_rule_count']}/{len(ex['rules'])} private, "
          f"fixed={len(ex['fixed_question_sets'])}, adaptive={ex['adaptive_tree'] is not None}")
    for r in ex["rules"]:
        c = r["choices"]
        print(f"  AB->{c['AB']} AC->{c['AC']} BC->{c['BC']}  {'private' if r['private'] else 'leaks D'}")
    print(f"Both private rules together: {cb['leaked_schedules']}/{cb['total']} schedules reveal D")
    print(f"Control <=2, >=1 of ABC ({len(CONTROL)}): {ct['private_rule_count']}/{len(ct['rules'])} private, "
          f"fixed={len(ct['fixed_question_sets'])}, adaptive={ct['adaptive_tree'] is not None}")
    for k, v in data["observer_on_exact_two"].items():
        print(f"Observer {k}: {v['private_rule_count']}/8 private ({v['overall_private_surviving']}/2 cyclic), "
              f"fixed={v['fixed_question_sets']}, adaptive={v['adaptive_works']}")


if __name__ == "__main__":
    main()
