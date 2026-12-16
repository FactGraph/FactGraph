.PHONY: reader serve fetch fetch-hoyt fetch-redshifts prepare-refit check-galaxy check-recheck check check-calibration verify proof proof-judges proof-tables proof-agreement proof-cuts proof-decisions proof-forecasts proof-packages proof-counts proof-disclosure proof-announcement proof-odds proof-influence proof-ages proof-overlap proof-pairing proof-entrances proof-priority proof-interview proof-hidden proof-directions proof-pairs proof-two-deletions proof-three-dimensions proof-beyond-four proof-six prepare-announcements research

# Rebuild the browser module on a machine with wasm32-unknown-unknown.
reader:
	python3 -B experiments/032-reader/build.py

serve:
	cargo run --locked --release -- serve

fetch: fetch-hoyt fetch-redshifts
	./data/fetch.sh

fetch-hoyt:
	./data/fetch.sh --hoyt

fetch-redshifts:
	./data/fetch.sh --redshifts

check-calibration:
	cd data && shasum -a 256 -c Hoyt.sha256
	cargo build --locked --release --bin factgraph
	FACTGRAPH_SKY="$${CARGO_TARGET_DIR:-target}/release/factgraph" python3 -B -m unittest discover -s experiments/025-calibration

check:
	cd data && shasum -a 256 -c SHA256SUMS
	cargo fmt --check
	cargo test --locked --release
	cargo clippy --locked --release --all-targets -- -D warnings
	node --check web/app.js
	node --check web/map.js
	node --check docs/try/reader.js
	node --check docs/try/app.js
	node --check experiments/032-reader/browser.cjs
	node --input-type=module --check < docs/try/five.js
	node --check experiments/034-priority/browser.cjs
	node --check experiments/036-recovery/browser.cjs
	node --test experiments/*/*.test.js
	$(MAKE) research
	$(MAKE) check-calibration

# Build each example once before the independent Python checks.
research:
	python3 -B papers/beyond-four/check.py
	python3 -B papers/beyond-four/recount.py
	python3 -B papers/six-in-space/check.py
	python3 -B papers/six-in-space/joined/check.py
	python3 -B papers/six-in-space/joined/batches.py
	python3 -B papers/six-in-space/joined/corners.py
	python3 -B papers/six-in-space/joined/period.py
	python3 -B research/rounds/028/chains.py
	python3 -B research/rounds/028/batches.py
	python3 -B research/rounds/028/trim.py
	python3 -B research/rounds/028/corners.py
	python3 -B research/rounds/025/counts.py
	python3 -B research/rounds/025/anchors.py
	python3 -B research/rounds/028/check.py
	python3 -B -m unittest discover -s research
	python3 -B -m unittest discover -s research/costs -p forecast.py
	python3 -B -m unittest discover -s research/rounds/002
	python3 -B -m unittest discover -s research/rounds/019
	cargo test --locked --release --example agreement --example clocks --example antalya --example packages
	python3 -B experiments/010-judges/solve.py
	python3 -B -m unittest discover -s experiments/010-judges
	cargo build --locked --release --example rehearsal_graph --example clocks --example shared --example forecasts --example packages --example chair --example calendar --example adaptive
	FACTGRAPH_REHEARSAL_GRAPH="$${CARGO_TARGET_DIR:-target}/release/examples/rehearsal_graph" python3 -B -m unittest discover -s experiments/011-readings
	FACTGRAPH_REHEARSAL_GRAPH="$${CARGO_TARGET_DIR:-target}/release/examples/rehearsal_graph" python3 -B -m unittest discover -s research/project
	python3 -B -m unittest discover -s experiments/012-logarithms
	FACTGRAPH_REHEARSAL_GRAPH="$${CARGO_TARGET_DIR:-target}/release/examples/rehearsal_graph" python3 -B -m unittest discover -s experiments/013-revisions
	python3 -B -m unittest discover -s experiments/014-agreement
	FACTGRAPH_CLOCKS="$${CARGO_TARGET_DIR:-target}/release/examples/clocks" python3 -B -m unittest discover -s experiments/015-clocks
	FACTGRAPH_SHARED="$${CARGO_TARGET_DIR:-target}/release/examples/shared" python3 -B -m unittest discover -s experiments/016-shared
	FACTGRAPH_FORECASTS="$${CARGO_TARGET_DIR:-target}/release/examples/forecasts" python3 -B -m unittest discover -s experiments/017-forecasts
	python3 -B -m unittest discover -s experiments/018-antalya
	FACTGRAPH_REHEARSAL_GRAPH="$${CARGO_TARGET_DIR:-target}/release/examples/rehearsal_graph" python3 -B -m unittest discover -s experiments/018-antalya/response
	FACTGRAPH_REHEARSAL_GRAPH="$${CARGO_TARGET_DIR:-target}/release/examples/rehearsal_graph" python3 -B -m unittest discover -s experiments/019-paragraph
	FACTGRAPH_PACKAGES="$${CARGO_TARGET_DIR:-target}/release/examples/packages" python3 -B -m unittest discover -s experiments/020-packages
	python3 -B -m unittest discover -s experiments/021-counts
	python3 -B -m unittest discover -s experiments/022-disclosure
	python3 -B -m unittest discover -s experiments/023-calendar
	python3 -B -m unittest discover -s experiments/024-odds
	python3 -B -m unittest discover -s experiments/026-recheck
	python3 -B -m unittest discover -s experiments/027-ash
	FACTGRAPH_ADAPTIVE="$${CARGO_TARGET_DIR:-target}/release/examples/adaptive" python3 -B -m unittest discover -s experiments/028-adaptive
	python3 -B -m unittest discover -s experiments/029-retractions
	python3 -B -m unittest discover -s experiments/030-overlap
	python3 -B -m unittest discover -s experiments/031-pairing
	python3 -B -m unittest discover -s experiments/033-entrances
	FACTGRAPH_REHEARSAL_GRAPH="$${CARGO_TARGET_DIR:-target}/release/examples/rehearsal_graph" python3 -B -m unittest discover -s experiments/034-priority
	FACTGRAPH_REHEARSAL_GRAPH="$${CARGO_TARGET_DIR:-target}/release/examples/rehearsal_graph" python3 -B -m unittest discover -s experiments/035-rail
	FACTGRAPH_REHEARSAL_GRAPH="$${CARGO_TARGET_DIR:-target}/release/examples/rehearsal_graph" python3 -B -m unittest discover -s experiments/036-recovery
	python3 -B -m unittest discover -s experiments/037-directions
	python3 -B research/rounds/006/replay.py
	python3 -B -m unittest discover -s research/rounds/006
	FACTGRAPH_REHEARSAL_GRAPH="$${CARGO_TARGET_DIR:-target}/release/examples/rehearsal_graph" node experiments/032-reader/compare.cjs
	FACTGRAPH_REHEARSAL_GRAPH="$${CARGO_TARGET_DIR:-target}/release/examples/rehearsal_graph" python3 -B -m unittest discover -s research/rounds/008

proof:
	cd experiments/004-cyrus && lake exe cache get Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
	cd experiments/004-cyrus && lake env lean ../../proof/Twin.lean

proof-judges:
	cd experiments/004-cyrus && lake exe cache get Mathlib.Data.Real.Basic Mathlib.Tactic.Linarith Mathlib.Tactic.NormNum
	python3 -B experiments/010-judges/solve.py
	python3 -B experiments/010-judges/prove.py

proof-tables:
	cd experiments/004-cyrus && lake exe cache get Mathlib.Analysis.Complex.ExponentialBounds Mathlib.Tactic.Linarith Mathlib.Tactic.NormNum
	cargo build --locked --release --example page91
	FACTGRAPH_PAGE91="$${CARGO_TARGET_DIR:-target}/release/examples/page91" python3 -B experiments/012-logarithms/prove_page.py

proof-agreement:
	cd experiments/004-cyrus && lean -DwarningAsError=true ../../proof/Agreement.lean

proof-cuts:
	cargo build --locked --release --example shared
	FACTGRAPH_SHARED="$${CARGO_TARGET_DIR:-target}/release/examples/shared" python3 -B experiments/016-shared/prove.py

proof-forecasts:
	cd experiments/004-cyrus && lake exe cache get Mathlib.Data.Real.Basic Mathlib.Tactic.Linarith Mathlib.Tactic.NormNum
	cargo build --locked --release --example forecasts
	FACTGRAPH_FORECASTS="$${CARGO_TARGET_DIR:-target}/release/examples/forecasts" python3 -B experiments/017-forecasts/prove.py

proof-decisions:
	cargo build --locked --release --example agreement --example clocks --example chair
	python3 -B experiments/014-agreement/prove_decisions.py

proof-packages:
	cargo build --locked --release --example packages
	FACTGRAPH_PACKAGES="$${CARGO_TARGET_DIR:-target}/release/examples/packages" python3 -B experiments/020-packages/prove.py

proof-counts:
	cargo build --locked --release --example chair
	python3 -B experiments/021-counts/prove.py

proof-disclosure:
	python3 -B experiments/022-disclosure/prove.py

prepare-announcements:
	cd experiments/004-cyrus && lake exe cache get Mathlib.Data.Real.Basic Mathlib.Tactic.Linarith Mathlib.Tactic.NormNum Mathlib.Algebra.Order.BigOperators.Group.Finset Mathlib.Algebra.BigOperators.Ring.Finset
	cargo build --locked --release --example calendar --example chair

proof-announcement: prepare-announcements
	python3 -B experiments/023-calendar/prove.py

proof-odds: prepare-announcements
	python3 -B experiments/024-odds/check.py

prepare-refit:
	cd data && shasum -a 256 -c SHA256SUMS Hoyt.sha256
	cargo build --locked --release --example refit

check-galaxy: prepare-refit
	cd data && shasum -a 256 -c Redshifts.sha256
	uv run --no-project --with numpy --with scipy python -B experiments/025-calibration/verify_galaxy.py

check-recheck: prepare-refit
	uv run --no-project --with numpy --with scipy python -B experiments/026-recheck/verify.py

proof-influence: prepare-refit
	cd experiments/004-cyrus && lake exe cache get Mathlib.Data.Real.Basic Mathlib.Tactic.Linarith Mathlib.Tactic.Ring Mathlib.Algebra.Order.BigOperators.Group.Finset Mathlib.Algebra.BigOperators.Ring.Finset
	cd experiments/004-cyrus && lake env lean ../../proof/Influence.lean
	uv run --no-project --with numpy --with scipy python -B experiments/025-calibration/verify_influence.py

proof-ages:
	cd experiments/004-cyrus && lake exe cache get Mathlib.Analysis.SpecialFunctions.Log.Basic Mathlib.Tactic.Linarith
	cd experiments/004-cyrus && lake env lean ../../proof/Recalibration.lean

proof-overlap:
	python3 -B experiments/030-overlap/test_study.py Study.test_exact_inputs_to_the_lean_theorems
	python3 -B experiments/030-overlap/test_repeat.py Repeated.test_lean_inputs
	cd experiments/004-cyrus && lake exe cache get Mathlib.Algebra.BigOperators.Fin Mathlib.Combinatorics.Hall.Finite Mathlib.Algebra.Order.BigOperators.Group.Finset Mathlib.Data.Fintype.BigOperators Mathlib.Tactic.Linarith
	cd experiments/004-cyrus && lake env sh -ec '\
	  out=$$(mktemp -d); cleanup() { rm -rf -- "$$out"; }; trap cleanup EXIT; \
	  lean -DwarningAsError=true -R ../../proof -o "$$out/Overlap.olean" ../../proof/Overlap.lean; \
	  LEAN_PATH="$$out:$$LEAN_PATH" lean -DwarningAsError=true -R ../../proof ../../proof/Gaps.lean; \
	  lean -DwarningAsError=true -R ../../proof ../../proof/Headcounts.lean'

proof-pairing:
	cd experiments/004-cyrus && lake exe cache get Mathlib.Algebra.BigOperators.Ring.Finset Mathlib.Tactic.Ring
	cd experiments/004-cyrus && lake env lean -DwarningAsError=true ../../proof/Paired.lean

proof-entrances:
	cd experiments/004-cyrus && lake exe cache get Mathlib.Data.Finset.Card Mathlib.Data.Finset.Lattice.Union Mathlib.Data.Finset.Max Mathlib.Algebra.Order.BigOperators.Group.Finset
	cd experiments/004-cyrus && lake env lean -DwarningAsError=true ../../proof/Entrances.lean

proof-hidden:
	cd experiments/004-cyrus && lake env lean -DwarningAsError=true ../../proof/Hidden.lean
	cd experiments/004-cyrus && lake exe cache get Mathlib.Combinatorics.Hall.Finite Mathlib.Algebra.Order.BigOperators.Group.Finset Mathlib.Algebra.BigOperators.Ring.Finset Mathlib.Data.Fintype.BigOperators Mathlib.Data.Finset.Prod
	cd experiments/004-cyrus && lake env lean -DwarningAsError=true ../../proof/Audit.lean

proof-interview:
	cd experiments/004-cyrus && lake exe cache get Mathlib.Data.Real.Archimedean Mathlib.MeasureTheory.Measure.Typeclasses.Probability Mathlib.Data.Matrix.Mul Mathlib.Tactic.Linarith
	cd experiments/004-cyrus && lake env sh -ec '\
	  out=$$(mktemp -d); cleanup() { rm -rf -- "$$out"; }; trap cleanup EXIT; \
	  export LEAN_PATH="$$out:$$LEAN_PATH"; \
	  lean -DwarningAsError=true -R ../../proof -o "$$out/Interview.olean" ../../proof/Interview.lean; \
	  lean -DwarningAsError=true -R ../../proof -o "$$out/InterviewRun.olean" ../../proof/InterviewRun.lean; \
	  lean -DwarningAsError=true -R ../../proof ../../proof/InterviewCounts.lean; \
	  lean -DwarningAsError=true -R ../../proof ../../proof/InterviewAmounts.lean'

proof-priority: proof-interview
	cd experiments/004-cyrus && lake exe cache get Mathlib.LinearAlgebra.Matrix.ToLinearEquiv Mathlib.LinearAlgebra.Matrix.NonsingularInverse Mathlib.LinearAlgebra.Basis.VectorSpace Mathlib.Data.Real.Basic Mathlib.Data.Real.Archimedean Mathlib.Data.Matrix.Mul Mathlib.Tactic.Linarith Mathlib.Tactic.Ring
	cd experiments/004-cyrus && lake env sh -ec '\
	  out=$$(mktemp -d); cleanup() { rm -rf -- "$$out"; }; trap cleanup EXIT; \
	  lean -DwarningAsError=true -R ../../proof -o "$$out/Priority.olean" ../../proof/Priority.lean; \
	  LEAN_PATH="$$out:$$LEAN_PATH" lean -DwarningAsError=true -R ../../proof ../../proof/Certificate.lean'

proof-directions proof-pairs proof-two-deletions proof-three-dimensions proof-beyond-four proof-six:
	cd experiments/004-cyrus && lake exe cache get Mathlib.Algebra.BigOperators.Fin Mathlib.Algebra.BigOperators.Ring.Finset Mathlib.Algebra.Order.BigOperators.Group.Finset Mathlib.Analysis.Convex.Radon Mathlib.Data.Fintype.Perm Mathlib.Data.Fintype.Powerset Mathlib.Data.Fintype.Sum Mathlib.Data.Real.Basic Mathlib.LinearAlgebra.Dimension.Finrank Mathlib.LinearAlgebra.FiniteDimensional.Basic Mathlib.Tactic.Linarith Mathlib.Tactic.NormNum Mathlib.Tactic.Ring
	@if test "$@" != proof-directions; then cd experiments/004-cyrus && lake exe cache get Mathlib.Analysis.Convex.Topology Mathlib.Analysis.LocallyConvex.Separation Mathlib.Analysis.Normed.Module.FiniteDimension Mathlib.Data.Nat.Choose.Bounds Mathlib.Tactic.LinearCombination Mathlib.Data.Fin.VecNotation Mathlib.Tactic.FieldSimp Mathlib.Tactic.Positivity $(if $(filter proof-six,$@),Mathlib.Analysis.SpecialFunctions.Log.Basic); fi
	cd experiments/004-cyrus && lake env sh -ec '\
	  src=../../papers/positive-k-bases/lean; out=$$(mktemp -d); \
	  cleanup() { rm -rf -- "$$out"; }; trap cleanup EXIT; export LEAN_PATH="$$out:$$LEAN_PATH"; \
	  for name in Directions Blocks SmallCovers Hemisphere Growth Affine Packing Audit; do \
	    lean -DwarningAsError=true -R "$$src" -o "$$out/$$name.olean" "$$src/$$name.lean"; \
	  done; \
	  if test "$@" != proof-directions; then \
	    src=../../papers/set-pairs/lean; \
	    for name in Exchange Reserve Star Charge Ground Parameters Shape Tuza Critical Keys Core Ledger Anchor Supply Subspaces Equator Selection Omission Retention Threshold Sphere PairsAudit; do \
	      lean -DwarningAsError=true -R "$$src" -o "$$out/$$name.olean" "$$src/$$name.lean"; \
	    done; \
	  fi; \
	  if test "$@" = proof-two-deletions || test "$@" = proof-three-dimensions || test "$@" = proof-beyond-four || test "$@" = proof-six; then \
	    src=../../papers/two-deletions/lean; \
	    for name in Arithmetic Sizes Prices PricesLarge PairsGraph Cut Minimal Leaf Payments Restrictions Finish Orders OrderCount Account Every Threefold Simplex SetCore Weights TwoCore HalfCertificate Pentagon TwoAudit; do \
	      lean -DwarningAsError=true -R "$$src" -o "$$out/$$name.olean" "$$src/$$name.lean"; \
	    done; \
	    lean -DwarningAsError=true -R ../../research/rounds/027 ../../research/rounds/027/Pruning.lean; \
	  fi; \
	  if test "$@" = proof-three-dimensions || test "$@" = proof-beyond-four || test "$@" = proof-six; then \
	    src=../../papers/three-dimensions/lean; \
	    for name in Spokes Diagonals Chart TightList Cycle Neighbours Peel Rotations Accounting ShortTable TallTable FixedArc ArcTables LastSizes ThreeDimensions ThreeAudit; do \
	      lean -DwarningAsError=true -R "$$src" -o "$$out/$$name.olean" "$$src/$$name.lean"; \
	    done; \
	  fi; \
	  if test "$@" = proof-beyond-four || test "$@" = proof-six; then \
	    src=../../papers/beyond-four/lean; \
	    for name in SeparateMisses CoverBudget Inward ReturnTest RepeatCover ReturnAudit GeometricGaps ChartCuts BowLines BlockChart SwitchPair TwoEnds BowedTests AtBows Midpoints LeftRight AcrossTriangle TestDepth TestOrbits SingleContact ContactLines TightCount FinalCuts CutList ThreeMore BeyondFour BowAudit AllDepths Limit GrowthAudit; do \
	      lean -DwarningAsError=true -R "$$src" -o "$$out/$$name.olean" "$$src/$$name.lean"; \
	    done; \
	  fi; \
	  if test "$@" = proof-six; then \
	    src=../../papers/six-in-space/lean; \
	    for name in SixLedger SixTree SixBuild SixLocal SixLabels SixBonus SixContact SixGaps SixGrid SixSites SixPanels SixParallel SixPairs SixInside SixDeck SixDepth SixTight SixLimit SixRate SixCross SixIntersection SixBalance SixWitness SixPull SixProtect SixMove SixAudit; do \
	      lean -DwarningAsError=true -R "$$src" -o "$$out/$$name.olean" "$$src/$$name.lean"; \
	    done; \
	    src=../../papers/six-in-space/joined/lean; \
	    for name in JoinedBridge JoinedPaths JoinedCuts JoinedMarks JoinedGaps JoinedCosts JoinedBudget JoinedProof JoinedPadding JoinedScore JoinedWindow JoinedOrder JoinedRate JoinedFive JoinedAudit \
	      BatchPair BatchWalk BatchSpan BatchSelect BatchGroups BatchFill BatchGain BatchCompare BatchWindow BatchThreshold BatchOrder BatchAudit \
	      TrimLedger TrimLower TrimSites TrimLinks TrimBound TrimFive TrimAudit \
	      CornerSites CornerRotate CornerGaps CornerMain CornerStart CornerGroup CornerPair CornerNest \
	      CornerFinish CornerCount CornerDepth CornerFive CornerGreedy CornerOrder CornerCeiling CornerMatch CornerAudit \
	      CornerSteps CornerPeriod CornerPeriodAudit \
	      CornerTail CornerReplace CornerThree CornerProfile CornerBoundary CornerExact CornerExactAudit \
	      CornerOmit CornerFirst CornerEndpoints CornerRemove CornerRemoveAudit; do \
	      lean -DwarningAsError=true -R "$$src" -o "$$out/$$name.olean" "$$src/$$name.lean"; \
	    done; \
	  fi'

verify: check proof proof-judges proof-tables proof-agreement proof-cuts proof-decisions proof-forecasts proof-packages proof-counts proof-disclosure proof-announcement proof-odds proof-influence proof-ages proof-overlap proof-pairing proof-entrances proof-priority proof-hidden proof-six check-galaxy check-recheck
	cargo build --locked --release
	uv run --no-project --with numpy --with scipy python tests/independent.py
	FACTGRAPH_FORECASTS="$${CARGO_TARGET_DIR:-target}/release/examples/forecasts" uv run --no-project --with numpy --with scipy python -B experiments/017-forecasts/independent.py
