# Three pairs with the age labels missing

Take three fictional people from the [survey example](README.md). They all answered about a child under five and a 16-year-old. The arrows run from the bracket for the child to the bracket for the 16-year-old.

| Pair of brackets | One way to place the labels | Another way |
| --- | ---: | ---: |
| 1 and 2 | 1 → 2 | 2 → 1 |
| 2 and 3 | 2 → 3 | 3 → 2 |
| 1 and 3 | 3 → 1 | 1 → 3 |

On either reading, each age gets one answer in bracket 1, one in bracket 2 and one in bracket 3. So both charts stay the same. On the left two people give the higher bracket to the 16-year-old. On the right only one does.

These three pairs are present in the age-16 part of [`cycle`](synthetic.csv). Among the other 177 people, 59 gave a higher bracket for the child, 59 for the other age and 59 gave the same bracket. Put the three back and the lead changes hands. The [checks](test_pairing.py) verify that both versions keep the same four charts and satisfy the [positive association condition](methods.md#the-shuffle).

## Can more scores settle it?

Give an exact match a point. Give a near miss half a point instead. Or decide that brackets 2, 3, 4 and 5 should all count as switching. **Any score that treats 1 → 2 and 2 → 1 alike, and likewise for all other pairs, gives the same total in both examples.** Every person's unordered pair is unchanged.

Ask how many people had a higher bracket for the youngest child. Together with the number of ties, that gives both directions. A survey team could report those two totals without publishing a single pair. We don't know the answer in this study.

## Which totals do the pairs always settle?

Here is a test that works for any number of brackets. Suppose we know how often each bracket occurred at each end. We also know how many people gave each unordered pair. A score adds up a number $w(i,j)$ for each person's answers. Write

$$
d(i,j) = w(i,j)-w(j,i).
$$

These summaries determine the total **for every possible table** exactly when

$$
d(i,j)+d(j,k)+d(k,i)=0
$$

for every triple of brackets. This is a test of the scoring rule. A particular table may determine more. For example, if everyone gave the same bracket twice, we know every direction.

* **Why a failure matters.** Use the three pairs above with the offending brackets. Reversing the arrows changes the total by the sum in the test. All supplied summaries agree.
* **Why a pass suffices.** Fix a bracket $b$ and give each bracket $i$ the number $p(i)=d(i,b)$. Apply the test to $i,j,b$. It gives $d(i,j)=p(i)-p(j)$. Now add up

$$
2w(i,j) = [w(i,j)+w(j,i)] + p(i)-p(j).
$$

The unordered pairs give the term in brackets. The totals for each end give the two sums of $p$. Divide by two.

This explains why counting steps and counting people can disagree. The sum of the differences in bracket numbers is fixed at 109 in favour of the younger age. You can get it by adding the [five differences between columns](methods.md#the-direction). Giving one vote to each person with unequal brackets fails the triangle test. The lengths of the steps matter in only one calculation. Neither calculation tells us how many dollars a step is worth.

## Earlier work

[Aoki and Takemura, Definition 4 and Theorem 2](https://www.keisu.t.u-tokyo.ac.jp/data/2002/METR02-08.pdf#page=23) describe cycles that preserve exactly these summaries in a test of quasi-symmetry. The diagonal is fixed here and can be put aside. On a complete graph, the triangle test for differences is the local consistency condition in [Jiang, Lim, Yao and Ye](https://doi.org/10.1007/s10107-010-0419-x). We use these ideas to decide what a proposed release of survey counts could tell another researcher.

[Lean checks both directions](../../proof/Paired.lean) for integer scores in `Paired.triangle_iff`. A margin fixes the total of every function of one answer. The unordered pairs fix the total of every symmetric function. These descriptions are equivalent to knowing the corresponding histograms, since we can count a single bracket or pair with a zero-or-one score.

The proof assumes every bracket pair is possible. If some pairs are forbidden, a longer cycle might remain even when there is no triangle to check. And the proof assumes we score each ordered pair the same way for every person. If the score depends on the comparison age, keep that age's tables separate.
