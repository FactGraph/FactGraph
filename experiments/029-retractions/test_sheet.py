"""Offline checks on the distributed workbook. Recalculate for the full test."""

from pathlib import Path
import re
import unittest
from xml.etree import ElementTree as ET
from zipfile import ZipFile


BOOK = Path(__file__).resolve().parents[2] / "docs/blog/when-no-studies-remain/worksheet.xlsx"
NS = "{http://schemas.openxmlformats.org/spreadsheetml/2006/main}"


class BlankTemplate(unittest.TestCase):
    def test_readout_points_to_the_split_and_input_checks(self):
        with ZipFile(BOOK) as archive:
            sheet = ET.fromstring(archive.read("xl/worksheets/sheet1.xml"))
        formulas = {cell.get("r"): cell.findtext(f"{NS}f") for cell in sheet.iter(f"{NS}c")}
        self.assertEqual(formulas["B8"], "SUM(Entries!T2:T3903)")
        for cell, col in {"B16": "W", "B17": "AF", "B28": "U", "C28": "AH",
                          "D28": "AC", "E28": "AG"}.items():
            self.assertEqual(formulas[cell],
                             f'IF($B$8=3902,SUM(Entries!{col}2:{col}3903),"")')

    def test_blank_with_formulas_only(self):
        with ZipFile(BOOK) as archive:
            self.assertEqual([p for p in archive.namelist() if p.startswith("xl/worksheets/")],
                             ["xl/worksheets/sheet1.xml", "xl/worksheets/sheet2.xml"])
            self.assertFalse(any(p.endswith(".bin") or "externalLinks" in p
                                 for p in archive.namelist()))
            for path in archive.namelist():
                if path.endswith(".rels"):
                    self.assertNotIn(b'TargetMode="External"', archive.read(path))
            sheet = ET.fromstring(archive.read("xl/worksheets/sheet2.xml"))
        rows = sheet.findall(f"{NS}sheetData/{NS}row")
        self.assertEqual(len(rows), 3903)
        for n, row in enumerate(rows[1:], start=2):
            cells = row.findall(f"{NS}c")
            self.assertEqual([c.get("r") for c in cells], [
                f"{col}{n}" for col in "T U V W X Y Z AA AB AC AD AE AF AG AH AI".split()
            ])
            for cell in cells:
                formula = cell.findtext(f"{NS}f")
                if not formula or cell.findtext(f"{NS}v"):
                    self.fail(f"Expected only a formula at {cell.get('r')}")
                if cell.get("r") == f"AF{n}":
                    self.assertEqual(formula, f'IF($T{n}=1,AA{n}-W{n},"")')
                refs = re.findall(r"\b[A-Z]+(\d+)\b", formula)
                if not refs or set(refs) != {str(n)}:
                    self.fail(f"Check references at {cell.get('r')}")


if __name__ == "__main__":
    unittest.main()
