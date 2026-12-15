# How many people showed the pair at least twice?

**Between 6 and 53 of 73 people** could have shown both responses for at least two categories of images. Every whole number in that range fits the published counts. We can even choose *which* six people to put in the first example.

We picked two regions after seeing [Supplementary Table 23](https://pmc-oa-opendata.s3.amazonaws.com/PMC12137136.1/41586_2025_8888_MOESM1_ESM.pdf#page=110) of the [Cogitate Consortium study](https://doi.org/10.1038/s41586-025-08888-1). We call an activation in the occipital pole and a deactivation in the superior frontal gyrus a **pair** when both appear in one person's results for the same image category. The [tests in the study](README.md#reading-the-source) apply within a category. We asked our own question across categories. The two responses could occur at different times. We cannot tell from the table whether the same voxels were involved across categories.

| Category | Activation | Deactivation | Fewest pairs | Most pairs |
| --- | ---: | ---: | ---: | ---: |
| Faces | 69 | 27 | 23 | 27 |
| Objects | 69 | 30 | 26 | 30 |
| Letters | 67 | 23 | 17 | 23 |
| False fonts | 69 | 27 | 23 | 27 |
| Total over categories | 274 | 107 | 89 | 107 |

Take faces. At most four of the 27 people with a deactivation could lack the activation. So at least 23 have both. Do the same for the other three columns of [the original table](counts.csv).

## Five people would leave us one short

Suppose only five people had a pair more than once. They could account for at most 20 pairs. Everyone else could contribute at most one each. That gives 88 in total. We need 89.

Six people suffice. Give six people all four pairs. Give a single pair to 17 others for faces, 20 for objects, 11 for letters and 17 for false fonts. That uses 71 people. Two have no pair. For each category, give everyone outside that category's paired group just one response. For faces that means 46 more activations and four more deactivations.

At the other end, 54 people with two pairs each would need 108 deactivations. We have 107. Sit 53 people in a circle. Give the first 27 the faces pair. Starting at the next seat, give 30 the objects pair. Continue with 23 for letters and 27 for false fonts. Everyone gets two pairs and one person gets three. Add the remaining activations in each category to people without that pair. We have used all the deactivations.

For three categories we can get all the way down to zero people. Deal the 89 pairs around a circle of 73 instead. Sixteen people get two pairs each. Nobody has three.

| Count someone if the pair occurs in… | Fewest people | Most people |
| --- | ---: | ---: |
| At least one category | 26 | 73 |
| At least two | 6 | 53 |
| At least three | 0 | 35 |
| All four | 0 | 23 |

[Knowing how many people appear in both groups of 27](linked.md) can change the limits. With no overlap, the minimum rises to eight. With complete overlap, the range narrows to 19 through 50.

A single arrangement needn't reach all four lower limits at once.

## A rule you can use on other tables

Suppose a rule takes any $k$ of $d$ conditions, where $1 ≤ k ≤ d$. Each condition can have its own rule. All refer to the same $N$ people. Each leaf stands for a different set of people. We know only that its size lies in an integer interval from $l_i$ to $u_i$, with $0 ≤ l_i ≤ u_i ≤ N$. We can assign any group of an allowed size to each leaf. No other constraints connect the assignments.

Pick a group of $m$ people, $0 ≤ m ≤ N$. Can they be exactly the ones who meet the rule? For each condition, take the interval already found for that child. Check that

$$
\sum_i \min(m,u_i) \ge k m,
\qquad
\sum_i \max(0,l_i-m) \le (k-1)(N-m).
$$

The first sum is the most hits we can give the chosen group. The second is the fewest we have to give everyone outside. We need both inequalities.

They suffice. Put the chosen people around one circle and the rest around another. For child $i$, deal $\min(m,u_i)$ hits around the first circle and $\max(0,l_i-m)$ around the other. **Continue from the next seat** on each circle when moving to the next child. An empty circle needs no hits. No child uses a seat twice. Its total is $m$ if that is allowed, otherwise the nearest allowed size. People on the same circle get totals differing by at most one. Everyone on the first therefore has at least $k$ hits. Everyone on the other has fewer.

Now each child has a particular group to supply. Apply the same construction inside that child. Doing this in one subtree leaves every other subtree free to supply its own group.

### Why an interval is enough

Sort the upper limits in decreasing order. If we put aside the first $j$ conditions, each qualifying person still needs at least $k-j$ hits from the rest. So the upper endpoint is at most

$$
U(k,u)=\min\left(N,\min_{0\le j<k}
\left\lfloor\frac{\sum_{i=j+1}^{d}u_i}{k-j}\right\rfloor\right).
$$

Conversely, suppose $m ≤ U(k,u)$. Take $j$ to be the number of upper limits at least $m$. If $j ≥ k$, those conditions alone have room. Otherwise the bound for this $j$ supplies the rest of the first inequality. So that inequality holds exactly up to $U(k,u)$.

Failing the rule requires $d+1-k$ misses. Apply the same bound to misses with capacities $N-l_i$. The second inequality holds exactly from $N-U(d+1-k,N-l)$ up. The two ranges intersect because any choice at the leaves gives some result. We get an interval again and we can assign any group of any size in it. This is why two numbers per child work all the way up the tree.

The upper bound for a single threshold in probability form is established work. [Padmanabhan and Natarajan, §1.2, equation 7](https://arxiv.org/pdf/1910.06321#page=4) credit Rüger (1978) and Morgenstern (1980). The issue here is how to realise each integer count in a *finite* population and pass that freedom to the next question.

### Two ways it can fail

* **Use a group twice.** With two people and three singleton sets, ask who belongs to A and B or to A and C. At most one person qualifies because everyone needs A. Allowing two different choices for A gives a maximum of two. The program rejects a repeated leaf name. It cannot detect one group given two different names.
* **Ask for exactly one.** With two people, let A and B each contain one. Zero or two people belong to exactly one of the sets. One is impossible. Passing just the endpoints would hide a gap.

## What to check

[Lean](../../proof/Headcounts.lean) proves the capacity test for every specified group (`gate_iff`). It proves the equivalent test by omitting subsets of conditions (`cuts`) and the interval step (`gate_range`). It then checks the eight inputs as a two-level rule (`Table23.categories`). It fills one person's conditions at a time. The Python generator uses the two circles instead.

[The tests](test_repeat.py) read the eight counts back from the Lean definition and compare them with the CSV. They compare all possible groups on 4,044 small one-level rules and 4,096 nested examples. For each of the 156 possible combinations of threshold and headcount in this study, they build a fictional population and recount all 384 totals. The 376 unused cells can be assigned freely in this model. Lean doesn't check the extraction, the program or whether the assignments could arise in a scan.

From the repository root, run

```sh
python3 -B experiments/030-overlap/repeat.py
python3 -B experiments/030-overlap/repeat.py --at-least 2 --people 6
python3 -B -m unittest discover -s experiments/030-overlap
make proof-overlap
```

Pick a character position from 1 through 73 in the JSON strings. For each category, compare the activation string of `Pole_occipital` with the deactivation string of `G_front_sup`. If both characters are 1, count one pair.

[What happens if we shuffle the names?](../../research/rounds/003/repeat.md#what-would-we-get-anyway) The table forces at least six repeats under every shuffle. That guarantee alone gives us no reason to believe one response predicts the other.

[Source, licence and extraction instructions](README.md#check-it). The questions and fictional populations are ours.
