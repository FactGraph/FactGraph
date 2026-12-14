"""Test whether factual questions resolve the eight hypothetical relocation cases."""
import csv
from itertools import product
from pathlib import Path
from runpy import run_path

here = Path(__file__).resolve().parent
reference = here.parents[2] / "experiments/028-adaptive/oracle.py"
evaluate = run_path(str(reference))["evaluate"]


def check(policies, ask_policy=False):
    """Test both options over all (policy, case) combinations left possible."""
    worlds = [(model, h, s, l, verdict)
              for model, verdicts in policies.items()
              for (h, s, l), verdict in zip(product("01", repeat=3), verdicts, strict=True)]
    statuses = {"?": "open", "Y": "supported", "N": "refuted"}
    offers = {
        "grant": [statuses[w[-1]] for w in worlds],
        "withhold": [statuses[{"Y": "N", "N": "Y", "?": "?"}[w[-1]]] for w in worlds],
    }
    questions = [{"cost": 1, "replies": [[w[i]] for w in worlds]}
                 for i in range(0 if ask_policy else 1, 4)]
    return evaluate(dict(offers=offers, questions=questions))


if __name__ == "__main__":
    with (here / "cases.csv").open(encoding="utf-8") as f:
        rows = {r["model"]: r["cases"] for r in csv.DictReader(f)}
    assert check({"control": "NNNNYNYN"})["fixed"] == 2
    assert check({"control": "NNNNNNYN"})["fixed"] == 3
    assert check({"control": "????????"})["coverage"] == "unresolved"
    assert check({"one": "NNNNYNYN", "two": "NNNNNNYN"})["coverage"] == "blocked"
    for name, values in rows.items():
        print(name, values, check({name: values}))
    print("Fact questions only", check(rows))
    print("If one rule can also be selected", check(rows, ask_policy=True))
    for i, scenario in enumerate(product("01", repeat=3)):
        if len({v[i] for v in rows.values()}) > 1:
            print("".join(scenario), {m: v[i] for m, v in rows.items()})
