"""Check the compiled Rust example's cut lists against layouts.json in Lean.

Run from the root after 'cargo build --locked --release --example shared'.
Pass --emit to see the whole proof instead of running Lean.
"""

import argparse
import json
import os
from pathlib import Path
import re
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
TARGET = Path(os.environ.get("CARGO_TARGET_DIR", ROOT / "target"))
EXAMPLE = Path(os.environ.get("FACTGRAPH_SHARED", TARGET / "release/examples/shared"))
# Minimum files lost, number of cuts that small and total number listed.
EXPECTED = {"X": (4, 1, 82), "Y": (5, 20, 83), "U": (4, 2, 74), "V": (4, 2, 74)}
NAMES = tuple(EXPECTED)


def distinct(fields):
    result = dict(fields)
    if len(result) != len(fields):
        raise ValueError("duplicate JSON key")
    return result


def numbers(rows, *, paths=False):
    """Only lists of integers in [0, 11] enter the Lean declarations."""
    if not isinstance(rows, list) or len(rows) > 4096 or (paths and len(rows) != 12):
        raise ValueError("wrong family size")
    family = []
    for row in rows:
        if not isinstance(row, str) or not re.fullmatch("[A-L]{1,12}", row):
            raise ValueError("expected file names from A to L")
        if len(set(row)) != len(row) or (paths and len(row) != 3):
            raise ValueError("incorrect or duplicate file names")
        family.append(sorted(ord(c) - ord("A") for c in row))
    if len(set(map(tuple, family))) != len(family):
        raise ValueError("duplicate set")
    return family


def obligations(layouts, output):
    if set(layouts) != set(NAMES) or set(output["layouts"]) != set(NAMES):
        raise ValueError("expected four layouts")
    yield "set_option maxRecDepth 4000\nset_option maxHeartbeats 2000000"
    for key in NAMES:
        n, count, total = EXPECTED[key]
        paths = numbers(layouts[key], paths=True)
        cuts = numbers(output["layouts"][key]["minimal_cuts"])
        yield f"""def paths{key} : Cuts.Family := {paths}
def cuts{key} : Cuts.Family := {cuts}

theorem certified{key} : Cuts.verify (List.range 12) paths{key} cuts{key} = true :=
  by decide +kernel

theorem losses{key} (failed : Nat → Prop) :
    Cuts.Has failed cuts{key} ↔ Cuts.Lost paths{key} failed :=
  Cuts.dual_sound _ _ _ (Bool.and_eq_true _ _ ▸ certified{key}).1 failed

theorem minimal{key} (failed : Nat → Prop) :
    Cuts.Minimal paths{key} failed ↔ ∃ c ∈ cuts{key}, ∀ i, failed i ↔ i ∈ c :=
  Cuts.exact_cuts _ _ _ certified{key} failed

theorem minimum{key} : Cuts.Minimum paths{key} {n} :=
  Cuts.minimum_sound (List.range 12) paths{key} cuts{key} {n}
    certified{key} (by decide +kernel) (by decide +kernel)

example : cuts{key}.length = {total} ∧
    (cuts{key}.filter (fun c => c.length == {n})).length = {count} := by decide +kernel

#print axioms losses{key}
#print axioms minimal{key}
#print axioms minimum{key}"""


def controls():
    """Keep the complete data for X, then change the proposed answers."""
    return """
-- Delete one minimal cut. Try a near miss. Add a redundant superset.
-- Reuse another layout's answer. Finally just reorder the valid list.
example : Cuts.verify (List.range 12) pathsX (cutsX.drop 1) = false := by decide +kernel
example : Cuts.verify (List.range 12) pathsX ([0,4,5] :: cutsX.drop 1) = false := by decide +kernel
example : Cuts.verify (List.range 12) pathsX ([0,4,5,6,7] :: cutsX) = false := by decide +kernel
example : Cuts.verify (List.range 12) pathsX cutsY = false := by decide +kernel
example : Cuts.verify (List.range 12) pathsX cutsX.reverse = true := by decide +kernel
"""


def check_lean(source):
    proc = subprocess.run(
        ["lean", "-DwarningAsError=true", "--stdin"], text=True, input=source,
        stdout=subprocess.PIPE, cwd=HERE.parent / "004-cyrus",
    )
    print(proc.stdout, end="")
    proc.check_returncode()
    expected = {"Cuts.dual_sound", "Cuts.exact_cuts", "Cuts.minimum_sound"}
    expected.update(prefix + key for key in NAMES for prefix in ("losses", "minimal", "minimum"))
    seen = set()
    for name, axioms in re.findall(r"'([^']+)' depends on axioms: \[([^\]]*)\]", proc.stdout):
        if not set(axioms.split(", ")) <= {"propext", "Classical.choice", "Quot.sound"}:
            raise ValueError(f"unexpected axiom in {name}")
        seen.add(name)
    if expected != seen:
        raise ValueError(f"incomplete axiom check: {expected ^ seen}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--emit", action="store_true", help="print Lean source without checking it")
    args = parser.parse_args()
    layouts = json.loads((HERE / "layouts.json").read_bytes(), object_pairs_hook=distinct)
    raw = subprocess.check_output([EXAMPLE.resolve(), "--json"])
    report = json.loads(raw, object_pairs_hook=distinct)
    source = (ROOT / "proof/Cuts.lean").read_text(encoding="utf-8")
    source += "\n\n" + "\n\n".join(obligations(layouts, report)) + "\n"
    source += controls()
    if args.emit:
        print(source, end="")
    else:
        check_lean(source)
        print("Checked four Rust cut lists, four damaged lists and one reordered list.")


if __name__ == "__main__":
    main()
