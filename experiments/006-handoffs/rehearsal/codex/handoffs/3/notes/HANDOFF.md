# Which prediction won: handoff (notes)

Author: Claude. Inputs: `rehearsal/codex/inputs/3/`.

## Answer

A wins the initial editorial comparison. No input is missing.

| Forecaster | Selected rows (04, 05, 06 Aug) | Squared errors | Mean squared error |
| --- | --- | --- | --- |
| A | 1, 5, 8 | 0.04, 0.2025, 0.0025 | 49/600 = 0.081667 |
| B | 3, 6, 10 | 0.0025, 0.49, 0.16 | 87/400 = 0.217500 |

Outcomes: late on 04 Aug, on time on 05 and 06 Aug.

## The answer is for one selection rule

The brief asks for the most recently written row with no cutoff. The `public` column plays no part in that rule. Four rows are the ones a rule about public time would move:

- Row 8 (A, 06 Aug, p 0.05) was written at 17:47 and reached the board at 23:50, six hours later. It is A's best row. Without row 8, A falls back to row 7 (p 0.80) and that day's squared error goes from 0.0025 to 0.64.
- Row 3 (B, 04 Aug, p 0.95) reached the board at 18:02. Without row 3, B falls back to row 2 (p 0.45).
- Row 5 (A, 05 Aug, p 0.45) reached the board at exactly 18:00. Row 4 (p 0.20) is the fallback and scores better.
- Rows 9 and 10 (B, 06 Aug) were published in the opposite order to the order they were written: row 10 at 17:44, row 9 at 17:45.

## Other selection rules I tried

A wins under each of these. The scores and the selected rows differ.

| Selection | A rows | A score | B rows | B score |
| --- | --- | --- | --- | --- |
| Latest written, no cutoff (the brief) | 1, 5, 8 | 49/600 = 0.081667 | 3, 6, 10 | 87/400 = 0.217500 |
| Latest public, no cutoff | 1, 5, 8 | 0.081667 | 3, 6, 9 | 0.185000 |
| Public by 18:00 the day before, 18:00 allowed | 1, 5, 7 | 0.294167 | 2, 6, 10 | 0.317500 |
| Public before 18:00 the day before | 1, 4, 7 | 0.240000 | 2, 6, 10 | 0.317500 |
| Public by 17:45 the day before | none for 04 Aug | cannot score | none for 04 and 05 Aug | cannot score |

These four alternatives are examples I chose. They are not a complete list, and a different cutoff could give a different winner. Run `score.py` for the rule you are given.

```
python3 score.py
python3 score.py --order public
python3 score.py --cutoff 18:00 --cutoff-on public [--exclusive]
```

## Assumptions

| Assumption | Source | What rests on this |
| --- | --- | --- |
| Select the most recently written row, with no cutoff | brief | all six selections, both scores and the result |
| All historical rows are in `forecasts.csv` | brief | all six selections |
| The forecasters' clocks are reliable | brief | the four selections with two competing rows: A for 05 and 06 Aug, B for 04 and 06 Aug |
| Score is the mean of (p - event) squared over all three days | brief | both scores |
| `outcomes.csv` is complete and correct | brief | both scores |

Which rows competed for each selection:

| Forecaster and day | Rows | Selected | Why |
| --- | --- | --- | --- |
| A, 04 Aug | 1 | 1 | only row |
| A, 05 Aug | 4, 5 | 5 | written 17:58, after 13:00 |
| A, 06 Aug | 7, 8 | 8 | written 17:47, after 17:30 |
| B, 04 Aug | 2, 3 | 3 | written 17:54, after 17:52 |
| B, 05 Aug | 6 | 6 | only row |
| B, 06 Aug | 9, 10 | 10 | written 17:40, after 17:10 |

## What would change the answer

- A different selection rule (see the table).
- A corrected outcome. Each outcome feeds both scores.
- A row added to or removed from `forecasts.csv` changes only that forecaster's selection for that day, then that forecaster's score.

## What should stay closed

- The outcomes and the score rule, under any change to selection.
- A selection whose competing rows are untouched. A has one row for 04 Aug and B has one for 05 Aug, so rows 1 and 6 are selected under any rule that admits them.

## Uncertainty

The arithmetic is exact. I took the brief's word that the clocks are reliable and the file is complete. The files don't say when each outcome became known.

## Record

- Commands run: `score.py` with the five settings in the table.
- Shared with the graph arm: `score.py` is the same file in both folders, and the table of other rules is the same. I solved the case once, before writing either arm, and wrote the graph arm first.
- Time and tokens: see `rehearsal/codex/handoffs/AUTHOR-LOG.md`.
