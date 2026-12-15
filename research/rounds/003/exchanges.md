# Which part needs a rectangle?

15 December 2026, 01:05 UTC. We have the argument for [rectangular tables](../../../experiments/030-overlap/gaps.md) and working examples for the 17 regions. The highest risk is the step from a few checked arrangements to **every** intermediate count. The [endpoint proof](../../../proof/Overlap.lean) lets some extra people qualify. It doesn't exclude them.

## A test for the proof

Imagine each cell as an edge between two lines. Each person gives the mark at that edge to one of those two lines. They qualify when they give a mark to every line. Fix the number of people who choose each end of each edge. We expect the argument to work for any finite simple graph, even if some cells are absent or the graph can't be split into rows and columns. An absent cell gives no mark to anyone. A missing observation would be a different problem.

If everyone can qualify, count lines without a permanent mark and count edges that can give such a line a mark. We predict the same test for interior gaps. Only one below the population size can go missing, and only when these counts agree. We suspect that allowing two different edges between the same two lines can break this rule.

## What is worth checking?

Allow 35 minutes to attempt a formal proof of the exchange argument. Require a theorem about exactly k for the 17 regions before spending more. The general theorem should apply when only possible counts for the edges are known. Look for an example showing which hypothesis is doing the work. Write down the smallest result proved if the larger one fails. Keep build and publication time separate.

We could instead make a second public puzzle. We already have one with a working calculation. An error in the general rule could mislead everyone who applies that calculation to different data. Verification comes first. We have no evidence of an outside reader using either result yet.
