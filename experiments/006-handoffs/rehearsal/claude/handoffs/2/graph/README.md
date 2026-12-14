# Case 2 Handoff (Graph Arm) — Three Workshop Sessions (Tidewater Makers' Club)

**Author:** Gemini (`graph` arm, Pass 1 of N-G-N)
**Source inputs:** `experiments/006-handoffs/rehearsal/claude/inputs/2/{README.md,sign_in.csv}`

## Summary of Decisions
- **Catering refund claim:** **84 credits** (`7 distinct qualifying participants × 12 credits`).
- **People counted (`M*`, non-struck, attended ≥ 1 session):**
  - `M01` (J. Okafor / Jo Okafor / Okafor — lines 1 & 5 in Session A, line 6 in Session B)
  - `M02` (Lindqvist — line 2 in A, line 10 in C)
  - `M03` (N. Bashir / Bashir — line 3 in A, line 11 in C)
  - `M04` (H. Tanaka / Tanaka — line 7 in B, line 12 in C)
  - `M06` (A. Mbeki — line 13 in C)
  - `M07` (S. Ferro — line 14 in C)
  - `M08` (D. Novak — line 15 in C)
- **People excluded:**
  - `M05` (P. Varga, line 8 in B): `struck = yes` → did not attend (Rule 1).
  - `S1` (Reyes, facilitator, lines 4, 9, 16): `S`-prefix is staff, excluded from catering refund (Rules 3–4).
- **Projector `P-3` (independent job):** **NOT YET RETURNED (OPEN TASK).** Borrowed for Session C, due back to the library by **Friday 13 March**. No return receipt exists in `inputs/2/`, so `return projector P-3 to library by Friday 13 March` remains open regardless of any refund-rule change.

## Per-Session Detail (Preserved in Graph & Script)
Because multi-session deduplication and staff exclusion depend on the specific refund question, per-session attendance is kept separate in `workshop.fg`:
- **Session A:** 3 distinct members (`M01` [lines 1 & 5 — duplicate signature in same session!], `M02` [line 2], `M03` [line 3]); 4 distinct people incl. staff `S1` (line 4).
- **Session B:** 2 distinct members (`M01` [line 6], `M04` [line 7]); 3 distinct people incl. staff `S1` (line 9). `M05` (line 8) was struck.
- **Session C:** 6 distinct members (`M02` [line 10], `M03` [line 11], `M04` [line 12], `M06` [line 13], `M07` [line 14], `M08` [line 15]); 7 distinct people incl. staff `S1` (line 16).
- **Deduplicated member-sessions:** `3 + 2 + 6 = 11` (`12` raw non-struck member lines because `M01` signed A twice; `14` distinct person-sessions including `S1`).

## Runnable Support Graph & Verification
Run against the Rust support engine:
```sh
cargo run -q --example rehearsal_graph -- experiments/006-handoffs/rehearsal/claude/handoffs/2/graph/workshop.fg
```
Test sensitivity to rule or session changes, e.g.:
```sh
cargo run -q --example rehearsal_graph -- experiments/006-handoffs/rehearsal/claude/handoffs/2/graph/workshop.fg --without "session C eligible for catering refund"
cargo run -q --example rehearsal_graph -- experiments/006-handoffs/rehearsal/claude/handoffs/2/graph/workshop.fg --without "rule: refund is 12 credits per distinct qualifying participant (at least one session)"
```
Verify arithmetic directly from `sign_in.csv`:
```sh
python3 experiments/006-handoffs/rehearsal/claude/handoffs/2/graph/check_workshop.py
```

## What Could Change the Conclusion
- Changing the refund basis (e.g., per-session instead of per-distinct-person, or including staff `S1`) invalidates the 84-credit claim while leaving per-session attendance claims intact; note `M01` signed Session A twice (lines 1 & 5), which must still count as 1 person in Session A!
- Dropping a session (e.g., Session C) removes `M06`, `M07`, `M08` while `M01`–`M04` retain support via A and B.
- Discovering an ID typo (splitting one ID into two people or merging two IDs) changes the distinct count.

## Authoring Log
- Start: `2026-12-14T02:55:09Z`
- End: `2026-12-14T02:55:59Z` (~0.8 min)
- Commands run:
  - `cargo run -q --example rehearsal_graph -- experiments/006-handoffs/rehearsal/claude/handoffs/2/graph/workshop.fg` (note: conjoining 4 multi-route participants expands 3×2×2×2 = 24 support combinations in output)
  - `cargo run -q --example rehearsal_graph -- experiments/006-handoffs/rehearsal/claude/handoffs/2/graph/workshop.fg --without "session C eligible for catering refund"`
  - `python3 experiments/006-handoffs/rehearsal/claude/handoffs/2/graph/check_workshop.py`
- Reuse across arms: none (first arm written for Case 2).
