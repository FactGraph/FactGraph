"""Unit tests for the (k, j) query-limit classification and witnesses."""

import json
from pathlib import Path
import subprocess
import sys
import unittest

import limits


class TestQueryLimits(unittest.TestCase):
    def test_menu_sizes_and_classification_counts(self):
        self.assertEqual(len(limits.COHERENT_MENU), 54)
        self.assertEqual(len(limits.FULL_MENU), 72)
        coherent_yes = [
            (k, j)
            for k in range(6)
            for j in range(6)
            if limits.is_guaranteed(k, j, coherent=True)
        ]
        full_yes = [
            (k, j)
            for k in range(6)
            for j in range(6)
            if limits.is_guaranteed(k, j, coherent=False)
        ]
        self.assertEqual(len(coherent_yes), 17)
        self.assertEqual(len(full_yes), 11)
        self.assertIn((3, 4), coherent_yes)
        self.assertIn((4, 0), coherent_yes)
        self.assertNotIn((3, 3), coherent_yes)
        self.assertNotIn((2, 4), coherent_yes)
        self.assertNotIn((4, 4), full_yes)

    def test_witness_3_3_matches_all_counts_and_existence(self):
        s1_yes, s1_no, others, target = limits.witness_3_3()
        coherent_set = set(limits.COHERENT_MENU)
        self.assertTrue(s1_yes.issubset(coherent_set))
        self.assertTrue(s1_no.issubset(coherent_set))
        self.assertEqual(len(s1_yes), 8)
        self.assertEqual(len(s1_no), 8)

        self.assertEqual(limits.count_replies(s1_yes, 3), limits.count_replies(s1_no, 3))
        self.assertEqual(
            limits.existence_replies(s1_yes, 3), limits.existence_replies(s1_no, 3)
        )
        self.assertEqual(set.intersection(s1_yes, *others), {target})
        self.assertEqual(set.intersection(s1_no, *others), set())

        self.assertNotEqual(
            limits.existence_replies(s1_yes, 4), limits.existence_replies(s1_no, 4)
        )
        self.assertNotEqual(
            limits.count_replies(s1_yes, 4), limits.count_replies(s1_no, 4)
        )

    def test_witness_2_4_matches_all_counts_and_existence(self):
        s1_yes, s1_no, others, target = limits.witness_2_4()
        coherent_set = set(limits.COHERENT_MENU)
        self.assertTrue(s1_yes.issubset(coherent_set))
        self.assertTrue(s1_no.issubset(coherent_set))
        self.assertEqual(len(s1_yes), 20)
        self.assertEqual(len(s1_no), 20)

        self.assertEqual(limits.count_replies(s1_yes, 2), limits.count_replies(s1_no, 2))
        self.assertEqual(
            limits.existence_replies(s1_yes, 4), limits.existence_replies(s1_no, 4)
        )
        self.assertEqual(set.intersection(s1_yes, *others), {target})
        self.assertEqual(set.intersection(s1_no, *others), set())

        self.assertNotEqual(
            limits.count_replies(s1_yes, 3), limits.count_replies(s1_no, 3)
        )
        self.assertNotEqual(
            limits.existence_replies(s1_yes, 5), limits.existence_replies(s1_no, 5)
        )

    def test_coherence_deletion_control_breaks_4_4(self):
        s1_yes, s1_no, others, target = limits.witness_4_4_unconstrained()
        full_set = set(limits.FULL_MENU)
        coherent_set = set(limits.COHERENT_MENU)
        self.assertTrue(s1_yes.issubset(full_set))
        self.assertTrue(s1_no.issubset(full_set))
        # Confirm this control actually uses incoherent drafts.
        self.assertTrue((s1_yes | s1_no) - coherent_set)
        self.assertEqual(len(s1_yes), 16)
        self.assertEqual(len(s1_no), 16)

        self.assertEqual(limits.count_replies(s1_yes, 4), limits.count_replies(s1_no, 4))
        self.assertEqual(
            limits.existence_replies(s1_yes, 4), limits.existence_replies(s1_no, 4)
        )
        self.assertEqual(set.intersection(s1_yes, *others), {target})
        self.assertEqual(set.intersection(s1_no, *others), set())

        self.assertNotEqual(
            limits.count_replies(s1_yes, 5), limits.count_replies(s1_no, 5)
        )
        self.assertNotEqual(
            limits.existence_replies(s1_yes, 5), limits.existence_replies(s1_no, 5)
        )
        # Coherent-menu recovery rules cannot distinguish or recover the 72-text witness.
        self.assertEqual(limits.recover_at_4_0(s1_yes), limits.recover_at_4_0(s1_no))
        self.assertEqual(limits.recover_at_3_4(s1_yes), limits.recover_at_3_4(s1_no))
        self.assertNotEqual(limits.recover_at_4_0(s1_yes), s1_yes)
        self.assertNotEqual(limits.recover_at_3_4(s1_yes), s1_yes)

    def test_exact_recovery_on_coherent_sets(self):
        w33_yes, w33_no, _, _ = limits.witness_3_3()
        w24_yes, w24_no, _, _ = limits.witness_2_4()
        samples = [
            set(),
            set(limits.COHERENT_MENU),
            {("mandated", "omitted", "omitted", "included", "Day 30")},
            {("mandated", "included", "omitted", "included", "Day 30")},
            {("mandated", "included", "included", "included", "Day 30")},
            w33_yes,
            w33_no,
            w24_yes,
            w24_no,
        ]
        for sample in samples:
            self.assertEqual(limits.recover_at_4_0(sample), sample)
            self.assertEqual(limits.recover_at_3_4(sample), sample)
            self.assertEqual(limits.recover_at_0_5(sample), sample)
        self.assertTrue(limits.verify_local_recoveries())

    def test_cli_json(self):
        folder = Path(__file__).resolve().parent
        raw = subprocess.check_output(
            [sys.executable, str(folder / "limits.py"), "--json"],
            text=True,
        )
        data = json.loads(raw)
        self.assertEqual(data["coherent_menu_size"], 54)
        self.assertEqual(data["full_menu_size"], 72)
        self.assertTrue(data["local_recoveries_ok"])
        for entry in data["witnesses"].values():
            self.assertTrue(entry["same_counts"])
            self.assertTrue(entry["same_existence"])
            self.assertTrue(entry["target_in_yes_only"])
            self.assertTrue(all(entry["separated_at"].values()))


if __name__ == "__main__":
    unittest.main()
