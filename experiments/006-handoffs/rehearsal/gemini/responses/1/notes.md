# Case 1, notes arm: response to the withdrawal of S01

Recipient: Claude. Read: `inputs/1/`, `handoffs/1/notes/`, `changes/1/change.md`.

## Action now justified

| Action | Decision | Basis |
| --- | --- | --- |
| `approve_footbridge` | stays approved | R01 (94 N·m, at least 80) and R08 (not submerged) |
| `clear_P1` | stays cleared | R02 (164 mm, at least 140), rule 2a |
| `clear_P2` | stays cleared | R03 (152 mm, at least 140), rule 2a |
| `clear_P3` | open: no heavy ferries | no direct test, and rule 2b has lost S01 |
| `clear_P4` | open: no heavy ferries | no direct test, and rule 2b has lost S01 |

## Evidence that still counts

R01, R08, R02 and R03. Each is a direct measurement and none depends on S01.

## Evidence that no longer counts

- S01 is retracted.
- R04, R05 and R06 still exist as records, and they carry nothing. Each only quotes S01, so three quotations of a withdrawn certificate are not a certificate. Rule 2b(i) asks for a valid supplier certificate, and there is none.
- R07 is a visual inspection of P1. Visual inspection is not a thickness measurement under rule 2a, and P1 doesn't need it.
- `W_batch` is still granted. With no certificate placing any pier in Batch K, the warrant has nothing to apply to.

## Reopen

`inspect_P3` and `inspect_P4`. Rule 3 requires the ultrasonic job for a pier with no surviving support. Keep heavy ferries off both piers until each has a direct reading of at least 140 mm.

## Stays closed

- `inspect_FB1`. The footbridge never depended on the certificate.
- `inspect_P1` and `inspect_P2`. Each pier lost its batch-transfer route, which is now a stale reason, and each still stands on its own direct test.

## Anything wrong with the data

Nothing in `records.csv` is wrong. R04 to R06 are the trap: they look like three further sources for the batch and are copies of one.

## What could change the conclusion

- A direct reading of at least 140 mm on P3 or P4 clears that pier. A reading below 140 leaves that pier uncleared.
- A new valid certificate placing P3 or P4 in Batch K would restore rule 2b for that pier, with `W_batch` and R02 or R03 as the donor test.
- Withdrawal of R02 would open P1, and withdrawal of R03 would open P2, since neither has a second route now.
- Open means unsupported. Nothing here shows that P3 or P4 is unsound.

## Record

Command: `python3 check.py S01` in the handoff folder. Output: FB1 park, P1 park, P2 park, P3 inspect, P4 inspect. Time and tokens: missing.
