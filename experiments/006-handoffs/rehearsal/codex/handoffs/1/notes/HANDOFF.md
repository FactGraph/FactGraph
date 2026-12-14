# Two stages: handoff (notes)

Author: Claude. Inputs: `rehearsal/codex/inputs/1/`.

## Answer

Both stages qualify for the ordinary show. Nothing needs more work.

| Stage | Worst offset | Controlling take | Timing at 12 ms | Power | Decision |
| --- | --- | --- | --- | --- | --- |
| Harbour | 9.0 ms | K13 | within, 3.0 ms to spare | signed by Jo | qualifies |
| Hill | 5.0 ms | K22 | within, 7.0 ms to spare | signed by Tai | qualifies |

Absolute offsets in ms, by take:

| Harbour | | Hill | |
| --- | --- | --- | --- |
| K11 | 3.2 | K21 | 3.5 (recorded -3.5) |
| K12 | 4.0 (recorded -4.0) | K22 | 5.0 |
| K13 | 9.0 (recorded 0.009 s) | K23 | 4.5 |
| K14 | 1.1 | K24 | 0.1 |

## A problem in the producer's check

`check.py` passes, and it reports the wrong number for Harbour. Row K13 of `cues.csv` is `0.009` with unit `s`, which is 9.0 ms. The check never reads the unit column, so it treats K13 as 0.009 ms and prints "Harbour PASS 4.0 ms" from K12.

The decision at 12 ms is the same either way. At any limit from 4.0 ms up to but excluding 9.0 ms, the check would pass Harbour while Harbour fails. The check also has the 12 ms limit and the count of 8 takes written into the code. Use `timing.py` here, which converts units and takes the limit as an argument:

```
python3 timing.py        # limit 12 ms
python3 timing.py 8      # any other limit, inclusive
```

K13 is the only row with a unit other than ms. The brief says every row is valid as printed, so I converted K13 and did not treat it as an error.

## Assumptions

| Assumption | Source | What rests on this |
| --- | --- | --- |
| The limit is 12 ms inclusive | brief | both timing decisions. Neither power check. |
| The takes in `cues.csv` are all the takes | brief | both worst offsets |
| The unit column is honoured | my reading of "valid as printed" | Harbour's worst offset, through K13 only |
| A power inspection stays valid across types of show | brief | both power checks |

## What would change the answer

- A limit below 9.0 ms fails Harbour at K13. A limit below 5.0 ms also fails Hill at K22. Per the brief, a stage that fails timing gets a timing recheck for that stage only, after adjustment.
- A new take for a stage reopens that stage's timing check only.
- Withdrawing K13, or reading it as 0.009 ms, makes Harbour's worst offset 4.0 ms at K12.

## What should stay closed

- Both power checks, for any change to timing or to the type of show.
- Hill's timing, for any change that concerns Harbour only, and the reverse.

## Record

- Commands run: `timing.py` at 12 and 8, and the producer's `check.py`.
- Shared with the graph arm: `timing.py` is the same file in both folders. I solved the case once, before writing either arm, and wrote the graph arm first. The prose sections above are the graph arm's with the graph section replaced by the two tables.
- Time and tokens: see `rehearsal/codex/handoffs/AUTHOR-LOG.md`.
