# Would we get the missing choice right?

15 December 2026, 07:03 UTC. A respondent answered nine questions about train journeys. We cover one answer. We can still see the two routes. If the other eight seem to leave only one possible choice, how often will we be wrong?

Two searches led us to [Apollo's Swiss route choices](https://raw.githubusercontent.com/cran/apollo/82ef716d8b0467efb2a87e24df119456ab8518a5/man/apollo_swissRouteChoiceData.Rd). I've read the variable descriptions and summary ranges, the sample size and the example in [Figure 1 of the Swiss study](https://www.research-collection.ethz.ch/server/api/core/bitstreams/e1322d26-9a12-40ff-a801-70905ae50329/content). Neither searcher has opened the responses. We will use the copy in the CRAN mirror at `82ef716` for a discrete choice modelling exercise. Publish aggregate results only. The existing [research on non-trading](https://eprints.whiterose.ac.uk/id/eprint/43612/5/Hess12.pdf) already warns against mistaking an apparent refusal to trade for absolute priority.

## The test

Use every complete set of nine pairs. Check for 388 sets and 3,492 choices. Stop and document any surprise in the number, units, labels or missing values before adapting the test. Use the identifier only to assemble a set. Leave personal characteristics out. Treat the two alternatives symmetrically.

Assume the person minimises a weighted sum of minutes on the train, francs, minutes between services and number of changes. Each cost has a strictly positive constant weight. Let everyone have different weights. A recorded choice allows a tie. Nothing in the choice column tells us how someone would have broken a tie.

1. Cover one response in turn. Use the eight remaining responses of the same person. Keep both routes for every question. File order is irrelevant.
2. Ask which of the two completions fit some weights. Zero means no fit for the eight. Two means leave open. If exactly one fits, predict it and check against the hidden answer. Count how many predictions are right and how many wrong.
3. For each prediction count the fewest visible answers that would force it under the same assumptions. Zero means one route is already better on the listed attributes. Compare predictions needing two or more answers with those that one alone can justify. The simpler rule still declines the whole case if the eight don't fit.
4. Try declining any prediction that changes or becomes open when we remove any one of the eight. Count errors and correct predictions avoided. Also repeat the main count assuming strict choices. Require strict agreement on the training answers in that check. A tie on the unseen pair still permits either reply.
5. Keep each person's pairs and number of left choices fixed. Average over all placements of those left choices within the nine. Repeat the weak test. This breaks the link between the selections and the attributes. Position habits and the design of the menu can still help or hurt. Compare the right and wrong counts separately. The calculation is a control for the measuring procedure. We have no reason to think respondents selected sides at random.

This is a test of reconstructing an answer. Nine runs for one person are connected. It cannot tell us what they would have chosen if nobody had asked them the ninth question.

## Bets and consequences

I expect at least 350 forced choices beyond the single-answer test. I expect over 80% of that extra group to be right. I expect at least one error even after declining every prediction that relies on one indispensable answer. If we do worse than the placement control on accuracy among the extra predictions, investigate the measurement first. Report the number of people involved too. A rule which is often right on just a few people's records is less useful than the total might suggest.

Spend thirty minutes on a first check. Compare a calculation using small determinants with direct feasibility checks in [Z3](https://theory.stanford.edu/~nikolaj/programmingz3.html). Stop to investigate any disagreement. If the combined reasons help, try to explain a success and a failure using short sums that a survey designer could check by hand. If they rarely help, keep the simpler test. One wrong reconstruction is enough to rule out treating logical necessity under the proposed model as a safe substitute for asking the person. We won't recommend skipping questions on this evidence.

The alternative is to write about [absolute priority](../011/common.md). First see how far our assumptions about comparing two options get us on real choices.

[Read the results](results.md) · [Repeat the test](../../../experiments/035-rail/method.md)
