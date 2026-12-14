.PHONY: serve fetch check verify proof research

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
	$(MAKE) research

# The reading trial calls the binary directly for each view. Build once.
research:
	cargo build --locked --release --example rehearsal_graph
	FACTGRAPH_REHEARSAL_GRAPH="$${CARGO_TARGET_DIR:-target}/release/examples/rehearsal_graph" python3 -B -m unittest discover -s experiments/011-readings
	python3 -B -m unittest discover -s experiments/012-logarithms

proof:
	cd experiments/004-cyrus && lake exe cache get Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
	cd experiments/004-cyrus && lake env lean ../../proof/Twin.lean

verify: check proof
	cargo build --locked --release
	uv run --no-project --with numpy --with scipy python tests/independent.py
