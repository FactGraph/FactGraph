# Case 2, notes arm: response to the changed questions

Recipient: Claude. Read: `inputs/2/`, `handoffs/2/notes/`, `changes/2/change.md`. I answered the graph arm of this case first, so I already knew the answer when I opened this packet.

## Action now justified

| Action | Decision | Basis |
| --- | --- | --- |
| `ship_seedlings` (North) | ship | M01 to M05, all calibrated, mean 11.2 °C against 10.0. Unchanged. |
| `ship_orchids` (South) | refuted: do not ship | M08, calibrated, 7.5 °C at 04:00, below 9.0 |
| `certify_0600_recovery` (South) | open | M10, uncalibrated, 13.5 ± 3.0 °C, so 10.5 to 16.5 °C, which straddles 12.0 |

## Earlier results that are unsafe to reuse

- "Mark the South mean compliant" is about the mean. The handoff says its results concern the means only and tells the reader to keep the individual readings. The minimum question turns on one of those readings, M08.
- The worst-case mean of 12.0 °C is not the worst case at 06:00. In the mean, M10's ±3.0 is divided by five. For Q3 the whole ±3.0 applies.
- The three parked tasks were parked "for these decisions", meaning the two mean rules.
- `summary.csv` is derived from the same ten readings and holds means only. Neither new question can be read from the summary.

## Reopen

- `inspect_south_thermostat`, as the new rule requires when `ship_orchids` is refuted. The heater was off at 04:00 (M08).
- `calibrate_SB`, as the new rule requires when `certify_0600_recovery` is open.

## Stays closed

`inspect_north_sensors`, `ship_seedlings` and the contract result `check_south_mean`, which stands for the contract and was not asked again.

## Anything wrong with the data

No value is wrong. The handoff's fourth table row already points at the oddity: S-B is recorded as calibrated at 04:00 and uncalibrated at 06:00. I applied each row's flag as written. If S-B was uncalibrated at 04:00 too, M08 becomes 4.5 to 10.5 °C and `ship_orchids` moves from refuted to open. Orchids still would not ship.

## What could change the conclusion

- Calibrating S-B settles Q3 one way or the other.
- A corrected calibration flag on M08 changes Q2 from refuted to open, as above.

## Record

Command: `python3 check.py` in the handoff folder, for the hourly intervals (M08: 15/2 at all three positions; M10: 21/2, 27/2, 33/2). The two new decisions were worked by hand from those intervals. Time and tokens: missing.
