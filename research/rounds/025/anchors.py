"""Recount the two tables for ten hits. Uses only the standard library.

The fixed quadrilaterals come from the printable list in paper.tex.
To check a PDF as well, pass the layout-preserving text of that page on stdin.
"""

import argparse
import re
import sys
from itertools import combinations
from pathlib import Path

from counts import cost, eligible, via_gaps


PAPER = Path(__file__).resolve().parents[3] / "papers" / "three-dimensions"

# Gap lists from the first count. Use all m cyclic shifts of each copy.
ROTATE = {
    13: (16, 0, [
        (1, 1, 3, 8, 1),
        (1, 1, 4, 7, 3),
        (1, 1, 5, 6, 2),
        (1, 2, 5, 5, 1),
        (1, 2, 8, 2, 2),
        (1, 3, 6, 3, 1),
        (2, 3, 5, 3, 1),
    ]),
    14: (24, 0, [
        (1, 1, 5, 7, 5),
        (1, 1, 6, 6, 3),
        (1, 2, 7, 4, 2),
        (1, 2, 8, 3, 6),
        (3, 3, 4, 4, 1),
    ]),
    15: (46, 9, [
        (1, 1, 4, 9, 5),
        (1, 1, 5, 8, 8),
        (1, 1, 6, 7, 9),
        (1, 2, 8, 4, 2),
        (1, 2, 9, 3, 8),
        (1, 2, 10, 2, 1),
        (2, 3, 7, 3, 1),
        (3, 3, 4, 5, 1),
    ]),
    16: (12, 0, [
        (1, 1, 7, 7, 4),
        (1, 2, 10, 3, 4),
        (4, 4, 4, 4, 1),
    ]),
    17: (13, 8, [
        (1, 1, 3, 12, 2),
        (1, 1, 4, 11, 2),
        (1, 1, 5, 10, 2),
        (1, 1, 6, 9, 2),
        (1, 1, 7, 8, 2),
        (1, 2, 12, 2, 1),
    ]),
}

# Exceptional sizes, D, surcharge z, sum Y, number of copies E.
FIXED = {
    15: ({10}, 6, 9, 16, 79),
    16: ({8, 9}, 19, 32, 150, 358),
    17: ({13}, 22, 51, 228, 484),
}


def lengths_only():
    # These counts survive the sum over rotations of every quadruple.
    examples = {
        15: [15, 5, 4, 5, 2, 0, 5, 0, 2, 3],
        16: [16, 3, 6, 5, 0, 1, 2, 2, 1, 0, 5],
        17: [17, 4, 4, 3, 0, 0, 0, 9, 0, 0, 0, 3, 1],
    }
    for m, counts in examples.items():
        assert sum(counts) == 41 and counts[0] >= m
        assert sum(s * n for s, n in enumerate(counts, 1)) == 10 * m
        for i, j, l in combinations(range(1, m), 3):
            gaps = i, j - i, l - j, m - l
            assert sum(n * via_gaps(gaps, s) for s, n in enumerate(counts, 1)) >= 10 * m


def rotate(m, d, h, templates):
    assert 0 <= h < d and all(t[-1] > 0 for t in templates)
    events = m * sum(t[-1] for t in templates)
    difference = []
    for s in range(1, m + 1):
        seen = cost(m, templates, s)
        assert seen == sum(copies * via_gaps(g, s) for *g, copies in templates)
        difference.append(d * (s - 1) + h * (s > 1) - seen)
    exceptions = {i for i, value in enumerate(difference, 1) if value < 0}
    assert exceptions == (FIXED[m][0] if m in FIXED else set())
    margin = 10 * events - d * (10 * m - 41) - h * (41 - m)
    assert margin > 0
    return margin, difference


