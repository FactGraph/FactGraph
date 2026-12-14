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

    def test_axiom_audit_handles_an_empty_list_and_fails_closed(self):
        a = "'a' does not depend on any axioms"
        b = "'b' depends on axioms: [propext, Quot.sound]"
        prove.check_axioms({"a", "b"}, a + "\n" + b)
        for report in [a, b, a + "\n" + a + "\n" + b, a + "\n" + b[:-1],
                       a + "\n" + b.replace("Quot.sound", "sorryAx"),
                       a + "\n" + b.replace("Quot.sound", "native_decide")]:
            with self.assertRaises(ValueError):
                prove.check_axioms({"a", "b"}, report)

    def test_no_extra_premise_or_unrecognized_direction_enters_a_case(self):
        item = dict(target=prove.FIXED_CLAIM, opposite=None, view=[],
                    withdrawable=list("ABCDEFGHIJKL"), fixed_before=[], fixed_after=[],
                    before="supported", after="supported", differences=[])
        case = dict(without=list("AEFG"), keep=list("BCJ"), fixed_witness=[],
                    side=prove.FIXED_CLAIM, before="open", after="supported", survives="after")
        def read(**fields):
            return prove.instructions({"XY": dict(item, differences=[dict(case, **fields)]),
                                       "UV": item})

        self.assertEqual(read()["XY"], [([0, 4, 5, 6], [1, 2, 9])])
        for fields in [dict(keep=["BC", "J"]), dict(without=["A", True]),
                       dict(fixed_witness=["D"]), dict(side="other"), dict(after="open"),
                       dict(survives="unknown"), dict(survives="before")]:
            with self.assertRaises(ValueError):
                read(**fields)
