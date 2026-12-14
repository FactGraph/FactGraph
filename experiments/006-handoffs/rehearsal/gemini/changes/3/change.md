# Change for Case 3 — Dual Withdrawal (W_band_humid and K03)

Before Lot-42 kits are dispatched, two notices arrive:

1. **Withdrawn warrant:** `W_band_humid` is withdrawn after a field alert shows Lot-42 enzyme strips degrade above `70%` relative humidity. (Transfer warrant `W_band_dry` for `30%–60%` clinics is **not** withdrawn and still stands.)
2. **Retracted measurement:** An internal QA audit retracts `K03` (`Central` clinic's direct benchtop PCR validation) due to an instrument pipetting error during that run.

All other records (`K01`, `K02`, `K04`, `K05`, `K06`, `K07`, `K08`, `K09`) and warrant `W_band_dry` remain standing.

Re-evaluate `release_controls` and `deploy_East` / `deploy_Central` / `deploy_West`, which evidence still counts, which validation tasks must reopen, which stay closed (noting any broken/stale reasons and single points of failure), and what could change the conclusion.
