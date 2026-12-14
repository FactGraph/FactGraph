.PHONY: serve fetch check verify proof

serve:
	cargo run --locked --release -- serve

fetch:
	./data/fetch.sh

check:
	cd data && shasum -a 256 -c SHA256SUMS
	cargo fmt --check
	cargo test --locked --release
	cargo clippy --locked --release --all-targets -- -D warnings
	node --check web/app.js
	node --check web/map.js
	node --test experiments/*/*.test.js

proof:
	cd experiments/004-cyrus && lake exe cache get Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
	cd experiments/004-cyrus && lake env lean ../../proof/Twin.lean

verify: check proof
	cargo build --locked --release
	uv run --no-project --with numpy --with scipy python tests/independent.py
