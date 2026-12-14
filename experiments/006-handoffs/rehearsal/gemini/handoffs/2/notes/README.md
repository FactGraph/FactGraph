# Morning shift

Both means pass. Ship North and mark the South mean compliant under the stated rule. Park inspect_north_sensors, inspect_south_thermostat and calibrate_SB for these decisions.

| Assumption or evidence | Consequence |
| --- | --- |
| Five hourly values, equally weighted | Python recomputation agrees with both rows of summary.csv, which is derived from the same readings. |
| North M01–05 all calibrated | Sum 56 gives 11.2 °C against a minimum mean of 10. |
| South M06–10 | Sum 63 gives 12.6 °C. Only M10 has error, 13.5 ± 3. The mean can range from 12.0 to 13.2 inclusive. Equality at 12 passes. |
| Calibration attaches to the row | M08 on S-B was calibrated. At 04:00 it read 7.5 with the heater off. M10 on the same instrument was uncalibrated. |

These results concern the means only. Keep the individual readings. The South low does not alone establish a thermostat fault. Run `python3 check.py` in this folder to verify counts, means, worst cases and hourly intervals using fractions.
