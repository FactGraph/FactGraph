"""Check the Rust refusal rows and the explanations of deadlock in Lean."""

import argparse
import json
import os
from pathlib import Path
import re
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
RULING = "The chair requires a nonempty text"
FIELDS = {
    "Peer": "peer", "Late": "late", "Mandate": "requireAudit", "Early": "early",
    "Scrutiny": "scrutiny", "Ban": "ban", "Note": "note", "Summary": "summary",
}


def require(ok, message):
    if not ok:
        raise ValueError(message)


def distinct(pairs):
    require(len(dict(pairs)) == len(pairs), "duplicate JSON key")
    return dict(pairs)


def read_report():
    target = Path(os.getenv("CARGO_TARGET_DIR", ROOT / "target"))
    binary = os.getenv("FACTGRAPH_PACKAGES", target / "release/examples/packages")
    return json.loads(subprocess.check_output([binary, "--json"]), object_pairs_hook=distinct)


def flag(value):
    require(type(value) is bool, "expected a Boolean")
    return "true" if value else "false"


def draft(row):
    # Only fixed Lean literals reach the proof, never text from the executable.
    audit = {"mandated": ".required", "omitted": ".silent", "prohibited": ".banned"}
    due = {30: ".by30", 60: ".by60", None: ".silent"}
    require(row["deadline"] is None or type(row["deadline"]) is int, "bad deadline")
    require(set(row) == {"audit", "summary", "joint", "peer", "deadline"}, "bad draft")
    values = [audit[row["audit"]], flag(row["summary"]), flag(row["joint"]),
              flag(row["peer"]), due[row["deadline"]]]
    return "⟨" + ", ".join(values) + "⟩"


def family(paths):
    require(type(paths) is list, "expected paths")
    result = []
    for path in paths:
        require(type(path) is list and path and len(path) == len(set(path)), "bad path")
        require(set(path) <= FIELDS.keys() | {RULING}, "unknown reason")
        s = set(path)
        require(not any(s <= t or t <= s for t in result), "redundant explanation")
        result.append(s)
    return result


def generate(report):
    menu = [draft(d) for d in report["menu"]]
    require(len(menu) == len(set(menu)) == 54, "expected 54 distinct drafts")
    base = (ROOT / "proof/Packages.lean").read_text(encoding="utf-8")
    lines = [base, "open Packages"]
    names = {"Packages.survivor", "Packages.explanations", "Packages.parties"}

    def prove(name, statement, proof):
        names.add(name)
        lines.append(f"theorem {name} {statement} := by\n  {proof}\n#print axioms {name}")

    lines.append("def menu : List Draft := [" + ",\n".join(menu) + "]")
    prove("exact_menu", "(d : Draft) : d ∈ menu ↔ onMenu true d",
          "rcases d with ⟨m,q,r,v,u⟩\n  cases m <;> cases q <;> cases r <;> cases v <;> cases u "
          "<;> simp only [onMenu] <;> decide +kernel")
    require(len(report["cases"]) == 2, "expected both reservation rules")
    for run, expected in zip(report["cases"], (True, False)):
        notes = flag(run["notes"])
        require(run["notes"] is expected and len(run["refusals"]) == len(menu), "bad row count or mode")
        for i, (text, row) in enumerate(zip(menu, run["refusals"])):
            require(type(row) is list and len(row) == len(set(row)), "bad refusal row")
            denials = " ∨ ".join("e." + FIELDS[key] for key in row) or "False"
            prove(f"row_{notes}_{i}", f"(e : Record) : veto e {notes} {text} ↔ ({denials})",
                  "simp [veto]")
        # Forbid the blank, then treat that ruling as an explicit premise.
        # Restoring the blank must remove exactly the routes that need it.
        loose, strict = run["cases"]
        require(loose["blank"] is True and strict["blank"] is False, "wrong chair ruling")
        paths = family(strict["block_premises"])
        require(family(loose["block_premises"]) == [p for p in paths if RULING not in p],
                "wrong routes with blank allowed")
        ors = []
        for p in paths:
            terms = ["e." + field for key, field in FIELDS.items() if key in p]
            if RULING in p:
                terms.append("¬blank")
            ors.append("(" + " ∧ ".join(terms) + ")")
        formula = " ∨ ".join(ors) or "False"
        prove(f"block_{notes}", f"(e : Record) (blank : Bool) : stuck e {notes} blank ↔ ({formula})",
              "rw [explanations]\n  simp [four, seven] <;> grind")
    return "\n\n".join(lines), names


def check(source, expected):
    output = subprocess.check_output(["lean", "-DwarningAsError=true", "--stdin"], text=True,
                                     input=source, cwd=HERE.parent / "004-cyrus",
                                     stderr=subprocess.STDOUT)
    entries = re.findall(r"^'([^'\n]+)' (?:does not depend on any axioms|depends on axioms: \[([^\]\n]+)\])$",
                         output, re.MULTILINE)
    require(len(entries) == len(expected) and {n for n, _ in entries} == expected, "axiom report mismatch")
    for name, axioms in entries:
        require(not axioms or set(axioms.split(", ")) <= {"propext", "Quot.sound", "Classical.choice"},
                f"unexpected axiom in {name}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--emit", action="store_true", help="print the generated file without checking it")
    source, expected = generate(read_report())
    if parser.parse_args().emit:
        print(source)
        return
    try:
        check(source, expected)
    except subprocess.CalledProcessError as e:
        print(e.output)
        raise
    print("Checked the 54 drafts, 108 refusal rows and both sets of deadlock explanations.")


if __name__ == "__main__":
    main()
