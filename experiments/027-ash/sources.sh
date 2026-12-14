#!/bin/sh
# Optional source checks. The ordinary tests use the checked extract.
set -eu
cd "$(dirname "$0")"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
curl -fsSL --retry 2 'https://journals.plos.org/plosone/article/file?type=supplementary&id=10.1371/journal.pone.0188426.s002' -o "$work/S2.xls"
uv run --no-project --with xlrd==2.0.2 python3 -B workbook.py "$work/S2.xls"
curl -fsSL --retry 2 'https://www.nature.com/articles/s41598-022-19896-w.pdf' -o "$work/paper.pdf"
curl -fsSL --retry 2 'https://media.springernature.com/full/springer-static/esm/art%3A10.1038%2Fs41598-022-19896-w/MediaObjects/41598_2022_19896_MOESM3_ESM.pdf' -o "$work/S1.pdf"
python3 -B sites.py --check "$work/paper.pdf" "$work/S1.pdf"
