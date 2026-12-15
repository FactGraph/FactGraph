# Can we show fewer arguments without changing a verdict?

15 December 2026 UTC · [Results](results.md) · [Size bound](bound.md) · [Nathan’s question](../../../internal-docs/chat/2026-12-16-pruning-a-graph.md) · [The team bound](../../../papers/two-deletions/) · [What the reader compares](../../../src/support/withdrawals.rs)

A reader asks which premises they can withdraw and still get the same answer. Could we hand them a shorter list of arguments to try? A historian looking for an independent line of evidence might need every argument. Keep the original graph either way.

## What we’ll test

Take the 14 tracked `.graph` files at [207eb4f](https://github.com/FactGraph/FactGraph/tree/207eb4f). Use each file’s starting view. Look at claims only. Count a set of active observations and granted assumptions as one argument if it suffices for the claim and no proper subset suffices. Use the sets the reader already computes. Work separately on arguments for and against. The same leaf keeps the same name everywhere in a file.

Choose a budget of one or two withdrawals. A shorter list must give exactly the same **status** after every withdrawal within budget, including no withdrawal. Keep the same list throughout a test. Count arguments and distinct leaves in each list. Compare a greedy removal in a fixed order with the shortest list where a small search allows. Also try a simpler answer with no explanations. For a single withdrawal it suffices to know which leaves appear in every argument and whether any argument exists.

We know the public examples. We’ve already looked at the three newspaper routes through the same guard. We expect at least one saving at one withdrawal but **less than a tenth** of all active arguments saved at two across the files. Count a claim’s own supporting arguments once, even if the claim also serves as an opposite. Keep the empty claims in the report. List any file we cannot read and say why. The examples say little about the size of future analyses.

## Try to break it

* Use the [van](../../../docs/try/depot.graph). The three reports share a premise about the guard. Try withdrawing that premise, then try withdrawing all the retained reports.
* Compare with [nine invented replies](../../../experiments/035-rail/tolerance.md). Does keeping a verdict preserve all the smallest repairs?
* Let any two out of A, B and C suffice. Dropping one argument should fail after a single withdrawal. When any one of four sources suffices, three arguments should do through two withdrawals. The fourth source still matters for the explanation. Try one more withdrawal.
* Reverse the argument order. A different list is fine. A different verdict within budget is a failure.

## What would justify changing the reader?

Time the cost of making a shorter list and answering the same questions using both lists. Count the work of checking the reduction separately. Compare with looking up the short lists of withdrawals that leave no support. A faster lookup on an invented example alone would be a poor reason to change the reader. If the files show little to save or the simple lookup suffices, keep this as a mathematical and practical check. No one has asked to hide evidence or to assume that two withdrawals are enough.
