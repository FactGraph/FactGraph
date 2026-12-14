"""A direct calculation over complete tables, independent of graph rules."""

import copy
import itertools
from pathlib import Path
import tempfile
import unittest

import revisions as r


# Every comparison in this paragraph uses equality or order against one of these
# years. Include one date in each gap and one on each unbounded side.
YEARS = sorted({y + offset for y in (1827, 1831, 1841, 1844, 1889, 1915)
                for offset in (-1, 0, 1)})


def read(books, skip=None, ink=False):
    """Count from scratch. Return the truth values, given complete dates."""
    year = {b["volume"]: int(b["year"]) for b in books}
    digits = {b["volume"]: (b["tail_24626"], b["tail_52943"]) for b in books}
    if ink:
        digits[r.MUSEUM] = ("3939", "8086")
    errors = {i: (a == "3940") + (b == "8086") for i, (a, b) in digits.items()}
    sample = set(year) - {skip}
    early = [errors[i] for i in sample if year[i] == 1827]
    later = [errors[i] for i in sample if year[i] > 1827]
    middle = [errors[i] for i in sample if 1831 <= year[i] <= 1844]
    last = max((year[i] for i in sample if digits[i][1] == "8086"), default=None)
    first = min((year[i] for i in sample if digits[i][1] == "8085"), default=None)
    results = {
        "Two books dated 1827": len(early) == 2,
        "Three books dated 1827": len(early) == 3,
        r.EARLY: all(n == 2 for n in early),
        r.LATE: all(n == 1 for n in later),
        "Five books dated 1831 to 1844": len(middle) == 5,
        r.MIDDLE: all(n == 1 for n in middle),
        "Max title year with 8086 is 1844": last == 1844,
        "Min title year with 8085 is 1889": first == 1889,
    }
    if r.MUSEUM in digits:
        results.update({
            r.BOTH: all(errors[i] == 0 for i in sample if year[i] in (1889, 1915)),
            r.NAMED: errors[r.MUSEUM] == 0 and errors["BabbagesLogarithmTables"] == 0,
            r.VISIBLE: True,
            r.DIFFERENT: year[r.NAPLES] != year["tablelogarithms01babbgoog"],
            r.SURFACE: True,
            r.CHANGE: not ink,
        })
    return results


def complete(books, lost=None, legible=False, annotation=False):
    variants = []
    for y in YEARS if lost else [None]:
        rows = copy.deepcopy(books)
        if lost:
            next(b for b in rows if b["volume"] == lost)["year"] = str(y)
        variants.append(read(rows, lost if legible else None, annotation))
    def status(q):
        values = {v[q] for v in variants}
        if len(values) == 2:
            return "Open"
        return "Supported" if True in values else "Refuted"
    return {q: status(q) for q in variants[0]}


class Revisions(unittest.TestCase):
    def test_rebuild_each_published_list(self):
        self.assertEqual([len(r.read_list(v)) for v in r.VERSIONS], [5, 7, 10])
        for v in r.VERSIONS:
            self.assertEqual(r.paragraph(v).run(), complete(r.read_list(v)))

    def test_a_digit_cannot_silently_change_the_historical_input(self):
        with tempfile.TemporaryDirectory() as tmp:
            changed = Path(tmp) / "copy.csv"
            changed.write_bytes(r.BOOKS.read_bytes().replace(b"3940", b"3939", 1))
            for version in r.VERSIONS:
                with self.assertRaisesRegex(ValueError, "differs"):
                    r.read_list(version, changed)

    def test_every_lost_title_both_questions_and_both_print_readings(self):
        books = r.read_list("6193f03")
        for b, legible, ink in itertools.product(books, (False, True), (False, True)):
            args = dict(lost=b["volume"], legible=legible, annotation=ink)
            with self.subTest(**args):
                self.assertEqual(r.paragraph(**args).run(), complete(books, **args))

    def test_a_new_title_reading_can_decide_the_universal_either_way(self):
        self.assertEqual(r.paragraph(lost=r.NAPLES).run()[r.EARLY], "Open")
        for y in YEARS:
            result = r.paragraph(restore=(r.NAPLES, y)).run()
            self.assertEqual(result[r.EARLY], "Refuted" if y == 1827 else "Supported")

    def test_counterexample_survives_an_open_roster(self):
        p = r.paragraph()
        s = p.run([p.scope])
        self.assertEqual(s[r.LATE], "Refuted")
        self.assertEqual(s[r.EARLY], "Open")
        self.assertEqual(s[r.NAMED], "Supported")
        self.assertEqual(s["Two books dated 1827"], "Refuted")
        possible_duplicate = p.run([p.distinct])
        self.assertEqual(possible_duplicate["Two books dated 1827"], "Open")
        self.assertEqual(possible_duplicate[r.EARLY], "Supported")

    def test_ink_and_type_are_separate(self):
        p = r.paragraph()
        museum = next(b for b in p.books if b["volume"] == r.MUSEUM)
        withheld = p.run([r.in_type(museum, 52943)])
        ink = r.paragraph(annotation=True).run()
        self.assertEqual(ink, complete(p.books, annotation=True))
        for result in [withheld, ink]:
            self.assertEqual(result[r.VISIBLE], "Supported")
            self.assertEqual(result[r.LATE], "Refuted")  # 1915 alone is enough.
            self.assertEqual(result[r.SURFACE], "Supported")
        self.assertEqual(withheld[r.CHANGE], "Open")
        self.assertEqual(withheld[r.NAMED], "Open")
        self.assertEqual(ink[r.NAMED], "Refuted")
        self.assertEqual(ink[r.CHANGE], "Refuted")

    def test_two_answers_need_different_updates_despite_equal_status(self):
        data = r.reports(evidence=True)
        seven, ten, ink = [data[key][r.LATE] for key in ("360f390", "6193f03", "ink")]
        self.assertTrue(all(s == "Refuted" for s, _, _ in [seven, ten, ink]))
        self.assertEqual(ink[2], seven[2])
        self.assertEqual(len(seven[2]), 1)
        self.assertIn(seven[2][0], ten[2])
        self.assertEqual(len(ten[2]), 2)
        self.assertIn("BabbagesLogarithmTables title reads 1915", seven[2][0])
        self.assertIn(f"{r.MUSEUM} title reads 1889", next(c for c in ten[2] if c not in seven[2]))

    def test_same_sentence_has_a_different_scope_even_when_supported(self):
        five, seven, ten = [r.paragraph(v) for v in r.VERSIONS]
        self.assertEqual(len({p.scope for p in [five, seven, ten]}), 3)
        for p in [five, seven, ten]:
            _, reasons, _ = p.run(evidence=True)[r.EARLY]
            self.assertTrue(reasons)
            self.assertTrue(all(p.scope in path for path in reasons))
