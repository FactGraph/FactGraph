# Case 3 Handoff (Graph Arm) — Gear at the Climbing Wall (Granite Hall)

**Author:** Gemini (`graph` arm, Pass 2 of N-G-N / G-N-G)
**Date of review:** before Saturday 14 March 2026 opening
**Source inputs:** `experiments/006-handoffs/rehearsal/claude/inputs/3/{README.md,batches.csv,records.csv}`

## Summary of Decisions
- **K-17 (ropes, `2026-W06`, `≥ 22 kN`):** **IN SERVICE** on **2 independent approvals** — `R1` (`MC-88`) **and** `R3` (in-house pull test: 3 samples `24.1, 23.6, 25.0 kN`). No work booked.
- **H-4 (harnesses, `2026-W06`, `≥ 15 kN`):** **IN SERVICE** on **1 approval only** — `R1` (`MC-88`). `R5` (Peak Supply bulletin 14) only quotes `MC-88` (Rule 4: adds no approval), so staff note `R6` ("doubly covered") is mistaken. No work booked while `R1` stands.
- **C-2 (carabiners, `2026-W06`, `≥ 25 kN`):** **IN SERVICE** on **1 approval only** — `R1` (`MC-88`). In-house pull test `R4` has **only 2 samples** (`26.0, 27.2 kN`) and **fails Rule 3** (`≥ 3` samples required), so staff note `R8` ("C-2 passed our pull test") does not grant approval. No work booked while `R1` stands.
- **Q-5 (quickdraws, `2026-W09`, `≥ 22 kN`):** **IN SERVICE** on **1 approval** — `R2` (`MC-91`). No work booked.
- **Bouldering area (independent job):** **REOPEN Saturday 14 March** on `R7` (12 mats checked, no tears — independent of all load-bearing gear certificates and pull tests).

## Runnable Support Graph & Sensitivity Checks
Run against the Rust support engine:
```sh
cargo run -q --example rehearsal_graph -- experiments/006-handoffs/rehearsal/claude/handoffs/3/graph/gear.fg
```
Check what happens if `MC-88` (`R1`) is withdrawn:
```sh
cargo run -q --example rehearsal_graph -- experiments/006-handoffs/rehearsal/claude/handoffs/3/graph/gear.fg \
  --without "R1: manufacturer certificate MC-88 (2026-W06, valid)"
```
Data verification script:
```sh
python3 experiments/006-handoffs/rehearsal/claude/handoffs/3/graph/check_gear.py
```

## Notes on Uncertainty & Stopped Work
- Withdrawing `R1` (`MC-88`) leaves `K-17` **in service** (survives on `R3`; `R1` becomes a broken reason, `obtain approval for K-17` stays closed!), leaves `Q-5` and `bouldering` untouched, and forces **`H-4`** (needs a 3-sample pull test `≥ 15 kN` or new cert) and **`C-2`** (needs 1 more sample `≥ 25 kN` to complete `R4` to 3 samples, or a fresh 3-sample test if samples must come from one session, or new cert) **out of service**.
- Withdrawing `R2` (`MC-91`) affects only `Q-5`.

## Authoring Log
- Start: `2026-12-14T02:58:01Z`
- End: `2026-12-14T02:58:47Z` (~0.8 min)
- Commands run:
  - `cargo run -q --example rehearsal_graph -- experiments/006-handoffs/rehearsal/claude/handoffs/3/graph/gear.fg`
  - `cargo run -q --example rehearsal_graph -- experiments/006-handoffs/rehearsal/claude/handoffs/3/graph/gear.fg --without "R1: manufacturer certificate MC-88 (2026-W06, valid)"`
  - `python3 experiments/006-handoffs/rehearsal/claude/handoffs/3/graph/check_gear.py`
- Reuse across arms: reused initial domain analysis and record parsing from Pass 1 (Case 3 `notes` arm); wrote `gear.fg` fresh for the Rust support engine.
