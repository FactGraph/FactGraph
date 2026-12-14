"""Compare the proposed title checks with all ways of completing a partial list."""

from itertools import product
import unittest

import revisions as r
import titles as t


def completions(books):
    """Give each of the 1,024 full date assignments one bit.

    A blank is absence of an answer. An unreadable title leaves both
    categories possible. For an open list a further 1827 book can be absent,
    match both entries or fail to match both. These exhaust the effects that
    extra books can have on our two questions.
    """
    worlds = list(product((False, True), repeat=len(books)))
    full = (1 << len(worlds)) - 1
    answers = {}
    for j, b in enumerate(books):
        bits = sum(1 << i for i, dates in enumerate(worlds) if dates[j])
        answers[t.answer(b["volume"], True)] = bits
        answers[t.answer(b["volume"], False)] = full ^ bits
    verdicts = {}
    for closed, target in product((False, True), (r.EARLY, t.NONEMPTY)):
        yes = no = 0
        for number, dates in enumerate(worlds):
            bit = 1 << number
            matches = []
            for b, included in zip(books, dates):
                if included:
                    matches.append((b["tail_24626"], b["tail_52943"]) == ("3940", "8086"))
            extras = [[]] if closed else [[], [True], [False]]
            possibilities = [all(group) and (target == r.EARLY or len(group) > 0)
                             for group in (matches + more for more in extras)]
            if all(possibilities):
                yes |= bit
            if not any(possibilities):
                no |= bit
        verdicts[closed, target] = yes, no
    return full, answers, verdicts


class Titles(unittest.TestCase):
    def test_all_partial_lists(self):
        p = t.question(t.masked())
        full, answers, verdicts = completions(p.books)
        cases = []
        for (closed, target), (yes, no) in verdicts.items():
            m = p.missing(target, p.withdrawn, without=[] if closed else [p.scope])
            self.assertEqual(m["status"], "open")
            for side, truth in (("support", yes), ("opposite", no)):
                options = m[side]["additions"]
                routes = {frozenset(a["observations"]) for a in options}
                self.assertEqual(len(routes), len(options))
                self.assertFalse(any(a["assumptions"] or a["conflicts"] for a in options))
                self.assertFalse(any(a < b for a in routes for b in routes))
                for route in routes:
                    possible = full
                    for answer in route:
                        possible &= answers[answer]
                    self.assertTrue(route and possible, route)
                cases.append((closed, target, side, routes, truth))
        # A graph answer must cover exactly those partial lists for which
        # every compatible complete assignment gives that side the verdict.
        for partial in product((None, False, True), repeat=len(p.books)):
            seen = {t.answer(b["volume"], v) for b, v in zip(p.books, partial) if v is not None}
            compatible = full
            for answer in seen:
                compatible &= answers[answer]
            for closed, target, side, routes, truth in cases:
                expected = compatible & truth == compatible
                if any(route <= seen for route in routes) != expected:
                    self.fail((closed, target, side, seen, expected))

    def test_identity_is_needed_on_both_sides(self):
        p = t.question(t.masked())
        link = t.belongs(r.NAPLES)
        m = p.missing(r.EARLY, [*p.withdrawn, link], without=[link])
        for side in ("support", "opposite"):
            selected = [a for a in m[side]["additions"] if link in a["assumptions"]]
            self.assertEqual(len(selected), 1)
            for a in m[side]["additions"]:
                self.assertEqual(link in a["assumptions"],
                                 t.answer(r.NAPLES, side == "opposite") in a["observations"])

    def test_withdrawal_is_different_from_an_untaken_reading(self):
        recorded = r.read_list("6193f03")
        held = r.paragraph(lost=r.NAPLES)
        old = held.missing(r.EARLY, held.withdrawn)
        self.assertEqual(len(old["support"]["additions"]), 1)
        self.assertIn("1844", old["support"]["additions"][0]["observations"][0])
        self.assertFalse(old["opposite"]["additions"])

        taken = [t.answer(b["volume"], b["year"] == "1827") for b in recorded
                 if b["volume"] != r.NAPLES]
        book = t.question(t.masked(), taken)
        pool = [t.answer(r.NAPLES, yes) for yes in (False, True)]
        current = book.missing(r.EARLY, pool)
        self.assertNotIn("1844", str(book.lines) + str(current))
        for side, reading in zip(("support", "opposite"), pool):
            self.assertEqual([a["observations"] for a in current[side]["additions"]], [[reading]])
        for supplied, expected in (([], "open"), (pool[:1], "supported"),
                                   (pool[1:], "refuted"), (pool, "contested")):
            p = t.question(t.masked(), taken + supplied)
            self.assertEqual(p.missing(r.EARLY, [])["status"], expected)

    def test_clashing_addition_is_reported(self):
        year = t.answer(r.NAPLES, True)
        other = t.answer(r.NAPLES, False)
        p = t.question(t.masked(), [year])
        out = p.missing(r.EARLY, p.withdrawn)
        self.assertEqual(out["status"], "refuted")
        option, = out["support"]["additions"]
        self.assertEqual(option["status"], "contested")
        self.assertIn({year, other, t.belongs(r.NAPLES)}, map(set, option["conflicts"]))

    def test_omitting_a_rule_loses_one_way_to_refute(self):
        p = t.question(t.masked())

        def counters():
            report = p.missing(t.NONEMPTY, p.withdrawn)
            return {frozenset(a["observations"]) for a in report["opposite"]["additions"]}

        before = counters()
        p.lines.remove(f"support | Against {t.NONEMPTY} | {t.NONE}")
        after = counters()
        omitted = frozenset(t.answer(b["volume"], False) for b in p.books
                            if (b["tail_24626"], b["tail_52943"]) == ("3940", "8086"))
        self.assertEqual((len(before), len(after)), (8, 7))
        self.assertEqual(before - after, {omitted})
        # These three readings still refute the claim in every compatible world.
        compatible, answers, verdicts = completions(p.books)
        for key in omitted:
            compatible &= answers[key]
        self.assertEqual(compatible.bit_count(), 128)
        self.assertEqual(compatible & verdicts[True, t.NONEMPTY][1], compatible)

    def test_inputs(self):
        with self.assertRaises(ValueError):
            t.question(r.read_list("6193f03"))
        with self.assertRaises(ValueError):
            t.question(t.masked(), ["absent book"])


if __name__ == "__main__":
    unittest.main()
