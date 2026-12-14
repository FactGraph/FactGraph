"""Check the lower bounds and the selections that attain them in Lean."""

import argparse
from functools import reduce
import operator
from pathlib import Path
import re
import subprocess

from disclosure import (ACCEPT, ALL, COLUMNS, DEAL, NINE, TEN, ELEVEN, FIFTEEN, PARTIES,
                        counterexample, exact, exposed, read, require)

ROOT = Path(__file__).resolve().parents[2]
# For each delegation, the least number of replies, least exposure at
# that number and least exposure with no limit on the number of replies.
FLOORS = [(2, 30, 24), (2, 30, 30), (3, 36, 36), (2, 36, 27)]


def mask(rows):
    return sum(1 << (i - 1) for i in rows)


def row(weights):
    return [(list(COLUMNS).index(q), a) for q, a in weights.items()]


def changes(party, questions):
    """One or more compatible lists. Every draft free to change under
    the swap test differs from the original in at least one list."""
    groups = {}
    for i in sorted(ALL):
        pattern = tuple(q for q in questions if i in COLUMNS[q])
        groups.setdefault(pattern, set()).add(i)
    flips = []
    for pattern, group in groups.items():
        if not pattern:
            flips.append(group)
            continue
        yes, no = sorted(group & ACCEPT[party]), sorted(group - ACCEPT[party])
        if not yes or not no:
            continue
        small, large = sorted((yes, no), key=len)
        for k in range(0, len(large), len(small)):
            part = large[k:k+len(small)]
            flips.append(set(part + small[:len(part)]))
    return [mask(ACCEPT[party] ^ flip) for flip in flips]


def generate(records):
    proof = ROOT / "proof"
    src = [(proof / name).read_text() for name in ("Cuts.lean", "Disclosure.lean")]
    require(set(records) == set(PARTIES), "expected the four delegations")
    positions = [mask(ACCEPT[p]) for p in PARTIES]
    require(len(ALL) == 54 and len(COLUMNS) == 13, "unexpected menu")
    src += ["open Disclosure", "set_option maxRecDepth 8192",
            "set_option maxHeartbeats 20000000",
            f"def menu : Survey := ⟨{len(ALL)}, {list(map(mask, COLUMNS.values()))}⟩"]
    for i, (party, pos, (cost, few, any_n)) in enumerate(zip(PARTIES, positions, FLOORS, strict=True)):
        right = reduce(operator.and_, positions[:i] + positions[i+1:])
        alternatives = []
        for flip in records[party]["flip"]:
            counterexample(party, flip)
            alternatives.append(mask(ACCEPT[party] ^ set(flip)))
        ws = records[party]["weights"]
        for w in ws:
            exposed(party, w)
        src += [
            f"def changes{i} : List Nat := {alternatives}",
            f"def weights{i} : List Weights := {list(map(row, ws))}",
            f"theorem floor{i} : Bound menu {pos} {right} {cost} {few} {any_n} :=",
            f"  lower _ _ _ changes{i} weights{i} _ _ _ (by decide +kernel)",
            f"#print axioms floor{i}",
        ]
    src += [f"def profile : Lists := ⟨{', '.join(map(str, positions))}⟩",
            "theorem necessary : Bounds menu profile := combine _ _ floor0 floor1 floor2 floor3",
            "#print axioms necessary"]
    for selection in (NINE, TEN, ELEVEN, FIFTEEN):
        k = sum(map(len, selection.values()))
        n = sum(exact(p, selection[p]) for p in PARTIES)
        deal = DEAL - 1  # file labels start at one, mask indices at zero
        used = []
        proofs = []
        for p in PARTIES:
            w = selection[p]
            used.append(f"keys {row(w)}")
            proofs.append(f"  (exact_answers menu {mask(ACCEPT[p])} {deal} {exact(p, w)} {row(w)} {changes(p, w)} "
                          "(by decide +kernel))")
        src += [
            f"def asked{k} : Questions := ⟨{', '.join(used)}⟩",
            f"theorem selection{k} : Example menu profile asked{k} {deal} {k} {n} :=",
            f"  example_of_exact menu profile asked{k} {deal} {k} _ _ _ _",
            *proofs, "  (by decide +kernel)", f"#print axioms selection{k}",
        ]
    return "\n".join(src) + "\n"


def check(code):
    proc = subprocess.run(["lean", "-DwarningAsError=true", "--stdin"],
                          cwd=ROOT / "experiments/004-cyrus", input=code,
                          text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    if proc.returncode:
        print(proc.stdout)
        proc.check_returncode()
    audit = re.findall(r"^'([^']+)' depends on axioms: \[([^\]\n]+)\]$", proc.stdout, re.MULTILINE)
    expected = {
        "Cuts.dual_sound", "Cuts.exact_cuts", "Cuts.minimum_sound", "Disclosure.fixes",
        "Disclosure.lower", "Disclosure.combine", "Disclosure.exact_answers",
        "Disclosure.example_of_exact", "floor0", "floor1", "floor2", "floor3",
        "necessary", "selection9", "selection10", "selection11", "selection15",
    }
    require(len(audit) == len(expected) and {name for name, _ in audit} == expected,
            "incomplete axiom report")
    for name, axioms in audit:
        require(set(axioms.split(", ")) <= {"propext", "Classical.choice", "Quot.sound"},
                f"unexpected axiom in {name}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--emit", action="store_true", help="print Lean source without checking it")
    args = parser.parse_args()
    code = generate(read())
    if args.emit:
        print(code)
        return
    check(code)
    print("Verified the minimum of nine replies and the bounds of 132, 123 and 117 positions.")
    print("Verified selections of 9, 10, 11 and 15 replies against the same menu and lists.")


if __name__ == "__main__":
    main()
