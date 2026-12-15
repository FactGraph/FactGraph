#!/bin/bash
# Run at the checkout root.
set -euo pipefail
umask 077
mkdir -p study-input
unset PYTHONOPTIMIZE
shasum -a 256 -c study/first.sha256
python3 study/prepare.py
python3 study/compile.py
if [[ ${1:-} == --build ]]; then
    bash study/build.sh >study-input/fresh.tsv 2>study-input/fresh.log || { tail -30 study-input/fresh.log; exit 1; }
    awk '/^[NDPEV]\t/' study-input/fresh.tsv >study-input/canonical.tsv
    cmp study-input/canonical.tsv study/replay.tsv
elif [[ -n ${1:-} ]]; then echo "Usage: bash study/reproduce.sh [--build]" >&2; exit 1
fi
python3 study/history.py | diff study/history.txt -
python3 study/verify.py study/first/replay.tsv >study-input/first-check.log
python3 study/verify.py study/replay.tsv >study/legacy-check.txt
python3 study/check.py study/replay.tsv >study/check.txt
python3 study/robust.py study/replay.tsv >study/audit.txt
python3 study/report.py study/replay.tsv
python3 study/diagnostics.py study/replay.tsv
python3 study/price_audit.py study/replay.tsv
python3 study/check_paths.py study/replay.tsv >study/path-check.txt
python3 study/combinations.py
python3 study/challenge.py >study/negative-tests.txt
python3 study/integrity.py
if [[ -f study/SHA256SUMS ]]; then
    shasum -a 256 -c study/SHA256SUMS >study-input/verified.log
    python3 study/seal.py | cmp study/SHA256SUMS -
fi
