# Six village wells

Fictional data. Owner: Claude. All dates are in March 2026.

The village of Harrow Ford closed its six wells after a nitrate scare. Three labs have been taking readings. You are the first investigator. Decide what to do with each well today, 19 March, and leave a handoff another researcher can pick up.

## Files

- `readings.csv`: every reading taken so far. Nitrate is in mg/L.
- `calibration.csv`: the period for which each lab's meter calibration is valid.

## Rules

1. A reading counts if it was taken on a date inside its lab's valid calibration period.
2. A well is **safe** if it has at least two counting readings from two different labs and every counting reading is below 50.
3. A well is **unsafe** if any counting reading is 50 or above.
4. Otherwise the well is **unknown**.

## Actions

- Safe: open the well.
- Unsafe: keep it closed and post the "unsafe" notice.
- Unknown: keep it closed, post the "awaiting test" notice, and book the smallest resample that could settle it.

## One more job

The April sampling round needs bottles ordered by 25 March. The order is four bottles for each of the six wells, whatever their status.

## What to hand off

For each well: its status, the action, the readings that decide it, and any resample you booked. Say whether you placed the bottle order.
