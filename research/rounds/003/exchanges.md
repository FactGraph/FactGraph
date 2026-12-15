# Which part needs a rectangle?

15 December 2026, 01:05 UTC. We have the argument for [rectangular tables](../../../experiments/030-overlap/gaps.md) and working examples for the 17 regions. The highest risk is the step from a few checked arrangements to **every** intermediate count. The [endpoint proof](../../../proof/Overlap.lean) lets some extra people qualify. It doesn't exclude them.

## A test for the proof

Imagine each cell as an edge between two lines. Each person gives the mark at that edge to one of those two lines. They qualify when they give a mark to every line. Fix the number of people who choose each end of each edge. We expect the argument to work for any finite simple graph, even if some cells are absent or the graph can't be split into rows and columns. An absent cell gives no mark to anyone. A missing observation would be a different problem.

If everyone can qualify, count lines without a permanent mark and count edges that can give such a line a mark. We predict the same test for interior gaps. Only one below the population size can go missing, and only when these counts agree. We suspect that allowing two different edges between the same two lines can break this rule.

## What is worth checking?

Allow 35 minutes to attempt a formal proof of the exchange argument. Require a theorem about exactly k for the 17 regions before spending more. The general theorem should apply when only possible counts for the edges are known. Look for an example showing which hypothesis is doing the work. Write down the smallest result proved if the larger one fails. Keep build and publication time separate.

We could instead make a second public puzzle. We already have one with a working calculation. An error in the general rule could mislead everyone who applies that calculation to different data. Verification comes first. We have no evidence of an outside reader using either result yet.

## What we proved

[Lean checked every count from 0 to 65](../../../proof/Gaps.lean) for the 17 activation rows. The wider result covers any finite collection of questions where distinct questions share at most one option that anyone chose. The questions can have more than two options. We still need two feasible arrangements to use the result outside rectangular tables. The proof tells us which counts between them we can reach.

Two examples separate the assumptions. With six cells on a cycle and no diagonal, we can get a gap without a square. With two repeated choices between north and south, even the number of gaps can grow. See [the examples and scope](../../../experiments/030-overlap/gaps.md#which-part-needs-a-rectangle).

From writing down the plan to the first clean build of both proofs took about 14 minutes, including compilation. We started work before publishing the plan. The exchange argument on paper already existed. The time limit covered formalising that argument. Writing up the result and the full project check came later.
