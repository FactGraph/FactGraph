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

## What the controls changed

We had been looking for a headcount across eight columns. Two of the columns alone give a sharper way to tell apart these two particular explanations. This observation came **after** we made [the predictions](https://github.com/FactGraph/FactGraph/blob/d04add5/research/rounds/003/repeat.md).

The [threshold calculation](../../../experiments/030-overlap/repeat.md) says between 6 and 53 people had paired responses in at least two categories. That says nothing about how likely the different counts are. For that we have to make a choice about how the names got into the columns.

| How to fill the columns | Possible headcount | Mean | Fraction with at least 28 |
| --- | ---: | ---: | ---: |
| Draw each column separately and uniformly | 6 to 53 | 31.16 | 93.94% |
| Draw one order per region independently and uniformly | 23 to 27 | 25.52 | 0% |

The first mean was close to our guess of thirty. Under those shuffles the chance of getting exactly six is about $4.75 \times 10^{-34}$. The chance of getting **at least** six is one. We have no observation of exactly six. A reader mistaking the bound for an observed count would think the shuffles had failed.

### Check the two calculations

For a person in the first model, the chance of the faces pair is $(69/73)(27/73)$. Get the other three chances the same way. Subtract the chances of no pairs and just one pair from one. Multiply by 73 to get the mean. People within a column are dependent since its total is fixed. The mean calculation works because we add probabilities one person at a time.

To count the whole distribution, keep track of how many people have no pairs, how many have one and how many have more. Suppose a new category has counts $a,b$ and we choose exactly $t$ people from the three groups to receive both. Everyone else must get at most one of the two. For a given choice of the $t$ people, there are

$$
\binom{N-t}{a-t} \binom{N-a}{b-t}
$$

ways to fill those places. Multiply by the number of ways of choosing the $t$ people from the three groups. Move the people who just got a pair into the next group, keeping those with two or more in the last group. Add up the ways to arrive at the same three group sizes. The program checks after each category that the sum counts every assignment.

In the second model a person needs a rank of 69 or better for activation and 27 or better for deactivation. Beyond either limit there is at most one category left. Meeting both limits suffices because faces and false fonts each use those exact cutoffs. So we are intersecting sets of 69 and 27 out of 73. That gives 23 to 27 **even if the two rankings are related**. To get the mean in the table, we did choose independent orders. That gives $69 \times 27 / 73$.

### One question about two columns

The superior frontal gyrus had 27 deactivations for faces and 27 for false fonts. **Were those the very same 27 people?**

A fixed order within this region requires yes. Under separate shuffles, condition on the names in the first column. Just one of the $\binom{73}{27} = 74{,}604{,}711{,}829{,}408{,}425{,}056$ equally likely second groups matches. A single difference rules out the strict ordering. Equal groups would still allow many other explanations, including a method that copied the same group twice.

We compared all 28 choices of two columns by total variation distance, the largest gap between the probabilities the two models give any event about the size of the intersection. For columns in the same region, the ordering rule puts all its probability on the smaller group lying inside the larger. For totals $a ≤ b$, a separate shuffle gives that event probability $\binom{b}{a}/\binom{73}{a}$. Subtract that from one to get the distance. The two groups of 27 give the largest distance. With separate, independent orders across regions, both models give exactly the same distribution for any cross-region pair.

### Could we use the shorter answer to choose between these two rules?

Yes, if the payoff depends only on the action and which of these two fully specified rules generated the columns. A reward for guessing the actual headcount is outside this comparison. The distance between the distributions of the eight-column headcount is 0.939538. The distance for the yes-or-no answer is one minus the tiny shuffle probability above. We can make a stronger comparison.

Suppose a decision depends on which rule generated the data. Someone tells us only whether those two groups of 27 match. We can imitate the headcount for the decision maker **without learning which model was used**.

Write $p_m$ for the probability of headcount $m$ under shuffling, $q_m$ for its probability under independent orders and $e=1/\binom{73}{27}$ for the shuffle probability of a match.

* On yes, draw a count from $q$.
* On no, use probabilities $(p_m-eq_m)/(1-e)$.

Under fixed orders we always hear yes and reproduce $q$. Under a shuffle we hear yes with probability $e$. Adding the two contributions gives $p_m$ for every $m$. The second lottery sums to one. It has no negative entries because the smallest $p_m/q_m$ for a positive $q_m$ is about 0.01427 at 24 people. That is more than enough room for $e$.

Any decision rule that saw only the count can now run on the imitation. It takes each action just as often under each model. This holds for any prior over those two models. If different alignments of the regional orders are themselves alternatives we want to distinguish, they all give the same yes but may give different headcounts. One lottery on yes cannot reproduce them all. The reverse imitation is impossible. To say yes with certainty under fixed orders one must say yes at every count from 23 through 27. Under a shuffle those counts occur about 6% of the time. That exceeds $e$.

This is the simulation direction of [Blackwell's comparison of experiments](https://doi.org/10.1214/aoms/1177729032). Our [earlier experiment on announcements](../../../experiments/024-odds/) used likelihood ratios to make guesses harder. Here we want a question that helps a reader tell two rules apart. The simulation reproduces the **distribution** of the headcount. It cannot recover the actual headcount of this group.

### One error changes the question

Allow an exception to the ordering rule. In at most one column, move one hit from one person to another. For example, start with identical orders in both regions. Move one deactivation for faces from the first person to the 51st. The count of people with repeated pairs stays at 27. The two groups of 27 now differ.

Suppose the rule can produce either answer with positive probability. The exact-match question can no longer imitate the count. Under the changed rule a single transfer can alter the count by at most one. A count of 29 is impossible. An imitator would have to avoid 29 after either answer, yet a shuffle can produce it.

Change the question to **do at least 26 of the 27 people match?** Now the changed rule always says yes. The shuffle chance is $(1+27 \times 46)/\binom{73}{27}$. The extra term picks one person to leave and one to join. This chance is smaller than the individual shuffle probability of *each* count from 22 through 28. Thus the same simulation works for any specified distribution of exceptions of this kind. We need that distribution to set up the lottery. We have no estimate of it in the study. Allow a second move and the new question can fail the same way. Two transfers from one group of 27 to outsiders can leave an overlap of 25. A count of 30 remains impossible under the altered order. A shuffle can produce 30. This exercise puts a limit on an assumption. It provides no evidence about how often real scans depart from such an order.

### What a yes would leave open

A second reader pointed out that the columns we didn't ask about can still change the headcount. Even if the two groups of 27 are identical, **19 to 50** people can have repeated pairs under the original counts alone.

* Inside the 27, at most four people can miss the activation for faces and four for false fonts. That leaves at least 19 with both pairs. Inside this group we can get any count from 19 to 27 by putting some or all of those eight misses on different people there and the remaining misses outside.
* Outside the 27, a person needs pairs for both objects and letters. That adds at most 23. Among the 46 outsiders choose 26 object pairs and 17 letter pairs. Those can be disjoint or overlap by up to 17. For 18 through 23, increase the number of letter pairs to the desired count and place all of them among the 26. Assign any remaining deactivations to people missing the relevant activation.

Our [test](../../../experiments/030-overlap/test_shuffle.py) builds all 32 examples. We chose two deliberately simple alternatives. A third could give the same answer for a different reason. Even a slight dependence between the two regional orders would require us to revisit the cross-region comparison.

If we want to know how many people repeated, ask for that count directly. Nobody has supplied either answer here. We chose the columns after seeing the totals. We cannot infer a neural mechanism, the probability that a model is true or a verdict on a theory of consciousness.

The first two controls and the comparison took about three minutes. We spent another five on the simulation and its limits. The paper review ran separately. It covered the two original models and the choice among 28 overlaps. A further reader checked the simulation and the change to 26 on paper. We narrowed the description of the decision after that review.

[Run the calculations](../../../experiments/030-overlap/shuffle.py) with `python3 -B experiments/030-overlap/shuffle.py`.

## A question from the display

We want a reader to be able to try more than a match of all 27. If they ask for 12 common names, which numbers should the control for repeated pairs offer? Keep the two groups of 27 fixed when building examples. Moving a hit within any other single column changes the number of people with repeated pairs by at most one. If we can build both endpoints, a path of such moves should reach every intermediate answer.

Here is our prediction before building the controls. Let $t$ be the number of people the two groups have in common, from 0 to 27. We expect the lowest possible count of people with repeated pairs to be $\max(6, 8-\lfloor t/2\rfloor,t-8)$. We expect the highest to be $\min(53,77-t)$. The new term at the lower end arises because only people with both deactivations can supply four pairs. At the upper end a person outside the two groups must have a pair for letters to qualify.

Give this extension twelve investigator minutes before committing to an interface. Require actual arrangements for every predicted combination, an independent check of the bounds and a way for a reader to count by hand. Fall back to a single control for the repeated count if we can't verify the link. This is a follow-up to the two models. The individual assignments still have no known probability.

## Linked controls

The [five bounds](../../../experiments/030-overlap/linked.md) held. A check of all 256 possible individual records confirmed the inequalities. We kept both groups of 27 fixed for each overlap and built all 1,241 permitted combinations. The construction and checks took under three investigator minutes. We could explain the changes near both ends by counting pairs, so we kept both controls.
