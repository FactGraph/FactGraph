"""Checks at the boundary between page91, the offline exhibit and Lean."""

import json
import unittest

import prove_page as proof


class ProofInputs(unittest.TestCase):
    def test_the_same_mark_is_a_reading_and_the_convention_is_a_condition(self):
        row = [proof.ROUND, proof.DOTS, proof.ONE] + [proof.OBS[i] for i in (1, 3, 4, 5, 7)]
        self.assertEqual(proof.sets([row], 1, "wrong", supports=True), [[1, 3, 4, 5, 7]])
        for name in [proof.ROUND, proof.DOTS, proof.ONE, proof.OBS[-1], proof.OBS[5]]:
            with self.subTest(drop=name), self.assertRaises(ValueError):
                proof.sets([[n for n in row if n != name]], 1, "wrong", supports=True)
        for changed in (0, 2):
            with self.assertRaises(ValueError):
                proof.sets([row], changed, "wrong", supports=True)

    def test_cuts_can_only_name_observations(self):
        x, y = proof.OBS[:2]
        self.assertEqual(proof.sets([[y, x]], 1, "digit", supports=False), [[0, 1]])
        for invalid in [[], [x, x], [proof.ONE], ["unknown"], [False], [x, y, 7]]:
            with self.subTest(invalid=invalid), self.assertRaises(ValueError):
                proof.sets([invalid], 1, "digit", supports=False)
        with self.assertRaises(ValueError):
            proof.sets([[x, y], [y, x]], 1, "digit", supports=False)

    def test_the_data_must_match_the_statement_in_lean(self):
        for field, bad in (("n", 52940), ("ending", 8004), ("offset", [8199, 8204]), ("dot", 0)):
            changed = json.loads(json.dumps(proof.PAGE))
            changed["entries"][2][field] = bad
            with self.subTest(field=field), self.assertRaisesRegex(ValueError, "this proof"):
                list(proof.obligations(changed, {"page": changed}, {}))

    def test_ambiguous_json_is_rejected(self):
        with self.assertRaises(ValueError):
            json.loads('{"cuts": [[1]], "cuts": [[2]]}', object_pairs_hook=proof.distinct)

    def test_a_successful_exit_alone_is_not_a_certificate(self):
        names = ["Page91.fits", "Page91.sound", "Page91.prediction", "Page91.coarse"]
        names.append("Page91.without22")
        names += [f"page_{q}_{k}" for q in proof.QUERIES for k in range(3)]
        lines = [f"'{n}' depends on axioms: [propext, Classical.choice, Quot.sound]" for n in names]
        proof.check_axioms("\n".join(lines))
        for bad in [[], lines[1:], lines[:-1], lines + ["'extra' depends on axioms: [sorryAx]"]]:
            with self.assertRaises(ValueError):
                proof.check_axioms("\n".join(bad))


if __name__ == "__main__":
    unittest.main()
