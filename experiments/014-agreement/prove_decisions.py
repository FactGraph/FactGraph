"""Rebuild the problems in Python, then check the exported groups and verdicts in Lean."""

import argparse
import json
from itertools import product
import os
from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
TARGET = Path(os.environ.get("CARGO_TARGET_DIR", ROOT / "target")) / "release/examples"
TOOLS = {"agreement": 17, "clocks": 4, "chair": 4}


def distinct(pairs):
    if len(dict(pairs)) != len(pairs):
        raise ValueError("duplicate JSON key")
    return dict(pairs)


def town_inputs(index):
    """Derive required payments from the two net gains in credits."""
    strict = 8 <= index < 16
    terms = [] if index == 16 else ["Both towns require a positive gain" if strict
                                   else "Both towns accept breaking even"]
    views = [["Building costs twelve credits", *terms,
              f"North values the project at {a}", f"South values the project at {16-a}"]
             for a in (5, 8, 11)]
    offers = {}
    for t in range(0, 25, 1 if index == 16 or index % 8 >= 4 else 2):
        price = t / 2
        name = f"Both accept North paying {price:g} and South paying {12-price:g}"
        gains = [min(a - price, 16 - a - (12 - price)) for a in (5, 8, 11)]
        offers[name] = ["open" if not terms else
                        "supported" if (g > 0 if strict else g >= 0) else "refuted" for g in gains]
    instruments = [
        ("no test", [["no reading"]] * 3),
        ("meter", [["S"], ["S", "N"], ["N"]]),
        ("assessment", [["south benefits more"], ["equal"], ["north benefits more"]]),
        ("meter", [["S", "blank"], ["S", "N", "blank"], ["N", "blank"]]),
    ]
    return views, offers, *instruments[1 if index == 16 else index % 4]


