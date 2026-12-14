# What gets the next half hour?

**Run the import check, then the theory comparison. Stop after those two attempts.** This is the plan under the working bids and base forecast. Either order has the same expected return. The import check earns more on its own, so it goes first. We wrote down the [estimates](forecast.json) and a [short calculation](table.md) before running the solver.

The first result cannot change the forecast for the second in our model. A genuine surprise outside the listed outcomes stops the trial. In particular we won't expand the theory comparison into a search for a general theory of consciousness. A useful outcome can be as small as finding out why one proposed test fails on one real study.

## What we'd give up

In our bids, doing both earns an expected 23.67 minutes of value after charging for time. The best program without the comparison earns 16.93. The best one without the import check earns 11.54. We charge for finishing a prototype here. Starting the same work from scratch would require a different forecast.

The comparison only beats forecasting run times by 6.74. It needs a 14.1% chance of a successful test to tie that alternative if the chance of a useful negative result stays at 46%. We assigned 22% and have little evidence for that number.

| Bids | Forecast | Selected work in order | Expected net |
| --- | --- | --- | ---: |
| Working | Base | Import, comparison | 23.67 |
| Working | Cautious | Import | 10.68 |
| Discovery | Base | Comparison, import | 29.17 |
| Discovery | Cautious | Comparison | 5.84 |
| Maintenance | Base | Import, timing | 29.94 |
| Maintenance | Cautious | Import, timing | 20.89 |

Compare choices across rows. Each set of bids defines its own scale of value. Under all six settings the simple rule of taking the largest immediate net that fits does just as well as planning ahead. We have no case here for building a larger planner.

## When would we pay to check the literature first?

After choosing the 30-minute plan we varied the time limit from 0 to 30. We held everything else fixed. This sensitivity check costs no research time from the trial.

| Available minutes | Plan | Net | Best fixed plan |
| --- | --- | ---: | ---: |
| 0 to 6 | Stop | 0 | 0 |
| 7 to 13 | Timing | 2.40 | 2.40 |
| 14 to 20 | Import | 14.53 | 14.53 |
| 21 to 25 | Import and timing | 16.93 | 16.93 |
| 26 or 27 | Screen, then comparison if promising. Otherwise import and timing. | 17.578 | 16.93 |
| 28 or 29 | Timing and screen, then comparison if promising. Otherwise import. | 18.538 | 16.93 |
| 30 | Import and comparison | 23.67 | 23.67 |

One extra minute can change whether information is worth buying. At 29 minutes the screen earns its cost because we have to choose between two promising jobs. At 30 minutes we can do both. The abrupt switch comes from charging for entire reservations. Real work can finish early.

To replay from the repository root, use Python 3.10 or later.

```sh
python3 -B research/plan.py research/rounds/001/forecast.json --all
python3 -B research/plan.py research/rounds/001/forecast.json --minutes 26 --json
python3 -B research/plan.py research/rounds/001/forecast.json screen=candidate --minutes 26
```
