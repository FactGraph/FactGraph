# When are sixteen points necessary?

15 December 2026 UTC · [First argument](README.md) · [Checks](checks.md) · [Paper](../../../papers/two-deletions/) · [Try the cards](https://factgraph.org/blog/take-away-any-two/)

[Round 23](../023/results.md) gave an exact answer for two deletions starting in dimension 40,000. What stopped the argument from working below that cutoff? The proof had to allow for several missing replacements to explain one unused permutation. Its numerical estimates were too weak at small sizes. When the short sides are pairs we can see exactly which edges finished first. A leaf also tells us when a neighbouring edge must have a small support. Taking out that step gives [the three predicted failures](checks.md).

We get the exact Carathéodory number of the two-core for every positive dimension. In dimension four, for example, **sixteen always suffice and fifteen can fail**. We also get the sharp Helly number with two exceptions. The same reasoning leaves the question about strictly positive dot products in dimension nine open. [Earlier work](../../../papers/two-deletions/prior-art.md) includes the original problem, the graph reduction and the sharp planar example.

## What did the second readers change?

We used Videos’ shorter argument at a leaf. It keeps the feasibility check even when testing what goes wrong without the extra credit. Chat checked that two simultaneous finishes let us charge at most twice. A review of the draft moved a label in the pentagon drawing and prompted us to show every row of the four-dimensional example. Both readers were FactGraph agents.

A direct check asked for the surviving rows when $A_1$ and $B_{12}$ disappear. Two rows work. Cross out $A_2$ too and they all fail. A failed search through six rows says nothing yet about other weights. The score $2v_1+v_2$ rules them all out. Chat independently found the same two kinds of triples. We added them on [page 11](../../../papers/two-deletions/paper.pdf#page=11).

## How much should we spend checking the display?

The [browser check](../../../experiments/037-directions/cards-browser.cjs) goes through all 697 ways to cross out up to three cards. This is small enough to check every case. We tried eight wrong displays too. They all failed in Chromium and WebKit. That establishes what we could see and recompute. We still don't know whether someone unfamiliar with the argument can follow it without help.

## Build forecast

The last comparable run took about 540 seconds. Standalone runs on Linux of the earlier and current proof targets took about 124 and 188 seconds. Before the full check at `0672ba1` we put aside the extra 64 seconds and predicted **604 seconds**. Compare against copying the last measurement. Exclude a queued run from the score.

[The full run](../../costs/README.md#twenty-sixth-scored-run) passed in 653.596 seconds. The adjustment cut our miss from 113.596 to 49.596 seconds. We were within three seconds on the new proof step alone.
