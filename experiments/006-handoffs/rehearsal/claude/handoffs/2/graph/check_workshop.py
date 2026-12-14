#!/usr/bin/env python3
"""Verify Case 2 sign-in counts directly from inputs/2/sign_in.csv."""
import csv
from collections import defaultdict
from pathlib import Path

INPUTS = Path(__file__).resolve().parents[3] / "inputs/2"


def main():
    rows = list(csv.DictReader((INPUTS / "sign_in.csv").open()))
    by_session_members = defaultdict(set)
    by_session_all = defaultdict(set)
    distinct_members = set()
    member_sessions_raw = 0

    for r in rows:
        if r["struck"] == "yes":
            continue
        pid = r["id"]
        sess = r["session"]
        by_session_all[sess].add(pid)
        if pid.startswith("M"):
            member_sessions_raw += 1
            by_session_members[sess].add(pid)
            distinct_members.add(pid)

    distinct_member_sessions = sum(len(s) for s in by_session_members.values())
    distinct_all_sessions = sum(len(s) for s in by_session_all.values())
    credits = len(distinct_members) * 12

    print("Distinct qualifying participants:", sorted(distinct_members))
    print(f"Refund claim (12 credits x {len(distinct_members)}): {credits} credits")
    for s in ["A", "B", "C"]:
        print(
            f"  Session {s}: {len(by_session_members[s])} distinct members {sorted(by_session_members[s])}; "
            f"{len(by_session_all[s])} distinct people incl. staff {sorted(by_session_all[s])}"
        )
    print(
        f"Totals: {distinct_member_sessions} deduplicated member-sessions "
        f"({member_sessions_raw} raw non-struck member lines — M01 signed A twice on lines 1 & 5), "
        f"{distinct_all_sessions} person-sessions incl. S1"
    )

    assert sorted(distinct_members) == ["M01", "M02", "M03", "M04", "M06", "M07", "M08"]
    assert credits == 84
    assert distinct_member_sessions == 11
    assert distinct_all_sessions == 14
    print("All assertions passed.")


if __name__ == "__main__":
    main()
