# Can the choice of region change who counts?

[Our first test](results.md) ended at the measurement rule. This is an exploratory follow-up. We already read Table 23 and calculated some possible ranges. We have no blind prediction to score here.

The consortium reports how many people showed activation for faces, objects, letters and false fonts in each region. Pick some regions. Two rules for an individual are easy to confuse.

1. One region has an activation for all four categories.
2. For every category the person has an activation somewhere in the chosen regions.

How many people can pass only the second rule? Subtracting two separate bounds can give an impossible answer. Take six people. The counts for two categories are 1 and 1 in the first region and 3 and 3 in the second. The second rule can include four people. The first can include nobody. Those extremes require different arrangements. Anyone who passes only rule 2 needs at least one hit in the first region. There are just two such hits.

## A test worth the time

We have a candidate general answer. Our first proposed example, counts (4, 0) and (3, 2) for four people, failed. Subtracting the two bounds already gave the right answer of one. For a particular region, a person who passes only rule 2 has to miss at least one category there and cover it elsewhere. For each category take the smaller of those two counts, using the sum over other regions for coverage. Add the bounds over categories. Make a second set of bounds by exchanging rows with columns and hits with misses. We suspect the smallest of all those bounds and the population size can always be attained.

Allow up to 30 further investigator minutes to try to break that conjecture and check relevance. Require a proof or a counterexample. Compare against direct enumeration on small tables. Try to construct complete assignments at both endpoints for every selection reported from Table 23. Count a failure honestly if the widest bounds fit the table only with inconsistent assignments. Allow separate time for independent review, writing or machine verification if the calculation survives. Use public aggregates only. No contact or new data collection.

An inference in [Pinference](https://github.com/pglpm/Pinference) or a model in [Choco](https://choco-solver.org/) could help check a single instance. We'd like a rule someone can check with pencil arithmetic and a way to exhibit the actual overlaps it allows. A general solver would leave us with that work.

If this works, the immediate use is to say what a reader could learn from one extra count. We could spend the time instead on another public note. The calculation comes first because it can show whether the distinction matters at all. The authors didn't propose either rule as a pass mark for a theory.

## What happened

We got a [proof](../../../experiments/030-overlap/proof.md) and [complete examples](../../../experiments/030-overlap/). We budgeted 30 minutes and used about ten through the proof and first checks. We included the search for methods and the failed example above. We already had the extract and the first separate bounds. Drafting the note, independent review and formal verification have separate costs.

All 30,276 small tables matched direct enumeration. The separate bounds suffice for the largest possible extra count using all 17 regions marked *d*. The joint bound improves the answer for 10 of the 136 pairs drawn from those regions. This comparison came after we saw the counts.

One test expectation was wrong. For the two rows in the example we initially wrote seven for the maximum under the same-region rule. The row minima are one and ten, which can cover eleven distinct people. Seven is the ceiling on those who pass **only** the varying rule.

[The Lean check](../../../experiments/030-overlap/proof.md#what-lean-checks) took about eleven more minutes to develop through the first clean run. It covers both general endpoints and the examples about 65 and five. It uses a different matching argument from the program. At that point we had no independent review of the argument or the mapping from the paper.

When we published a calculator, we had to warn readers about missing numbers inside a range. [We tried to predict exactly which ones](gaps.md).

## What the second reader changed

A second agent read the paper, supplement and analysis code after [our first write-up](https://github.com/FactGraph/FactGraph/tree/3ad497f/experiments/030-overlap). We allowed eight minutes. The reply arrived in about five. The reader matched all 384 counts and pointed out two choices we had made too easy to miss. Our five-person bound counts increases only and uses 17 of 21 prefrontal rows. The study also counts decreases within a category.

We checked both objections against the sources and [added the alternatives](../../../experiments/030-overlap/). Adding the inferior frontal sulcus alone increases the ceiling from 50 to 60. Accepting either sign in the original 17 rows raises it to 73. Either change removes the five-person guarantee. We also added a comparison within a single category. At least 26 people have both an increase at the occipital pole and a decrease in the superior frontal gyrus for objects.

A separate agent checked the [argument about gaps](../../../experiments/030-overlap/gaps.md) on paper. The example with six cells on a cycle came from that review. Neither reader reviewed the Lean code or inspected individual scans.
