# Case 3, notes arm: response to the withdrawal of W_band_humid and K03

Recipient: Claude. Read: `inputs/3/`, `handoffs/3/notes/`, `changes/3/change.md`.

## Action now justified

| Action | Decision | Basis |
| --- | --- | --- |
| `release_controls` | release | K01, 0 colonies after 48 h. Saline is independent of Lot-42. |
| `deploy_East` | deploy | K02 (98% on 80 samples, rule 2a) and cold chain K05 (4 °C) |
| `deploy_Central` | deploy | Transfer from East under rule 2b: K02, `W_band_dry` (East 42% and Central 45% are both in the 30 to 60% band), and cold chain K06 (5 °C) |
| `deploy_West` | blocked | West has no direct study (K04). Its only route was a transfer under `W_band_humid`, which is withdrawn. |

## Evidence that still counts

K01, K02, K05, K06 and `W_band_dry`. K07 still stands as West's cold-chain check, and is not enough without a validation route.

## Evidence that no longer counts

- K03 is retracted. It was Central's direct route and one of two possible donors for the other clinics.
- `W_band_humid` is withdrawn.
- K08 and K09 cite K02. They add nothing to K02 and could not replace it.

## Reopen

`validate_West`. Do not send Lot-42 to West until West has its own PCR study with at least 95% concordance on at least 50 samples.

## Stays closed

- `check_saline_lot`. Untouched by either notice.
- `validate_East`. East stands on K02 directly. Its spare route (K03 with `W_band_dry`) is broken, which is a stale reason only.
- `validate_Central`. Central's direct reason (K03) is broken, and Central still has a complete route through K02 and `W_band_dry`. Under the rules that is enough, so the task stays parked. This is the decision most worth a second look by a person: Central now deploys with no validation of its own.

## Single points of failure

- K02 now carries both East and Central. If K02 were withdrawn, both would be blocked and `validate_East` and `validate_Central` would open. The brochure and the memo look like backing for K02 and are copies.
- `W_band_dry` carries Central alone. Without the warrant, `validate_Central` opens and East is unaffected.
- K05 and K06 each carry their own clinic's cold-chain prerequisite.

## Anything wrong with the data

No row is wrong. One point beyond the rules: the field alert says the strips degrade above 70% humidity, and West runs at 81% (K04 and K07 agree). Rule 2a would still let West deploy on a passing direct study. Whoever opens `validate_West` should know that a pass at the bench may not hold in West's rooms.

## What could change the conclusion

- A passing direct study at West clears West. A passing rerun at Central gives Central its own route again.
- Withdrawal of K02 or of `W_band_dry`, as above.
- A cold-chain reading above 8 °C at a clinic blocks that clinic alone.

## Record

Commands, in the handoff folder: `python3 check.py W_band_humid K03` (saline closed, East closed, Central closed, West open) and the same with `K02` added (East, Central and West open). Time and tokens: missing.
