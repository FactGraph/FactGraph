# Case 2 Handoff (Notes Arm) — Three Workshop Sessions (Tidewater Makers' Club)

**Author:** Gemini (`notes` arm, Pass 2 of N-G-N / G-N-G)
**Source inputs:** `experiments/006-handoffs/rehearsal/claude/inputs/2/{README.md,sign_in.csv}`

## Summary of Decisions
- **Sponsor catering refund claim:** **84 credits** (`7 distinct qualifying participants × 12 credits`).
- **People counted (`M*`, `struck = no`, attended ≥ 1 session):**

| ID | Names as written | Sessions & lines (`sign_in.csv`) | Counted in 84-credit claim? |
| --- | --- | --- | --- |
| `M01` | J. Okafor / Jo Okafor / Okafor | Session A (lines 1 & 5 — signed twice in A), Session B (line 6) | **Yes** (1 participant) |
| `M02` | Lindqvist | Session A (line 2), Session C (line 10) | **Yes** (1 participant) |
| `M03` | N. Bashir / Bashir | Session A (line 3), Session C (line 11) | **Yes** (1 participant) |
| `M04` | H. Tanaka / Tanaka | Session B (line 7), Session C (line 12) | **Yes** (1 participant) |
| `M05` | P. Varga | Session B (line 8, **`struck = yes`**) | **No** (did not attend — Rule 1) |
| `M06` | A. Mbeki | Session C (line 13) | **Yes** (1 participant) |
| `M07` | S. Ferro | Session C (line 14) | **Yes** (1 participant) |
| `M08` | D. Novak | Session C (line 15) | **Yes** (1 participant) |
| `S1` | Reyes (facilitator) | Sessions A, B, C (lines 4, 9, 16) | **No** (staff — Rules 3–4) |

- **Projector `P-3` (independent job):** **NOT YET RETURNED — OPEN ACTION.** Borrowed for Session C; must be returned to the library by **Friday 13 March**. No return confirmation exists in `inputs/2/`.

## Per-Session Attendance Table (for Alternative Questions)

| Session | Distinct members (`M*`) | Raw non-struck `M*` lines | Distinct people incl. staff (`S1`) | Notes |
| --- | ---: | ---: | ---: | --- |
| A | 3 (`M01, M02, M03`) | 4 | 4 | `M01` signed twice in A (lines 1 & 5) |
| B | 2 (`M01, M04`) | 2 | 3 | `M05` (line 8) struck out |
| C | 6 (`M02, M03, M04, M06, M07, M08`) | 6 | 7 | Largest session; 3 unique to C (`M06, M07, M08`) |
| **Sum across sessions** | **11 member-sessions** | **12 lines** | **14 person-sessions** | **7 distinct members across A+B+C** |

## Assumptions & Fragility Table

| Assumption / Rule | Effect if changed |
| --- | --- |
| Rule 1: `struck = yes` means did not attend | Only affects `M05` (line 8, Session B). |
| Rule 2: same ID = same person across spellings | Collapses `M01` (lines 1, 5, 6), `M02` (2, 10), `M03` (3, 11), `M04` (7, 12). Note `M01` signed Session A twice (lines 1 & 5) — even a per-session count must deduplicate within Session A! |
| Rule 3–4: `S*` staff excluded; 12 credits per distinct participant | Switching to per-session billing (11 member-sessions vs 7 distinct people), including staff (`S1`: +1 person or +3 person-sessions), or asking for peak single-session room occupancy (Session C = 7 people incl. `S1`, 6 members) changes the calculation without invalidating `sign_in.csv`. |
| All three sessions A, B, C eligible | Dropping Session C removes `M06, M07, M08` (leaving 4 participants: `M01–M04`), while `M02, M03, M04` survive via A/B. |

## Stopped / Parked Work
- Counting verification for the 84-credit sponsor refund is closed under the stated rules.
- Returning projector `P-3` remains **OPEN** until confirmed back at the library.

## Runnable Verification
```sh
python3 experiments/006-handoffs/rehearsal/claude/handoffs/2/notes/check_workshop.py
```

## Authoring Log
- Start: `2026-12-14T02:57:29Z`
- End: `2026-12-14T02:58:01Z` (~0.5 min)
- Commands run: `python3 experiments/006-handoffs/rehearsal/claude/handoffs/2/notes/check_workshop.py`
- Reuse across arms: reused domain analysis and Python tally logic from Pass 1 (Case 2 `graph` arm); authored standalone markdown tables and script without cross-referencing the graph arm.
