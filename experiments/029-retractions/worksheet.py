# /// script
# requires-python = ">=3.11"
# dependencies = ["openpyxl==3.1.5"]
# ///
"""Generate the blank workbook, without the authors' data or any macros."""

import argparse
from datetime import datetime
from io import BytesIO
from pathlib import Path
import re
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

from openpyxl import Workbook
from openpyxl.styles import Alignment, Font, PatternFill
from openpyxl.utils import get_column_letter as letter

N = 3902
INK, BLUE, TEAL, PALE, PAPER = "182B3A", "1C4762", "136455", "E0F2EB", "F4F6F7"
SOURCE = ("RCTs srfile doi retractionofdataissues srid maid noofstudies noofretraction "
          "methods effectsize type all_es all_lci all_uci all_p exclude_es exclude_lci "
          "exclude_uci exclude_p").split()
# The original sheet uses two decimals for P. Classing .05 with higher
# values gives the published classification on these data.
RULES = [
    ("Complete", 'IF(COUNTA(A@:S@)=0,"",--AND(B@<>"",J@<>"",COUNT(F@:H@,L@,O@:S@)=9,G@>0,H@<=G@,H@>=0))'),
    ("Four zeros", '--AND(P@=0,Q@=0,R@=0,S@=0)'),
    ("Edited estimate", 'IF(AND(U@=1,H@<G@),1,P@)'),
    ("Special", '--AND(V@=0,Q@=0,R@=0,S@=0)'),
    ("Null", 'IF(OR(EXACT(J@,"OR"),EXACT(J@,"RR"),EXACT(J@,"HR"),EXACT(J@,"IRR"),'
             'EXACT(J@,"Ratio of mean")),1,IF(OR(EXACT(J@,"RD"),EXACT(J@,"MD"),'
             'EXACT(J@,"WMD"),EXACT(J@,"SMD"),EXACT(J@,"SMD-Cochen"),'
             'EXACT(J@,"SMD-Hedge"),EXACT(J@,"hedges"),EXACT(J@,"NA")),0,""))'),
    ("Direction", '--OR(W@=1,IF(ISNUMBER(X@),(L@-X@)*(V@-X@)<0,FALSE()))'),
    ("Significance", '--OR(W@=1,(O@<0.05)<>(S@<0.05))'),
    ("Both", 'Y@*Z@'),
    ("Either", 'MAX(Y@:Z@)'),
    ("P tie", '--OR(O@=0.05,S@=0.05)'),
    ("Can change sig.", 'AC@*(1-W@)'),
    ("Can change both", 'AD@*Y@'),
    ("Numerical both", 'AA@-W@'),
    ("P out of range", '--OR(O@<0,O@>1,S@<0,S@>1)'),
    ("Equal counts", '--(G@=H@)'),
    ("Strict P test", '--OR(W@=1,(O@-0.05)*(S@-0.05)<0)'),
]


def style(cell, fill, ink, size=11, bold=False, align="left"):
    cell.font = Font(name="Calibri", size=size, bold=bold, color=ink)
    cell.fill = PatternFill("solid", fgColor=fill)
    cell.alignment = Alignment(horizontal=align, vertical="center", indent=1, wrap_text=True)


def input_sheet(ws):
    ws.freeze_panes = "C2"
    ws.sheet_view.showGridLines = True
    ws.sheet_properties.pageSetUpPr.fitToPage = True
    ws.row_dimensions[1].height = 38
    headers = SOURCE + [name for name, formula in RULES]
    for col, title in enumerate(headers, 1):
        cell = ws.cell(1, col, title)
        style(cell, BLUE if col <= len(SOURCE) else TEAL, "FFFFFF", 10, True)
        ws.column_dimensions[letter(col)].width = min(28, max(13, len(title) + 4))
    for n in range(2, N + 2):
        for i, (_, rule) in enumerate(RULES):
            expr = rule if i == 0 else f'IF($T@=1,{rule},"")'
            ws.cell(n, len(SOURCE) + i + 1, "=" + expr.replace("@", str(n)))
    ws.auto_filter.ref = f"A1:{letter(len(headers))}{N+1}"
    ws.sheet_properties.tabColor = BLUE


