"""Check the numbers a reader sees for every possible bulletin size."""

from html.parser import HTMLParser
from pathlib import Path
import unittest


class Exhibit(HTMLParser):
    """Group the variable numbers in the page by radio choice and section."""

    def __init__(self):
        super().__init__()
        self.choices = []
        self.sections = {name: {} for name in ("answer", "legend", "cells", "sum", "equation")}
        self.section = self.key = None

    def handle_starttag(self, tag, attrs):
        el = dict(attrs)
        style = el.get("class", "")
        if tag == "input" and el.get("name") == "total":
            self.choices.append(int(el["value"]))
        if tag == "figcaption":
            self.section = "legend"
        elif tag == "tbody":
            self.section = "cells"
        elif style in ("answer", "calculation", "formula"):
            self.section = {"answer": "answer", "calculation": "sum", "formula": "equation"}[style]
        elif tag == "span" and style.startswith("v"):
            self.key = int(style[1:])

    def handle_endtag(self, tag):
        if tag == "span":
            self.key = None

    def handle_data(self, data):
        if self.key is not None:
            numbers = self.sections[self.section].setdefault(self.key, [])
            numbers.append(int(data.replace(",", "").rstrip("%")))


class MissingTotal(unittest.TestCase):
    def test_every_total_has_a_complete_table(self):
        page = Exhibit()
        page.feed(Path(__file__).with_name("index.html").read_text(encoding="utf-8"))
        # Each judge votes against 320 proposals. Iterate over all possible
        # sizes of the intersection of those two lists.
        found = []
        for overlap in range(321):
            shown = 1600 - (640 - overlap)
            draws, rem = divmod(shown, 64)
            if rem:
                continue
            found.append(shown)
            aa, ad, af, da, dd, df, fa, fd, ff = page.sections["cells"][shown]
            self.assertEqual((aa, dd, df, fd, ff), (overlap, draws, 7*draws, 7*draws, 49*draws))
            self.assertGreaterEqual(min(page.sections["cells"][shown]), 0)
            self.assertEqual((aa+ad+af, da+dd+df, fa+fd+ff), (320, 160, 1120))
            self.assertEqual((aa+da+fa, ad+dd+fd, af+df+ff), (320, 160, 1120))
            loss = aa + ad + da
            self.assertEqual(page.sections["legend"][shown], [shown, af+fa, loss])
            self.assertEqual(page.sections["sum"][shown], [aa, ad, da, loss])
            self.assertEqual(page.sections["equation"][shown], [ff, dd, loss])
            self.assertEqual(ff - dd - 640, loss)
            rate, total = page.sections["answer"][shown]
            self.assertEqual(total, loss)
            self.assertEqual(rate * 16, loss)
        self.assertEqual(page.choices, found)
        self.assertEqual(len(found), 6)


if __name__ == "__main__":
    unittest.main()
