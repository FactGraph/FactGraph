"""Replay the four decisions on the project graph. Does not execute any checks."""

from itertools import combinations, product
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "project"))
import check_project as p

QUESTIONS = (
    "The page has a checked path from Lean to the browser",
    "A checked route to the split of 218 remains",
    "The displayed limit of 65 has a checked route to the study and proof",
    "The 17 marked rows in the CSV allow every extra count from 0 to 65",
)
ASSUMPTIONS = {
    "We accept the transcription of the VITALITY rule and the released inputs",
    "The activation percentages refer to the same 73 participants",
}
BUILD = {
    "Lean accepted the page 91 output",
    "Rust agreed with the direct count and checked the CSS",
    "Recounted all 66 synthetic groups and their 68 cell totals",
    "Lean checked all counts up to 65 on the marked inputs",
    "Lean accepted the theorem about 65",
    "The marked Lean inputs matched the CSV",
}
# Elapsed milliseconds from the first runs, including process startup.
JOBS = {
    "page": (1362 + 2519, "Two browsers matched the count for all 384 settings"),
    "python": (2018, "Python matched the four totals and the split of 218"),
    "calc": (6186 + 1020, "Calc displayed the four totals and the split of 218",
             "All 74138 copied cells matched the pinned source"),
    "pdf": (176, "The PDF check matched 48 labels and 384 counts"),
    "calculator": (8354 + 8473, "Both browsers displayed the marked counts and the expected limits"),
}


def routes(question, withheld):
    report = p.check(question, sorted(withheld))
    if report["status"] == "supported":
        return {frozenset()}
    if report["status"] != "open":
        raise ValueError("Review conflicting or negative evidence before planning")
    jobs = {leaf: job for job, (_, *evidence) in JOBS.items() for leaf in evidence}
    # Never sell an assumption, a file match or a missing historical check.
    return {frozenset(jobs[leaf] for leaf in option["observations"])
            for option in report["support"]["additions"]
            if not option["assumptions"] and jobs.keys() >= set(option["observations"])}


def cost(plan):
    return sum(JOBS[job][0] for job in plan)


def rank(plan):
    return cost(plan), sorted(plan)


def minimal(plans):
    plans = set(plans)
    return {s for s in plans if not any(t < s for t in plans)}


def direct(withheld):
    # Ignore the missing-premise lists. Try every subset against each claim.
    for size in range(len(JOBS) + 1):
        for subset in combinations(JOBS, size):
            missing = sorted(withheld - {leaf for job in subset for leaf in JOBS[job][1:]})
            status = [p.check(q, missing)["status"] for q in QUESTIONS]
            yield frozenset(subset), status


def main():
    if p.compare(p.ROOT):
        raise SystemExit("Recorded files changed. Review them with check_project.py first.")
    files = {group["premise"] for group in p.FILES.values()}
    leaves = set(p.names(p.GRAPH, "observation", "assumption"))
    accepted = files | BUILD | ASSUMPTIONS
    expected = accepted | {leaf for _, *evidence in JOBS.values() for leaf in evidence}
    if expected - leaves:
        raise SystemExit(f"Unknown premises: {sorted(expected - leaves)}")
    withheld = leaves - accepted
    answers = [routes(q, withheld) for q in QUESTIONS]
    for question, options in zip(QUESTIONS, answers):
        print(question)
        print("  ", " or ".join(" + ".join(sorted(s)) or "covered"
                                for s in sorted(options, key=rank)) or "no route")

    plans = minimal(frozenset().union(*parts) for parts in product(*answers))
    # Check all 32 subsets against each of the four claims.
    for subset, status in direct(withheld):
        predicted = [any(route <= subset for route in options) for options in answers]
        if predicted != [s == "supported" for s in status]:
            raise ValueError(f"Mismatch for {sorted(subset)}")
        if all(predicted) != any(plan <= subset for plan in plans):
            raise ValueError(f"Joint mismatch for {sorted(subset)}")
    if not plans:
        raise SystemExit("No combination of these checks answers all four questions")
    for plan in sorted(plans, key=rank):
        print(" + ".join(sorted(plan)), cost(plan), "ms")
    separate = frozenset().union(*(min(options, key=rank) for options in answers))
    print("Saving over the union of individual choices:", cost(separate) - min(map(cost, plans)), "ms")
    for assumption in sorted(ASSUMPTIONS):
        blocked = [i for i, q in enumerate(QUESTIONS, 1) if not routes(q, withheld | {assumption})]
        print(f"Without '{assumption}' no plan covers question(s) {blocked}")


if __name__ == "__main__":
    main()
