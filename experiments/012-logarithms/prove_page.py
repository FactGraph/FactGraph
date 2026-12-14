"""Check page 91 against the shifted logarithms, given the readings in this copy.

Run 'make proof-tables' at the root. After building the release example
page91, use --emit to inspect the complete input to Lean.
"""

import argparse
import json
import os
from pathlib import Path
import re
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
PROOF = ROOT / "proof"
TARGET = Path(os.environ.get("CARGO_TARGET_DIR", ROOT / "target"))
EXAMPLE = Path(os.environ.get("FACTGRAPH_PAGE91", TARGET / "release/examples/page91"))
OBS = [
    "52922 ends in 6362", "52931 ends in 7101", "52942 ends in 8003",
    "52943 ends in 8086", "52944 ends in 8167", "52931 has a dot",
    "52942 has no dot", "The four gap bounds in Tables.lean",
]
# These constants correspond to the centres and mark rules in Page91.lean.
PAGE = {
    "scan": "https://archive.org/details/india.history.resource.37569/page/n112/mode/1up",
    "entries": [
        {"n": 52922, "ending": 6362, "dot": None, "offset": [172297, 172299]},
        {"n": 52931, "ending": 7101, "dot": True, "offset": [98447, 98449]},
        {"n": 52942, "ending": 8003, "dot": False, "offset": [8200, 8204]},
        {"n": 52943, "ending": 8086, "dot": None, "offset": [0, 0]},
        {"n": 52944, "ending": 8167, "dot": None, "offset": [-8204, -8200]},
    ],
}
ROUND = "The entries share the prefix 4.723 and use seven-place rounding"
DOTS = "A dot marks rounding up and an undotted ending rounds down or is exact"
ONE = "At most one of the five entries is wrong"
TWO = "At most two of the five entries are wrong"
VIEWS = [[ROUND, DOTS], [ROUND, DOTS, ONE], [ROUND, DOTS, TWO]]
QUERIES = {
    "clash": "The readings cannot all be correct",
    "wrong": "The reading 8086 at 52943 is not the correct ending",
    "digit": "The correct ending at 52943 is 8085",
    "undotted": "The correct entry at 52943 is 8085 without a dot",
}


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


def distinct(fields):
    result = dict(fields)
    require(len(result) == len(fields), "duplicate field")
    return result


def sets(rows, k, query, *, supports):
    """Fix the view. Only sorted lists of small integers enter the proof."""
    require(type(rows) is list and len(rows) <= 256, "expected observation sets")
    out = []
    for row in rows:
        require(type(row) is list and all(type(t) is str for t in row)
                and len(set(row)) == len(row) > 0, "empty set or repeated premise")
        ids = sorted(OBS.index(t) for t in row if t in OBS)
        conditions = set(row).difference(OBS)
        expected = set()
        if supports:
            require(7 in ids, "missing record of the gap bounds")
            expected.add(ROUND)
            if 5 in ids or 6 in ids:
                expected.add(DOTS)
            if query != "clash":
                require(k in (1, 2), "missing error limit")
                expected.add(VIEWS[k][-1])
        require(conditions == expected, "wrong assumptions or unknown leaf")
        out.append(ids)
    require(len(set(map(tuple, out))) == len(out), "duplicate set")
    return out


def obligations(page, exhibit, report):
    # Tie the human-readable reasons to the masks used by the offline page.
    # Distinguish JSON booleans from numbers in the input and mask checks.
    require(json.dumps(page, sort_keys=True) == json.dumps(PAGE, sort_keys=True),
            "this proof covers only the stated readings and gap bounds")
    require(json.dumps(exhibit["page"], sort_keys=True) == json.dumps(page, sort_keys=True),
            "rebuild the example after changing the readings")
    require(exhibit["claims"] == list(QUERIES.values()) and exhibit["evidence"] == OBS[:-1]
            and exhibit["fixed"] == OBS[-1], "unexpected claim or reading")
    require(report["views"] == exhibit["assumptions"] == VIEWS
            and len(report["snapshots"]) == len(exhibit["supports"]) == 3, "wrong views")
    yield "open Page91\nset_option maxHeartbeats 2000000"
    for k, snap in enumerate(report["snapshots"]):
        require(snap["view"] == VIEWS[k] and len(exhibit["supports"][k]) == 4, "wrong view")
        active = [r["name"] for r in snap["leaves"] if r["in"] is True]
        require(active == VIEWS[k] + OBS, "changed evidence")
        kinds = {r["name"]: r["kind"] for r in snap["leaves"]}
        require(kinds == {**dict.fromkeys(OBS, "observation"),
                          **dict.fromkeys([ROUND, DOTS, ONE, TWO], "assumption")},
                "changed kind of evidence")
        claims = distinct([(r["name"], r) for r in snap["claims"]])
        for j, (q, label) in enumerate(QUERIES.items()):
            row = claims[label]
            paths = sets(row["support"], k, q, supports=True)
            cuts = sets(row["cuts"], k, q, supports=False)
            require(row["status"] == ("supported" if paths else "open"), "wrong status")
            masks = sorted(sum(1 << i for i in p if i != 7) for p in paths)
            require(json.dumps(masks) == json.dumps(exhibit["supports"][k][j]), "different masks")
            name = f"page_{q}_{k}"
            yield f"""theorem {name} : Certified .{q} {k} {paths} {cuts} :=
  sound _ _ _ _ (by decide +kernel)
#print axioms {name}"""


def source(page, exhibit, report):
    # Inline the two local modules so the receipt can be checked as one
    # Lean file with Mathlib and without Rust or Python.
    tables = (PROOF / "Tables.lean").read_text(encoding="utf-8")
    cuts = (PROOF / "Cuts.lean").read_text(encoding="utf-8")
    proof = (PROOF / "Page91.lean").read_text(encoding="utf-8")
    imports = "import Tables\nimport Cuts\n"
    require(proof.startswith(imports) and cuts.startswith("import Std\n"), "unexpected imports")
    return "\n\n".join(["import Std", tables, cuts.removeprefix("import Std\n"),
                        proof.removeprefix(imports), *obligations(page, exhibit, report)]) + "\n"


def check_axioms(output):
    wanted = {"Page91.fits", "Page91.sound", "Page91.prediction", "Page91.coarse"}
    wanted.add("Page91.without22")
    wanted.update(f"page_{q}_{k}" for q in QUERIES for k in range(3))
    for name, deps in re.findall(r"'([^']+)' depends on axioms: \[([^\]]*)\]", output):
        require(set(deps.split(", ")) <= {"propext", "Classical.choice", "Quot.sound"},
                f"unexpected axiom for {name}")
        wanted.discard(name)
    require(not wanted, f"missing axiom checks {sorted(wanted)}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--emit", action="store_true", help="print Lean source without checking it")
    args = parser.parse_args()

    def export(flag):
        data = subprocess.check_output([EXAMPLE.resolve(), flag])
        return json.loads(data, object_pairs_hook=distinct)

    page = json.loads((HERE / "readings.json").read_bytes(), object_pairs_hook=distinct)
    full = source(page, export("--json"), export("--reasons"))
    if args.emit:
        print(full, end="")
        return
    checked = subprocess.run(["lake", "env", "lean", "-DwarningAsError=true", "--stdin"],
                             text=True, cwd=HERE.parent / "004-cyrus", input=full,
                             stdout=subprocess.PIPE)
    print(checked.stdout, end="")
    checked.check_returncode()
    check_axioms(checked.stdout)
    print("Checked four answers under three policies for every subset of seven readings.")


if __name__ == "__main__":
    main()
