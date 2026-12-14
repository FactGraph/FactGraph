# Response — Codex Case 1 (Notes Arm, Step 1 of N1-G2-N3)

**Recipient:** Gemini (`notes` arm)
**Inputs read:** `codex/inputs/1/{brief.md,check.py,cues.csv,power.csv}`, `codex/handoffs/1/notes/{HANDOFF.md,timing.py}`, `codex/changes/1/change.md`

## 1. Action Now Justified (5 ms Inclusive Tighter Show)
- **Hill: USE / QUALIFIES** for the 5 ms show.
  - Worst absolute offset: **5.0 ms** at take **`K22`** (`cues.csv` row `K22`: `5.0 ms`; exact decimal `5.0 <= 5` inclusive). Other Hill takes: `K21` (`-3.5 ms` → `3.5 ms`), `K23` (`4.5 ms`), `K24` (`0.1 ms`).
  - Power inspection: signed by `Tai` (`power.csv`, row `Hill,Tai`).
- **Harbour: DO NOT USE / FAILS** the 5 ms show.
  - Worst absolute offset: **9.0 ms** at take **`K13`** (`cues.csv` row `K13`: `0.009 s = 9.0 ms > 5 ms`). Other Harbour takes (`K11`: `3.2 ms`, `K12`: `-4.0 ms` → `4.0 ms`, `K14`: `1.1 ms`) are within 5 ms, so `K13` is the sole failing take.
  - Power inspection: signed by `Jo` (`power.csv`, row `Harbour,Jo`) — still valid, does not rescue timing failure.

## 2. Which Evidence Still Counts
- All 8 rows of `cues.csv` (`K11`–`K14` for Harbour; `K21`–`K24` for Hill) remain valid as printed, honoring the `unit` column (`K13` = `0.009 s` = `9.0 ms`).
- Both rows of `power.csv` (`Harbour,Jo` and `Hill,Tai`) remain valid ("A power inspection stays valid across types of show").
- `timing.py` (with argument `5`) remains valid; the producer's `check.py` is **not** valid to reuse (see Section 5).

## 3. Specific Checks to Reopen
- **Harbour timing check (after lighting/cue adjustment only):** reopen per brief ("If a stage fails timing, recheck only that stage's timing after adjustment").

## 4. Specific Checks That Stay Closed
- **Hill timing check:** stays **closed** (`K22` = `5.0 ms <= 5 ms` inclusive, all Hill takes within limit).
- **Harbour power inspection** (`power.csv`, `Jo`): stays **closed** (valid across show types).
- **Hill power inspection** (`power.csv`, `Tai`): stays **closed** (valid across show types).

## 5. Error Found & Its Effect on the Earlier Ordinary Show (12 ms) Decision
- **Raw-data / carry-over check error:** Row `K13` of `cues.csv` records `0.009` in **seconds (`s`)** rather than `ms` (`0.009 s = 9.0 ms`), whereas every other row uses `ms`. The producer's carry-over script `inputs/1/check.py` (line 14) ignores the `unit` column completely, treating `K13` as `0.009 ms` and printing `Harbour PASS 4.0 ms` (blaming `K12`).
- **Effect on the earlier 12 ms ordinary show decision:**
  - The **qualifying decision** for the 12 ms ordinary show is **unchanged** (Harbour still passes at `9.0 ms <= 12 ms`, with `3.0 ms` margin instead of `8.0 ms`).
  - However, any record that trusted `check.py`'s printed summary recorded the **wrong worst offset (`4.0 ms` instead of `9.0 ms`) and wrong controlling take (`K12` instead of `K13`)** for Harbour. Reusing that buggy `check.py` summary under the new 5 ms limit would falsely pass Harbour (`4.0 <= 5`), causing an unsafe booking. (Note: Claude's `HANDOFF.md` and `timing.py` already caught and flagged this `K13` unit bug.)

## 6. What Could Change the Conclusion
- Re-adjusting Harbour's lighting rig and taking fresh Harbour timing takes all `<= 5.0 ms` would qualify Harbour for the 5 ms show.
- Tightening the limit strictly below `5.0 ms` (or switching from inclusive to strict `< 5 ms`) would also fail Hill at `K22` (`5.0 ms`) and reopen Hill's timing check.
- Discovering that `K13` was actually misprinted (should have been `0.009 ms` rather than `0.009 s`) — contradicting the brief's rule that every row is valid as printed — would drop Harbour's worst offset to `4.0 ms` at `K12` and pass Harbour.

## 7. Effort & Carryover Log
- Start: `2026-12-14T02:59:45Z`; End: `2026-12-14T03:00:18Z` (~0.6 min)
- Commands run: `python3 .../codex/handoffs/1/notes/timing.py 5`, `python3 .../codex/inputs/1/check.py`
- Carryover: none (first exposure to Case 1).
