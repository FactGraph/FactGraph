"""Check the calendars and Arden's drafts, then certify each announced rule in Lean."""

import argparse
import json
import os
from pathlib import Path
import re
import subprocess
import sys

import days

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "experiments/021-counts"))
import positions
sys.path.pop(0)

FLEXIBLE = "Arden would let both drafts pass"
COUNT = 8


def require(ok, message):
    if not ok:
        raise ValueError(message)


def distinct(pairs):
    obj = dict(pairs)
    require(len(obj) == len(pairs), "duplicate JSON key")
    return obj


def read(name, flag):
    target = Path(os.getenv("CARGO_TARGET_DIR", ROOT / "target"))
    path = Path(os.getenv("FACTGRAPH_" + name.upper(), target / "release/examples" / name))
    return json.loads(subprocess.check_output([path.resolve(), flag]), object_pairs_hook=distinct)


def natural(value):
    require(type(value) is int and 0 <= value < 2**64, "expected unsigned integer")
    return value


def validate(report, fact, menu, expected):
    """Check the exact input table. Even a supported choice with no tickets must appear."""
    require(report["fact"] == fact, "wrong fact")
    require(re.fullmatch("[a-f0-9]{64}", report["comparison_sha256"]), "missing comparison digest")
    require(report["event"] == sorted(set(report["event"]) & set(menu)), "invalid event")
    require(len(report["rows"]) == len(expected), "wrong number of states")
    for row, (name, holds, weight, allowed) in zip(report["rows"], expected):
        require(row["view"] == [name] and row["holds"] is holds, "wrong state or fact value")
        require(natural(row["weight"]) == weight, "wrong weight")
        require(row["tickets"].keys() == allowed, "wrong set of supported offers")
        for value in row["tickets"].values():
            natural(value)
    revealing = {}
    totals = {}
    for day in menu:
        if any(day in r["tickets"] for r in report["rows"]):
            totals[day] = {
                label: sum(r["tickets"].get(day, 0) for r in report["rows"] if r["holds"] is value)
                for label, value in [("given_true", True), ("given_false", False)]
            }
        sides = {r["holds"] for r in report["rows"] if r["tickets"].get(day, 0)}
        if len(sides) == 1:
            revealing[day] = sides.pop()
    require(json.dumps(report["totals"], sort_keys=True) == json.dumps(totals, sort_keys=True),
            "wrong conditional totals")
    require(report["revealing"].keys() == revealing.keys() and
            all(report["revealing"][k] is v for k, v in revealing.items()),
            "wrong list of revealing replies")
    return report, menu


def calendars(data):
    schedules = days.EXACT_TWO
    first, second = data["first"], data["second"]
    private = [list(r.values()) for r in days.all_rules() if days.keeps_private(r)]
    require(sorted([first, second]) == sorted(private), "expected the two cycles")
    for key, pool in [("uniform", schedules), ("busy_a", ("BC", "BD", "CD")),
                      ("known_a", ("AB", "AC", "AD")), ("weighted", schedules)]:
        yield validate(data[key], "D", days.USABLE, [
            (s, "D" in s, 8 if key == "weighted" and s == "AD" else 1, set(s) & set(days.USABLE))
            for s in pool
        ])
    require(data["uniform"]["comparison_sha256"] == data["weighted"]["comparison_sha256"],
            "changing weights changed the comparison")
    remaining = []
    for i, row in enumerate(data["uniform"]["rows"]):
        require([d for d, n in row["tickets"].items() if n] == [first[i]], "wrong first rule")
        a = [j for j, day in enumerate(first) if day == first[i]]
        b = [j for j, day in enumerate(second) if day == second[i]]
        require(len(a) == len(b) == 2 and set(a) & set(b) == {i}, "failed to recover calendar")
        remaining.append([a, b, [i]])
    require(json.dumps(data["remaining"]) == json.dumps(remaining), "wrong remaining states")


