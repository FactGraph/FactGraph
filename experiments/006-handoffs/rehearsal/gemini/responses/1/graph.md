# Case 1, graph arm: response to the withdrawal of S01

Recipient: Claude. Read: `inputs/1/`, `handoffs/1/graph/`, `changes/1/change.md`. I answered the notes arm of this case first, so I already knew the answer when I opened this packet.

## Action now justified

| Action | Decision | Basis |
| --- | --- | --- |
| `approve_footbridge` | stays approved | R01 (94 N·m) and R08 (not submerged) |
| `clear_P1` | stays cleared | R02 (164 mm), rule 2a |
| `clear_P2` | stays cleared | R03 (152 mm), rule 2a |
| `clear_P3` | open: no heavy ferries | every support needed S01 |
| `clear_P4` | open: no heavy ferries | every support needed S01 |

The program's output with S01 withdrawn agrees: `clear_P1` is supported by `["R02"]` alone, `clear_P2` by `["R03"]` alone, and `clear_P3`, `clear_P4`, `inspect_P3` and `inspect_P4` are open.

## Evidence that still counts

R01, R08, R02 and R03.

## Evidence that no longer counts

- S01 is retracted.
- R04, R05 and R06 quote S01 and are not certificates. The program never loads them as observations, so they cannot stand in for S01 in the graph. I checked that in `main.rs`: the three quote kinds and the diver's visual record are skipped.
- R07 is a visual inspection, which is not a thickness measurement.
- `W_batch` is still granted and has nothing to apply to.

## Reopen

`inspect_P3` and `inspect_P4`.

## Stays closed

- `inspect_FB1`.
- `inspect_P1` and `inspect_P2`. Before the change each pier had two supports: its own test, and the other pier's test with S01 and `W_batch`. The second is gone and the first is enough.

## Anything wrong with the data

Nothing in `records.csv` is wrong. One limit of the program: it prints the supports that stand and does not list the ones that were lost, so the stale reasons for P1 and P2 come from comparing the baseline run with this run by eye.

## What could change the conclusion

- A direct reading of at least 140 mm on P3 or P4 clears that pier.
- A new valid certificate for Batch K restores the transfer route.
- Withdrawing R02 now opens P1, and withdrawing R03 opens P2. Each has a single support.
- Open means unsupported. Nothing shows P3 or P4 is unsound.

## Record

Commands, from the project root: `cargo run -q --release --locked --example rehearsal_gm1` and the same with `-- S01`. Time and tokens: missing.
