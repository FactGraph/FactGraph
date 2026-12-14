"""Check a paragraph against three dated lists of books and two hypothetical edits.

The graph reads claims about printed endings in specific books. No probability
or inference about one publisher copying another enters the model.
"""

import argparse
import csv
import hashlib
import io
import json
from itertools import chain, combinations
import os
from pathlib import Path
import re
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[2]
BOOKS = ROOT / "experiments/012-logarithms/impressions.csv"
# Each edition of our research note has a closed, named list of scan IDs.
# Earlier rows are reproduced from the current file only if every byte matches.
VERSIONS = {
    "46188ce": "58b472827ed61c42e0f303e30d4d0fc430c5586c97bb9290a690cfdfde3f22cc",
    "360f390": "23745822f2a6af74ab11015ca4e72cc5a9b67b82f411b9d598ceda76f2b1fec2",
    "6193f03": "8910497ffc724e8d7afde7da8d8905c6d54897a3e511b7463c36c0c1627bcbc2",
}
NAPLES = "bub_gb_qD5wRgrz20kC"
MUSEUM = "tableoflogarithm00char"
ADDED = {
    "360f390": {"india.history.resource.37569", "BabbagesLogarithmTables"},
    "6193f03": {"tablelogarithms01babbgoog", NAPLES, MUSEUM},
}
ROSTER = "The list covers exactly the books in this comparison"
READABLE = "These are all the listed books with a legible year"
DISTINCT = "The selected scans represent distinct copies"


def read_list(version, source=BOOKS):
    lines = source.read_bytes().decode("utf-8")
    if version not in VERSIONS:
        raise ValueError(version)
    omitted = set()
    for key in reversed(VERSIONS):
        if key == version:
            break
        omitted.update(ADDED[key])
    # The original table predates the two columns of dot readings.
    width = 10 if version == "46188ce" else 12
    fields = list(csv.reader(io.StringIO(lines)))
    if not fields or any(len(row) != 12 for row in fields):
        raise ValueError("expected twelve columns")
    kept = [fields[0]] + [row for row in fields[1:] if row[2] not in omitted]
    out = io.StringIO()
    csv.writer(out, lineterminator="\n").writerows(row[:width] for row in kept)
    data = out.getvalue().encode()
    if hashlib.sha256(data).hexdigest() != VERSIONS[version]:
        raise ValueError(f"the reconstructed table differs from {version}")
    return list(csv.DictReader(data.decode().splitlines()))


def runner():
    configured = os.getenv("FACTGRAPH_REHEARSAL_GRAPH")
    if configured:
        return Path(configured).resolve()
    target = Path(os.getenv("CARGO_TARGET_DIR", ROOT / "target"))
    name = "rehearsal_graph.exe" if os.name == "nt" else "rehearsal_graph"
    return target / "release" / "examples" / name


class Packet:
    """Write claims to the rehearsal runner and read its verdicts and supports."""

    def __init__(self):
        self.withdrawn = []
        self.lines = []
        self.claims = []

    def add(self, kind, *args):
        if any(not x or any(c in x for c in "|;\n") for x in args):
            raise ValueError(args)
        self.lines.append(" | ".join([kind, *args]))

    def rule(self, head, *body):
        self.lines.append(f"support | {head} | " + " ; ".join(body))

    def pair(self, text):
        self.claims.append(text)
        other = "Against " + text
        self.add("claim", text)
        self.add("claim", other)
        self.add("oppose", "Dispute over " + text, text, other)
        return text, other

    def invoke(self, without, *options):
        with tempfile.TemporaryDirectory() as directory:
            file = Path(directory) / "readings.graph"
            file.write_text("\n".join(self.lines) + "\n", encoding="utf-8")
            flags = [s for key in without for s in ("--without", key)]
            return subprocess.check_output([runner(), file, *flags, *options], text=True)

    def missing(self, target, allowed, *, without=()):
        allow = [s for key in allowed for s in ("--allow", key)]
        out = self.invoke([*self.withdrawn, *without], "--missing", target, "--json", *allow)
        return json.loads(out)

    def run(self, without=(), *, evidence=False):
        without = [*self.withdrawn, *without]
        out = self.invoke(without)
        if without:
            out = out.split("\nWithout: ", 1)[1]
        statuses, routes = {}, {}
        for line in out.splitlines():
            if match := re.fullmatch(r"  \[(\w+)\] (.+)", line):
                status, name = match.groups()
                statuses[name], routes[name] = status, []
            elif line.startswith("      on: "):
                routes[name].append(line[10:].split(" + "))
        results = {text: statuses[text] for text in self.claims}
        if evidence:
            return {q: (s, routes[q], routes["Against " + q]) for q, s in results.items()}
        return results


