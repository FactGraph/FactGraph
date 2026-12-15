"""Copies only. Run from the pinned Lake environment. See results.md."""

import os
from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory
from time import monotonic

PROOF = Path(__file__).resolve().parents[3] / "proof"
# Each case must stop at the expected place or check both applications.
STAGES = ("Interview", "InterviewRun", "InterviewCounts", "InterviewAmounts")


def replace(text, old, new):
    if text.count(old) != 1:
        raise ValueError(f"Expected one occurrence of {old!r}. Review the exercise.")
    return text.replace(old, new)


def cases(text):
    yield "original", text, None, None
    tie = replace(text, "then .gt else .eq", "then .gt else .gt")
    yield "tie", tie, "InterviewAmounts", "unsolved goals"
    verdict = replace(text, "answer out []}", "answer (!out) []}")
    yield "verdict", verdict, "InterviewRun", "finite_run"
    start = text.index("lemma eventually_positive")
    end = text.index("\nvariable {n", start)
    postulate = text[start:end].split(" := by")[0].replace("lemma ", "axiom ") + "\n"
    yield "axiom", text[:start] + postulate + text[end:], "InterviewAmounts", (
        "extra axiom Interview.eventually_positive")
    rename = replace(text, "have hp := power", "have estimate := power")
    yield "rename", replace(rename, "falseNegative hp)", "falseNegative estimate)"), None, None


def check(case, text, expected, diagnostic):
    with TemporaryDirectory() as temp:
        root = Path(temp)
        (root / "Interview.lean").write_text(text)
        for name in STAGES[1:]:
            shutil.copyfile(PROOF / f"{name}.lean", root / f"{name}.lean")
        env = dict(os.environ, LEAN_PATH=temp + os.pathsep + os.environ["LEAN_PATH"])
        print(case, end="", flush=True)
        for name in STAGES:
            args = ["lean", "-DwarningAsError=true"]
            if name in STAGES[:2]:
                args.extend(["-o", f"{name}.olean"])
            start = monotonic()
            run = subprocess.run([*args, f"{name}.lean"], cwd=root, env=env,
                                 stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
            status = "pass" if run.returncode == 0 else "reject"
            print(f"  {name} {status} ({monotonic() - start:.2f}s)", end="", flush=True)
            if run.returncode:
                if name != expected or diagnostic not in run.stdout:
                    raise RuntimeError(f"Unexpected error in {case} at {name}\n{run.stdout}")
                break
        else:
            if expected is not None:
                raise ValueError(f"{case} passed. Expected a failure at {expected}.")
        print()


if __name__ == "__main__":
    for args in cases((PROOF / "Interview.lean").read_text()):
        check(*args)
