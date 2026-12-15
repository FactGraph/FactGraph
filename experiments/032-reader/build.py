"""Rebuild the static reader and collect the notices supplied with its sources."""

import hashlib
import json
import os
from pathlib import Path
from subprocess import check_output, run
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

ROOT = Path(__file__).resolve().parents[2]
WEB = ROOT / "docs" / "try"
WASM = "wasm32-unknown-unknown"


def output(*args):
    return check_output(args, cwd=ROOT, text=True).strip()


def notices():
    sysroot = Path(output("rustc", "--print", "sysroot"))
    std = sysroot / "share/doc/rust"
    meta = json.loads(
        output(
            "cargo",
            "metadata",
            "--format-version=1",
            "--locked",
            "--no-default-features",
            "--filter-platform",
            WASM,
        )
    )
    sources = {
        "FactGraph/LICENSE": ROOT / "LICENSE",
        "rust/COPYRIGHT-library.html": std / "COPYRIGHT-library.html",
    }
    for f in (std / "licenses").glob("*.txt"):
        sources["rust/licenses/" + f.name] = f
    for p in meta["packages"]:
        if p["name"] == "factgraph":
            continue
        prefix = p["name"] + "-" + p["version"]
        root = Path(p["manifest_path"]).parent
        files = [
            f
            for f in root.iterdir()
            if f.is_file()
            and f.name.lower().startswith(("license", "copyright", "notice"))
        ]
        if not files:
            raise ValueError(f"Check notices for {prefix}")
        for file in files:
            sources[f"{prefix}/{file.name}"] = file
    # ZipInfo starts with a fixed date. Keep file names and order stable too.
    with ZipFile(WEB / "notices.zip", "w") as z:
        for name, path in sorted(sources.items()):
            z.writestr(ZipInfo(name), path.read_bytes(), compress_type=ZIP_DEFLATED)


def main():
    # Use the native library's source and lock file. Keep host
    # paths out of potential Rust error messages in the published binary.
    target = Path(os.environ.get("CARGO_TARGET_DIR", "target"))
    if not target.is_absolute():
        target = ROOT / target
    run(
        [
            "cargo",
            "rustc",
            "--locked",
            "--target",
            WASM,
            "--profile",
            "reader",
            "--no-default-features",
            "--lib",
            "--crate-type",
            "cdylib",
            "--",
            "-C",
            "link-arg=--max-memory=67108864",
            f"--remap-path-prefix={ROOT}=.",
            f"--remap-path-prefix={Path.home()}=~",
        ],
        cwd=ROOT,
        check=True,
    )
    module = (target / WASM / "reader/factgraph.wasm").read_bytes()
    if any(bytes(path) in module for path in (ROOT, Path.home())):
        raise ValueError("Local path in module")
    notices()
    (WEB / "reader.wasm").write_bytes(module)
    print(output("rustc", "--version"))
    print(hashlib.sha256(module).hexdigest(), "reader.wasm")


if __name__ == "__main__":
    main()
