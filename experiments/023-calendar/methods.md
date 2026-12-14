# What can one announcement protect?

A sender knows which state holds. Each state has a list of offers the sender can make. The sender must announce **one** of them. An observer knows the lists and the rule for choosing. They want to guess one yes or no fact about the state.

In the [calendar](README.md) the fact is whether Thursday is free. In the [river negotiation](../021-counts/) it could be whether Arden would accept both drafts. The sender can use a lottery. The observer hears the choice and never sees the draw.

## A rule that works for whom?

In six equally likely calendars the chance of hearing Monday is one third on each side of the Thursday question under either cycle. Suppose instead that AD has weight eight and the other five calendars have weight one each.

* If Thursday is free, the team has to say Monday at least 8 times in 10. The calendars are AD, BD and CD.
* If Thursday is busy, the team can say Monday at most 2 times in 3. Only AB and AC permit it.

The difference is at least **2/15**. We can attain that bound. Always say Monday on AB and AC. On BC a fair coin works. Neither of the other days has a bigger gap. For three days every two-day event is the complement of a single day, so that covers every possible test.

For a longer menu, take the largest absolute difference in probability over **all sets of announcements**. This is the total variation distance. Call it the gap. At zero, hearing the announcement leaves the observer’s odds unchanged. At one, every possible announcement gives the answer away. An intermediate gap can hide big differences between individual replies.

### One rule for seven people

Return to six equally likely calendars. Besides the outsider there are six colleagues. Each knows one of A, B or C to be free or busy.

Let p, q and r be the probabilities of naming the first day in AB, BC and CA respectively. The three colleagues who know a day is free see the following gaps.

| Known free | Thursday free | Thursday busy | Gap |
| --- | --- | --- | --- |
| A | AD | AB or CA | (1 − p + r) / 2 |
| B | BD | BC or AB | (1 − q + p) / 2 |
| C | CD | CA or BC | (1 − r + q) / 2 |

For the first colleague, Thursday free forces the answer A. The gap is the probability of hearing something else when Thursday is busy. The other rows follow by rotating the days. The three gaps always add to 3/2. **At least one colleague sees a gap of 1/2 or more.**

Set p = q = r. All three gaps are now 1/2 and the outsider’s is zero. What about a colleague who knows C is busy? With Thursday free they hear A and B equally often. With Thursday busy they hear A with probability p. Their gap is the distance from p to 1/2. So a fair coin is the only rule that also gives all three colleagues who know a busy day a gap of zero.

The planner can optimize separately for any one of these seven people. If everyone knows A is free, just announce A. That rule needs the information that A is free. The bound above is for a single rule that must work before the team knows who will hear it.

## Which concession matters?

In [the chair’s problem](../021-counts/), the chair needs one more answer to know which of two drafts to offer. Now let Arden choose the draft. Arden knows what the other three delegations will accept. Assume the observer gives equal weight to the eleven possible lists for Arden.

Eight lists allow only the draft with joint review. One allows only the draft without. Two allow both. Write q for the average probability of naming the draft **without** joint review on those two lists. The probabilities on the two lists can differ.

| What the observer wants to know | Gap | Best q | Smallest gap |
| --- | --- | --- | --- |
| Would Arden accept the draft with joint review? | 1 − q/5 | 1 | 4/5 |
| Would Arden accept the draft without it? | (1 + 2q)/3 | 0 | 1/3 |
| Could Arden accept both? | Distance from q to 1/9 | 1/9 | 0 |

For the first row, the one list refusing joint review has to name the other draft. Among the ten lists accepting joint review, only the two flexible lists can give that same answer. Even if both always do, the observer sees a difference of eight in ten.

In the last row, a flexible Arden can copy the choices of the nine inflexible lists. If the observer gives double weight to the single list that rules out joint review, the right fraction becomes 2/10. This change concerns the observer’s assumptions. Arden’s choices still say nothing about a separate vote on a clause.

## How to check the result

[The planner](../../src/decisions/announcement.rs) accepts a comparison of up to sixteen states with positive integer weights. Every state needs a definite answer to the fact and at least one supported offer. Active conflicts stop the calculation. If silence is an option in every state, always staying silent gives a gap of zero. The examples require a real choice.

For each state on the true side, multiply its weight by the sum of weights on the false side. Do the reverse on the false side. Both sides now have the same number of tickets, called `scale`. The procedure depends only on relative weights within each side.

1. Pair as many tickets across the sides as possible. Two states can pair if they share an offer. Give the two matched tickets the same offer. The [maximum flow routine](https://docs.rs/petgraph/0.8.2/petgraph/algo/ford_fulkerson/fn.ford_fulkerson.html) finds the pairs.
2. Matched tickets cancel in every comparison. If g tickets on each side remain unpaired, the gap is at most g / scale.
3. For the reverse bound, the report names a set of offers, `event`. Add up the true rows with **all** their options in the set. Subtract the false rows with **any** option in the set. The difference is g tickets. No rule can close that gap, even one that uses arbitrary real probabilities.

The last test is an instance of [Strassen’s theorem with deficiency](https://arxiv.org/pdf/2202.02092#page=8). To find the set, start from true states with unmatched tickets. Follow possible pairs over to false states and used pairs back. Collect every offer supported by a true state reached this way.

### A tie that matters

Suppose true states offer {A, B} and {C} with weights three and one. False states offer {B} and {C} with weight one each. Six tickets on the first row can pair with only four on B. Putting the remaining two on A gives the minimum gap of 2/8. But A now settles the fact. Putting both on B achieves the same gap and every possible reply leaves both sides open.

The planner gives each state that can pair at least one match. If a state has none, any neighbour must be full or we could match another ticket. A full neighbour has at least as many tickets as the number of opposite states. Since one edge gets nothing, some other edge has at least two tickets. Move one. No previous partner loses its last match. We first reduce the weights on each side by their common divisor so a change of units cannot affect this step.

Each row puts its remaining tickets on an offer already matched there. Only states with no possible partner have to disclose the fact. The report lists the replies that do so in `revealing`. In `totals`, divide each count by `scale` to get the probability of hearing that offer given each answer. A tiny chance on one side can still make a reply almost decisive.

## What the proofs cover

[Announcement.lean](../../proof/Announcement.lean) checks that every row spends exactly its tickets on supported choices. It proves the two bounds for all events and all competing lotteries. It also checks that each reply a row can give leaves both sides possible whenever the row has a partner. [Calendar.lean](../../proof/Calendar.lean) proves the seven-observer bound and the fair coin result for all real probabilities.

[The bridge](prove.py) checks four calendar reports and four negotiation reports against [the six calendars](days.py) and [the eleven lists](../021-counts/positions.py). Python checks the possible calendars after each reply, the conditional totals and the list of revealing replies. Lean takes the translated tables as given. It checks the answers without running the search. [Rust tests](../../tests/announcement.rs) also try 9,604 small inputs against every set of offers.

These checks assume the sender follows the announced rule. Someone who sees a booked day cannot check whether a coin was tossed fairly. They may know more than the weights assume. And the result covers only one release.
