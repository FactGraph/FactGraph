# What should survive pruning?

16 December 2026. **Research question.** Nathan asked whether the maths behind the four papers could help us build, prune and compute with knowledge graphs.

**My reading.** Suppose any two of three observations A, B and C suffice to establish a claim. With all three available, the argument using B and C looks expendable. Withdraw A and it becomes the only argument left. The claim can survive losing any one observation even though every two arguments overlap.

That issue came up in the [train survey analysis](https://github.com/FactGraph/FactGraph/tree/c84acc0/research/rounds/022). The papers give size bounds for particular mathematical models. A graph with arbitrary rules or probabilities needs a separate justification.

**Proposed test.** Pick a claim and compress the evidence shown for it. Keep the source record intact. Use the [withdrawal comparison](https://github.com/FactGraph/FactGraph/blob/c84acc0/src/support/withdrawals.rs) to find a withdrawal that changes the claim’s status in only one version. Try removing an underlying source shared by several reports. Measure whether the smaller graph saves work after paying for the comparison.

**Open.** Does the application need to preserve the claim’s status after one withdrawal, the identities of the supporting sources, or a numerical estimate? The current comparison checks status. Nathan has made no choice among those goals.