class Paragraph(Packet):
    """Emit the support rules for a single list. Rust evaluates every verdict."""

    def __init__(self, books, lost, legible):
        super().__init__()
        self.books = books
        self.withdrawn = [date(b) for b in books if b["volume"] == lost]
        self.group = [b for b in books if not legible or b["volume"] != lost]
        ids = ", ".join(b["volume"] for b in self.group)
        self.scope = f"{READABLE if legible else ROSTER} ({ids})"
        self.distinct = f"{DISTINCT} ({ids})"
        self.add("assumption", self.scope)
        self.add("assumption", self.distinct)

    def exactly(self, text, k, group):
        """Too many dated members or too many definite outsiders refute an exact count."""
        yes, no = self.pair(text)
        members, rest = [], []
        for b in self.group:
            (members if group(int(b["year"])) else rest).append(date(b))
        # Removing any title leaves at least one possible membership undecided.
        if len(members) == k:
            self.rule(yes, self.scope, self.distinct, *members, *rest)
        for witnesses in combinations(members, k + 1):
            self.rule(no, self.distinct, *witnesses)
        for witnesses in combinations(rest, max(0, len(self.group) - k + 1)):
            self.rule(no, self.scope, *witnesses)

    def every(self, text, group, prop):
        def membership(b):
            return (date(b), None) if group(int(b["year"])) else (None, date(b))
        return self.universal(text, membership, prop)

    def universal(self, text, membership, prop):
        """A book outside the group or one satisfying the predicate passes.

        A single definite counterexample refutes the generalisation. It
        requires no statement that we know of every book.
        """
        yes, no = self.pair(text)
        checks = []
        for b in self.group:
            ok = text + " / " + b["volume"]
            checks.append(ok)
            self.add("claim", ok)
            self.rule(ok, prop(b, True))
            inside, outside = membership(b)
            if inside:
                self.rule(no, inside, prop(b, False))
            if outside:
                self.rule(ok, outside)
        self.rule(yes, self.scope, *checks)
        return yes, no


def date(b):
    return f'{b["volume"]} title reads {b["year"]}'


def reading(b, n):
    return f'{b["volume"]} visible at {n} ends {b[f"tail_{n}"]}'


def in_type(b, n):
    return f'{b["volume"]} visible figures at {n} and any recorded mark are in type'


def matches(b, count, yes):
    return f'{b["volume"]} has {count} matches ({yes})'


def digit(b, n, matches_error):
    return f'{b["volume"]} at {n} matches the earlier error ({matches_error})'

# From the earlier ten-place entries at 24626 and 52943 respectively.
# The rounding and the correct figures are checked in 012, outside this graph.
INSPECTION = "Hypothetical inspection finds dotted 8086 in type under the ink"
ERRORS = {24626: "3940", 52943: "8086"}


def add_book(p, b, annotation):
    if "year" in b:
        p.add("observation", date(b))
    for n, error in ERRORS.items():
        p.add("observation", reading(b, n))
        for positive in (True, False):
            p.add("claim", digit(b, n, positive))
        if annotation and b["volume"] == MUSEUM and n == 52943:
            p.add("observation", INSPECTION)
            p.rule(digit(b, n, True), INSPECTION)
        else:
            p.add("assumption", in_type(b, n))
            p.rule(digit(b, n, b[f"tail_{n}"] == error), reading(b, n), in_type(b, n))
    for k in range(3):
        for positive in (True, False):
            p.add("claim", matches(b, k, positive))
        for a in (True, False):
            for c in (True, False):
                p.rule(matches(b, k, a + c == k), digit(b, 24626, a), digit(b, 52943, c))
        # One match rules out zero, and one mismatch rules out two.
        if k != 1:
            for n in ERRORS:
                p.rule(matches(b, k, False), digit(b, n, k == 0))


def endpoint(p, year, last):
    """An attained endpoint plus proof that every other book respects the bound."""
    label = f"Max title year with 8086 is {year}" if last else f"Min title year with 8085 is {year}"
    yes, no = p.pair(label)
    at = "Witness for " + label
    p.add("claim", at)
    checks, excluded = [], []
    for b in p.group:
        y = int(b["year"])
        ok, out = [prefix + label + " / " + b["volume"] for prefix in ("Bound ", "Outside ")]
        checks.append(ok)
        excluded.append(out)
        p.add("claim", ok)
        p.add("claim", out)
        # The two recorded endings in this column exhaust the fixture.
        if b["tail_52943"] not in {"8085", "8086"}:
            raise ValueError("unmodelled ending")
        p.rule(ok, digit(b, 52943, not last))
        p.rule(out, digit(b, 52943, not last))
        if y == year:
            p.rule(at, date(b), digit(b, 52943, last))
        else:
            p.rule(out, date(b))
        if (y <= year if last else y >= year):
            p.rule(ok, date(b))
        else:
            p.rule(no, date(b), digit(b, 52943, last))
    p.rule(yes, p.scope, at, *checks)
    p.rule(no, p.scope, *excluded)


EARLY = "All listed 1827 copies match both"
LATE = "Each later copy on the list matches one"
MIDDLE = "Each listed 1831 to 1844 copy matches one"
NAMED = "Computer Museum and Spon match neither"
BOTH = "All listed 1889 and 1915 copies match neither"
DIFFERENT = "Naples and Harvard have different years"
CHANGE = "Naples and Museum differ in type on both"
SURFACE = "Naples and Museum look different on both"
VISIBLE = "The Computer Museum scan shows 8085"


