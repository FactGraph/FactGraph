# Eleven gains vanish with one correction

15 December 2026 UTC. [Questions and forecasts](README.md) at [`1185c5c`](https://github.com/FactGraph/FactGraph/commit/1185c5c).

A different price on the first change of train let us fit [eleven more Swiss passengers' records](../021/results.md). For **each** of the eleven, allowing the simpler model to change one of nine answers wipes out its disadvantage. This says how close those answers were to a fit. It gives no evidence of transcription mistakes.

We would drop the eleven gains as a reason to collect different prices if a reader wanted the result to survive one wrong reply per person. A survey designer could still ask whether some menus would settle the question even on that standard.

## What the questions could have shown

We held the offers fixed. For each of the 388 interviews we considered all 512 answer sheets. We required positive prices. A tie can produce either answer. An additional sheet is one that fits with separate prices on the first and later changes and fails when all changes cost the same.

| What one menu could show on at least one sheet | Menus |
|---|---:|
| An additional sheet | 356 |
| An additional sheet still out of reach after one correction | 95 |
| Two disjoint groups of replies that each rule out the simple model | 87 |
| A difference that survives two corrections | 0 |

We expected fewer than 194 menus to survive one correction, and at most two of the eleven recorded gains. Both forecasts held. We knew the count of 356 and the eleven gains before betting.

Among the 95, the shortest possible demonstration takes four replies on six menus, five on two and six on 87. The two counts of 87 classify menus in different ways.

## Where counting independent reasons fails

Two disjoint contradictions always survive one correction. Eight menus would be missed by requiring them. On these menus **every** possible demonstration that survives a correction uses overlapping arguments. One more menu permits examples of both kinds.

There are 4,734 additional sheets across the menus. Of these, 4,631 are just one reply from a simple fit. The remaining 103 are exactly two replies away. Here is how many answers are needed to exhibit that distance on each of those 103 sheets.

| Shortest demonstration | Two disjoint contradictions exist somewhere on the sheet | All contradictions overlap in pairs |
|---|---:|---:|
| 4 | 11 | 0 |
| 5 | 0 | 2 |
| 6 | 82 | 8 |

The counts give no probabilities to possible answers. The second column checks the whole sheet, even when a shorter demonstration exists. We have scored only contradictions to the simple account. If an actual entry could be corrupted once on either side of a comparison of model predictions, error balls of radius one around the two sheets can intersect at distance two. None of the menus guarantees disjoint balls around even one selected flexible sheet and all simple fits.

## What changed in our work

When someone wants a result that survives one withdrawal, look for a **single reply shared by every contradiction**. If one exists, withdrawing it suffices. Requiring two disjoint contradictions would throw out valid evidence.

The same distinction led to a [nine-reply example](../../../experiments/035-rail/tolerance.md) in which every answer is needed. FactGraph recovered ten minimal repairs from six overlapping contradictions. A count of the shortest repairs alone missed a deliberate error in the evidence. The example led us to ask [how many inequalities can all be necessary](../../../experiments/037-directions/) in higher dimensions.

[Reproduce both counts](../../../experiments/035-rail/tolerance.md#check-the-survey-calculation). The two solvers agreed on the feasible sheets and the recorded answers for all 388 menus. Their checks of distance, shortest demonstration and overlap agreed on all 4,734 additional sheets. These reruns require the public source file. The ordinary test suite covers synthetic cases.
