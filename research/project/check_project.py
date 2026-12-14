"""Read a dated project record through FactGraph. Never run or alter a build."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
GRAPH = HERE / "project.graph"
FILES = json.loads((HERE / "files.json").read_text())
RUNNER = os.environ.get("FACTGRAPH_REHEARSAL_GRAPH") or ROOT / "target/release/examples/rehearsal_graph"


def compare(root, simulated=()):
    """A single file can belong to several checks."""
    paths = {name for group in FILES.values() for name in group["files"]}
    unknown = set(simulated) - paths
    if unknown:
        raise ValueError(f"No recorded check covers {sorted(unknown)}")
    actual = {}
    for name in paths:
        try:
            actual[name] = sha256((root / name).read_bytes()).hexdigest()
        except FileNotFoundError:
            actual[name] = None
    changed = {}
    for group in FILES.values():
        mismatch = [name for name, expected in group["files"].items()
                    if actual[name] != expected or name in simulated]
        if mismatch:
            changed[group["premise"]] = mismatch
    return changed


def names(path, *kinds):
    for line in path.read_text().splitlines():
        kind, sep, name = line.partition("|")
        if sep and kind.strip() in kinds:
            yield name.strip()


def check(target, absent=(), graph=GRAPH):
    args = [RUNNER, graph, "--missing", target, "--json"]
    for leaf in dict.fromkeys(absent):
        args.extend(["--without", leaf, "--allow", leaf])
    return json.loads(subprocess.check_output(args))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--edit", action="append", default=[], metavar="PATH",
                        help="also treat this repository file as changed, without touching it")
    parser.add_argument("--without", action="append", default=[], metavar="PREMISE",
                        help="also set aside a named observation or assumption")
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()
    try:
        changes = compare(ROOT, args.edit)
    except ValueError as exc:
        parser.error(str(exc))
    absent = [*changes, *args.without]
    unknown = set(absent).difference(names(GRAPH, "observation", "assumption"))
    if unknown:
        parser.error(f"No observation or assumption named {sorted(unknown)}")
    reports = [check(name, absent) for name in names(GRAPH, "claim")]
    if args.json:
        print(json.dumps(dict(simulated=args.edit, files=changes, declined=args.without,
                              reports=reports), indent=2))
        return
    for name in args.edit:
        print("Simulated edit:", name)
    for name, files in changes.items():
        print("Set aside:", name, "for", ", ".join(files))
    for name in args.without:
        print("Set aside:", name)
    for report in reports:
        print(f"{report['status']:10} {report['target']}")
        for option in report["support"]["additions"]:
            missing = option["observations"] + option["assumptions"]
            print("  Would suffice:", " + ".join(missing))


if __name__ == "__main__":
    main()
