# How we checked the limits

[The question](README.md) concerns the original [river packet](../020-packages/packet.md) with reservations allowed. We use [the table](../020-packages/table.py) to generate the 54 drafts and the replies. From that point on we allow every list that fits the replies, however odd it looks.

## One more answer

After the three questions for Arden there are two groups of twelve drafts without joint review. One has a Day 30 deadline. The other has no deadline. Arden takes six drafts from each. There are also six drafts with joint review at Day 60. Any subset of those six can pass.

Write C(n,k) for the number of ways to choose k from n. The number of possible lists is

    C(12,6) × C(12,6) × 2⁶ = 54,641,664.

Each group of twelve splits evenly on peer review. So do the six at Day 60. Consider asking for the count **without** peer review. Arden says 18. Six of those are already certain, leaving twelve to find.

Suppose Arden takes x drafts **with** peer review from the first group and y from the second. That leaves 6 − x and 6 − y **without** it. To make up the twelve, Arden needs x + y of the three Day 60 drafts without peer review. So x + y can range from zero to three. The three Day 60 drafts with peer review remain completely free.

| x + y | Ways to fill the first two groups | Ways to choose from the three | Product |
| ---: | ---: | ---: | ---: |
| 0 | 1 | 1 | 1 |
| 1 | 72 | 3 | 216 |
| 2 | 1,746 | 3 | 5,238 |
| 3 | 17,000 | 1 | 17,000 |

For a given x there are C(6,x)² ways to fill the first group. Choose x drafts with peer review and leave out x without it. Use the same calculation for y. For instance, the 72 in the second row comes from 36 choices in either group. Add the last column and multiply by eight to get **179,640**.

At x = y = 0 all twelve come from the first two groups. Change either variable to one and you can swap any one of those drafts for any peer review draft in the same group. Pick any of the three Day 60 drafts without peer review to compensate. This shows why each of the 30 uncertain answers can still change.

## The nine replies

