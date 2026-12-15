"""Recount public review records. No network unless --live is requested."""

import argparse
import csv
import hashlib
import json
import re
import urllib.request
from collections import Counter
from datetime import datetime
from pathlib import Path

HERE = Path(__file__).resolve().parent
SAMPLES = {"first": (50, "2025-01-01"), "second": (100, "2024-11-01")}
ALLOW = {"NO_CODE_CHANGE", "NO_CHANGE", "TRIVIAL_REBASE"}
KINDS = ALLOW | {"REWORK", "TRIVIAL_REBASE_WITH_MESSAGE_UPDATE", "MERGE_FIRST_PARENT_UPDATE"}
FIELDS = ["sample", "change", "submitted_utc", "final_upload_utc", "final_set", "steps"]
VOTES = ["change", "list_date_utc", "message_date_utc", "reviewed_set"]
ACTION = re.compile(r"(?<![-\w])(?:-Code-Review\b|Code-Review[+-]?\d\b)")


def second(date):
    """Preserve the released precision. Stop if this sample changes resolution."""
    if not date or not date.endswith(".000000000"):
        raise ValueError("Open case. Missing time or unexpected precision")
    return datetime.strptime(date[:-10], "%Y-%m-%d %H:%M:%S").isoformat()


def events(messages):
    for m in messages:
        head = m["message"].split("\n", 1)[0]
        actions = ACTION.findall(head)
        if actions:
            yield (
                m.get("author", {}).get("_account_id"),
                m.get("date"),
                m.get("_revision_number"),
                actions,
            )


def origin(person, messages, submitted):
    # Use the message's patch number. The label and upload times are hidden.
    own = [
        (second(t), patch, actions)
        for who, t, patch, actions in messages
        if who == person and second(t) <= submitted
    ]
    last = max((time for time, _, _ in own), default=None)
    choices = [(p, a) for t, p, a in own if t == last]
    if not person or len(choices) != 1:
        raise ValueError("Open case. No unique latest review")
    patch, actions = choices[0]
    if not patch or actions != ["Code-Review+2"]:
        raise ValueError("Open case. Expected a +2 with a patch set")
    return last, str(patch)


def project(sample, number, submitted, n, revisions, labels, messages):
    # Leave account identifiers and review text out of the extract.
    if set(revisions) != set(range(1, n + 1)):
        raise ValueError(f"Missing or extra patch sets on {number}")
    at = second(submitted)
    steps = " ".join(revisions[k][1] for k in range(2, n + 1))
    row = [sample, str(number), at, second(revisions[n][0]), str(n), steps]
    votes = []
    people = set()
    for person, date in labels:
        if person in people:
            raise ValueError(f"Duplicate voter on {number}")
        people.add(person)
        when, patch = origin(person, messages, at)
        votes.append([str(number), second(date), when, patch])
    return row, sorted(votes)


def fetch(sample):
    size, cutoff = SAMPLES[sample]
    url = (
        "https://gerrit-review.googlesource.com/changes/"
        f"?q=project:gerrit+status:merged+before:{cutoff}&n={size}"
        "&o=ALL_REVISIONS&o=DETAILED_LABELS&o=MESSAGES"
    )
    with urllib.request.urlopen(url, timeout=45) as f:
        data = f.read()
    print(sample, hashlib.sha256(data).hexdigest())
    prefix, body = data.split(b"\n", 1)
    if prefix != b")]}'":
        raise ValueError("Unexpected Gerrit response")
    for item in json.loads(body):
        revisions = item["revisions"]
        final = revisions[item["current_revision"]]["_number"]
        labels = item["labels"].get("Code-Review", {}).get("all", [])
        yield project(
            sample,
            item["_number"],
            item["submitted"],
            final,
            {p["_number"]: (p["created"], p.get("kind")) for p in revisions.values()},
            [
                (v.get("_account_id"), v.get("date"))
                for v in labels
                if v.get("value") == 2 and not v.get("post_submit")
            ],
            list(events(item.get("messages", []))),
        )