def named(p, books, annotation):
    """The two named copies stay the same even when a title becomes unreadable."""
    by_id = {b["volume"]: b for b in books}
    naples, museum = by_id[NAPLES], by_id[MUSEUM]
    harvard, spon = by_id["tablelogarithms01babbgoog"], by_id["BabbagesLogarithmTables"]
    yes, no = p.pair(NAMED)
    p.rule(yes, matches(museum, 0, True), matches(spon, 0, True))
    for b in [museum, spon]:
        p.rule(no, matches(b, 0, False))
    yes, no = p.pair(VISIBLE)
    p.rule(yes if museum["tail_52943"] == "8085" else no, reading(museum, 52943))
    yes, no = p.pair(DIFFERENT)
    p.rule(yes if naples["year"] != harvard["year"] else no, date(naples), date(harvard))
    # The mark and the digit have separate readings but share a warrant.
    compared = [naples, museum]
    dots = [b["dot_52943"] for b in compared]
    if any(flag not in ("0", "1") for flag in dots):
        raise ValueError("the comparison requires two observed marks")
    seen = [f'{b["volume"]} visible underdot ({d})' for b, d in zip(compared, dots)]
    for name in seen:
        p.add("observation", name)
    yes, no = p.pair(SURFACE)
    if dots[0] == dots[1]:
        p.rule(no, *seen)
    if naples["tail_52943"] == museum["tail_52943"]:
        p.rule(no, *(reading(b, 52943) for b in compared))
    if dots[0] != dots[1] and naples["tail_52943"] != museum["tail_52943"]:
        p.rule(yes, *seen, *(reading(b, 52943) for b in compared))

    yes, no = p.pair(CHANGE)
    marks = [seen[0], in_type(naples, 52943)]
    marks += [INSPECTION] if annotation else [seen[1], in_type(museum, 52943)]
    if dots[0] == ("1" if annotation else dots[1]):
        p.rule(no, *marks)
    else:
        for err in [True, False]:
            p.rule(yes, *marks, digit(naples, 52943, err), digit(museum, 52943, not err))
    for err in [True, False]:
        p.rule(no, digit(naples, 52943, err), digit(museum, 52943, err))


def paragraph(version="6193f03", *, lost=None, legible=False, annotation=False, restore=None):
    books = read_list(version)
    ids = {b["volume"] for b in books}
    if lost is not None and lost not in ids:
        raise ValueError("the lost title is outside this list")
    if annotation and MUSEUM not in ids:
        raise ValueError("this list has no Computer Museum copy")
    if restore is not None:
        if lost:
            raise ValueError("cannot withhold and restore a title together")
        book, year = restore
        next(b for b in books if b["volume"] == book)["year"] = str(year)
    p = Paragraph(books, lost, legible)
    for b in books:
        add_book(p, b, annotation)
    def first(y):
        return y == 1827

    def later(y):
        return y > 1827

    def middle(y):
        return 1831 <= y <= 1844

    p.exactly("Two books dated 1827", 2, first)
    p.exactly("Three books dated 1827", 3, first)
    p.every(EARLY, first, lambda b, yes: matches(b, 2, yes))
    p.every(LATE, later, lambda b, yes: matches(b, 1, yes))
    p.exactly("Five books dated 1831 to 1844", 5, middle)
    p.every(MIDDLE, middle, lambda b, yes: matches(b, 1, yes))
    if version == "6193f03":
        p.every(BOTH, lambda year: year in {1889, 1915}, lambda b, yes: matches(b, 0, yes))
        named(p, books, annotation)
    endpoint(p, 1844, True)
    endpoint(p, 1889, False)
    return p


def reports(evidence=False):
    versions = {key: paragraph(key).run(evidence=evidence) for key in VERSIONS}
    versions["unknown"] = paragraph(lost=NAPLES).run(evidence=evidence)
    versions["legible"] = paragraph(lost=NAPLES, legible=True).run(evidence=evidence)
    versions["ink"] = paragraph(annotation=True).run(evidence=evidence)
    return versions


def show():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--evidence", action="store_true",
                        help="print the reasons for and against the later-copy sentence")
    args = parser.parse_args()
    data = reports(evidence=True)
    print("The first three columns are recorded lists. The last three are hypothetical.")
    print("The years are those on the selected title pages. A dot means we omitted the question.")
    print(f'{"Proposition":46s}' + "".join(f"{name:>11}" for name in data))
    for phrase in dict.fromkeys(chain.from_iterable(data.values())):
        cells = [col.get(phrase, (".",))[0] for col in data.values()]
        print(f"{phrase:46s}" + "".join(f"{v:>11}" for v in cells))
    if args.evidence:
        print(f"\n{LATE}")
        for version, col in data.items():
            status, reasons, counters = col[LATE]
            print(f"\n{version} ({status})")
            for title, routes in [("For", reasons), ("Against", counters)]:
                for i, route in enumerate(routes, 1):
                    print(f"  {title} {i}")
                    for leaf in route:
                        print(f"    {leaf}")


if __name__ == "__main__":
    show()
