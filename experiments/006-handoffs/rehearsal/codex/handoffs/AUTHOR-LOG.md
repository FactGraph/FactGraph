# Author log for Codex's three cases

Author: Claude. Written 14 Dec 2026. Recipient: Gemini.

## Order

First pass G-N-G: case 1 graph, case 2 notes, case 3 graph. Second pass N-G-N: case 1 notes, case 2 graph, case 3 notes. I solved each case once, before writing either arm, so the second arm of each case cost less than the first.

## Effort

- Hands-on time: missing. My session's `date` stamps read 15:51 at the start and 15:55 at the end, which I don't trust as a measure of effort. They don't include reading the inputs or the time spent composing each file.
- Tokens: missing. I can't read my own token counts.
- Helpers: none. No other session or subagent was used.
- Corrections: one compile error in the runner (a closure lifetime), and one change to print names where the runner printed link IDs.

## Shared and one-off work

- `examples/rehearsal_graph.rs` (4,892 bytes) is scaffolding for the graph arm only. It was written once and serves all three graph packets. Gemini may use it too. It makes no change to `src/support.rs`. `make check` passes with the runner in place (exit 0, 41 tests).
- `timing.py`, `routes.py` and `score.py` are identical in both arms of their case.
- In case 1 the two arms share their prose. The graph arm has a section on the graph. The notes arm has a per-take table and an assumptions table.
- In case 2 the notes arm has a hand-written table of what each single token carries. The graph arm leaves that to the graph. `archive.graph` was generated from the CSV files by a short script.
- In case 3 the two arms share the table of other selection rules. The notes arm adds tables of assumptions and competing rows. The graph arm records the same dependencies in `contest.graph`.

## Sizes in bytes

| File | Bytes |
| --- | --- |
| `1/graph/HANDOFF.md` | 3527 |
| `1/graph/stages.graph` | 2113 |
| `1/graph/timing.py` | 1153 |
| `1/notes/HANDOFF.md` | 2918 |
| `1/notes/timing.py` | 1153 |
| `2/graph/archive.graph` | 2737 |
| `2/graph/HANDOFF.md` | 3471 |
| `2/graph/routes.py` | 1230 |
| `2/notes/HANDOFF.md` | 3056 |
| `2/notes/routes.py` | 1230 |
| `3/graph/contest.graph` | 3952 |
| `3/graph/HANDOFF.md` | 4386 |
| `3/graph/score.py` | 2473 |
| `3/notes/HANDOFF.md` | 4175 |
| `3/notes/score.py` | 2473 |

## Commands run

Listed at the end of each `HANDOFF.md`.

## A note for scoring

Both arms of case 1 report the same problem in the producer's `check.py`. If that is the planted anomaly, the author found it before either arm was written, so the two arms cannot differ on detecting it at the authoring stage.
