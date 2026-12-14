import json
import unittest

import prove


class ProofInputs(unittest.TestCase):
    def test_only_file_sets_enter_the_proof(self):
        rows = ["ABH", "L", "FC"]
        self.assertEqual(prove.numbers(rows), [[0, 1, 7], [11], [2, 5]])
        self.assertEqual(prove.numbers(list(reversed(rows))), [[2, 5], [11], [0, 1, 7]])
        for bad in (["ABA"], ["CAB", "ABC"], [""], ["M"], [False], [3], "ABC",
                    ["ABC\n"], ["AB]"], ["ＡBC"]):
            with self.subTest(bad=bad), self.assertRaises(ValueError):
                prove.numbers(bad)

    def test_layouts_have_twelve_triples(self):
        with self.assertRaises(ValueError):
            prove.numbers(["ABC", "DEF"], paths=True)
        with self.assertRaises(ValueError):
            prove.numbers(["A" + c for c in "BCDEFGHIJKL"] + ["FGL"], paths=True)

    def test_ambiguous_json_is_refused(self):
        with self.assertRaises(ValueError):
            json.loads('{"X": {"minimal_cuts": [], "minimal_cuts": ["A"]}}',
                       object_pairs_hook=prove.distinct)