def summary(ws):
    ws.sheet_view.showGridLines = False
    ws.sheet_properties.tabColor = TEAL
    ws.sheet_properties.pageSetUpPr.fitToPage = True
    ws.print_options.horizontalCentered = True
    ws.page_setup.fitToWidth = ws.page_setup.fitToHeight = 1
    for i, width in enumerate((33, 17, 21, 16, 17), 1):
        ws.column_dimensions[letter(i)].width = width

    def line(n, text, bg=PAPER, ink=INK, bold=False, size=11, height=23):
        ws.merge_cells(start_row=n, start_column=1, end_row=n, end_column=5)
        style(ws.cell(n, 1, text), bg, ink, size, bold)
        ws.row_dimensions[n].height = height

    def cells(n, values, bg="FFFFFF", ink=INK, bold=False):
        for col, value in enumerate(values, 1):
            style(ws.cell(n, col, value), bg, ink, 11, bold, "left" if col == 1 else "right")
        ws.row_dimensions[n].height = 28

    def ready(expr):
        return f'=IF($B$8={N},{expr},"")'

    def total(col):
        return f"SUM(Entries!{col}2:{col}{N+1})"

    def four(n, name, sig, joint, union):
        cells(n, [name, ready(total("Y")), ready(sig), ready(joint), ready(union)],
              PALE if n == 11 else PAPER, INK, n == 11)

    line(1, "Counting changes after trial retractions", INK, "FFFFFF", True, 18, 38)
    line(2, "VITALITY Study I     /     Xu and colleagues, The BMJ (2025)     /     doi.org/10.1136/bmj-2024-082068", BLUE, "FFFFFF")
    line(3, "1   Download the workbook from osf.io/ukg3j. Choose the sheet named Remove dup.")
    line(4, "2   In the name box beside the formula bar, enter A2:S3903 and press Return. Copy the selection.")
    line(5, "3   Open Entries here. Paste values only into A2. Keep the formulas from T onwards. Return to this tab.")
    line(6, "The counts below use the rule on page 394 of the supplement. They do not assess any treatment.", PALE, TEAL, True)
    cells(8, ["Complete rows", "=" + total("T"), "Expected", N, ""], PAPER, INK, True)
    cells(10, ["Raw counts", "Direction", "Significance", "Both", "Either"], INK, "FFFFFF", True)
    four(11, "Published comparison", total("Z"), total("AA"), total("AB"))
    four(12, "Strict test on sheet values", total("AI"),
         "SUMPRODUCT(Entries!Y2:Y3903,Entries!AI2:AI3903)",
         total("Y") + "+" + total("AI") + "-D12")
    line(13, "For the published count, 0.05 goes with larger P values. A strict test on the sheet treats 0.05 as equal.")
    cells(15, ["Breakdown of both", "Rows", " ", " ", " "], INK, "FFFFFF", True)
    for n, label, col in [(16, "Special rule", "W"), (17, "Two numerical crossings", "AF")]:
        cells(n, [label, ready(total(col)), "", "", ""], PALE if n == 16 else PAPER, TEAL, True)
    line(18, "The special rule counts a row when all four fields after exclusion are zero after the code’s first edit.")
    line(19, "Filter Entries by W or AF for the two groups. Columns B and F identify each analysis in the source file.")
    cells(21, ["If ties can go either way", "Direction", "Significance", "Both", "Either"], INK, "FFFFFF", True)
    four(22, "Lowest possible", "C12", "D12", "E12")
    four(23, "Highest possible", "C12+" + total("AD"), "D12+" + total("AE"),
         "E12+" + total("AD") + "-" + total("AE"))
    line(24, "Keep the reported estimates fixed and vary each P entry of 0.05 independently. Filter AE for 1.")
    line(25, "These are limits on the counts under that assumption. They are not confidence intervals.")
    cells(27, ["Input checks", "Four zeros", "Equal counts", "P ties", "P beyond 0 to 1"],
          INK, "FFFFFF", True)
    cells(28, ["Rows", *(ready(total(c)) for c in ("U", "AH", "AC", "AG"))], PAPER)
    line(29, "A row count cannot verify the source or rule out duplicates. Keep all rows in their original order.")
    line(30, "The formulas preserve the supplied values, including P entries outside the interval from 0 to 1.")


def create():
    book = Workbook()
    book.properties.creator = "Open research worksheet"
    book.properties.created = datetime(2026, 12, 15)
    ws = book.active
    ws.title = "Readout"
    summary(ws)
    input_sheet(book.create_sheet("Entries"))
    buffer = BytesIO()
    book.save(buffer)
    # Keep timestamps and compression fixed for reproducible builds.
    data = BytesIO()
    with ZipFile(buffer) as src, ZipFile(data, "w") as dst:
        for name in sorted(src.namelist()):
            payload = src.read(name)
            if name == "docProps/core.xml":
                payload = re.sub(rb">[0-9]{4}-[0-9-]+T[0-9:]+Z<", b">2026-12-15T00:00:00Z<", payload)
            info = ZipInfo(name, (2026, 12, 15, 0, 0, 0))
            info.create_system = 3
            dst.writestr(info, payload, compress_type=ZIP_DEFLATED, compresslevel=9)
    return data.getvalue()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("destination", type=Path)
    args = parser.parse_args()
    with args.destination.open("xb") as output:
        output.write(create())
