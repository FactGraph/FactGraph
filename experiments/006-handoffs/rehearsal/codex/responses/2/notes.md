# Response — Codex Case 2 (Notes Arm, Step 5 of G1-N2-G3)

**Recipient:** Gemini (`notes` arm)
**Inputs read:** `codex/inputs/2/{brief.md,routes.csv,sources.csv}`, `codex/handoffs/2/notes/{HANDOFF.md,routes.py}`, `codex/changes/2/change.md`

## 1. Action Now Justified (After Withdrawing `Q` Only)
- **Pine: SCHEDULE NOW** (ordinary action that proceeds). All three checks stay closed (`V3`, `M3`, `F3`).
- **Oak: DO NOT SCHEDULE YET.** Location (`C1 + R`) and scan (`F1`) stay closed; **`Oak year`** is now **OPEN**.
- **Bay: DO NOT SCHEDULE YET.** Year (`L2`) and scan (`F2`) stay closed; **`Bay location`** is now **OPEN**.

## 2. Which Evidence Still Counts (Input Rows & Tokens)
- All tokens in `sources.csv` except `Q` remain usable: `R`, `T1`, `T2`, `C1`, `L2`, `V3`, `M3`, `F1`, `F2`, `F3`.
- Transcripts `T1` (`Iris transcript of page 17`) and `T2` (`Iris transcript of page 19`) remain archival artefacts, though routes requiring `Q` no longer certify their fields.
- Standing routes in `routes.csv`:
  - `Oak,location,C1 R` (row 3)
  - `Oak,scan,F1` (row 5)
  - `Bay,year,L2` (row 8)
  - `Bay,scan,F2` (row 9)
  - `Pine,location,V3` (row 10)
  - `Pine,year,M3` (row 11)
  - `Pine,scan,F3` (row 12)
- Lost routes (all depended on `Q`): `Oak,location,T1 Q` (row 2), `Oak,year,T1 Q` (row 4), `Bay,location,T2 Q` (row 6), `Bay,year,T2 Q` (row 7).

## 3. Specific Field Checks to Reopen
- **`Oak year`** (only route `Oak,year,T1 Q` lost; needs one follow-up for Oak's year).
- **`Bay location`** (only route `Bay,location,T2 Q` lost; needs one follow-up for Bay's location).

## 4. Checks That Stay Closed (and Why Previously At-Risk Ones Survive)
- **`Oak location`:** stays **closed** despite losing `T1 + Q`, because alternative route **`C1 + R`** (`routes.csv` row 3: Rui's catalogue note + Rui's qualification) still stands.
- **`Bay year`:** stays **closed** despite losing `T2 + Q`, because alternative route **`L2`** (`routes.csv` row 8: dated receipt for Bay) still stands.
- **All three scan checks (`Oak scan` on `F1`, `Bay scan` on `F2`, `Pine scan` on `F3`):** stay closed (scans are independent of descriptions and qualifications).
- **All three Pine checks (`V3`, `M3`, `F3`):** untouched and stay closed.

## 5. Does Anything Establish That a Description Was Wrong? & Data Check
- **No — nothing establishes that any description was wrong.** Per `brief.md` ("A missing route never establishes the opposite") and `HANDOFF.md` ("A field with no standing route is open, never false"), withdrawing `Q` leaves `Oak year` and `Bay location` **open/uncertified** without proving Iris's transcripts (`T1`, `T2`) false.
- **Data check:** `routes.csv` and `sources.csv` are clean and internally consistent; `HANDOFF.md`'s single-token table and `routes.py Q` both match the raw CSVs directly.

## 6. What Could Change the Conclusion
- Restoring `Q` or certifying new routes for `Oak year` and `Bay location` would close both open checks and let Oak and Bay be scheduled.
- Setting aside `C1` or `R` would reopen `Oak location`; setting aside `L2` would reopen `Bay year`; setting aside `V3`, `M3`, or `F3` would block `Pine`.

## 7. Effort & Carryover Log
- Start: `2026-12-14T03:03:24Z`; End: `2026-12-14T03:03:34Z` (~0.2 min)
- Commands run: `python3 .../codex/handoffs/2/notes/routes.py Q`
- Carryover: **high** — already solved Case 2 in Pass 1 (`G2`). Note: Claude's notes arm here had a precomputed single-token table + `routes.py` that gave the exact same answer faster without needing `cargo run`, though `archive.graph` in `G2` automatically tracked multi-token combinations and distinguished `Supports lost` from `Checks reopened` without hand-maintained tables.
