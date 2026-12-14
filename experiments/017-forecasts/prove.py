"""Check the Rust example's list of stories against the predicate in Forecasts.lean."""

import argparse
import json
import os
from pathlib import Path
import re
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
TARGET = Path(os.environ.get("CARGO_TARGET_DIR", ROOT / "target"))
EXAMPLE = Path(os.environ.get("FACTGRAPH_FORECASTS", TARGET / "release/examples/forecasts"))
COLUMNS = ["Wire report", "Herald report", "Courier report", "guard's account is reliable",
           "gate log entry at 21:04", "gate clock shows UTC", "van entered before the alarm"]


def distinct(pairs):
    if len(dict(pairs)) != len(pairs):
        raise ValueError("repeated JSON key")
    return dict(pairs)


def bridge(report):
    if report["columns"] != COLUMNS or report["rates"] != [0.9, 0.9, 0.9, 0.6, 0.7]:
        raise ValueError("the proof assumes a particular column order and five fixed rates")
    rows = report["stories"]
    if not isinstance(rows, list) or not all(
            isinstance(row, list) and len(row) == 7 and all(type(x) is bool for x in row)
            for row in rows):
        raise ValueError("expected seven flags per story")
    if len(rows) != len(set(map(tuple, rows))) or len(rows) > 128:
        raise ValueError("duplicate story")
    # Only arrays of Boolean literals can enter Lean.
    return f"""
namespace Depot
def exported : List (List Bool) := {json.dumps(rows)}

theorem stories : ∀ a b c g l u e : Bool,
    allowed ⟨a,b,c,g,l,u,e⟩ = exported.contains [a,b,c,g,l,u,e] := by
  decide +kernel
example : exported.length = 75 := by decide
end Depot
"""


def check(source):
    proc = subprocess.run(["lake", "env", "lean", "-DwarningAsError=true", "--stdin"],
                          text=True, input=source, cwd=HERE.parent / "004-cyrus",
                          stdout=subprocess.PIPE)
    print(proc.stdout, end="")
    proc.check_returncode()
    audit = re.findall(r"'([^']+)' depends on axioms: \[([^\]]*)\]", proc.stdout)
    expected = ["necessary", "attain", "exact_region", "limits", "conditional",
                "jump", "joint", "at_limit"]
    if {n for n, _ in audit} != {"Depot." + k for k in expected}:
        raise ValueError("incomplete axiom report")
    for name, axioms in audit:
        if not set(axioms.split(", ")) <= {"propext", "Classical.choice", "Quot.sound"}:
            raise ValueError(f"unexpected axiom in {name}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--emit", action="store_true", help="print the source without checking it")
    args = parser.parse_args()
    result = json.loads(subprocess.check_output([EXAMPLE.resolve(), "--json"]),
                        object_pairs_hook=distinct)
    proof = (ROOT / "proof/Forecasts.lean").read_text(encoding="utf-8") + bridge(result)
    if args.emit:
        print(proof, end="")
    else:
        check(proof)
        print("Checked the depot's 128 assignments and the two forecast regions.")
