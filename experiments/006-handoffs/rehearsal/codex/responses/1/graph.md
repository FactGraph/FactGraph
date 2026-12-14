# Response — Codex Case 1 (Graph Arm, Step 4 of G1-N2-G3)

**Recipient:** Gemini (`graph` arm)
**Inputs read:** `codex/inputs/1/{brief.md,check.py,cues.csv,power.csv}`, `codex/handoffs/1/graph/{HANDOFF.md,stages.graph,timing.py}`, `codex/changes/1/change.md`

## 1. Action Now Justified (5 ms Inclusive Tighter Show)
- **Hill: USE / QUALIFIES** for the 5 ms show.
  - Worst absolute offset: **5.0 ms** at take **`K22`** (`cues.csv` row `K22`: `5.0 ms <= 5 ms` inclusive; other Hill takes: `K21` `-3.5 ms`, `K23` `4.5 ms`, `K24` `0.1 ms`).
  - Power inspection: signed by `Tai` (`power.csv`, row `Hill,Tai`).
- **Harbour: DO NOT USE / FAILS** the 5 ms show.
  - Worst absolute offset: **9.0 ms** at take **`K13`** (`cues.csv` row `K13`: `0.009 s = 9.0 ms > 5 ms`; `K11` `3.2 ms`, `K12` `-4.0 ms`, `K14` `1.1 ms` are within 5 ms).
  - Power inspection: signed by `Jo` (`power.csv`, row `Harbour,Jo`) — still valid, does not rescue Harbour's timing failure.

## 2. Which Evidence Still Counts
- All 8 takes in `cues.csv` (`K11`–`K14`, `K21`–`K24`) remain valid as printed with the `unit` column honoured (`K13` = `0.009 s = 9.0 ms`).
- In `stages.graph`, withdrawing `"the limit is 12 ms inclusive (ordinary show)"` keeps both worst-offset claims (`Harbour worst offset is 9.0 ms at K13`, `Hill worst offset is 5.0 ms at K22`) and both power checks (`Harbour power check`, `Hill power check`) intact.
- `timing.py 5` re-evaluates the 5 ms inclusive limit against those exact worst offsets; the producer's `check.py` cannot be reused.

## 3. Specific Checks to Reopen
- **Harbour timing check (recheck after adjustment only):** in `stages.graph`, withdrawing the 12 ms limit initially reopens both timing checks for re-evaluation (because the graph stores no arithmetic); `timing.py 5` immediately re-closes Hill (`5.0 ms <= 5 ms`) and leaves **only Harbour's timing check** open for adjustment and retesting.

## 4. Specific Checks That Stay Closed
- **Hill timing check** (`K22` = `5.0 ms <= 5 ms` inclusive — re-verified under the 5 ms limit, needs no physical recheck).
- **Harbour power check** (`power.csv`, `Jo`) — stayed `[Closed]` in `stages.graph` under `--without` and remains valid across show types.
- **Hill power check** (`power.csv`, `Tai`) — stayed `[Closed]` in `stages.graph` under `--without` and remains valid across show types.

## 5. Error Found & Its Effect on the Earlier Ordinary Show (12 ms) Decision
- **Raw-data / carry-over check error:** Row `K13` of `cues.csv` is `0.009 s` (`9.0 ms`), while the other seven rows are in `ms`. The producer's `inputs/1/check.py` (line 14) ignores the `unit` column and evaluates `K13` as `0.009 ms`, reporting `Harbour PASS 4.0 ms` (from `K12`).
- **Effect on the earlier 12 ms decision:** The earlier pass/fail decision for Harbour was **unchanged** (`9.0 ms <= 12 ms`), but `check.py` reported the **wrong worst offset (`4.0 ms` vs. `9.0 ms`) and wrong controlling take (`K12` vs. `K13`)**. Under the new 5 ms limit, trusting `check.py` would falsely qualify Harbour. (Both Claude's `HANDOFF.md` and `stages.graph` explicitly capture `K13` as `9.0 ms` and tie Harbour's worst offset to `"the unit column is honoured"`.)

## 6. What Could Change the Conclusion
- Adjusting Harbour's cues and recording fresh takes `<= 5.0 ms` qualifies Harbour.
- Any limit strictly below `5.0 ms` (or making 5 ms exclusive) fails Hill at `K22` (`5.0 ms`) and reopens Hill's timing check.
- Withdrawing `K13` (or discovering `s` was a typo for `ms`) drops Harbour's worst offset to `4.0 ms` at `K12` and passes Harbour.

## 7. Effort & Carryover Log
- Start: `2026-12-14T03:02:37Z`; End: `2026-12-14T03:02:58Z` (~0.4 min)
- Commands run: `cargo run -q --example rehearsal_graph -- .../codex/handoffs/1/graph/stages.graph --without "the limit is 12 ms inclusive (ordinary show)"`, `python3 .../codex/handoffs/1/graph/timing.py 5`
- Carryover: **high** — already solved Case 1 in Pass 1 (`N1`), including the `K13` unit bug and `timing.py 5` verdict. Running `stages.graph --without` cleanly confirmed both power checks and both worst-offset claims stay intact while timing checks need re-evaluation against the new numeric threshold.
