# Case 1 Handoff (Graph Arm) — Six Village Wells (Harrow Ford)

**Author:** Gemini (`graph` arm, Pass 2 of N-G-N / G-N-G)
**Date of investigation:** 19 March 2026
**Source inputs:** `experiments/006-handoffs/rehearsal/claude/inputs/1/{README.md,calibration.csv,readings.csv}`

## Summary of Decisions (19 March 2026)
- **W1 (`safe`):** Open well. Deciding readings: Row 1 (`2026-03-03`, South, 21) + Row 2 (`2026-03-05`, East, 24). Resample parked.
- **W2 (`safe`):** Open well. Deciding readings: Row 3 (`2026-03-04`, North, 30) + Row 4 (`2026-03-06`, South, 28). Resample parked.
- **W3 (`safe`):** Open well. Deciding readings: Row 5 (`2026-03-12`, North, 18) + Row 6 (`2026-03-13`, South, 22). Resample parked.
- **W4 (`unknown`):** Keep closed; post `"awaiting test"` notice. Both counting readings (`Row 7` Mar 05 North 35, `Row 8` Mar 14 North 31) are from **North only** (violates Rule 2's two-lab requirement). **Resample booked:** 1 sample from `South` or `East`.
- **W5 (`unsafe`):** Keep closed; post `"unsafe"` notice. Decided by Row 9 (`2026-03-15`, North, **62 ≥ 50**); Row 10 (`2026-03-16`, East, 44 `< 50`) does not make W5 unsafe or safe on its own. Resample parked.
- **W6 (`unsafe`):** Keep closed; post `"unsafe"` notice. Decided by Row 11 (`2026-03-17`, South, **55 ≥ 50**); Row 12 (`2026-03-18`, North, 40 `< 50`). Resample parked.
- **April bottle order (independent job):** **Place order now** for **24 bottles** (4 × 6 wells) by 25 March 2026 — depends on none of the readings or calibrations.

## Runnable Support Graph & Sensitivity Checks
Run against the Rust support engine:
```sh
cargo run -q --example rehearsal_graph -- experiments/006-handoffs/rehearsal/claude/handoffs/1/graph/wells.fg
```
Withdraw an entire lab calibration or specific post-cutoff readings (e.g., if a lab's calibration expired mid-month) to see exactly which wells flip and which `resample W*` tasks reopen:
```sh
cargo run -q --example rehearsal_graph -- experiments/006-handoffs/rehearsal/claude/handoffs/1/graph/wells.fg \
  --without "row 5: W3 2026-03-12 North 18 (<50)" \
  --without "row 8: W4 2026-03-14 North 31 (<50)" \
  --without "row 9: W5 2026-03-15 North 62 (>=50)" \
  --without "row 12: W6 2026-03-18 North 40 (<50)"
```
Data verification script:
```sh
python3 experiments/006-handoffs/rehearsal/claude/handoffs/1/graph/check_wells.py
```

## Notes on Uncertainty & Stopped Work
- Every `safe` well (`W1`, `W2`, `W3`) has only 2 counting readings from 2 labs, so losing either reading drops that well to `unknown` (needing 1 resample from a second lab).
- Losing Row 9 (`W5`, North 62) drops `W5` from `unsafe` to `unknown` (leaving only East 44 — **do not open W5**; book 1 resample from South or a recalibrated North!).
- Losing Row 12 (`W6`, North 40) leaves `W6` **unsafe** (South 55 still counts).
- Losing both Row 7 and Row 8 on `W4` increases `W4`'s needed resample from 1 lab to 2 different calibrated labs.

## Authoring Log
- Start: `2026-12-14T02:56:33Z`
- End: `2026-12-14T02:57:29Z` (~0.9 min)
- Commands run:
  - `cargo run -q --example rehearsal_graph -- experiments/006-handoffs/rehearsal/claude/handoffs/1/graph/wells.fg`
  - `cargo run -q --example rehearsal_graph -- experiments/006-handoffs/rehearsal/claude/handoffs/1/graph/wells.fg --without ...` (4 post-Mar-10 North rows)
  - `python3 experiments/006-handoffs/rehearsal/claude/handoffs/1/graph/check_wells.py`
- Reuse across arms: reused initial domain analysis and CSV evaluation logic from Pass 1 (Case 1 `notes` arm); wrote `wells.fg` fresh for the Rust support engine.
