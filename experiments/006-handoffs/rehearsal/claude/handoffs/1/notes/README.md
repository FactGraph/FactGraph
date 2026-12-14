# Case 1 Handoff (Notes Arm) — Six Village Wells (Harrow Ford)

**Author:** Gemini (`notes` arm, Pass 1 of N-G-N)
**Date of investigation:** 19 March 2026
**Source inputs:** `experiments/006-handoffs/rehearsal/claude/inputs/1/{README.md,calibration.csv,readings.csv}`

## Summary of Decisions (19 March 2026)

| Well | Status | Action today | Deciding counting readings (`readings.csv`) | Resample booked |
| --- | --- | --- | --- | --- |
| **W1** | **safe** | Open well | Row 1 (`2026-03-03`, South, 21), Row 2 (`2026-03-05`, East, 24) — 2 labs, both `< 50` | None (parked) |
| **W2** | **safe** | Open well | Row 3 (`2026-03-04`, North, 30), Row 4 (`2026-03-06`, South, 28) — 2 labs, both `< 50` | None (parked) |
| **W3** | **safe** | Open well | Row 5 (`2026-03-12`, North, 18), Row 6 (`2026-03-13`, South, 22) — 2 labs, both `< 50` | None (parked) |
| **W4** | **unknown** | Keep closed; post `"awaiting test"` notice | Row 7 (`2026-03-05`, North, 35), Row 8 (`2026-03-14`, North, 31) — both `< 50`, **only 1 lab (`North`)** | **1 sample from South or East** |
| **W5** | **unsafe** | Keep closed; post `"unsafe"` notice | Row 9 (`2026-03-15`, North, **62 ≥ 50**); Row 10 (`2026-03-16`, East, 44 `< 50`) | None (parked) |
| **W6** | **unsafe** | Keep closed; post `"unsafe"` notice | Row 11 (`2026-03-17`, South, **55 ≥ 50**); Row 12 (`2026-03-18`, North, 40 `< 50`) | None (parked) |

### April Bottle Order (Independent Job)
- **Action:** **Place the order now** for **24 bottles** (4 bottles × 6 wells), due by 25 March 2026.
- **Dependency:** Depends on none of the readings or lab calibrations ("whatever their status"). Keep this order standing even if well decisions change.

## Assumptions & Fragility Table

| Assumption / Input | Used by | What breaks if it changes |
| --- | --- | --- |
| `North` calibration valid `2026-03-01..2026-03-31` | Row 3 (`W2`, Mar 04), Row 5 (`W3`, Mar 12), Row 7 (`W4`, Mar 05), Row 8 (`W4`, Mar 14), Row 9 (`W5`, Mar 15), Row 12 (`W6`, Mar 18) | If `North` fails after some date `D` (or entirely), every `North` reading after `D` stops counting! Specifically: losing Row 3 makes `W2` **unknown** (1 lab left: South); losing Row 5 makes `W3` **unknown** (1 lab left: South); losing Row 9 makes `W5` **unknown** (only East 44 remains — **not safe**!); losing Rows 7 & 8 means `W4` needs **2** resamples (2 labs) instead of 1; losing Row 12 leaves `W6` **unsafe** (South 55 still counts!). |
| `South` calibration valid `2026-03-01..2026-03-31` | Row 1 (`W1`, Mar 03), Row 4 (`W2`, Mar 06), Row 6 (`W3`, Mar 13), Row 11 (`W6`, Mar 17) | Losing Row 1/4/6 drops `W1`/`W2`/`W3` to **unknown** (1 lab left). Losing Row 11 drops `W6` from **unsafe** to **unknown** (only North 40 remains). |
| `East` calibration valid `2026-03-01..2026-03-31` | Row 2 (`W1`, Mar 05), Row 10 (`W5`, Mar 16) | Losing Row 2 drops `W1` to **unknown**. Losing Row 10 leaves `W5` **unsafe** (North 62 still counts). |
| Nitrate threshold = `50 mg/L`, two-lab rule | All 6 wells | Lowering threshold below `44` or `40` would flip `W5`/`W6` secondary readings to unsafe too; lowering below `35` would flip `W4` to unsafe! |
| All 12 rows in `readings.csv` accurately recorded | All 6 wells | Retracting any single deciding reading moves its well per above. |

## Stopped / Parked Work
- Parked resamples for `W1`, `W2`, `W3` (safe — 2 calibrated labs `< 50`), and for `W5`, `W6` (settled as unsafe by a counting `>= 50` reading).
- Active resample booked ONLY for `W4` (1 sample from `South` or `East`, because both existing counting readings came from `North`).

## Runnable Check
```sh
python3 experiments/006-handoffs/rehearsal/claude/handoffs/1/notes/check_wells.py
```
If `calibration.csv` or `readings.csv` changes, re-run `evaluate()` against the updated files to recompute all six wells and exact minimal resamples.

## Authoring Log
- Start: `2026-12-14T02:54:36Z`
- End: `2026-12-14T02:55:09Z` (~0.6 min)
- Commands run: `python3 experiments/006-handoffs/rehearsal/claude/handoffs/1/notes/check_wells.py`
- Reuse across arms: none (first arm written for Case 1).
