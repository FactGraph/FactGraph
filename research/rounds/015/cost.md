# Is a check worth repeating?

08:26 UTC. The [last full run](../../costs/#seventeenth-scored-run) took 437.840 seconds. Its [trace](../../costs/steps.csv) puts 2.010 seconds against the proof for the train interview and 19.359 against the earlier proofs about brain scans.

Adding a Lean file to the train check changed `Makefile`. [Our graph](../../project/) now sets aside two checks from the brain study. We [paid for that before](../011/cost.md). A first comparison of `make -n verify` shows just two extra lines at the train check. A dry run lists commands but doesn't run them. A command can do something different because one of its inputs changed.

## Choice before the run

Use two clean exports to confirm that those are the only command changes. Compare the source files too. If those tests pass, repeat the train and brain study proofs on the warm Linux worker. Also build the Rust reader and run the train tests. This gives us a measured price for retaining the stricter file rule. Allow 17 seconds to prepare, 15 for the train proof with the new file, 20 for the study and 8 for the reader and tests. Total forecast **60 seconds**. Measure from pickup. Keep the forecast of 438 seconds for the next full run.

If a change to an input of one of the other checks turns up, investigate before treating the previous evidence as current. If the comparison finds nothing and the study costs more than the train proofs, try separating two claims in the next round. Does the old result still hold for the mathematics on disk? Will the current build command still check it? An idle command that exits successfully would put the second question to the test.

## Result

Across clean exports of `e6ab9ba` and [`27045ec`](https://github.com/FactGraph/FactGraph/commit/27045ec9ea6c2ed2db88871c727ca831e2425887), the dry run differed only by the two new commands. The proof of the study intervals and the rest of the study files were unchanged. The command adding the new proof file first fetched its Mathlib dependencies.

| Part | Forecast in seconds | Measured seconds |
| --- | ---: | ---: |
| Transfer and setup | 17 | 13.240 |
| `make proof-hidden` | 15 | 12.291 |
| `make proof-overlap` | 20 | 20.606 |
| Build the Rust reader and run 26 local rail tests | 8 | 6.409 |
| **Total from pickup** | **60** | **52.547** |

All four parts passed. We took the first time on the machine sending the export and the others on the worker. A clock difference would affect the setup and total. The two proof intervals use one clock. We updated just the two matching records from that Linux run. We didn't run the full suite again. We repeated the survey calculations separately.

The older proofs cost more than the new ones. We'll try separating the evidence about a proof from the evidence about the command that runs it.
