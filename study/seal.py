"""List the hashes of the tracked, local evidence package and its Rust dependencies."""
from hashlib import sha256
from pathlib import Path
from subprocess import check_output

targets = [
    "study", "Cargo.toml", "Cargo.lock", "src", "examples/nz.rs", "examples/nz",
    "data/SHA256SUMS", "data/Hoyt.sha256", "tests/witness.rs", "tests/withdrawals.rs",
    "tests/decisions.rs", "tests/scope.rs", "tests/mask.rs",
]
paths = set(check_output(["git", "ls-files", "-z", "--", *targets]).decode().split("\0"))
paths.discard("")
paths.discard("study/SHA256SUMS")
assert set(targets) - {"study", "src", "examples/nz"} <= paths
assert {"study/answers.tsv", "study/replay.tsv", "study/guide.md", "study/audit.md",
        "src/support.rs", "examples/nz/arguments.rs", "study/seal.py"} <= paths
assert len([key for key in paths if key.startswith("study/traces/")]) == 30
for key in sorted(paths):
    path = Path(key)
    assert path.is_file() and not path.is_symlink()
    print(sha256(path.read_bytes()).hexdigest(), key, sep="  ")
