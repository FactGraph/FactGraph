import json
from pathlib import Path
import tempfile
import unittest
from versions import (
    DRAFTS, HERE, REFERENCES, VERSIONS, check_copy, compare_items,
    mentions, paragraphs, subjects,
)


class Versions(unittest.TestCase):
    def test_no_silent_overwrite(self):
        def distinct(pairs):
            result = dict(pairs)
            self.assertEqual(len(result), len(pairs))
            return result
        data = json.loads((HERE / "drafts.json").read_text(), object_pairs_hook=distinct)
        self.assertEqual(len(set(d["sha256"] for d in data.values())), 5)
        for d in data.values():
            self.assertRegex(d["sha256"], r"^[0-9a-f]{64}$")
            for group in ["paragraphs", "ocean"]:
                self.assertTrue(all(1 <= int(n) <= d["last"] for n in d[group]))

    def test_two_references_are_right_in_different_files(self):
        for _, target, n in REFERENCES:
            for version in VERSIONS:
                self.assertEqual(subjects(version, n) == ("plan", "report"), version == target)
        self.assertEqual(subjects("dawn", 74), ("trade", "trade"))
        self.assertEqual(subjects("cma", 70), ("finance", "finance"))
        self.assertEqual(subjects("mid", 59), ("plan", "report"))
        self.assertEqual(subjects("earlier", 129), ("plan", "report"))
        self.assertEqual(DRAFTS["cop"]["paragraphs"]["9"]["topic"], "reference")

    def test_counts_lose_identity_even_in_order(self):
        def counts(key):
            return {int(n): v for n, v in DRAFTS[key]["ocean"].items()}
        a, b = counts("dawn"), counts("cma")
        self.assertEqual(sorted(a), [21, 26, 32, 33, 35, 40, 69, 70, 71, 72])
        self.assertEqual(sorted(b), [22, 27, 33, 34, 36, 41, 73, 74, 75, 76])
        for d in [a, b]:
            self.assertEqual([d[n] for n in sorted(d)], [1, 1, 3, 2, 1, 1, 1, 3, 4, 2])
        # Even the one paragraph number shared by both lists changes count.
        self.assertEqual(a.keys() & b.keys(), {33})
        self.assertEqual((a[33], b[33]), (2, 3))
        self.assertEqual(sum(b.values()), 19)
        self.assertEqual(sum(b.values()) + sum(counts("cop").values()), 22)

    def test_a_page_break_inside_a_paragraph_with_a_footnote(self):
        text = ("1. Oceans and ocean-based work\n2. Ocean\n\n"
                " 6   https://example.org\n\n 9\n\f  DRAFT\n"
                "  (a) Ocean data\n  (b) Ocean and oceans\n"
                "3. Oceanography\n")
        sections = paragraphs(text, 3)
        self.assertEqual(mentions(sections), {"1": 2, "2": 4})
        self.assertEqual(sections["3"][0], 2)
        for bad in ["1. A\n1. B\n", "1. A\n3. B\n", "2. B\n1. A\n"]:
            with self.assertRaises(ValueError):
                paragraphs(bad, 2)

    def test_item_change_is_not_a_change_to_its_neighbour(self):
        def row(word, verb):
            return f"(f) {word} plan; (g) Trees; (h) {verb} carbon capture;"
        a = {"40": (1, row("Ocean", "Accelerating"))}
        b = {"41": (2, row("ocean", "Increasing"))}
        compare_items(a, b)
        for wrong in [row("ocean data", "Increasing"), row("ocean", "Accelerating")]:
            with self.assertRaises(ValueError):
                compare_items(a, {"41": (2, wrong)})

    def test_wrong_file_is_refused_before_text_extraction(self):
        with tempfile.TemporaryDirectory() as tmp:
            (Path(tmp) / "cma.pdf").write_bytes(b"not the text")
            with self.assertRaisesRegex(ValueError, "Different bytes"):
                check_copy("cma", Path(tmp))


if __name__ == "__main__":
    unittest.main()
