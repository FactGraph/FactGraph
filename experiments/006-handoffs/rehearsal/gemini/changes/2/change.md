# Change for Case 2 — Changed Question (No Data Changed)

No sensor readings changed, and no records were retracted. The morning greenhouse manager changes **only the questions** for `South` greenhouse (while `ship_seedlings` for `North` stays in effect with the exact same rule):

1. **Ordinary action (`ship_seedlings` from `North`):** Unchanged — ship if `North`'s overnight worst-case mean is `>= 10.0 °C`.
2. **New Question Q2 (`ship_orchids` from `South`):** Can we export the frost-sensitive orchids from `South`?
   - **Rule:** Export `South` orchids iff `South`'s **minimum** overnight temperature stayed `>= 9.0 °C` across every reading (`M06`–`M10`), under worst-case calibration uncertainty. If any calibrated reading is `< 9.0 °C`, `ship_orchids` is **refuted** (do not ship) and `inspect_south_thermostat` must reopen.
3. **New Question Q3 (`certify_0600_recovery` in `South`):** Did `South` recover to strictly `>= 12.0 °C` at `06:00` (`M10`)?
   - **Rule:** Certified iff `M10`'s entire calibration uncertainty interval `[temp_c - max_error_c, temp_c + max_error_c]` is `>= 12.0 °C`. If the interval straddles `12.0 °C`, `certify_0600_recovery` is **open/unknown** and `calibrate_SB` must reopen.

Re-evaluate the actions (`ship_seedlings`, `ship_orchids`, `certify_0600_recovery`), which earlier summary/merge assumptions are now unsafe to reuse, which tasks reopen, which stay closed, and what could change the conclusion.
