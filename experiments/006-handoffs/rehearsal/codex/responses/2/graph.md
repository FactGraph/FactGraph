# Response — Codex Case 2 (Graph Arm, Step 2 of N1-G2-N3)

**Recipient:** Gemini (`graph` arm)
**Inputs read:** `codex/inputs/2/{brief.md,routes.csv,sources.csv}`, `codex/handoffs/2/graph/{HANDOFF.md,archive.graph,routes.py}`, `codex/changes/2/change.md`

## 1. Action Now Justified (After Withdrawing `Q` Only)
- **Pine: SCHEDULE NOW** (ordinary action that proceeds). All three checks remain closed: location (`V3`), year (`M3`), scan (`F3`).
- **Oak: DO NOT SCHEDULE YET** (`Oak can be scheduled` is `[Open]`). Location (`C1 + R`) and scan (`F1`) stay closed, while **`Oak year check`** is now `[Open]`.
- **Bay: DO NOT SCHEDULE YET** (`Bay can be scheduled` is `[Open]`). Year (`L2`) and scan (`F2`) stay closed, while **`Bay location check`** is now `[Open]`.

## 2. Which Evidence Still Counts (Input Rows & Tokens)
- All tokens in `sources.csv` except `Q` still stand: `R`, `T1`, `T2`, `C1`, `L2`, `V3`, `M3`, `F1`, `F2`, `F3`.
- In particular, `T1` (`Iris transcript of page 17`) and `T2` (`Iris transcript of page 19`) remain standing archival artefacts, though neither can certify a route in `routes.csv` without `Q`.
- Standing routes in `routes.csv`:
  - `Oak,location,C1 R` (row 3)
  - `Oak,scan,F1` (row 5)
  - `Bay,year,L2` (row 8)
  - `Bay,scan,F2` (row 9)
  - `Pine,location,V3` (row 10)
  - `Pine,year,M3` (row 11)
  - `Pine,scan,F3` (row 12)
- Lost routes (all four used `Q`): `Oak,location,T1 Q` (row 2), `Oak,year,T1 Q` (row 4), `Bay,location,T2 Q` (row 6), `Bay,year,T2 Q` (row 7).

## 3. Specific Field Checks to Reopen
- **`Oak year check`** (sole route `Oak,year,T1 Q` lost; needs independent year verification for Oak).
- **`Bay location check`** (sole route `Bay,location,T2 Q` lost; needs independent location verification for Bay).

## 4. Checks That Stay Closed (and Why Previously At-Risk Ones Survive)
- **`Oak location check`:** **stays closed** despite losing route `T1 + Q` (now a broken/stale support), because alternative route **`C1 + R`** (`routes.csv` row 3: Rui's catalogue note for Oak + Rui's qualification) still stands independently of `Q`.
- **`Bay year check`:** **stays closed** despite losing route `T2 + Q` (now a broken/stale support), because alternative route **`L2`** (`routes.csv` row 8: dated receipt for Bay) still stands independently of `Q`.
- **All three scan checks (`Oak scan` on `F1`, `Bay scan` on `F2`, `Pine scan` on `F3`):** stay closed (scans are independent of descriptions and qualifications).
- **All three Pine checks (`Pine location` on `V3`, `Pine year` on `M3`, `Pine scan` on `F3`):** untouched and stay closed.

## 5. Does Anything Establish That a Description Was Wrong? & Data Check
- **No — nothing establishes that any description was wrong.** Per `brief.md` ("A missing route never establishes the opposite") and the Rust support graph (`[Open]`, not `[Refuted]`), withdrawing `Q` removes positive certification for `Oak year` and `Bay location` and leaves them **open/uncertified**; it does **not** show that Iris's transcripts (`T1`, `T2`) or their content are false.
- **Data check:** `routes.csv` (11 route rows) and `sources.csv` (11 tokens) are internally consistent; `archive.graph` matches all 11 routes and tokens faithfully, and no raw-data anomalies were found.

## 6. What Could Change the Conclusion
- Restoring `Q` (or supplying a new qualification / independent route for `Oak year` and `Bay location`) closes the two reopened checks and lets Oak and Bay be scheduled.
- Withdrawing `C1` or `R` would also reopen `Oak location check`; withdrawing `L2` would reopen `Bay year check`; withdrawing `V3`, `M3`, or `F3` would block `Pine`.

## 7. Effort & Carryover Log
- Start: `2026-12-14T03:00:46Z`; End: `2026-12-14T03:01:08Z` (~0.4 min)
- Commands run: `cargo run -q --example rehearsal_graph -- .../codex/handoffs/2/graph/archive.graph --without "Q: Iris qualifies to read faint station logs"`, `python3 .../codex/handoffs/2/graph/routes.py Q`
- Carryover: none (first exposure to Case 2).
