# Case 2 — Overnight Greenhouse Temperature Check

## Background
You are reviewing overnight sensor logs (`02:00`–`06:00`) for two fictional research greenhouses (`North` and `South`) following a cold snap. Both `raw_logs.csv` (10 individual sensor readings) and `summary.csv` (overnight means per greenhouse, computed directly from `raw_logs.csv`) are provided.

## Rules (Initial Investigation)
1. **Hardy seedlings (`ship_seedlings` from `North`):** Ship the hardy seedlings from `North` if `North`'s overnight **mean** temperature is `>= 10.0 °C` (worst-case, accounting for any stated sensor calibration uncertainty).
2. **Heating contract compliance (`check_south_mean` for `South`):** `South` satisfies its overnight heating contract if `South`'s overnight **mean** temperature across the five hourly readings (`02:00`–`06:00`) is `>= 12.0 °C` even under the worst-case calibration error of any uncalibrated sensor.
   - A calibrated sensor (`calibrated = yes`) has negligible uncertainty (`±0.0 °C` for these rules).
   - An uncalibrated sensor (`calibrated = no`) has true temperature anywhere in `[temp_c - max_error_c, temp_c + max_error_c]`.
3. **Unknown / open rule:** If a threshold holds across the entire uncertainty interval, the claim is **supported**; if it fails across the entire uncertainty interval (or a calibrated reading directly violates a strict bound), it is **refuted**; if the uncertainty interval straddles the threshold, it is **open/unknown**.
4. **Parked tasks under consideration:** `inspect_north_sensors`, `inspect_south_thermostat`, `calibrate_SB`. (For the initial investigation, a follow-up task may be parked if it cannot change either initial decision `ship_seedlings` or `check_south_mean`.)

## Task for the author
Evaluate `ship_seedlings` and `check_south_mean`, verify `summary.csv` against `raw_logs.csv`, decide which follow-up tasks can be parked, and leave a handoff packet for the morning shift.
