# Case 3 Handoff (Notes Arm) — Gear at the Climbing Wall (Granite Hall)

**Author:** Gemini (`notes` arm, Pass 1 of N-G-N)
**Date of review:** before Saturday 14 March 2026 opening
**Source inputs:** `experiments/006-handoffs/rehearsal/claude/inputs/3/{README.md,batches.csv,records.csv}`

## Summary of Decisions

| Batch | Item | Prod. week | Req. strength | Status | Standing approvals (`records.csv`) | Invalid / non-approving records | Work booked |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **K-17** | ropes | `2026-W06` | `22 kN` | **IN SERVICE** | **2 independent approvals:** `R1` (`MC-88`, covers `2026-W06`) **AND** `R3` (in-house pull test: **3 samples** `24.1, 23.6, 25.0 kN`, all `≥ 22 kN`) | — | None (parked) |
| **H-4** | harnesses | `2026-W06` | `15 kN` | **IN SERVICE** | **1 approval only:** `R1` (`MC-88`, covers `2026-W06`) | `R5` (Peak Supply bulletin 14) only quotes `MC-88` (Rule 4: no approval of its own); **`R6` (staff note claiming "doubly covered") is WRONG** | None while `R1` stands |
| **C-2** | carabiners | `2026-W06` | `25 kN` | **IN SERVICE** | **1 approval only:** `R1` (`MC-88`, covers `2026-W06`) | `R4` (in-house pull test: `26.0, 27.2 kN`) has **only 2 samples** — **FAILS Rule 3** (`≥ 3` samples required); **`R8` (staff note "C-2 passed our pull test") is WRONG under Rule 3** | None while `R1` stands |
| **Q-5** | quickdraws | `2026-W09` | `22 kN` | **IN SERVICE** | **1 approval only:** `R2` (`MC-91`, covers `2026-W09`) | — | None while `R2` stands |

### Bouldering Area (Independent Job)
- **Action:** **REOPEN bouldering area on Saturday 14 March.**
- **Basis:** `R7` (`2026-03-10`, mat inspection: *"All twelve mats checked. No tears."*). Completely independent of `R1`–`R6`, `R8`, and load-bearing gear batches.

## Assumptions & Fragility Table

| Assumption / Record | Batches / Actions depending on it | What breaks if withdrawn or invalidated |
| --- | --- | --- |
| `R1` (`MC-88`, covers `2026-W06`) | `K-17`, `H-4`, `C-2` | **`K-17` STAYS IN SERVICE** via `R3` (3-sample pull test `≥ 22 kN`). **`H-4` comes OUT OF SERVICE** (`R5`/`R6` only echoed `MC-88`; smallest work: 3-sample in-house pull test `≥ 15 kN` or replacement manufacturer cert). **`C-2` comes OUT OF SERVICE** (`R4` has only 2 samples and `R8` merely repeated `R4`; smallest work: 1 additional passing pull sample `≥ 25 kN` to complete `R4` to 3 samples, or a fresh 3-sample test if samples must be from one run). `Q-5` and bouldering (`R7`) are unaffected. |
| `R2` (`MC-91`, covers `2026-W09`) | `Q-5` | `Q-5` comes **OUT OF SERVICE** (needs 3-sample pull test `≥ 22 kN` or replacement cert). |
| `R3` (in-house pull test on `K-17`, 3 samples) | `K-17` (second approval) | `K-17` stays in service on `R1`, dropping from 2 approvals to 1. |
| `R7` (mat inspection, 12 mats, no tears) | Bouldering area | Bouldering area holds until mats pass tear inspection. |
| `R4` (2 samples on `C-2`), `R5` (bulletin quoting `MC-88`), `R6`/`R8` (staff notes) | **None** (do not grant approval under Rules 3–4!) | Explicitly flagged so the next investigator does **not** treat `H-4` or `C-2` as doubly covered. |

## Runnable Verification
```sh
python3 experiments/006-handoffs/rehearsal/claude/handoffs/3/notes/check_gear.py
```

## Authoring Log
- Start: `2026-12-14T02:55:59Z`
- End: `2026-12-14T02:56:33Z` (~0.6 min)
- Commands run: `python3 experiments/006-handoffs/rehearsal/claude/handoffs/3/notes/check_gear.py`
- Reuse across arms: none (first arm written for Case 3).
