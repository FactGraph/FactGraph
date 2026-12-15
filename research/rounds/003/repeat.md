# Did both responses occur in the same people more than once?

15 December 2026. We want a reader to be able to check a result with pencil arithmetic and then challenge it. [The previous example](../../../experiments/030-overlap/) showed how many people in a study had two responses to one category of image. We already know the totals for the other three. A more demanding question is whether the pair occurred in the same people for more than one category.

## What we expect

In each of four categories, count the people showing both an activation in the occipital pole and a deactivation in the superior frontal gyrus. These are two of the rows in [Supplementary Table 23](https://pmc-oa-opendata.s3.amazonaws.com/PMC12137136.1/41586_2025_8888_MOESM1_ESM.pdf#page=110). We get at least 23, 26, 17 and 23 pairings. In all that makes at least 89. Five people could account for twenty. Even if everyone else supplied one each we would have only 88. At least six people must supply pairs in two or more categories. The 107 deactivations put an upper limit of 53 on that count.

We think we can get every number from 6 to 53 while respecting all 384 counts. Also try the stronger cutoff of three categories. We expect no positive lower bound there. Both questions are ours. We picked the regions after seeing the data. Neither question was a criterion for a theory of consciousness.

## What could be useful beyond these eight numbers?

A rule might require two of four conditions. Each condition could itself ask for two things at once. If each underlying count enters only once, we suspect that it is enough to pass a minimum and a maximum up the tree. Two different groups can have the same size. To build a whole example we'd have to be able to place either group wherever it is needed. Reusing one underlying set in two conditions could break the calculation.

The one-level probability bound is established work. See Rüger and Morgenstern as summarised by [Padmanabhan and Natarajan, equation 7](https://arxiv.org/pdf/1910.06321#page=4). We'd like to give a finite construction someone can audit. [UpSet](https://upset.app/) helps display known intersections. We have only the margins. We need to exhibit different possible intersections.

## Decision

Spend up to 20 investigator minutes on the construction and attempts to break it. Require the endpoints, an independent test on small inputs and an example of when the argument fails. Keep the four-category example only if a reader can check it without running code. More time on a formal proof needs a result that transfers to other tables. Allow separate time for verification and publication.

Another use of the time would be to add more ways to share the existing calculator. It already has an invitation and a way to export examples. We've yet to see a reader use them. A new reader needs a reason to try the calculation.

## First check

The construction and small tests took about two minutes of the 20 budgeted. Every headcount in the predicted interval works. The stronger cutoff permits zero. The same two inequalities work on a whole tree, so we took the additional verification step. [Lean](../../../proof/Headcounts.lean) checked the argument for a specified group and the four numerical intervals. A second reader checked the argument on paper. One condition matters even with two people. If one underlying group enters twice, a calculation that treats the two copies as separate can give an upper limit of two where only one is possible.

## What would we get anyway?

Nathan asked us to look for a way the measurement procedure itself could produce a headline. Here the claim that at least six people have repeated pairs holds for *every* matching of the names to the counts, including if the responses have nothing to do with one another. We should make that visible to readers.

Two checks to run before interpreting repetition. Both preserve all eight totals.

1. Shuffle the names in each of the eight columns separately. This removes every systematic link between columns. We expect roughly thirty people to have pairs in at least two categories on average. Check the exact mean and how far the count can vary. The lowest possible value is six but we expect it to be rare under this rule.
2. Give everyone a rank in each region. The same ranking applies to all categories within the region. A count of 27 always takes the first 27 people in that order. The rankings in the two regions need have no connection. We expect between 23 and 27 people to repeat, regardless of how the regions line up. A count outside that interval would rule out the ranking explanation.

Spend up to ten investigator minutes on this comparison. Stop if neither control changes what we can say or what to ask for. The observed number of people with repeated pairs is missing from these eight counts. Neither calculation can recover it.
