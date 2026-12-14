"""Independent answer checker for adaptive vs fixed decision plans.

Reads a small JSON problem (or a serialized Rust Decisions report) from stdin
and prints {"adaptive", "fixed", "coverage", "priced_coverage"} to stdout.
Uses literal reply-label recursion with an explicit asked-set for adaptive
plans and direct subset/tuple enumeration for fixed bundles and coverage.
"""

import json
import sys

VALID_STATUSES = frozenset({"supported", "open", "refuted"})


def _parse_input(data):
    if not isinstance(data, dict):
        raise ValueError("input must be a JSON object")

    raw_offers = data.get("offers")
    if not isinstance(raw_offers, dict) or not raw_offers:
        raise ValueError("offers must be a non-empty object")

    offers = []
    n_states = None
    for name, row in raw_offers.items():
        if not isinstance(name, str) or not name:
            raise ValueError("offer name must be a non-empty string")
        if not isinstance(row, list) or not row:
            raise ValueError(f"offer {name!r} must have a non-empty status list")
        if n_states is None:
            n_states = len(row)
        elif len(row) != n_states:
            raise ValueError(f"offer {name!r} has {len(row)} statuses, expected {n_states}")
        for status in row:
            if status not in VALID_STATUSES:
                raise ValueError(f"invalid status {status!r} in offer {name!r}")
        offers.append(tuple(row))

    raw_questions = data.get("questions", [])
    if not isinstance(raw_questions, list):
        raise ValueError("questions must be a list")

    questions = []
    for idx, q in enumerate(raw_questions):
        if not isinstance(q, dict):
            raise ValueError(f"question {idx} must be an object")
        cost = q.get("cost")
        if cost is not None:
            if isinstance(cost, bool) or not isinstance(cost, int) or cost < 0:
                raise ValueError(f"question {idx} cost must be null or a nonnegative integer")
        replies = q.get("replies")
        if not isinstance(replies, list) or len(replies) != n_states:
            raise ValueError(f"question {idx} replies must have length {n_states}")
        cleaned = []
        for s_idx, row in enumerate(replies):
            if not isinstance(row, list) or not row:
                raise ValueError(f"question {idx} state {s_idx} must allow at least one reply")
            for lbl in row:
                if not isinstance(lbl, str) or not lbl:
                    raise ValueError(f"question {idx} state {s_idx} has an invalid reply label")
            cleaned.append(frozenset(row))
        questions.append({"cost": cost, "replies": tuple(cleaned)})

    return n_states, tuple(offers), tuple(questions)


def _has_supported(offers, states):
    return any(all(row[i] == "supported" for i in states) for row in offers)


def _has_unvetoed(offers, states):
    return any(all(row[i] != "refuted" for i in states) for row in offers)


def _bundle_coverage(n_states, offers, questions):
    surviving = {frozenset(range(n_states))}
    for q in questions:
        replies = q["replies"]
        next_surviving = set()
        for states in surviving:
            labels = {lbl for i in states for lbl in replies[i]}
            for lbl in labels:
                nxt = frozenset(i for i in states if lbl in replies[i])
                if nxt:
                    next_surviving.add(nxt)
        surviving = next_surviving

    if any(not _has_unvetoed(offers, states) for states in surviving):
        return "blocked"
    if any(not _has_supported(offers, states) for states in surviving):
        return "unresolved"
    return "covered"


def _min_adaptive_cost(n_states, offers, priced_questions):
    memo = {}

    def solve(states, asked):
        key = (states, asked)
        if key in memo:
            return memo[key]
        if _has_supported(offers, states):
            memo[key] = 0
            return 0

        best = None
        for qi, q in enumerate(priced_questions):
            if qi in asked:
                continue
            replies = q["replies"]
            labels = {lbl for i in states for lbl in replies[i]}
            next_asked = asked | {qi}
            worst = 0
            feasible = True
            for lbl in labels:
                nxt = frozenset(i for i in states if lbl in replies[i])
                sub = solve(nxt, next_asked)
                if sub is None:
                    feasible = False
                    break
                if sub > worst:
                    worst = sub
            if feasible:
                cand = q["cost"] + worst
                if best is None or cand < best:
                    best = cand

        memo[key] = best
        return best

    return solve(frozenset(range(n_states)), frozenset())


def _min_fixed_cost(n_states, offers, priced_questions):
    m = len(priced_questions)
    best = None
    for subset in range(1 << m):
        chosen = [priced_questions[k] for k in range(m) if (subset >> k) & 1]
        total = sum(q["cost"] for q in chosen)
        if best is not None and total >= best:
            continue
        if _bundle_coverage(n_states, offers, chosen) == "covered":
            best = total
    return best


def evaluate(data):
    n_states, offers, questions = _parse_input(data)
    priced = tuple(q for q in questions if q["cost"] is not None)
    coverage = _bundle_coverage(n_states, offers, questions)
    priced_coverage = _bundle_coverage(n_states, offers, priced)
    adaptive = _min_adaptive_cost(n_states, offers, priced)
    fixed = _min_fixed_cost(n_states, offers, priced)
    return {
        "adaptive": adaptive,
        "fixed": fixed,
        "coverage": coverage,
        "priced_coverage": priced_coverage,
    }


def main():
    data = json.load(sys.stdin)
    result = evaluate(data)
    json.dump(result, sys.stdout)
    sys.stdout.write("\n")


if __name__ == "__main__":
    main()
