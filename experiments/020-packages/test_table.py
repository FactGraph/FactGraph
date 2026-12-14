"""Unit tests for the independent river-basin table baseline."""

from itertools import combinations, product
from pathlib import Path
import json
import subprocess
import sys
import unittest

import table


class TestPackagesTable(unittest.TestCase):
    def test_packet_domains_and_menu_size(self):
        domains = table.DOMAINS
        self.assertEqual(domains["M"], ("mandated", "omitted", "prohibited"))
        self.assertEqual(domains["Q"], ("included", "omitted"))
        self.assertEqual(domains["R"], ("included", "omitted"))
        self.assertEqual(domains["V"], ("included", "omitted"))
        self.assertEqual(domains["D"], ("Day 30", "Day 60", "omitted"))

        menu = table.coherent_menu()
        self.assertEqual(len(menu), 54)
        empty_text = {slot: "omitted" for slot in table.SLOTS}
        self.assertIn(empty_text, menu)
        for whole_text in menu:
            self.assertFalse(
                whole_text["R"] == "included" and whole_text["Q"] == "omitted"
            )

    def test_reservation_allowed_unique_whole_text(self):
        menu = table.coherent_menu()
        surviving = table.surviving_texts(table.PARTIES, "allowed", menu)
        self.assertEqual(
            surviving,
            [
                {
                    "M": "omitted",
                    "Q": "included",
                    "R": "included",
                    "V": "included",
                    "D": "omitted",
                }
            ],
        )
        self.assertEqual(table.minimal_blocking_groups("allowed", menu=menu), [])

        facts = table.separate_statements(surviving[0])
        self.assertEqual(set(facts), {"R", "Q"})
        self.assertIn("vote no", facts["Q"])

    def test_nonempty(self):
        report = table.summary(blank=False)
        self.assertEqual(report["coherent_menu_size"], 53)
        cases = report["by_reservation"]
        self.assertEqual(cases["allowed"]["surviving_count"], 1)
        self.assertEqual(cases["unavailable"]["minimal_blocking_groups"], [["Arden", "Breva", "Dalen"]])
        self.assertEqual(cases["unavailable"]["drop_one_counts"]["Corva"], 0)
        self.assertEqual(table.minimal_blocking_groups(menu=[]), [()])

    def test_reservation_unavailable_four_party_minimal_blocking_group(self):
        menu = table.coherent_menu()
        self.assertEqual(
            table.surviving_texts(table.PARTIES, "unavailable", menu), []
        )
        self.assertEqual(
            table.minimal_blocking_groups("unavailable", menu=menu),
            [table.PARTIES],
        )
        # Every proper subset leaves at least one coherent whole text.
        for size in range(1, len(table.PARTIES)):
            for subset in combinations(table.PARTIES, size):
                self.assertGreaterEqual(
                    len(table.surviving_texts(subset, "unavailable", menu)),
                    1,
                    f"Subset {subset} should not block on its own",
                )

    def test_day25_premises_independent_of_whole_text_pass(self):
        menu = table.coherent_menu()
        surviving = table.surviving_texts(table.PARTIES, "allowed", menu)
        whole_text = surviving[0]
        for premises in product((True, False, None), repeat=3):
            expected = "false" if False in premises else "holds" if all(premises) else "open"
            self.assertEqual(table.day25_overlap(whole_text, *premises), expected)
        with self.assertRaises(ValueError):
            table.day25_overlap(whole_text, True, True, "unknown")

        with_deadline = dict(whole_text, D="Day 30")
        self.assertEqual(
            table.day25_overlap(with_deadline, True, True, True),
            "not_applicable",
        )

    def test_minimal_blocking_groups_prunes_supersets(self):
        menu = table.coherent_menu()
        # Force D to Day 30 or Day 60: Arden and Breva form a 2-party minimal block.
        deadlines_only = [t for t in menu if t["D"] != "omitted"]
        self.assertEqual(
            table.minimal_blocking_groups("allowed", menu=deadlines_only),
            [("Arden", "Breva")],
        )
        # Force D to Day 30 only: Breva alone blocks.
        day30_only = [t for t in menu if t["D"] == "Day 30"]
        self.assertEqual(
            table.minimal_blocking_groups("allowed", menu=day30_only),
            [("Breva",)],
        )

    def test_cli_json(self):
        raw = subprocess.check_output(
            [sys.executable, str(Path(table.__file__)), "--json"],
            text=True,
        )
        data = json.loads(raw)
        self.assertEqual(data["coherent_menu_size"], 54)
        self.assertEqual(data["by_reservation"]["allowed"]["surviving_count"], 1)
        self.assertEqual(data["by_reservation"]["unavailable"]["surviving_count"], 0)
        self.assertEqual(
            data["by_reservation"]["unavailable"]["minimal_blocking_groups"],
            [list(table.PARTIES)],
        )


if __name__ == "__main__":
    unittest.main()
