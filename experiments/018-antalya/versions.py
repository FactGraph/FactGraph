"""Check two real references against four versions of a negotiating text.

The classifications in drafts.json are our readings. With --pdf-dir we
also check the exact PDFs, page numbers and short search cues.
"""

import argparse
import hashlib
import json
from pathlib import Path
import re
import subprocess


OCEAN = re.compile(r"\boceans?\b", re.IGNORECASE)
HERE = Path(__file__).resolve().parent
DRAFTS = json.loads((HERE / "drafts.json").read_text())
VERSIONS = ("earlier", "mid", "dawn", "cma")
# The Review cites 70 through 72. We check the first two of those paragraphs.
REFERENCES = (("Fiji Political Review", "dawn", 70), ("COP L.14 paragraph 9", "cma", 74))


def subjects(key, start):
    paragraphs = DRAFTS[key]["paragraphs"]
    return tuple(paragraphs[str(n)]["topic"] for n in (start, start + 1))


def paragraphs(text, last):
    # Only for these five files. A running header or a footnote on a page
    # break does not end a paragraph. L.25 paragraph 75 straddles both.
    starts = list(re.finditer(r"^[ \t\f]*(\d+)\.[ \t]+", text, flags=re.MULTILINE))
    if [int(m[1]) for m in starts] != list(range(1, last + 1)):
        raise ValueError("Missing, duplicated or displaced paragraph")
    result = {}
    for i, match in enumerate(starts):
        start = match.start(1)
        end = starts[i + 1].start(1) if i + 1 < len(starts) else len(text)
        result[match[1]] = text[:start].count("\f") + 1, " ".join(text[start:end].split())
    return result


def mentions(sections):
    return {n: len(OCEAN.findall(body)) for n, (_, body) in sections.items() if OCEAN.search(body)}


def compare_items(dawn, cma):
    """Check the two subparagraphs that share a numbered paragraph."""
    def item(body, letter):
        marker = f"({letter}) "
        if body.count(marker) != 1:
            raise ValueError(f"Check paragraph item ({letter})")
        return body.split(marker)[1].split(";", 1)[0].rstrip()

    left, right = dawn["40"][1], cma["41"][1]
    a, b = item(left, "f"), item(right, "f")
    if not OCEAN.search(a) or a == b or a.casefold() != b.casefold():
        raise ValueError("Recheck the ocean item")
    for body, verb in [(left, "Accelerating"), (right, "Increasing")]:
        h = item(body, "h")
        if not h.startswith(verb + " ") or "carbon capture" not in h.casefold():
            raise ValueError("Recheck the carbon capture item")


def check_copy(key, directory):
    draft = DRAFTS[key]
    pdf = directory / (key + ".pdf")
    if hashlib.sha256(pdf.read_bytes()).hexdigest() != draft["sha256"]:
        raise ValueError(f"Different bytes for {key}. Inspect this edition before using it.")
    text = subprocess.check_output(
        ["pdftotext", "-layout", "-enc", "UTF-8", str(pdf), "-"]
    ).decode("utf-8")
    sections = paragraphs(text, draft["last"])
    hits = mentions(sections)
    if hits != draft["ocean"] or sum(hits.values()) != len(OCEAN.findall(text)):
        raise ValueError(f"Check {key} ocean references")
    for number, row in draft["paragraphs"].items():
        page, body = sections[number]
        if page != row["page"] or row["cue"] not in body:
            raise ValueError(f"Check {key} paragraph {number} on page {page}")
    return sections


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pdf-dir", type=Path)
    args = parser.parse_args()
    if args.pdf_dir:
        sections = {k: check_copy(k, args.pdf_dir) for k in DRAFTS}
        compare_items(sections["dawn"], sections["cma"])
        count = sum(len(d["paragraphs"]) for d in DRAFTS.values())
        print(f"Matched {len(DRAFTS)} file hashes and {count} paragraph locations and cues.")
    for d in DRAFTS.values():
        counts = d["ocean"]
        print(
            f"{d['label']:19} {sum(counts.values())} matches in {len(counts)} paragraphs"
            f" ({', '.join(sorted(counts, key=int))})"
        )
    print("\nTake the same pair of numbers to each document.")
    print(f"{'PDF':19} {'59 and 60':22} {'70 and 71':22} 74 and 75")
    for key in VERSIONS:
        cells = [", ".join(subjects(key, n)) for n in (59, 70, 74)]
        print(f"{DRAFTS[key]['label']:19} {cells[0]:22} {cells[1]:22} {cells[2]}")
    print("\nCheck for the plan and the report in that order.")
    for who, target, first in REFERENCES:
        matches = [k for k in VERSIONS if subjects(k, first) == ("plan", "report")]
        if matches != [target]:
            raise ValueError(f"Recheck {who}. Found {matches}.")
        print(f"{who} ({first}, {first+1}) matches only {DRAFTS[target]['label']} here.")


if __name__ == "__main__":
    main()