def drafts(reports):
    both = tuple(positions.OFFERS.values())
    menus = [{positions.OFFERS[d] for d in positions.common(s)} for s in positions.positions()]
    require(len(menus) == 11 and len(reports) == 4, "unexpected Arden example")
    require(len({r["comparison_sha256"] for r in reports}) == 1, "changed Arden comparison")
    for i, (report, fact) in enumerate(zip(reports, [*both, FLEXIBLE, FLEXIBLE])):
        yield validate(report, fact, both, [
            (f"Arden list {j}", len(offers) == 2 if fact == FLEXIBLE else fact in offers,
             2 if i == 3 and offers == {both[1]} else 1, offers)
            for j, offers in enumerate(menus, 1)
        ])


def instance(index, report, menu):
    # Only validated integers and Boolean literals reach the generated source.
    rows = report["rows"]
    truth = json.dumps([r["holds"] for r in rows])
    weights = json.dumps([r["weight"] for r in rows])
    allowed = json.dumps([[d in r["tickets"] for d in menu] for r in rows])
    choices = json.dumps([[r["tickets"].get(d, 0) for d in menu] for r in rows])
    event = json.dumps([d in report["event"] for d in menu])
    gap, scale = natural(report["gap"]), natural(report["scale"])
    return f"""
def s{index} : Model :=
  ⟨{len(rows)}, {len(menu)}, (fun i => ({truth} : List Bool)[i]?.getD false),
   (fun i => ({weights} : List ℕ)[i]?.getD 0),
   (fun i j => (({allowed} : List (List Bool))[i]?.getD [])[j]?.getD false)⟩
def t{index} : Tickets :=
  fun i j => (({choices} : List (List ℕ))[i]?.getD [])[j]?.getD 0
def e{index} : Event := fun j => ({event} : List Bool)[j]?.getD false

theorem report{index} : Optimal s{index} t{index} e{index} {gap} {scale} ∧
    Protects s{index} (chosen t{index}) := by
  have h := optimal s{index} t{index} e{index} {gap} {scale} (by decide +kernel)
  exact ⟨h, protected_choice _ _ h.2.2.2.1 (by decide +kernel)⟩
#print axioms report{index}
"""


def generate(calendar, chair):
    reports = [*calendars(calendar), *drafts(chair)]
    require(len(reports) == COUNT, "missing report")
    proof = (ROOT / "proof/Announcement.lean").read_text()
    extra = (ROOT / "proof/Calendar.lean").read_text()
    proof += "\n" + "\n".join(line for line in extra.splitlines() if not line.startswith("import "))
    proof += "\nopen Announcement\nset_option maxRecDepth 8192\nset_option maxHeartbeats 4000000\n"
    return proof + "".join(instance(i, report, menu) for i, (report, menu) in enumerate(reports))


def check(code, extra=("Calendar.floor", "Calendar.best", "Calendar.noSignal", "Calendar.coin"),
          count=COUNT):
    proc = subprocess.run(["lake", "env", "lean", "-DwarningAsError=true", "--stdin"],
                          cwd=ROOT / "experiments/004-cyrus", input=code,
                          text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    if proc.returncode:
        print(proc.stdout)
        proc.check_returncode()
    audit = re.findall(r"^'([^']+)' depends on axioms: \[([^\]\n]+)\]$", proc.stdout, re.MULTILINE)
    expected = {
        *extra, "Announcement.upper", "Announcement.lower", "Announcement.optimal",
        "Announcement.necessary", "Announcement.protected_choice",
        "Announcement.whole", "Announcement.normalized", *(f"report{i}" for i in range(count)),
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
    code = generate(read("calendar", "--json"), read("chair", "--announcements"))
    if args.emit:
        print(code)
        return
    check(code)
    print(f"Checked {COUNT} announcement rules against the calendars and the eleven lists.")
    print("Lean verified all eight bounds and ruled out avoidable disclosures.")
    print("The best common rule for all seven calendar observers has a worst gap of 1/2.")


if __name__ == "__main__":
    main()
