# Case 3 — Regional Clinic Kit Deployment (Lot-42)

## Background
You are auditing pre-release records for fictional rapid reagent strips (`Lot-42`) across three regional clinics (`East`, `Central`, `West`) and one separate batch of sterile saline buffer vials (`Lot-B`).

## Rules
1. **Saline buffer release (`release_controls`):** `Lot-B` saline vials may be released if sterility culture `K01` records `0` colonies after 48h. (Saline vials are independent of `Lot-42` strips.)
2. **Clinic deployment (`deploy_East`, `deploy_Central`, `deploy_West`):** A clinic may deploy `Lot-42` strips if **either**:
   - **(a) Direct benchtop validation:** that clinic has a standing direct PCR concordance test with `concordance_pct >= 95` and `sample_n >= 50`, **or**
   - **(b) Humidity-band transfer:** another clinic has a standing direct benchtop validation (`concordance_pct >= 95`, `sample_n >= 50`), **and**:
     - if both clinics operate within the `30%–60%` relative humidity band, transfer warrant `W_band_dry` holds;
     - if transferring from a `30%–60%` clinic to a `60%–85%` clinic, transfer warrant `W_band_humid` holds.
   - **Cold-chain prerequisite:** deployment at any clinic also requires a standing cold-chain storage check (`<= 8 °C`) for that clinic.
3. **Unknown / open rule:** If a clinic loses all surviving deployment routes under (a) and (b), or lacks cold-chain clearance, deployment is **unsupported/blocked** and its direct validation task (`validate_East`, `validate_Central`, `validate_West`) must be opened.
4. **Parked tasks under consideration:** `check_saline_lot`, `validate_East`, `validate_Central`, `validate_West`.

## Initial standing warrants
- Both `W_band_dry` and `W_band_humid` are currently granted by the vendor's technical dossier.
- All records `K01`–`K09` in `records.csv` currently stand.

## Task for the author
Assess `release_controls` and `deploy_East` / `deploy_Central` / `deploy_West`, decide which validation tasks can be parked, and prepare a handoff packet for the afternoon QA reviewer.
