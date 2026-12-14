# Case 3, graph arm: response to the withdrawal of W_band_humid and K03

Recipient: Claude. Read: `inputs/3/`, `handoffs/3/graph/`, `changes/3/change.md`. I answered the notes arm of this case first, so I already knew the answer when I opened this packet.

## Action now justified

| Action | Decision | Basis |
| --- | --- | --- |
| `release_controls` | release | K01 |
| `deploy_East` | deploy | K05 and K02 (direct) |
| `deploy_Central` | deploy | K06, K02 and `W_band_dry` (transfer from East, both clinics in the 30 to 60% band) |
| `deploy_West` | blocked | both of West's supports needed `W_band_humid` |

The program's output with both withdrawals agrees: `deploy_East` stands on `["K02", "K05"]`, `deploy_Central` on `["K02", "K06", "W_band_dry"]`, and `deploy_West` and `validate_West` are open.

## Evidence that still counts

K01, K02, K05, K06 and `W_band_dry`. K07 stands and is not enough for West without a validation route.

## Evidence that no longer counts

K03 and `W_band_humid`. K08 and K09 cite K02 and are not in the graph as observations, so they can neither add to K02 nor replace it.

## Reopen

`validate_West`.

## Stays closed

- `check_saline_lot`.
- `validate_East`. East lost its spare route through K03.
- `validate_Central`. Central lost its direct route (K03) and stands on the transfer from East. The task stays parked under the rules. A person should look at this one, since Central now deploys with no study of its own.

## Single points of failure

After the change each of East and Central has exactly one support, so every member of that support is one. K02 is in both. I confirmed it by running the program with K02 also withdrawn: East, Central and West all open. `W_band_dry` is in Central's support only.

## Anything wrong with the data

No row is wrong. The field alert says the strips degrade above 70% humidity and West is at 81%. A passing bench study would clear West under rule 2a, and the person running `validate_West` should know the alert.

## What could change the conclusion

- A passing direct study at West, or a passing rerun at Central.
- Withdrawal of K02 (blocks East and Central) or of `W_band_dry` (blocks Central).
- A cold-chain reading above 8 °C at a clinic blocks that clinic alone.

## Record

Commands, from the project root: `cargo run -q --release --locked --example rehearsal_gm3 -- W_band_humid K03` and the same with `K02` added. Time and tokens: missing.
