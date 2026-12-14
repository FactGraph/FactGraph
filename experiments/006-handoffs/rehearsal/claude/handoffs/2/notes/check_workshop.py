#!/usr/bin/env python3
"""Verify Case 2 workshop refund claim and per-session breakdowns from inputs/2/sign_in.csv."""
import csv
from collections import defaultdict
from pathlib import Path

INPUTS = Path(__file__).resolve().parents[3] / "inputs/2"


def main():
    rows = list(csv.DictReader((INPUTS / "sign_in.csv").open()))
    by_session_members = defaultdict(set)
    by_session_all = defaultdict(set)
    distinct_members = set()
    raw_non_struck_member_lines = 0

    for r in rows:
        if r["struck"] == "yes":
            continue
        pid = r["id"]
        sess = r["session"]
        by_session_all[sess].add(pid)
        if pid.startswith("M"):
            raw_non_struck_member_lines += 1
            by_session_members[sess].add(pid)
            distinct_members.add(pid)

    refund_credits = len(distinct_members) * 12
    member_sessions = sum(len(v) for v in by_session_members.values())
    all_person_sessions = sum(len(v) for v in by_session_all.values())

    print("Qualifying participants:", sorted(distinct_members))
    print(f"Refund claim: {refund_credits} credits ({len(distinct_members)} x 12)")
    for s in ["A", "B", "C"]:
        print(
            f"  Session {s}: {len(by_session_members[s])} distinct members {sorted(by_session_members[s])}; "
            f"{len(by_session_all[s])} distinct people incl. staff {sorted(by_session_all[s])}"
        )
    print(
        f"Member-sessions (deduped within session): {member_sessions} "
        f"(raw non-struck member lines: {raw_non_struck_member_lines}, due to M01 signing A twice on lines 1 & 5)"
    )
    print(f"Person-sessions incl. staff S1: {all_person_sessions}")

    assert sorted(distinct_members) == ["M01", "M02", "M03", "M04", "M06", "M07", "M08"]
    assert refund_credits == 84
    assert member_sessions == 11
    assert all_person_sessions == 14
    print("All assertions passed.")


if __name__ == "__main__":
    main()
