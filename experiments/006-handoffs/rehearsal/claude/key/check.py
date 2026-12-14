"""Finite check of the expected answers for Claude's three rehearsal cases."""
import csv, os, sys
from datetime import date
IN = sys.argv[1]

# ---- case 1 ----
def wells(valid):
    rows = list(csv.DictReader(open(os.path.join(IN, "1", "readings.csv"))))
    out = {}
    for w in sorted({r["well"] for r in rows}):
        counting = [r for r in rows if r["well"] == w
                    and valid[r["lab"]][0] <= date.fromisoformat(r["date"]) <= valid[r["lab"]][1]]
        values = [int(r["nitrate_mg_per_l"]) for r in counting]
        labs = {r["lab"] for r in counting}
        if any(v >= 50 for v in values): out[w] = "unsafe"
        elif len(labs) >= 2: out[w] = "safe"
        else: out[w] = "unknown"
    return out
march = (date(2026, 3, 1), date(2026, 3, 31))
before = wells({"North": march, "South": march, "East": march})
after = wells({"North": (date(2026, 3, 1), date(2026, 3, 9)), "South": march, "East": march})
assert before == {"W1": "safe", "W2": "safe", "W3": "safe", "W4": "unknown", "W5": "unsafe", "W6": "unsafe"}, before
assert after == {"W1": "safe", "W2": "safe", "W3": "unknown", "W4": "unknown", "W5": "unknown", "W6": "unsafe"}, after
assert 4 * 6 == 24

# ---- case 2 ----
rows = [r for r in csv.DictReader(open(os.path.join(IN, "2", "sign_in.csv"))) if r["struck"] == "no"]
participants = {r["id"] for r in rows if r["id"].startswith("M")}
assert sorted(participants) == ["M01", "M02", "M03", "M04", "M06", "M07", "M08"]
assert 12 * len(participants) == 84
seats = {s: len({r["id"] for r in rows if r["session"] == s}) for s in "ABC"}
assert seats == {"A": 4, "B": 3, "C": 7}, seats
assert 5 * sum(seats.values()) == 70
assert [s for s in seats if seats[s] > 6] == ["C"]
# the tempting wrong answers
assert 5 * len(participants) == 35
assert len({r["id"] for r in rows if r["session"] == "C" and r["id"].startswith("M")}) == 6

# ---- case 3 ----
batches = {r["batch"]: r for r in csv.DictReader(open(os.path.join(IN, "3", "batches.csv")))}
tests = {"K-17": [24.1, 23.6, 25.0], "C-2": [26.0, 27.2]}
def approvals(certs):
    out = {}
    for b, r in batches.items():
        a = []
        if certs.get(r["production_week"]): a.append("certificate")
        t = tests.get(b, [])
        if len(t) >= 3 and all(x >= float(r["required_strength_kn"]) for x in t): a.append("in-house test")
        out[b] = a
    return out
before = approvals({"2026-W06": True, "2026-W09": True})
after = approvals({"2026-W06": False, "2026-W09": True})
assert all(before.values())
assert after == {"K-17": ["in-house test"], "H-4": [], "C-2": [], "Q-5": ["certificate"]}, after
assert all(x >= 25 for x in tests["C-2"]) and len(tests["C-2"]) == 2
print("all expected answers hold")
