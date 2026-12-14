"""Recheck paragraph numbers, the shared subject and the dates in two saved PDFs."""

import argparse
import hashlib
from pathlib import Path
import re
import subprocess

from check import DEADLINES, PROPOSAL_DATE

FILES = {
    "rm19.pdf": "a7f230e9515df5df3b68a3d3641aa57bfc3f8e87b0043529472a1eb8a004e9c5",
    "rm21.pdf": "9755386e0f8a4ac27354a156705285fcfca48ad6541678625c5a2a526d9f5512",
}


def read(path):
    if hashlib.sha256(path.read_bytes()).hexdigest() != FILES[path.name]:
        raise ValueError(f"Check the version of {path.name}")
    return subprocess.check_output(
        ["pdftotext", "-layout", "-enc", "UTF-8", path, "-"]
    ).decode("utf-8")


def parse(text):
    """Group each numbered clause by option. Paragraph 16 resumes the shared text."""
    starts = list(re.finditer(r"^[ \t]*(?:Option ([1-4])[:.]|([0-9]+[a-z]*)\.)\s+", text, re.M))
    scope = 0
    parts = {i: {} for i in range(5)}
    for i, m in enumerate(starts):
        if m[1]:
            scope = int(m[1])
            continue
        key = m[2]
        if key == "16":
            scope = 0
        if key in parts[scope]:
            raise ValueError(f"Duplicate paragraph {key} in option {scope}")
        end = starts[i + 1].start() if i + 1 < len(starts) else len(text)
        parts[scope][key] = " ".join(text[m.end():end].split())
    return parts


def check_texts(draft, proposal):
    before = parse(draft)
    shared = before[0]
    after = parse(proposal)[0]
    if not re.search(r"Option 4:\s+No text", draft) or before[4]:
        raise ValueError("Recheck option 4")
    for para, cue in (
        (shared["9"], "paragraph 13 below"), (shared["17"], "paragraph 12ter above"),
        (after["9"], "paragraph 18 below"), (after["19"], "paragraphs 15\u201316 above"),
        (shared["16"], "capacity-building"), (after["18"], "capacity-building"),
    ):
        if cue not in para:
            raise ValueError(f"Recheck the reference or topic near {cue!r}")

    refs = {}
    for target in ("13", "12ter"):
        if target in shared:
            raise ValueError(f"Unexpected shared paragraph {target}")
        refs[target] = [i for i in range(1, 5) if target in before[i]]
    if refs != {"13": [2], "12ter": [1]}:
        raise ValueError(f"Recheck paragraph targets {refs}")

    # Extract the words rather than accepting any mention of the same topic.
    subjects = []
    for clause, day in (
        (before[1]["12ter"], DEADLINES[1]), (before[2]["13"], DEADLINES[2]),
        (before[3]["12bis"], DEADLINES[3]), (after["15"], PROPOSAL_DATE),
    ):
        match = re.search(r"\bviews on .+?response measures\b", clause)
        month = {1: "January", 2: "February"}[day.month]
        deadline = f"{day.day} {month} {day.year}"
        if not match or "Parties" not in clause or "submission portal" not in clause or deadline not in clause:
            raise ValueError("Check the Party invitation and its date")
        subjects.append(match[0])
    if len(set(subjects)) != 1 or len(subjects[0].split()) != 16:
        raise ValueError("Check the four subjects")
    return refs


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    root = parser.parse_args().directory
    result = check_texts(read(root / "rm19.pdf"), read(root / "rm21.pdf"))
    print("Both PDFs match. Four invitations share a 16-word subject.")
    for number, options in result.items():
        print(f"Only option {options[0]} contains paragraph {number}.")
