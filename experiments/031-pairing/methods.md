# How far can the scores move?

## The four charts

Our [source](https://www.idinsight.org/wp-content/uploads/2021/04/IDinsight_BeneficiaryPreferencesFinalReport.pdf#page=110) is Redfern and colleagues, *Beneficiary Preferences*, 7 November 2019. We used the copy on [IDinsight's site](https://www.idinsight.org/publication/measuring-peoples-preferences/). Its SHA-256 is `3ff479d07f1e9e2a98f8a46246774bbe071a44c437818720a1868f65961f3222`.

Two readers independently transcribed Figures 21 and 24 on pages 111 and 112. For age 16 the chart omits the 100 to 1,000 bracket. Its five bars already sum to the caption's 55, so we entered zero. The shares in the last bracket round to 48%, 44%, 33% and 39% in age order. They match Figure 20 on always choosing to save the life. We use the printed categories directly. We don't need to decide where an offer at a boundary went, in what order offers appeared or what someone would have chosen above the highest offer.

For the 180 people in this exercise we assume one record per person in the under-five chart and one in the other three charts combined. If some people answered twice in that second group while others never answered, matching the totals at 180 wouldn't catch it. In that case we'd need a common set of respondents before applying the argument.

## Two prediction scores

Let $t$ count people in bracket 6 for both ages. There are 87 in that bracket for the younger child and 70 for the other age. The two-way copy score counts agreements in the top bracket and outside it.

$$
t + (180-87-70+t) = 23+2t.
$$

The possible endpoints are **23 and 163**. Guessing the more frequent answer at each other age gets 110 right. Copying wins exactly when $t$ is at least 44.

The six-way copy score counts the diagonal. At each position it can use at most the smaller of the two counts for that bracket. The sum is $22+34+17+2+8+70=153$. The possible endpoints are **0 and 153**. Guessing the most frequent bracket for each age gets 70 right.

[`test_endpoints`](test_pairing.py) supplies examples at both ends of both comparisons. Each column of an aggregate example can be split according to the three reported age counts for that column. Any split works if we have no further conditions on the pairs. In particular the same overall scores are possible with those three totals fixed in every bracket.

The [opening example](README.md) illustrates a difference between two questions a survey team might answer. Reporting $t$ settles the yes-or-no comparison. It needn't settle the exact comparison. With $t=50$ the example has 59 exact matches. Exchange the second answers in six pairs of rows of types 1 → 2 and 2 → 1. That adds twelve exact matches. It leaves $t$ alone and changes which forecast wins. Make one exchange at age 16, two at 30 and three at 60. The [new table](test_pairing.py) still meets the association condition below.

## The direction

Put the two sets of counts side by side. Count people **above** each possible cutoff.

| Above bracket | Under five | Other age | Difference |
| --- | ---: | ---: | ---: |
| 1 | 158 | 134 | 24 |
| 2 | 124 | 100 | 24 |
| 3 | 107 | 80 | 27 |
| 4 | 95 | 78 | 17 |
| 5 | 87 | 70 | 17 |

Each difference is also the net number of people crossing the cutoff in favour of the youngest age. Someone who moves five steps appears in every row. What happens when we give each person just one vote?

Write $S$ for the number with a higher bracket for the child minus the number with a higher bracket for the other age. The **lowest possible value is −35 and the highest is 88**. A reader can check the bounds without a solver. For a person in row $i$, column $j$, count a true statement inside brackets as 1 and a false one as 0. The contribution is $s=1$ when $i>j$, $-1$ when $i<j$ and 0 otherwise.

$$
[j ≤ 2]-[i<6]-[i=1] ≤ s ≤ 1-[i=1]-[j=6].
$$

Check the 36 cells or try the three cases. The left side sums to $80-93-22=-35$. The right sums to $180-22-70=88$. The [tests](test_pairing.py) check both inequalities in every cell and exhibit tables attaining both bounds. For the general problem with ordered outcomes, see [Lu, Zhang and Ding](https://doi.org/10.1111/biom.13148). The same arithmetic applies here to two answers from the same person. We draw no causal inference.

### Could more than half give the higher bracket to the other age?

Yes. In the [fictional example](synthetic.csv) called `majority`, 93 do. Another 58 give the child the higher bracket. The remaining 29 give equal answers. Even within each comparison age more than half give the other age the higher bracket.

That gives $58-93=-35$. There are other ways to reach the same lower bound. In the age 30 group take one reply pair $(2,6)$ and one $(6,2)$. Exchange the second replies. The new pairs $(2,2)$ and $(6,6)$ add two ties. The lead stays the same at $57-92=-35$.

An absolute majority takes an extreme pairing. Only 93 people are below bracket 6 for the child. For 91 of them to go higher for the other age, at most two of the 93 can land in bracket 1. Of the 46 in bracket 1 for the other age, **at least 44 would have to be in bracket 6 for the child**. That single count could rule out an absolute majority. More votes among people with unequal answers is a different claim. The [three-person example](labels.md) needs only 61 out of 180 to take the lead.

## The shuffle

For each comparison age, imagine shuffling the answers for that age among the people who got that question. This breaks the link with the under-five answers. Let $n$ be the size of one group. If $a$ people predict a particular answer and $b$ give it, the expected number of matches for that answer is $ab/n$. Add these contributions over answers and groups.

We know the target counts $b$ but lack the breakdown of the child replies by comparison age. Here is the **invented** split used in [our examples](synthetic.csv). Every entry is within one person of splitting in proportion to the group sizes.

| Comparison age | 1 | 2 | 3 | 4 | 5 | 6 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 16 | 7 | 10 | 5 | 4 | 2 | 27 |
| 30 | 6 | 10 | 5 | 3 | 2 | 25 |
| 60 | 9 | 14 | 7 | 5 | 4 | 35 |

The mean scores in the [main example](README.md) depend on this split. Trade one child reply in bracket 1 at age 16 for one in bracket 6 at age 30. The binary shuffle mean changes because $24/55$ and $17/51$ differ. We don't have the actual shuffle mean.

We can still put a ceiling on it. Give each prediction its most favourable group even if there isn't room. For the binary task this gives $87×24/55+93×34/51<100$. The same calculation for exact brackets gives less than 56. Both fall short of the popular guess. Beating the shuffle **on average** sets a lower bar than beating that guess. An individual shuffle can score higher.

We added another check after seeing the first bounds. For each pair of cutoffs in an age group, require at least $ab/n$ people to lie above both, where $a$ and $b$ count those above each cutoff. This is [positive quadrant dependence](https://pmc.ncbi.nlm.nih.gov/articles/PMC7597655/). The examples `cycle`, `reversed` and `exact` all pass. The example `majority` fails. Country could influence both replies. The [report](https://www.idinsight.org/wp-content/uploads/2021/04/IDinsight_BeneficiaryPreferencesFinalReport.pdf#page=111) describes differences between Ghana and Kenya. We don't have the country breakdown needed to keep it fixed in the shuffles. Even a strong association wouldn't by itself show why people chose as they did.

## How we found the examples

We used [SciPy's assignment solver](https://docs.scipy.org/doc/scipy/reference/generated/scipy.optimize.linear_sum_assignment.html) on 180 copies of the category labels. Pairing two labels earns the chosen score. Negating the score finds the other extreme. To find the examples with extra conditions we used integer programming on three six-by-six tables. We set the margins and the desired scores, then imposed the 75 inequalities. In `cycle` we required the inequalities to survive reversing three arrows. Among feasible tables we looked for ones with less concentration in a few cells. This search gives us examples. The [checks](test_pairing.py) use only the integer tables. The search gives no probabilities for which pairings occurred.