Use the eleven replies on the [first page](README.md#how-much-do-counts-alone-give-away) for Breva and Corva. For Arden ask about drafts **with** joint review (12) and drafts at Day 60 (0). For Dalen ask about the audit ban (0) and drafts with peer review (18).

* Arden must take all twelve drafts with joint review outside Day 60.
* Breva takes none at Day 30 and twelve silent on audits. Those are all twelve silent on audits outside Day 30.
* Dalen takes none that ban audits. Only eighteen other drafts have peer review. Dalen takes all eighteen.
* Corva takes all eighteen drafts with a mandatory audit. Those account for twelve of its eighteen without joint review and nine of its 21 with peer review. Among the rest it needs twelve with peer review. At most six of those can lack joint review, so it takes at least six with both. There are exactly six with both.

The draft with a quarterly summary and both reviews falls in all four groups when it leaves audits and deadlines unspecified. The ten reply example replaces only Dalen’s questions with the three in the table. The eleven reply example replaces Arden’s questions too. Dalen’s two audit answers then give 24 drafts without a ban. At most six can lack peer review. That still forces all eighteen with peer review.

## Why fewer won’t do

A sufficient selection of replies must leave a common draft in **every** combination of lists that fits those replies. It needn’t be the same draft in each combination. For instance, if each delegation accepts 41 drafts, the four can reject at most 52 between them. They must share at least two. Those four totals tell us nothing about any particular draft.

For a necessary test, leave three lists alone. Change the fourth until there’s no draft in common. Every sufficient selection must include a question whose answer changed. [The file of examples](checks.json) gives 97 such changes. Each `flip` reverses the answer on the numbered drafts. Run `python3 -B experiments/022-disclosure/disclosure.py --menu` to see those numbers.

The file also gives 75 rows of weights. The keys in each row name a set of questions. A zero weight keeps a question in the set even if we don’t need it in the sum below.

[The checker](disclosure.py) tries all 8,192 subsets of the thirteen questions for each delegation. For every subset it verifies at least one of these two facts.

1. A listed change destroys every deal without changing any of the chosen replies.
2. The subset contains all the questions in a row of weights.

We needn’t show that every selection surviving the first test suffices. The test can let through a selection that would fail if several delegations changed their lists together.

We used linear programming to look for weights and integer programming to look for alternative lists. For the latter, give each draft a zero or a one. Match the selected counts and put zero on every draft the other three delegations would all accept. A solution rules out every subset of the replies it preserves. The search only has to supply examples. The checks use integers and don’t rely on a solver reporting that it found everything.

### Which decisions do the weights reveal?

Give each draft the sum of the weights of the questions that count it. For Arden in the nine reply example, add one for joint review and subtract two for Day 60.

Every list that fits the replies has the same total score. In this example that’s 12 × 1 − 0 × 2 = 12. It’s the highest score possible. To attain it a list must include every positive draft and leave out every negative one. That fixes twelve yes answers and eighteen no answers for Arden.

The checker verifies this maximum for every row of weights. It counts a draft with score zero as uncertain for this lower bound. Other information may still fix the answer. To show that a selection attains a bound we also exhibit changes that preserve every reply and between them reverse every remaining answer.

| Delegation | Fewest replies needed | Decisions forced at that minimum, at least | Decisions forced at any cost, at least |
| --- | ---: | ---: | ---: |
| Arden | 2 | 30 | 24 |
| Breva | 2 | 30 | 30 |
| Corva | 3 | 36 | 36 |
| Dalen | 2 | 36 | 27 |

Add the columns. Nine replies force at least 132 decisions. At ten replies the best change is to replace Dalen’s two questions with three. That saves nine decisions. Switching Arden’s questions too saves another six. The four lower bounds sum to 117.

### How many lists can remain?

Once we fix every nonzero score, put the other drafts into groups. Two drafts go together if they enter exactly the same counts. For each group of n, try taking k from zero to n. Subtract k from each relevant count and multiply the number of ways to fill the remaining groups by C(n,k). At the end all counts must reach zero.

Every sufficient selection contains a row of weights for each delegation. Further replies can only narrow the possibilities. We can therefore bound the number of possible lists by taking the largest count over those rows. If the chair has only k replies, the four rows together can have at most k questions. At nine replies that leaves only the shortest rows for each delegation. We multiply the four counts because the lists vary independently.

| Delegation | Most lists with the fewest replies | Most lists at any cost |
| --- | ---: | ---: |
| Arden | 16,777,216 | 54,641,664 |
| Breva | 16,777,216 | 16,777,216 |
| Corva | 59,136 | 59,136 |
| Dalen | 262,144 | 3,612,672 |

Our nine and eleven reply selections attain both columns. The ratio of the products is about 44.88. Counting combinations gives every compatible list one place in the count. It doesn’t make them equally likely.

### Why fifteen can give everything away

The weights in `FIFTEEN` give every draft a strict sign for each delegation. To check that fewer won’t do, the program tries one fewer question for each delegation in turn. In every such subset we can either reverse an answer that nobody counted or exchange a yes and a no that enter exactly the same counts. Those changes work for any smaller subset too. A simple swap proves that an answer can change. Failing to find one proves nothing. The example with 179,640 lists needs changes in more than one group.

## What Lean checks

`make proof-disclosure` runs [the bridge](prove.py). It encodes the menu and the four original lists as bit masks. [Lean](../../proof/Disclosure.lean) also gets the counterexamples and the weights. It reuses [the archive proof](../../proof/Cuts.lean) to check which question sets distinguish the original lists from every listed counterexample.

Lean checks the lower bounds of 9 replies and 132, 123 and 117 decisions. It verifies the exact number of decisions revealed for the four selections of 9, 10, 11 and 15 replies. In each case it proves that a specific draft passes even when all four lists change at once. Use `--emit` on the bridge to print the input without checking it.

The bridge checks the axioms of the generated theorems. It allows propositional extensionality, classical choice and the quotient axiom. The definition of a fixed decision quantifies over arbitrary lists and uses classical logic.

Python checks the eight shortest selections and the split between yes and no. It also checks the possible list counts, the extra question and the minimality of fifteen. The reading of the packet and the translation into masks sit outside this proof.

## Related work

[Dobra and Fienberg](https://pmc.ncbi.nlm.nih.gov/articles/PMC17264/) study what published totals reveal about the cells of a table. Here each cell holds a yes or a no and the drafting rule excludes some combinations. The sign argument follows the proof of Chow’s theorem in [O’Donnell and Servedio, section 2.3](https://www.cs.cmu.edu/~odonnell/papers/chow-params.pdf#page=8). We use the same sum on a restricted menu and allow ties when proving a lower bound.
