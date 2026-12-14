"""Replay one disputed rule against the current claim and compare the answers."""

import argparse
import json
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

from check import CALL, DECISION, GENERAL, GRAPH, JULY, PERMITTED, find_runner

LABEL = "Replay of a shortcut. The historical claims had different wording."
RULE = f"support | {GENERAL} | {PERMITTED} ; {CALL}"
SOURCES = (DECISION, JULY, CALL)


def compare(runner):
    # Change only one rule. Use precisely the same question in both graphs.
    with TemporaryDirectory() as folder:
        shortcut = Path(folder) / "shortcut.graph"
        shortcut.write_text(GRAPH.read_text(encoding="utf-8") + "\n" + RULE + "\n", encoding="utf-8")
        cmd = [runner, shortcut, "--compare", GRAPH, GENERAL, "--json"]
        for name in SOURCES:
            cmd += ["--vary", name]
        report = json.loads(subprocess.check_output(cmd))
    return dict(replay=LABEL, added_to_first=RULE, comparison=report)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()
    result = compare(find_runner())
    if args.json:
        print(json.dumps(result, indent=2))
        return
    print(result["replay"])
    print("The first graph adds one rule to the second.")
    print(result["added_to_first"])
    diff = result["comparison"]
    print(f'All three sources present    {diff["before"]} / {diff["after"]}')
    for case in diff["differences"]:
        print(f'Withdraw {", ".join(case["without"])}    {case["before"]} / {case["after"]}')
        print(f'Keep {", ".join(case["keep"])}')


if __name__ == "__main__":
    main()
