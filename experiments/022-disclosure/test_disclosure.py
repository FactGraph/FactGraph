"""Independent checks on the reported selections and negative controls."""

from itertools import product
from math import comb
import unittest

import disclosure as d
import prove


class TestDisclosure(unittest.TestCase):
    def test_original_packet_with_reservations(self):
        self.assertEqual(d.DRAFTS[d.DEAL], dict(M="omitted", Q="included", R="included",
                                               V="included", D="omitted"))
        self.assertEqual([len(d.ACCEPT[p]) for p in d.PARTIES], [24, 24, 30, 24])
        self.assertEqual([len(d.ALL), len(d.COLUMNS)], [54, 13])
        self.assertEqual(len(set(map(frozenset, d.COLUMNS.values()))), 13)
        self.assertEqual(d.counts(d.ACCEPT["Arden"], d.ELEVEN["Arden"]),
                         dict(no_joint=12, day30=12, undated=12))

    def test_complete_bounds(self):
        result = d.report()
        self.assertEqual(result["shortest_by_disclosure"], {132: 2, 138: 4, 144: 2})
        self.assertEqual([(e["questions"], e["yes"], e["no"]) for e in result["selections"]],
                         [(9, 66, 66), (10, 66, 57), (11, 66, 51), (15, 102, 114)])
        b = 2**24
        c = comb(12, 6) * 2**6
        a = 2**6 * comb(12, 6)**2
        dalen = 2**9 * comb(9, 3)**2
        self.assertEqual([e["profiles"] for e in result["selections"]],
                         [2**24*b*c*2**18, 2**24*b*c*dalen, a*b*c*dalen, 1])

    def test_yes_and_no_in_all_eight_shortest_selections(self):
        _, shortest = d.audit(d.read())
        splits = []
        for choice in shortest:
            yes = no = 0
            for p, (q, _) in zip(d.PARTIES, choice):
                w, = [w for w in d.read()[p]["weights"] if set(q) == w.keys()]
                _, free = d.compatible(p, w)
                yes += len(d.ACCEPT[p] - free)
                no += len(d.ALL - free - d.ACCEPT[p])
            splits.append((yes, no))
        self.assertCountEqual(splits, [(72, 72), (72, 66), (66, 72), (66, 66)] * 2)

    def test_split_remaining_groups_by_peer_review(self):
        # x and y count peer-review drafts among the two choices of six.
        # The third group without peer review must supply their sum.
        lists = 8 * sum(comb(6, x)**2 * comb(6, y)**2 * comb(3, x+y)
                        for x in range(4) for y in range(4-x))
        self.assertEqual(d.follow_up(), {
            "peer": dict(reply=6, lists=8, fixed=51),
            "no_peer": dict(reply=18, lists=lists, fixed=24),
        })
        self.assertEqual(lists, 179640)
        # Once total is given, the two complementary counts are equivalent.
        pairs = [d.compatible("Arden", {**d.ELEVEN["Arden"], "total": 0, q: 0})
                 for q in ("peer", "no_peer")]
        self.assertEqual(pairs[0], pairs[1])
        self.assertEqual(pairs[0][0], 1)

    def test_profile_count_against_individual_drafts(self):
        # Saturate the two early groups directly, without using Arden's
        # list to decide which of the drafts without joint review pass.
        p = "Arden"
        weights = {**d.ELEVEN[p], "peer": 0}
        answers = d.counts(d.ACCEPT[p], weights)
        joint = d.COLUMNS["joint"] - d.COLUMNS["day60"]
        self.assertEqual(len(joint), answers["day30"] + answers["undated"] - answers["no_joint"])
        self.assertEqual(len(joint & d.COLUMNS["peer"]), answers["peer"])
        forced = joint.copy()
        for q in ("day30", "undated"):
            possible = (d.COLUMNS[q] & d.COLUMNS["no_joint"]) - d.COLUMNS["peer"]
            self.assertEqual(len(possible), answers[q] - len(joint & d.COLUMNS[q]))
            forced.update(possible)
        self.assertEqual(len(forced & d.COLUMNS["no_joint"]), answers["no_joint"])
        candidates = d.COLUMNS["day60"] & d.COLUMNS["joint"]
        alternatives = []
        for mask in product((False, True), repeat=len(candidates)):
            alt = forced | {i for keep, i in zip(mask, candidates) if keep}
            if d.counts(alt, weights) == answers:
                alternatives.append(alt)
        possible = set.union(*alternatives) - set.intersection(*alternatives)
        self.assertEqual((len(alternatives), possible), d.compatible(p, weights))

    def test_reading_a_zero_score_as_unknown_would_be_wrong(self):
        weights = {**d.ELEVEN["Arden"], "peer": 0}
        self.assertEqual(len(d.exposed("Arden", weights)), 24)
        self.assertEqual(len(d.compatible("Arden", weights)[1]), 3)
        with self.assertRaisesRegex(ValueError, "open positions"):
            d.exact("Arden", weights)

    def test_missing_counterexample_or_score(self):
        for field in ("flip", "weights"):
            records = d.read()
            records["Arden"][field].pop(0)
            with self.subTest(field=field), self.assertRaisesRegex(ValueError, "unverified case"):
                d.audit(records)

    def test_bad_inputs(self):
        for row in ([1], [0], [True], [55], [d.DEAL, d.DEAL]):
            with self.subTest(row=row), self.assertRaises(ValueError):
                d.counterexample("Corva", row)
        for w in ({"joint": -1}, {"joint": True}, {"bad": 1}, {"peer": 0},
                  {"total": 1, "joint": -1, "no_joint": -1}):
            with self.subTest(w=w), self.assertRaises(ValueError):
                d.exposed("Arden", w)
        with self.assertRaisesRegex(ValueError, "duplicate"):
            d.distinct([("peer", 1), ("peer", 1)])

    def test_all_lean_witnesses_replay(self):
        for selection in (d.NINE, d.TEN, d.ELEVEN, d.FIFTEEN):
            for p, w in selection.items():
                unknown = set()
                for mask in prove.changes(p, w):
                    alt = {i for i in d.ALL if mask & (1 << (i - 1))}
                    self.assertEqual(d.counts(alt, w), d.counts(d.ACCEPT[p], w))
                    unknown.update(d.ACCEPT[p] ^ alt)
                self.assertEqual(unknown, d.ALL - d.exposed(p, w))


if __name__ == "__main__":
    unittest.main()
