"""Find the two occurrences by walking forward in UTC, then check the Rust report.

Uses the local IANA time zone database. No clock, network or real log is read.
Run this file directly to see the datetime comparison, or pass --check PATH
to check the JSON produced by the compiled clocks example.
"""

import argparse
from collections import defaultdict
from datetime import datetime, timedelta, timezone
from itertools import combinations, product
import json
from pathlib import Path
import subprocess
from zoneinfo import ZoneInfo

UTC = timezone.utc
MINUTE = timedelta(minutes=1)
START = datetime(2026, 4, 4, tzinfo=UTC)
ZONE = ZoneInfo("Pacific/Auckland")


def readings():
    """Avoid constructing local times which might be ambiguous or nonexistent."""
    van, bell = [], []
    for i in range(48 * 60):
        local = (START + i * MINUTE).astimezone(ZONE)
        if (local.year, local.month, local.day, local.hour) == (2026, 4, 5, 2):
            if local.minute == 4:
                van.append(local)
            elif local.minute == 30:
                bell.append(local)
    return list(product(van, bell))


def instant(pair):
    return tuple(stamp.astimezone(UTC) for stamp in pair)


def answers(pair):
    van, bell = pair
    return (van.fold, bell.fold, int(van.utcoffset() != bell.utcoffset()))


def delta(pair):
    van, bell = pair
    return (van - bell) // MINUTE


def possible(pairs, supplied, errors):
    """Set aside at most that many supplied fields, then require exact matches."""
    indices = [k for k, s in enumerate(supplied) if s is not None]
    needed = max(len(indices) - errors, 0)
    return [
        i for i, pair in enumerate(pairs)
        if any(
            all(answers(pair)[k] == supplied[k] for k in keep)
            for keep in combinations(indices, needed)
        )
    ]


def decision(pairs, compatible):
    signs = {delta(instant(pairs[i])) < 0 for i in compatible}
    if not signs:
        return "no_fit"
    if len(signs) > 1:
        return "unsettled"
    return "van_first" if signs == {True} else "bell_first"


def guaranteed(pairs, losses):
    """If two orders yield the same reply history, the bundle fails."""
    for size in range(4):
        for subset in combinations(range(3), size):
            early, late = set(), set()
            for pair in pairs:
                replies = early if delta(instant(pair)) < 0 else late
                for lost in losses:
                    replies.add(tuple(None if k in lost else answers(pair)[k] for k in subset))
            if early.isdisjoint(late):
                yield subset


def exact(a, b):
    """Reject false for 0 and true for 1, which compare equal in Python."""
    return json.dumps(a, sort_keys=True) == json.dumps(b, sort_keys=True)


def check(pairs, result):
    """Raise on any mismatch, including absent or duplicate cases."""
    if len(pairs) != 4 or len(set(map(instant, pairs))) != 4:
        raise ValueError("the local time zone data did not yield four distinct histories")
    for pair, row in zip(pairs, result["histories"], strict=True):
        signed = delta(instant(pair))
        offsets = [t.utcoffset() // timedelta(hours=1) for t in pair]
        expected = dict(
            offsets=offsets, same=offsets[0] == offsets[1], minutes=signed,
            answers=list(answers(pair)), order="supported" if signed < 0 else "refuted",
        )
        if not exact(row, expected):
            raise ValueError((row, expected))
    todo = set(product((0, 1, None), (0, 1, None), (0, 1, None), range(4)))
    for row in result["cases"]:
        reports, budget = row["reports"], row["max_errors"]
        key = (*reports, budget)
        if any(type(r) is not int and r is not None for r in reports) or type(budget) is not int:
            raise ValueError(row)
        if key not in todo:
            raise ValueError(f"invalid or duplicate case: {key}")
        todo.remove(key)
        keep = possible(pairs, reports, budget)
        if not exact(row["possible"], keep) or decision(pairs, keep) != row["order"]:
            raise ValueError(row)
    if todo:
        raise ValueError(f"missing cases: {len(todo)}")
    names = ["Read van offset", "Read bell offset", "Check equality"]
    for key, lost in {
        "available": [()],
        "one_missing": [(), (0,), (1,), (2,)],
        "shared_loss": [(), (0, 2), (1, 2)],
        "total_loss": [(), (0, 1, 2)],
    }.items():
        options = list(guaranteed(pairs, lost))
        best = min(map(len, options), default=None)
        bundles = [[names[i] for i in choice] for choice in options if len(choice) == best]
        plan = result[key]
        if not exact(plan["cost"], best) or plan["bundles"] != bundles or plan["truncated"] is not False:
            raise ValueError((key, best, bundles))


def stylesheet(cases):
    """Group the 108 checked settings by the set of histories that survive."""
    selectors = defaultdict(list)
    for c in cases:
        key = "".join(map(str, c["possible"])) or "none"
        ids = [f"{f}{'x' if v is None else v}" for f, v in zip("vbr", c["reports"], strict=True)]
        ids.append(f'e{c["max_errors"]}')
        selectors[key].append("form" + "".join(f":has(#{i}:checked)" for i in ids))

    lines = ["/* Generated by clock.py --check PATH --css rules.css */"]
    for key in sorted(selectors):
        lines.append(",\n".join(selectors[key]) + " {")
        lines.append(f"  --answer-{key}: block;")
        for i in range(4):
            if str(i) in key:
                lines.append(f"  --fits-{i}: inline; --out-{i}: none; --ink-{i}: var(--ink);")
        lines.append("}")
    return "\n".join(lines) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", type=Path, help="path to the Rust clocks example")
    parser.add_argument("--css", type=Path, help="write the verified table of choices for index.html")
    args = parser.parse_args()
    if args.css and not args.check:
        parser.error("--css requires --check")
    pairs = readings()
    print("                    van                     bell    wall   UTC (minutes)")
    for pair in pairs:
        v, b = pair
        print(f"{v.isoformat()} {b.isoformat()}  {delta(pair):+3}   {delta(instant(pair)):+3}")
    print(f"Distinct pairs as local datetimes: {len(set(pairs))}")
    print(f"Distinct pairs as UTC instants:    {len(set(map(instant, pairs)))}")
    if args.check:
        raw = subprocess.check_output([args.check.resolve(), "--json"], text=True)
        result = json.loads(raw)
        check(pairs, result)
        if args.css:
            args.css.write_text(stylesheet(result["cases"]), encoding="utf-8")
        print("All four histories, 108 evidence settings and four question menus agree.")


if __name__ == "__main__":
    main()