def read_lists(text):
    """Read the three blocks in order. A four-character word is a quadruple."""
    blocks = {}
    copies = None
    for line in text.splitlines():
        fields = line.split()
        if not fields:
            continue
        if fields[1:2] == ["y"]:
            m = int(fields[0])
            assert m in FIXED and m not in blocks
            gifts = list(map(int, fields[2:]))
            assert len(gifts) == m and min(gifts) >= 0
            copies = None
            spots = {}
            blocks[m] = gifts, spots
            continue
        if len(fields[0]) < 4:
            copies = int(fields.pop(0))
        assert copies and copies > 0 and fields
        for code in fields:
            assert len(code) == 4
            a, b, c, d = q = tuple(int(digit, 17) for digit in code)
            assert a < b < c < d < m and q not in spots
            spots[q] = copies
    assert blocks.keys() == FIXED.keys()
    return blocks


def source_lists():
    tex = (PAPER / "paper.tex").read_text()
    return read_lists(tex.split(r"\begin{verbatim}")[1].split(r"\end{verbatim}")[0])


def match_lean(m, gifts, spots):
    """Catch differences even if both lists would prove the same bound."""
    text = (PAPER / "lean" / "ArcTables.lean").read_text()
    pairs = text.split(f"private def y{m} ")[1].split(f"private def q{m} ")[0]
    vertices = re.findall(r"\((\d+), (\d+)\)", pairs)
    assert [(int(i), int(v)) for i, v in vertices] == list(enumerate(gifts))
    terms = text.split(f"private def q{m} ")[1].split("]")[0]
    rows = re.findall(r"spot (\d+) (\d+) (\d+) (\d+) (\d+)", terms)
    assert sorted(tuple(map(int, r)) for r in rows) == sorted(q + (w,) for q, w in spots.items())


def fixed(m, gifts, spots):
    sizes, d, z, y, events = FIXED[m]
    assert sum(gifts) == y and sum(spots.values()) == events
    assert 10 * events - (d * (10 * m - 41) + 9 * y - z) == 1
    examples = []
    for start in range(m):
        spare = []
        for s in range(1, m + 1):
            arc = {(start + j) % m for j in range(s)}
            hits = sum(n for q, n in spots.items() if eligible(arc, q))
            extra = sum(gifts[i] for i in arc) if s > 1 else 0
            charge = z if start == 0 and s in sizes else 0
            limit = d * (s - 1) + extra
            assert hits + charge <= limit, (m, start, s, hits, charge, limit)
            spare.append(limit - hits - charge)
            if m == 15 and s == 10:
                examples.append((hits, limit))
        assert min(spare) == 0
    if m == 15:
        assert [c for c, _ in examples] == [59, 65, 66, 64, 64, 63, 64, 64, 64, 64, 63, 64, 64, 66, 65]
        assert [v for _, v in examples] == [68, 66, 66, 64, 64, 63, 64, 64, 64, 64, 63, 64, 64, 66, 66]
    return m * m


def main():
    if not __debug__:
        raise RuntimeError("Run Python without -O so all checks are active.")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--page", action="store_true", help="read the rendered table page on stdin")
    args = parser.parse_args()
    lengths_only()
    for m in range(13, 22):
        if m <= 17:
            rule = ROTATE[m]
        else:
            rule = m - 3, m - 7, [(1, 1, i, m - 2 - i, 1) for i in range(2, m - 3)]
        margin, diff = rotate(m, *rule)
        if m >= 18:
            assert margin == m * m - 27 * m + 164
        print(f"{m:2}  {margin:2}  {diff}")
    blocks = source_lists()
    if args.page:
        page = sys.stdin.read()
        start = re.search(r"(?m)^\s*15\s+y\s", page)
        assert start and read_lists(page[start.start():]) == blocks
        print("The printed lists match the LaTeX.")
    total = 0
    for m, (gifts, spots) in blocks.items():
        total += fixed(m, gifts, spots)
        match_lean(m, gifts, spots)
    print(f"All {total} arcs checked. The LaTeX lists match the Lean inputs.")


if __name__ == "__main__":
    main()
