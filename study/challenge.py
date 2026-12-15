"""Check that the independent verifiers reject specific corruptions in temporary copies."""
from pathlib import Path
import subprocess
import sys
import tempfile

root = Path("study")
base = (root / "replay.tsv").read_text()
cases = [
    ("First decision changed", "verify", "D\tbase\t0\tD\t", "D\tbase\t0\tB\t", "('072', 'base'"),
    ("Revised decision changed", "check", "P\tcentral\t0\tD\t", "P\tcentral\t0\tB\t", "('072', 'central'"),
    ("Wrong consequence of zero historical grants", "check",
     "E\tobs.citz0.grants\tcase1.delay\t0\t0.000000000",
     "E\tobs.citz0.grants\tcase1.delay\t0\t1.000000000",
     "('obs.citz0.grants', 'case1.delay'"),
    ("Legal source edge removed", "check_paths",
     "case1.argument1.bridge,cit2,obs.cit0.scope",
     "case1.argument1.bridge,obs.cit0.scope", "('drop.cit2', 1"),
]
assert __debug__
with tempfile.TemporaryDirectory(dir="study-input") as private:
    copy = Path(private) / "mutant.tsv"
    for name, script, old, new, witness in cases:
        assert base.count(old) == 1
        copy.write_text(base.replace(old, new))
        test = subprocess.run([sys.executable, root / (script + ".py"), copy],
                              capture_output=True, text=True)
        error = test.stderr.splitlines()[-1] if test.stderr else ""
        assert (test.returncode != 0 and error.startswith("AssertionError: ")
                and witness in error), (name, test.returncode, error)
        print(name, "rejected by", script + ".py")
assert base == (root / "replay.tsv").read_text()