def clock_inputs(limit):
    """The four UTC histories in the clock note, in minutes after 13:00."""
    times = [(4, 30), (4, 90), (64, 30), (64, 90)]
    fields = [("Van +13", "Van +12"), ("Bell +13", "Bell +12"),
              ("Same offsets", "Different offsets")]
    views, replies = [], []
    for a, b in times:
        truth = (a // 60, b // 60, int(a // 60 != b // 60))
        views.append(["These entries faithfully time the two events on the same local date",
                      "Both clocks followed Auckland civil time that day (+13 or +12)",
                      *(pair[bit] for pair, bit in zip(fields, truth))])
        replies.append(["".join(row) for row in product("01?", repeat=3)
                        if sum(r == "?" or r == str(x) for r, x in zip(row, truth)) >= 3 - limit])

    def status(ok):
        return "supported" if ok else "refuted"

    offers = {"Assert " + tag: [status(tag in view) for view in views]
              for pair in fields for tag in pair}
    offers["The van arrived before the bell"] = [status(a < b) for a, b in times]
    offers["The bell rang before the van"] = [status(b < a) for a, b in times]
    return views, offers, f"Up to {limit} wrong reports", replies


def verify_inputs(name, index, d):
    if name == "chair":
        sys.path.insert(0, str(ROOT / "experiments/021-counts"))
        try:
            from positions import expected_inputs
        finally:
            sys.path.pop(0)
        expected = expected_inputs(index)
    else:
        views, offers, question, replies = (town_inputs if name == "agreement" else clock_inputs)(index)
        expected = views, offers, [(question, replies)]
    questions = [(q["name"], q["replies"]) for q in d["questions"]]
    if (d["views"], d["offers"], questions) != expected:
        raise ValueError(f"wrong inputs for {name} report {index}")


def checked_rows(d):
    n = len(d["views"])
    if not 1 <= n <= 16 or not 1 <= len(d["offers"]) <= 25 or len(d["questions"]) > 20:
        raise ValueError("unexpected example size")
    for row in d["offers"].values():
        if not isinstance(row, list) or len(row) != n or not all(
                s in ("supported", "refuted", "open") for s in row):
            raise ValueError("invalid offer row")

    # For each possible label, list the states that allow it. Labels and
    # claim names never enter Lean. Only bounded integer indices do.
    questions = []
    for q in d["questions"]:
        if q["views"] != d["views"] or len(q["replies"]) != n:
            raise ValueError("misaligned replies")
        cells = {}
        for i, replies in enumerate(q["replies"]):
            if not isinstance(replies, list) or not replies or not all(
                    isinstance(r, str) and r for r in replies):
                raise ValueError("invalid reply row")
            for r in set(replies):
                cells.setdefault(r, []).append(i)
        questions.append(dict(sorted(cells.items())))
    return n, questions


def groups(rows, n, questions):
    result = []
    for row in rows:
        states = row["states"]
        if not isinstance(states, list) or not states or not all(
                type(i) is int and 0 <= i < n for i in states):
            raise ValueError("invalid state number")
        if sorted(set(states)) != states or states in result:
            raise ValueError("repeated or unordered states")
        expected = [i for i, q in enumerate(questions)
                    if not any(set(states) <= set(cell) for cell in q.values())]
        if not all(type(i) is int for i in row["separated_by"]) or expected != row["separated_by"]:
            raise ValueError("wrong separating questions")
        result.append(states)
    return result


def replay(d, n, questions):
    """A tuple can keep more states than the group that produced it."""
    replies = d["counterexample"]
    if d["coverage"] == "covered":
        if replies is not None:
            raise ValueError("unexpected counterexample")
        return
    if not isinstance(replies, list) or len(replies) != len(questions):
        raise ValueError("missing counterexample")
    remaining = set(range(n))
    for reply, q in zip(replies, questions):
        remaining.intersection_update(q.get(reply, []))
    if not remaining:
        raise ValueError("unlisted tuple")
    choices = [{row[i] for i in remaining} for row in d["offers"].values()]
    if {"supported"} in choices:
        raise ValueError("one offer works on the proposed counterexample")
    expected = "blocked" if all("refuted" in s for s in choices) else "unresolved"
    if d["coverage"] != expected:
        raise ValueError("counterexample and verdict disagree")


def examples(d):
    n, questions = checked_rows(d)
    replay(d, n, questions)
    cells = [list(q.values()) for q in questions]
    tests = (("gaps", ("open", "refuted"), d["coverage"] == "covered"),
             ("vetoes", ("refuted",), d["coverage"] != "blocked"))
    for key, exclusions, answer in tests:
        failures = [[i for i, status in enumerate(offer) if status in exclusions]
                    for offer in d["offers"].values()]
        listed = groups(d[key], n, questions)
        yield f"""Decisions.Correct {n} {cells} {failures} {listed} {str(answer).lower()} :=
  Decisions.sound _ _ _ _ _ (by decide +kernel)
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--emit", action="store_true", help="print the source without proving it")
    args = parser.parse_args()
    source = [(ROOT / "proof" / f"{name}.lean").read_text() for name in ("Cuts", "Decisions")]
    source.append("set_option maxHeartbeats 1000000")
    instances = set()
    for name, count in TOOLS.items():
        binary = Path(os.environ.get("FACTGRAPH_" + name.upper(), TARGET / name))
        data = subprocess.check_output([binary.resolve(), "--decisions"])
        reports = json.loads(data, object_pairs_hook=distinct)
        if not isinstance(reports, list) or len(reports) != count:
            raise ValueError(f"expected {count} reports from {name}")
        for i, report in enumerate(reports):
            verify_inputs(name, i, report)
            for key, statement in zip(("gaps", "vetoes"), examples(report), strict=True):
                label = f"{name}_{i}_{key}"
                instances.add(label)
                source.append(f"theorem {label} : {statement}\n#print axioms {label}")
    code = "\n\n".join(source)
    if args.emit:
        print(code)
        return
    proc = subprocess.run(["lean", "-DwarningAsError=true", "--stdin"],
                          cwd=ROOT / "experiments/004-cyrus", input=code, text=True,
                          stdout=subprocess.PIPE)
    if proc.returncode:
        print(proc.stdout, end="")
    proc.check_returncode()
    audit = re.findall(r"'([^']+)' depends on axioms: \[([^\]]*)\]", proc.stdout)
    expected = {"Cuts.dual_sound", "Cuts.exact_cuts", "Cuts.minimum_sound",
                "Decisions.shared_iff", "Decisions.guarantee", "Decisions.sound"}
    if {name for name, _ in audit} != expected | instances:
        raise ValueError("incomplete axiom report")
    for name, axioms in audit:
        if not set(axioms.split(", ")) <= {"propext", "Classical.choice", "Quot.sound"}:
            raise ValueError(f"unexpected axiom in {name}")
    print(f"Checked {len(audit)} axiom reports, including {len(instances)} instances.")
    print(f"Checked both lists and the coverage verdict in {sum(TOOLS.values())} decision reports.")


if __name__ == "__main__":
    main()
