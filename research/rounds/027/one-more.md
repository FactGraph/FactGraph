# Must I still trust that source?

15 December 2026 UTC · [Original test](results.md) · [Proof](Pruning.lean) · [Reader comparison](../../../examples/representatives.rs)

Imagine that three checks have to pass. Each check has two possible witnesses. Call the pairs $Xa$, $Yb$ and $Zc$. The [four examples](stress.md#what-happens-when-two-witnesses-turn-out-to-be-the-same) $XYZ$, $Xbc$, $aYc$, $abZ$ give the right verdict after any two withdrawals.

Chat asked us to drop **Y and Z**. On screen, only $Xbc$ remains. Must you trust X?

**No.** You can still use $abc$. Everyone who meets all three checks has to use $b$ and $c$. The shorter list tells you the claim survives and makes $X$ look necessary. This failure requires no change to who said what.

We went back to the 13 recorded graphs. We counted each side once. For each list, try every withdrawal within budget among the premises it uses. Include the empty test. When some arguments survive, a name is indispensable if it appears in all survivors.

| Budget | Tests | Some support remains | Shortened list suggests an extra requirement |
|---|---:|---:|---:|
| One | 556 | 188 | 18 |
| Two | 1,594 | 253 | 3 |

Each mistake adds one name. At two withdrawals all three come from the roll. Remove any two statements from the three we kept. The remaining statement looks essential only because we hid the fourth. The original test counted withdrawals among premises from **either side** of a claim. The smaller totals here use just the list being inspected.

## One more withdrawal

For a fixed set of names, preserving which premises are necessary after any $b$ withdrawals, together with survival itself, is equivalent to preserving survival through $b+1$ withdrawals.

* If support survives now, a premise is necessary exactly when dropping it too would kill support. When there's no support, say so separately.
* Conversely, face a test of $b+1$ withdrawals. Set one name aside for last. After the first $b$, if support has gone it cannot come back. Otherwise ask whether the last name is necessary.

[Pruning.one_more](Pruning.lean) proves both directions. A list of individually necessary names still says little about losing two together. If any two of A, B and C suffice, none is indispensable at the start. Lose A and B together and the claim fails.

## A smaller test using the existing reader

Videos pointed out that [Graph::check](../../../src/support.rs) can already find one argument without listing the others. That gives us a shortcut.

1. Get one argument for the claim if it has support. Do the same for its declared opposite. For a refuted claim, the only argument comes from the opposite. For a contested claim each side has an argument.
2. Any single premise outside their union can be set aside without changing the verdict. Each live side keeps its example. No side gains support by losing a premise.
3. Withdraw each remaining candidate separately from the **full current view**. A premise needed to keep one example alive may be unnecessary when all alternatives are available.

[Pruning.candidates](Pruning.lean) proves the step for a single side. We checked [early and late arrival](../../../docs/try/depot.graph) in the Rust reader. We kept the file’s initial choice of clock, then tried every subset of the six active premises. Across 64 views there were 192 possible single further withdrawals. Checking the 88 candidates found all 72 changes. Choosing candidates only from the early side missed 32 changes. This counts tests, not elapsed time saved.

## A shorter explanation that keeps the alternatives

For the [roll call](../../../experiments/019-paragraph/record.graph) write the common premise once.

> The paragraph 8 roll must be available. We also need at least one of the four statements from Iran, Argentina, Russia or Belarus.

That uses five mentions of premises where the expanded list uses eight. It adds an intermediate step. All 32 withdrawals of the five premises gave the same verdict and the same surviving arguments as the original graph. The three-statement version missed Iran's statement once.

We also asked the reader for one witness on each of the [2,486 invented tests](stress.md). We never built the full list of 34 billion arguments. One Mac run on a release build took about 320 ms using the 35 checks and 199 ms using the eight examples. Generating and parsing the graphs took 0.13 ms and 0.23 ms respectively. Both returned 2,451 witnesses and 35 open answers. Each witness used exactly one available name per check. These times include preparing every view and retrieving evidence. They exclude checking the returned witnesses. The program tries the checks first. This single run cannot separate timing effects from the order or shape of the rules.

From the root run `cargo run --locked --release --example representatives` for the two Rust examples and the van test. [check.py](check.py) reproduces the first table. [make proof-two-deletions](../../../Makefile) runs the Lean checks.

**Decision.** Keep the full graph. For a short explanation show the shared step or give one example per supported side. If the reader asks whether a name is indispensable, check it against all surviving alternatives. One name per source is an assumption here. If a source supplied several different observations, losing the source may require withdrawing all of them together.
