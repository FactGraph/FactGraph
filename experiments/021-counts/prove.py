"""Certify that the Rust example used all and only the possible lists for Arden."""

import argparse
import json
import os
from pathlib import Path
import re
import subprocess

from positions import COUNTS, MENU, SLOTS, TOTAL

ROOT = Path(__file__).resolve().parents[2]


def require(ok, message):
    if not ok:
        raise ValueError(message)


def distinct(pairs):
    require(len(dict(pairs)) == len(pairs), "duplicate JSON key")
    return dict(pairs)


def read_example():
    target = Path(os.environ.get("CARGO_TARGET_DIR", ROOT / "target"))
    binary = Path(os.getenv("FACTGRAPH_CHAIR", target / "release/examples/chair"))
    return json.loads(subprocess.check_output([binary.resolve(), "--json"]), object_pairs_hook=distinct)


def rows():
    # List each menu index once per count it contributes to.
    result = [(list(range(len(MENU))), TOTAL)]
    for col, key in enumerate(SLOTS):
        for value, count in COUNTS[key].items():
            result.append(([i for i, d in enumerate(MENU) if d[col] == value], count))
    return result


def encode(lists):
    """Only menu indices can reach Lean. Off-menu and repeated drafts are errors."""
    require(len(MENU) == len(set(MENU)) == 54, "bad menu")
    masks = []
    for record in lists:
        require(type(record) is list and all(type(d) is list for d in record), "bad draft list")
        indices = [MENU.index(tuple(d)) for d in record]
        require(len(indices) == len(set(indices)), "repeated draft")
        masks.append(sum(1 << i for i in indices))
    require(len(masks) == len(set(masks)), "repeated list")
    return masks


def tree(rules, masks):
    """At each fork try a draft in a row close to a lower or upper limit."""
    entries = [(sum(1 << i for i in line), n) for line, n in rules]

    def grow(yes, free):
        if not free and yes in masks:
            return f"(.found {masks.index(yes)})"
        best = len(MENU) + 1
        branch = 0
        for j, (line, wanted) in enumerate(entries):
            remaining = wanted - (line & yes).bit_count()
            possible = line & free
            slack = possible.bit_count() - remaining
            if remaining < 0 or slack < 0:
                return f"(.impossible {j} {'true' if remaining < 0 else 'false'})"
            if possible and min(remaining, slack) < best:
                best = min(remaining, slack)
                branch = possible & -possible
        require(branch, f"missing compatible list {yes}")
        left = grow(yes, free ^ branch)
        right = grow(yes | branch, free ^ branch)
        return f"(.split {branch.bit_length()-1} {left}\n{right})"

    return grow(0, (1 << len(MENU)) - 1)


def generate(lists):
    rules = rows()
    masks = encode(lists)
    code = (ROOT / "proof/Counts.lean").read_text(encoding="utf-8")
    return code + f"""
open Counts
set_option maxRecDepth 4096
set_option maxHeartbeats 4000000
def replies : List Row := {rules}
def supplied : List Nat := {masks}
def branches : Tree := {tree(rules, masks)}
theorem arden (p : Nat → Bool) : Fits replies p ↔ Listed {len(MENU)} supplied p :=
  exact_lists _ _ _ branches (by decide +kernel) p

#print axioms arden
"""


def check(code):
    proc = subprocess.run(["lean", "-DwarningAsError=true", "--stdin"],
                          cwd=ROOT / "experiments/004-cyrus", input=code,
                          text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    if proc.returncode:
        print(proc.stdout)
        proc.check_returncode()
    audit = re.findall(r"^'([^']+)' depends on axioms: \[([^\]\n]+)\]$", proc.stdout, re.MULTILINE)
    expected = {"Counts.complete", "Counts.exact_lists", "arden"}
    require(len(audit) == len(expected) and {name for name, _ in audit} == expected,
            "incomplete axiom report")
    for name, axioms in audit:
        require(set(axioms.split(", ")) <= {"propext", "Classical.choice", "Quot.sound"},
                f"unexpected axiom in {name}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--emit", action="store_true", help="print Lean source without checking it")
    args = parser.parse_args()
    lists = read_example()["lists"]
    code = generate(lists)
    if args.emit:
        print(code)
        return
    check(code)
    print(f"Checked all {len(lists)} lists for Arden against the counts on {len(MENU)} drafts.")


if __name__ == "__main__":
    main()
