"""Optional check against local copies of the UN documents in sources.json."""

import argparse
import csv
from hashlib import sha256
import json
from pathlib import Path
import re
import subprocess
import unicodedata

from votes import HERE, read_votes


def require(test, message):
    if not test:
        raise ValueError(message)


def documents(folder):
    files = {}
    for key, entry in json.loads((HERE / "sources.json").read_text()).items():
        path = folder / f"{key}.pdf"
        data = path.read_bytes()
        require(sha256(data).hexdigest() == entry["sha256"], f"Different PDF for {key}")
        files[key] = subprocess.check_output(
            ["pdftotext", "-layout", "-enc", "UTF-8", "-", "-"], input=data
        ).decode("utf-8").split("\f")
    return files


def words(text):
    return " ".join(text.split())


def between(text, start, end):
    require(text.count(start) == 1, f"Expected one {start!r}")
    rest = text.partition(start)[2]
    require(end in rest, f"Missing {end!r}")
    return rest.partition(end)[0]


def paragraph(page):
    text = words(page).replace("‑", "-").replace("basis 1no", "basis 1 no")
    text = re.sub(r"high *- *level", "high-level", text)
    body = between(text, "Requests the President of the General Assembly to draw up", ";")
    note = between(text, "The list will include", "the requester.")
    return body, note


def check_texts(files):
    draft, note = paragraph(files["proposal"][2])
    require(paragraph(files["adopted"][2]) == (draft, note), "Paragraph 8 or note 1 changed")
    changes = [
        ("participate in the high-level meeting, including its panel discussions",
         "attend the high-level meeting and participate in its intergenerational "
         "multi-stakeholder panel discussions"),
        ("the Assembly for a final decision by the Assembly on participation in the high-level meeting",
         "the General Assembly"),
    ]
    for old, new in changes:
        require(draft.count(old) == 1, f"Missing original text {old!r}")
        draft = draft.replace(old, new)
    require(paragraph(files["amendment"][0]) == (draft, note), "Unexpected change in L.88")


def roll(page, result):
    block = between(words(page), "A recorded vote was taken.", result)
    # Compare the rendered pages. Poppler can split these three names mid-word.
    block = block.replace("Timor- Leste", "Timor-Leste").replace("Panam a", "Panama")
    block = block.replace("Trinidad a nd Tobago", "Trinidad and Tobago")
    parts = re.fullmatch(r" In favour: (.+) Against: (.+) Abstaining: (.+) ", block)
    require(parts, "Unrecognised vote headings")
    records = {}
    for code, group in zip("YNA", parts.groups()):
        for name in group.split(", "):
            require(name and name not in records, f"Empty or duplicate entry {name!r}")
            records[name] = code
    return records


def check_votes(files, rows):
    recorded = [
        roll(files["may"][5], "Draft amendment A/79/L.88 was rejected by 15 votes to 76, with 47 abstentions."),
        roll(files["may"][6], "Operative paragraph 8 was retained by 91 votes to 12, with 36 abstentions."),
        roll(files["july"][25], "The draft oral amendment to draft decision A/79/L.105 was adopted "
             "by 68 votes to 8, with 52 abstentions."),
    ]
    for i, names in enumerate(recorded):
        data = {c: v[i] for c, v in rows.items() if v[i]}
        require(names == data, f"Roll {i + 1} differs from votes.csv")


def attachment(pages, numbered):
    names = []
    # Use only the organization column. The country in row 19 spans two lines.
    for line in "\n".join(pages).splitlines():
        if numbered:
            found = re.match(r" *(\d+) +(.+)", line)
            if not found:
                continue
            require(int(found[1]) == len(names) + 1, "Unexpected sequence in July list")
            line = found[2]
        elif not line.strip() or line.strip().startswith("Organization Name "):
            continue
        names.append(re.split(r" {2,}", line.strip())[0])
    return names


def annex(text):
    # A/79/49 has several other lists, some with the very same names.
    continuations = (
        "Climat, Biodiversité", "Désertification pour", "TREE (Foundation", "Holistic and",
        "Durable", "NATIONS UNIES", "(RIEHAD-Liberia", "EMPOWERMENT FOUNDATION)",
    )
    names = []
    for line in text[text.index("ACTION 4 CHANGE"):].splitlines():
        line = line.strip()
        if not line or re.fullmatch(r"IV\. Decisions|30[3-9]|A/79/L\.105|.*/8.*25-11553|25-11553.*/8", line):
            continue
        line = words(unicodedata.normalize("NFKC", line).replace("‐", "-"))
        if line.startswith(continuations):
            names[-1] += " " + line
        else:
            names.append(line)
    require(names[-1] == "Ziinesaif’s Foundations Uganda", "Incorrect end of annex")
    return names


def ten():
    with (HERE / "ten.csv").open(encoding="utf-8", newline="") as file:
        return list(csv.DictReader(file))


def compare(first, second, draft, decision, names):
    for label, entries, expected in [
        ("first", first, 223), ("second", second, 213),
        ("draft", draft, 213), ("decision", decision, 223),
    ]:
        require(len(entries) == len(set(entries)) == expected, f"Unexpected count for {label}")
    missing = [(i, s) for i, s in enumerate(first, 1) if s not in second]
    require(missing == [(int(r["number"]), r["name"]) for r in names], "Unexpected omissions")
    require([s for s in first if s in second] == second, "Other names or order changed")
    for i, name in missing:
        require(name not in draft and decision[i - 1] == name, f"Check row {i}")

    # The ten above need no identifications. Check the other rows separately.
    added = {s for _, s in missing}
    rest = [name for name in decision if name not in added]
    edits = [(before, after) for before, after in zip(draft, rest) if before != after]
    require(edits == [
        ("Initiative Congolaise pour l’Autonimisation de Femmes",
         "Initiative Congolaise pour l’Autonomisation de Femmes"),
        ("L’ORGANISATION D’ANCRAGE POUR LE PROGRAMME DEVELOPPEMENT NATIONS UNIES",
         "L’ORGANISATION D’ANCRAGE POUR LE PROGRAMME DEVELOPPEMNT NATIONS UNIS"),
    ], "Unexpected difference outside the ten entries")


def check_lists(files, names):
    book = "\n".join(files["compilation"][305:313])
    decision = between(book, "79/565. Participation", "79/566. Participation")
    compare(attachment(files["originalList"], True), attachment(files["finalList"], False),
            annex("\n".join(files["invite"][1:])), annex(decision), names)

    # The record prints a different list of strings. Check that transcription
    # too, without substituting it for what either annex actually prints.
    speech = between(words(files["july"][23]), "decision A/79/L.105: ", " Pakistan. We invite")
    spoken = (speech + " Pakistan").replace("; and YPEER", "; YPEER").split("; ")
    require(spoken == [r["as_recorded"] for r in names], "Check the ten names on page 24")
    require(all((r["name"] == r["as_recorded"]) == (r["match"] == "exact") for r in names),
            "Inconsistent name match")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path, help="one PDF per key, e.g. may.pdf")
    args = parser.parse_args()
    files = documents(args.folder)
    check_texts(files)
    require("on 27 May 2025, without a vote, on the basis of draft resolution A/79/L.86" in
            words(files["compilation"][84]), "Check the adoption of resolution 79/289")
    check_votes(files, read_votes())
    check_lists(files, ten())
    print(f"Checked {len(files)} file hashes, paragraph 8 and its footnote, the three rolls,")
    print("the four lists and the names in the July speech. Read the letters by hand.")


if __name__ == "__main__":
    main()
