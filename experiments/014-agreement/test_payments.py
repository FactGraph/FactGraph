"""Check the displayed bill and payment options against the towns' gains."""

from fractions import Fraction
from html.parser import HTMLParser
from itertools import product
from pathlib import Path
import unittest


class Payments(HTMLParser):
    def __init__(self):
        super().__init__()
        self.page = []
        self.controls = {}
        self.panel = self.cell = None

    def handle_starttag(self, tag, attrs):
        el = dict(attrs)
        if tag == "input":
            self.controls.setdefault(el["name"], []).append(el["id"])
        elif tag == "section":
            self.panel = {"when": set(el["class"].split()) - {"case"}, "text": [], "values": []}
            self.page.append(self.panel)
        elif tag == "span":
            self.cell = el.get("class")

    def handle_endtag(self, tag):
        if tag == "section":
            self.panel = None
        if tag == "span":
            self.cell = None

    def handle_data(self, data):
        if self.panel is None or not data.strip():
            return
        if self.cell in ("x", "y"):
            self.panel["values"].append((self.cell, 2 * Fraction(data)))
        else:
            self.panel["text"].append(data.strip())


def accepted(total, minimum, step, reading):
    # The towns must accept the split in every row that permits this reading.
    north = {"s": [10, 16], "n": [16, 22], "blank": [10, 16, 22]}[reading]
    menu = range(0, total + 1, step)
    return [(x, y) for x, y in product(menu, repeat=2)
            if x + y == total
            and all(x + minimum <= n and y + minimum <= 32 - n for n in north)]


class AllChoices(unittest.TestCase):
    def test_every_screen(self):
        html = Payments()
        html.feed(Path(__file__).with_name("index.html").read_text(encoding="utf-8"))
        self.assertEqual(html.controls, {
            "terms": ["strict", "weak"], "payments": ["half", "whole"],
            "fee": ["free", "mid", "one"], "reading": ["s", "n", "blank"],
        })
        settings = product(*(html.controls[k] for k in ("terms", "payments", "fee", "reading")))
        for terms, payment, fee, reading in settings:
            choices = {terms, payment, fee, reading}
            with self.subTest(choices=choices):
                panel, = [p for p in html.page if p["when"] <= choices]
                bill = {"free": 24, "mid": 25, "one": 26}[fee]
                minimum = int(terms == "strict")
                step = 1 if payment == "half" else 2
                replies = ["s", "n"] + (["blank"] if reading == "blank" else [])
                options = {r: accepted(bill, minimum, step, r) for r in replies}
                count = sum(1 for _ in product(*options.values()))
                expected = [item for x, y in options[reading] for item in (("x", x), ("y", y))]
                self.assertEqual(panel["values"], expected)
                text = panel["text"]
                self.assertIn(f"Bill of {bill / 2:g}", text)
                self.assertIn("On a blank" if reading == "blank" else "On " + reading.upper(), text)
                self.assertIn({0: "No complete rule", 1: "1 rule works"}.get(
                    count, f"{count} rules work"), text)
                self.assertEqual("No split works" in text, not expected)


if __name__ == "__main__":
    unittest.main()
