# Case 2, graph arm: response to the changed questions

Recipient: Claude. Read: `inputs/2/`, `handoffs/2/graph/`, `changes/2/change.md`.

## Action now justified

| Action | Decision | Basis |
| --- | --- | --- |
| `ship_seedlings` (North) | ship | M01 to M05 are all calibrated and sum to 56.0, so the mean is 11.2 °C, above 10.0. Unchanged. |
| `ship_orchids` (South) | refuted: do not ship | M08 is a calibrated 7.5 °C at 04:00, below 9.0. One calibrated reading under the bound refutes the claim. |
| `certify_0600_recovery` (South) | open | M10 is 13.5 ± 3.0 °C uncalibrated, so its interval is 10.5 to 16.5 °C and straddles 12.0. |

## Earlier results that are unsafe to reuse

- "South meets the heating contract" answered a question about the five-hour mean. That result says nothing about the minimum. A mean of 12.6 sits beside a reading of 7.5.
- South's worst-case mean of 12.0 °C is not a statement about 06:00. The mean spreads M10's ±3.0 over five readings, which makes ±0.6. The new question takes the full ±3.0 on M10 alone.
- "All three follow-ups are parked" was decided for the two original questions. The brief parked a task only if it could not change those decisions. Two of them can change the new ones.
- `summary.csv` holds only means, so neither new question can be answered from the summary. Use `raw_logs.csv`.

The handoff's graph ties `check_south_mean` to M06 to M10 and to the rule "South five-hour mean >= 120/10 C". That support does not carry to a different rule, and the handoff says so. I evaluated the two new rules against the raw rows by hand. I did not extend the graph.

## Reopen

- `inspect_south_thermostat`, required by the new rule because `ship_orchids` is refuted. M08 also records the heater as off at 04:00, the only "off" in the file.
- `calibrate_SB`, required by the new rule because `certify_0600_recovery` is open.

## Stays closed

- `inspect_north_sensors`. North's rule and data are unchanged.
- `ship_seedlings`.
- `check_south_mean`. The contract result stands for the contract (worst-case mean exactly 12.0, and the bound is inclusive). Nobody asked for it again.

## Anything wrong with the data

No value is wrong, and `summary.csv` agrees with the raw rows. One thing to raise with whoever calibrates S-B: the same sensor is recorded as calibrated at 04:00 (M08) and uncalibrated at 06:00 (M10). I applied each row's flag as written, as the rules say. If S-B was in fact uncalibrated all night, M08 would be 7.5 ± 3.0, which is 4.5 to 10.5 and straddles 9.0. `ship_orchids` would then be open, not refuted. Orchids still would not ship.

## What could change the conclusion

- Calibrating S-B settles `certify_0600_recovery`: certified if the corrected 06:00 value is at least 12.0, refuted if below.
- A finding that M08's calibration flag is wrong moves `ship_orchids` from refuted to open. Nothing in the file moves it to supported: M08 would need a true value of at least 9.0, and M10's lower end of 10.5 already clears 9.0.
- A sixth South reading would change the contract mean and is outside these rules, which name M06 to M10.

## Record

Command: `cargo run -q --release --locked --example rehearsal_gm2` from the project root, to confirm the per-row intervals (M08 is [75..75] tenths, M10 is [105..165] tenths). The two new decisions were worked by hand from those intervals. Time and tokens: missing.
