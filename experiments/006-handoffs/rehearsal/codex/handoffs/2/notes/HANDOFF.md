# The railway sound archive: handoff (notes)

Author: Claude. Inputs: `rehearsal/codex/inputs/2/`.

## Answer

All nine checks close. The editor can schedule Oak, Bay and Pine now. No follow-up is needed.

| Item | Location | Year | Scan |
| --- | --- | --- | --- |
| Oak | T1 + Q, or C1 + R | T1 + Q | F1 |
| Bay | T2 + Q | T2 + Q, or L2 | F2 |
| Pine | V3 | M3 | F3 |

Each cell lists the routes from `routes.csv` that stand. "T1 + Q" means both tokens are needed. "or" separates alternative routes.

## Assumptions

| Assumption | Source | What rests on this |
| --- | --- | --- |
| Every token in `sources.csv` is usable | brief | every cell above |
| A field holds if any one route stands | brief | Oak location, Bay year (the two cells with two routes) |
| A field with no standing route is open, never false | brief | what to do after a loss: reopen the check, conclude nothing |
| The routes listed are the only routes | brief | "open" is final until a token comes back |
| Scans don't depend on either description | brief | the scan column |

## What each token carries

If one token is set aside, these checks reopen. Everything else stays closed.

| Token | Checks that reopen | Checks that survive on another route |
| --- | --- | --- |
| Q (Iris qualifies) | Oak year, Bay location | Oak location (C1 + R), Bay year (L2) |
| R (Rui qualifies) | none | Oak location (T1 + Q) |
| T1 | Oak year | Oak location (C1 + R) |
| T2 | Bay location | Bay year (L2) |
| C1 | none | Oak location (T1 + Q) |
| L2 | none | Bay year (T2 + Q) |
| V3 | Pine location | |
| M3 | Pine year | |
| F1, F2, F3 | that item's scan | |

Q is the token with the widest reach: two items lose a field each. That would be two follow-ups, one per item, and neither Oak nor Bay could be scheduled until its follow-up closes. Pine uses no transcript and no reader's qualification.

Two cells have a single route through Iris and nothing else: Oak year and Bay location. Oak location loses both routes only if one of T1 or Q goes together with one of C1 or R.

For two or more tokens at once, run the script instead of combining rows by hand:

```
python3 routes.py            # everything usable
python3 routes.py Q          # set Q aside
python3 routes.py T1 R       # set several aside
```

## What should stay closed

- All three scan checks, whatever happens to a transcript or a qualification. The brief says a source is still an archival artefact when its content is set aside.
- Pine, for any change to Q, R, T1, T2, C1 or L2.
- A field that still has one standing route. Losing one of two routes is no reason to recheck the field.

## Uncertainty

None in the current answer: it follows from the two files and the brief's rules. I have not judged whether any transcript is right. The files give no way to.

## Record

- Commands run: `routes.py` with no argument and with `Q`.
- Shared with the graph arm: `routes.py` is the same file in both folders. I solved the case once, before writing either arm.
- Time and tokens: see `rehearsal/codex/handoffs/AUTHOR-LOG.md`.
