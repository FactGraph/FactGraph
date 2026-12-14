"""Compare the proposals with each other and the general stocktake call."""

import argparse
from datetime import date
from itertools import combinations
import json
import os
from pathlib import Path
import re
import subprocess


HERE = Path(__file__).resolve().parent
GRAPH = HERE / "options.graph"
KEEP = {i: f"keep Option {i}" for i in range(1, 5)}
KEEP[4] += " (No text)"

# Each row names a feature of the 19 November block and the options that include it.
FEATURES = {
    "a request for Party views via the portal": {1, 2, 3},
    "a 28 February deadline and a request that the secretariat submit the views": {2, 3},
    "a KCI synthesis report by 28 February": {1, 2},
    "a role for all forum and KCI products as possible inputs": {1, 2},
    "the verb “serve” without “may” for all forum and KCI products": {1},
    "a 31 January deadline with a secretariat synthesis and cross-border analysis": {1},
}
JAN, FEB = date(2027, 1, 31), date(2027, 2, 28)
DEADLINES = {1: JAN, 2: FEB, 3: FEB, 4: None}
PROPOSAL_DATE = FEB

DRAFT = "19 Nov draft RM_DT_cop313"
PROPOSAL = "21 Nov proposal L.12/L.5/L.21"
DECISION = "2018 decision 19/CMA.1"
JULY = "July guiding questions"
CALL = "GST2 call"
BULLETIN = "Closing report on response measures"
RELY = "Rely on the closing report for the outcome"
BASIS = (DRAFT, PROPOSAL, DECISION, JULY, CALL, BULLETIN, RELY)
TOPIC = "A voluntary Party answer about these effects is on topic"
GENERAL = "The general call covers that answer by 28 February 2027 for the June dialogue"
ADOPTED = "The Parties adopted the 21 November response measures proposal at COP31"
TIMING = "A paper ready by 31 January 2027 meets the timing in all four proposed invitations for Party views"


def common(kept):
    """Intersection over a nonempty selection. An empty selection warrants nothing."""
    return [name for name, owners in FEATURES.items() if kept and kept <= owners]


def ready_by(kept):
    """Latest common date in the retained invitations, if each option has one."""
    dates = [DEADLINES[i] for i in kept]
    return min(dates) if dates and None not in dates else None


def expected(kept, basis):
    def support(condition):
        return "Supported" if condition else "Open"

    both = DRAFT in basis and PROPOSAL in basis
    outcome = BULLETIN in basis and RELY in basis
    relevant = DECISION in basis or JULY in basis
    result = {
        "The proposal changes both the main verb and the modal in Option 2": support(both),
        "The proposal drops the IPCC sentence in paragraph 5 of the draft": support(both),
        TIMING: support(both and JAN <= min(ready_by({1, 2, 3}), PROPOSAL_DATE)),
        "Voluntary Party submissions are among the sources for the stocktake": support(DECISION in basis),
        "The stocktake may consider efforts to address these social and economic effects": support(DECISION in basis),
        "Question 26 asks Parties for evidence about these effects": support(JULY in basis),
        TOPIC: support(relevant),
        GENERAL: support(relevant and CALL in basis),
        ADOPTED: "Refuted" if outcome else "Open",
        "The 21 November response measures proposal failed at COP31": support(outcome),
        "Every Party consented to the activities listed in both drafts": "Open",
        "A particular submission will be used in June": "Open",
    }
    for feature, owners in FEATURES.items():
        result["A retained option includes " + feature] = support(DRAFT in basis and kept & owners)
        result["A retained option omits " + feature] = support(DRAFT in basis and kept - owners)
    return result


def find_runner(explicit=None):
    configured = explicit or os.getenv("FACTGRAPH_REHEARSAL_GRAPH")
    if configured:
        return Path(configured).resolve(strict=True)
    target = Path(os.getenv("CARGO_TARGET_DIR", HERE.parents[2] / "target"))
    for profile in ("release", "debug"):
        path = target / profile / "examples/rehearsal_graph"
        if path.is_file():
            return path.resolve()
    raise FileNotFoundError("Run cargo build --locked --release --example rehearsal_graph")


def read(runner, kept, basis):
    cmd = [runner, GRAPH]
    for i, name in KEEP.items():
        if i not in kept:
            cmd += ["--without", name]
    for leaf in BASIS:
        if leaf not in basis:
            cmd += ["--without", leaf]
    text = subprocess.check_output(cmd, text=True)
    if len(cmd) > 2:
        text = text.split("\nWithout: ", 1)[1].split("\nChanged: ", 1)[0]
    rows = re.findall(r"^  \[(\w+)\] (.+)$", text, re.MULTILINE)
    return {name: status for status, name in rows}


def subsets(keys):
    for size in range(len(keys) + 1):
        for group in combinations(keys, size):
            yield set(group)


def verify(runner):
    checked = 0
    for kept in subsets(KEEP):
        for basis in subsets(BASIS):
            actual = read(runner, kept, basis)
            wanted = expected(kept, basis)
            if actual != wanted:
                diff = actual.items() ^ wanted.items()
                raise ValueError(f"Check {kept}, {basis}, differences {diff}")
            shared = [
                f for f in FEATURES
                if actual["A retained option includes " + f] == "Supported"
                and actual["A retained option omits " + f] == "Open"
            ]
            if shared != (common(kept) if DRAFT in basis else []):
                raise ValueError(f"Check the intersection for {kept}, {basis}")
            checked += 1
    return checked


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--json", action="store_true")
    parser.add_argument("--verify-rust", action="store_true")
    parser.add_argument("--rust-runner", type=Path)
    args = parser.parse_args()
    rows = []
    for kept in ({1, 2, 3, 4}, {1, 2, 3}, {1, 2}, {1, 3}, {2, 3}):
        day = ready_by(kept)
        rows.append(dict(kept=sorted(kept), features=common(kept),
                         ready_by=day.isoformat() if day else None))
    out = {"rows": rows}
    if args.verify_rust:
        out["checked"] = verify(find_runner(args.rust_runner))
    if args.json:
        print(json.dumps(out, indent=2))
        return
    print("Proposed invitations on 19 November. Dates concern preparation only.")
    for row in rows:
        timing = "Ready by " + row["ready_by"] if row["ready_by"] else "No shared date"
        print(f"\nOptions {row['kept']}    {timing}")
        for feature in row["features"]:
            print(f"  {feature}")
        if not row["features"]:
            print("  None of the six features occurs in every option.")
    if "checked" in out:
        print(f"\nChecked every claim in {out['checked']:,} graph readings.")


if __name__ == "__main__":
    main()