def load():
    def rows(name, columns):
        with (HERE / name).open(newline="") as f:
            header, *rest = csv.reader(f)
        if header != columns:
            raise ValueError(f"Unexpected columns in {name}")
        return rest

    changes = rows("changes.csv", FIELDS)
    grouped = {c[1]: [] for c in changes}
    if len(grouped) != len(changes):
        raise ValueError("Repeated change")
    if Counter(c[0] for c in changes) != {s: n for s, (n, _) in SAMPLES.items()}:
        raise ValueError("Unexpected sample sizes")
    for vote in rows("votes.csv", VOTES):
        grouped[vote[0]].append(vote)
    return [(c, grouped[c[1]]) for c in changes]


def classify(final, uploaded, listed, patch, steps):
    if len(steps) != final - 1 or not 1 <= patch <= final or not set(steps) <= KINDS:
        raise ValueError("Check the transition history")
    path = steps[patch - 1 :]  # steps[0] goes from set 1 to set 2.
    relation = "earlier" if listed < uploaded else "tie" if listed == uploaded else "later"
    rules = {"listed"}
    if patch == final:
        rules.add("current")
    if not path or path[-1] in ALLOW:
        rules.add("last")
    if all(step in ALLOW for step in path):
        rules.add("whole")
    return relation, rules


def required(steps, patches, quorum):
    """Kinds a common carry rule must allow for at least quorum current voters."""
    if quorum < 1 or any(not 1 <= p <= len(steps) + 1 for p in patches):
        raise ValueError("Check quorum and reviewed patch numbers")
    if len(patches) < quorum:
        return None
    patch = sorted(patches, reverse=True)[quorum - 1]
    return frozenset(steps[patch - 1 :])


def count(records):
    votes, changes, dates = Counter(), Counter(), Counter()
    exceptions = []
    for row, entries in records:
        _, number, submitted, uploaded, final, steps = row
        kept = set()
        for date in (submitted, uploaded):
            datetime.strptime(date, "%Y-%m-%dT%H:%M:%S")
        if (
            int(final) < 1
            or len(steps.split()) != int(final) - 1
            or not set(steps.split()) <= KINDS
            or uploaded > submitted
        ):
            raise ValueError(f"Check patch sets on {number}")
        for key, reported, message, patch in entries:
            for date in (reported, message):
                datetime.strptime(date, "%Y-%m-%dT%H:%M:%S")
            if key != number or max(reported, message, uploaded) > submitted:
                raise ValueError(f"Unexpected vote on {number}")
            relation, rules = classify(int(final), uploaded, reported, int(patch), steps.split())
            dates[relation, "current" in rules] += 1
            votes.update(rules)
            kept.update(rules)
        need = required(steps.split(), [int(v[3]) for v in entries], 1)
        if (need is not None and need <= ALLOW) != ("whole" in kept):
            raise ValueError(f"Compact record disagrees on {number}")
        changes.update(kept)
        if "last" in kept and "whole" not in kept:
            exceptions.append(number)
    return dates, votes, changes, exceptions


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--live", action="store_true", help="compare both current API pages")
    records = load()
    if parser.parse_args().live:
        for sample in SAMPLES:
            current = list(fetch(sample))
            if current != [pair for pair in records if pair[0][0] == sample]:
                raise SystemExit(f"{sample} changed. Compare the change numbers and fields.")
        print("Both extracts match.")
    for sample in SAMPLES:
        selected = [r for r in records if r[0][0] == sample]
        dates, votes, changes, exceptions = count(selected)
        print(sample, len(selected), "changes")
        for when in ("earlier", "tie", "later"):
            print(when, dates[when, True], "on final,", dates[when, False], "on earlier")
        for rule in ("listed", "current", "whole", "last"):
            print(rule, votes[rule], "votes on", changes[rule], "changes")
        print("Only the last-step test accepts", *exceptions or ["none"])


if __name__ == "__main__":
    main()
