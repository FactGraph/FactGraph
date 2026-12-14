"""Ask Lean to check the actual endpoints *and* the accompanying tables.

The mapping from each named condition to a proposition is deliberately
explicit. Only bounded natural-number literals from JSON enter Lean syntax.
Run from any directory after fetching the mathlib cache (make proof-judges).
"""

import json
from pathlib import Path
import re
import subprocess

HERE = Path(__file__).resolve().parent
PROOFS = HERE.parents[1] / "proof"
PROJECT = HERE.parent / "004-cyrus"
CASES = [
    ([], "fun _ : Table => True", "margins_only"),
    (["scores"], "Scores", "scores_only"),
    (["indicators"], "Indicators", "indicators_only"),
    (["scores", "indicators"], "fun t => Scores t ∧ Indicators t", "both_tests"),
    (["independent"], "Independent", "independent_verdicts"),
]
EXPECTED = {"outcomes": ["against", "draw", "for"],
            "weights": [80, 40, 280], "scores": [-1, 0, 1]}


def require(ok, message):
    if not ok:
        raise ValueError(message)


def distinct(pairs):
    obj = dict(pairs)
    require(len(obj) == len(pairs), "repeated field")
    return obj


def natural(n):
    require(type(n) is int and 0 <= n <= 400, "expected a count from 0 to 400")
    return str(n)


def table(t):
    require(type(t) is list and len(t) == 3 and
            all(type(row) is list and len(row) == 3 for row in t), "expected 3 by 3 cells")
    return "⟨" + ", ".join(natural(x) for row in t for x in row) + "⟩"


def obligations(forecast, output):
    require(json.dumps(forecast, sort_keys=True) == json.dumps(EXPECTED, sort_keys=True),
            "this proof is about one particular forecast")
    require(set(output) == {"per", "score_sum_per_judge", "rows"} and
            natural(output["per"]) == "400" and natural(output["score_sum_per_judge"]) == "200",
            "wrong denominator or expectation")
    require(len(output["rows"]) == len(CASES), "wrong number of cases")
    yield "open Judges"
    total = natural(output["score_sum_per_judge"])
    yield (f"theorem receipt_mean (t : Table) (h : Valid t) :\n"
           f"  t.fa + t.fd + t.ff - (t.aa + t.ad + t.af) = {total} ∧\n"
           f"  t.af + t.df + t.ff - (t.aa + t.da + t.fa) = {total} := fixed_mean t h\n"
           "#print axioms receipt_mean")
    for row, (conditions, predicate, theorem) in zip(output["rows"], CASES):
        require(set(row) == {"requires", "both", "negative"} and row["requires"] == conditions,
                f"wrong conditions for {theorem}")
        counts = []
        for key, event in [("both", "Table.aa"), ("negative", "negative")]:
            require(set(row[key]) == {"lower", "upper"}, "missing or unexpected bound")
            for side in ["lower", "upper"]:
                end = row[key][side]
                require(set(end) == {"count", "table"}, "bad endpoint")
                count = natural(end["count"])
                counts.append(count)
                name = f"receipt_{theorem}_{key}_{side}"
                yield (f"theorem {name} : let t : Table := {table(end['table'])}\n"
                       f"          Valid t ∧ ({predicate}) t ∧ {event} t = {count} := by\n"
                       "  norm_num [Valid, Scores, Indicators, Independent, negative]\n"
                       f"#print axioms {name}")
        yield (f"theorem receipt_{theorem} : Sharp ({predicate}) {' '.join(counts)} := {theorem}\n"
               f"#print axioms receipt_{theorem}")


def check_lean(source, expected):
    checked = subprocess.run(["lake", "env", "lean", "-DwarningAsError=true", "--stdin"],
                             text=True, cwd=PROJECT, input=source, stdout=subprocess.PIPE)
    print(checked.stdout, end="")
    checked.check_returncode()
    # Reject an incomplete audit and any unexpected dependency (including sorryAx).
    found = set()
    for name, dependencies in re.findall(r"'([^']+)' depends on axioms: \[([^\]]*)\]",
                                         checked.stdout):
        require(set(dependencies.split(", ")) <= {"propext", "Classical.choice", "Quot.sound"},
                f"unexpected axiom in {name}")
        found.add(name)
    require(found == expected, f"axiom audit differs: {found ^ expected}")


def main():
    data = [json.loads((HERE / name).read_bytes(), object_pairs_hook=distinct)
            for name in ("forecast.json", "bounds.json")]
    examples = "\n\n".join(obligations(*data))
    source = (PROOFS / "Judges.lean").read_text(encoding="utf-8")
    theorems = [name for _, _, name in CASES] + [
        "fixed_mean", "visible_diagonal", "scores_identity", "draws_determine_loss", "draw_threshold"]
    theorems += ["for_determines_loss", "released_count", "indicators_recover", "scores_recover",
                 "hidden_denominator", "either_recovers", "boundary_pinch"]
    generated = {"receipt_mean"}
    for _, _, name in CASES:
        generated.add(f"receipt_{name}")
        generated.update(f"receipt_{name}_{event}_{end}"
                         for event in ("both", "negative") for end in ("lower", "upper"))
    check_lean(source + "\n" + examples + "\n", {"Judges." + name for name in theorems} | generated)
    check_lean((PROOFS / "Threshold.lean").read_text(encoding="utf-8"), {"Threshold.interior"})
    print("Lean checked five sharp ranges per event, 20 witnesses, the hidden totals and the threshold theorem.")


if __name__ == "__main__":
    main()
