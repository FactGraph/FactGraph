# Nine answers that need two corrections

Here is an invented list of choices. We made it to test a claim about evidence. There are no passengers' answers here.

Suppose someone values a change of train at one unit of cost. They put positive prices $w_1,w_2,w_3$ on journey time, fare and the interval between departures. The price of each is measured relative to the price of one change. They choose the lower total cost, with either answer allowed at a tie.

For each of the three attributes $i$, let $j,\ell$ denote the other two. Imagine all nine replies favour the left option.

| Reply | Cost of right minus cost of left | How to count changes |
|---|---|---|
| $A_i$ | $w_i-3$ | Both options already have a change. The left has three more. |
| $B_i$ | $w_i-w_j-w_\ell+4$ | The left has no changes. The right has four. |
| $C_i$ | $-w_i-2w_j-2w_\ell+13$ | The left has no changes. The right has thirteen. |

A plus sign means the right option carries more of that cost. Common levels cancel. Thirteen changes is deliberately artificial. If the first change costs ten units and each subsequent change costs one, $(w_1,w_2,w_3)=(4,4,4)$ makes every margin positive.

## One correction never suffices at a single price

Write $x_i=3-w_i$. The nine answers require the following inequalities.

$$
A_i:\ x_i\le0,\qquad
B_i:\ x_i\le1+x_j+x_\ell,\qquad
C_i:\ x_i\ge2-2x_j-2x_\ell.
$$

$A_j,A_\ell,B_i,C_i$ contradict each other. The first two imply that the last two require $x_i\le1$ and $x_i\ge2$ simultaneously. Take these four replies for each $i$ in turn. No single reply appears in all three arguments.

**Every answer is necessary to show this.** Set the other two $x$ values to zero. At $x_i=2$ only $A_i,B_i$ fail. At $x_i=1$ only $A_i,C_i$ fail. Every corresponding price is positive. So if we hide any one of the nine replies, changing at most one more suffices.

**No two contradictions are disjoint.** Set any two $x$ values to 2 and the third to zero. All six B and C answers fit, as does the remaining A. Every contradiction must therefore use at least two of the three A answers.

## Check the list of repairs

Number the replies $A_1,A_2,A_3,B_1,C_1,B_2,C_2,B_3,C_3$. [The test](test_tolerance.py) finds all six minimal contradictions by comparing with every feasible sheet. Besides the three above, each $C_i$ contradicts the three A replies together.

We give FactGraph just those sets of question numbers. Its [reader](orders.py) finds the same minimal repairs as direct enumeration. There are nine pairs and one triple. The triple drops all three C replies. Minimal means that no proper subset works.

Omit the contradiction $\{1,2,3,5\}$ and a spurious triple $\{4,7,9\}$ passes. The smallest size stays two. Omit $\{2,3,4,5\}$ instead and dropping question 1 alone looks sufficient. Reversing the order in which we enter the six contradictions changes no repair.

## Why nine is the limit for four prices

For a fixed list of replies, normalize one of four positive prices to one. Each reply cuts out a convex set in three dimensions, including the requirement of strictly positive prices. Helly's theorem gives a contradiction of at most four replies whenever a list is impossible.

If one correction cannot save the list, the family of these short contradictions has empty common intersection. Otherwise remove a reply common to them all, fit what remains and choose the answer those prices permit on the missing comparison.

Take a minimal collection of $r$ short contradictions with empty common intersection. For each one we can pick a reply shared by all the others and absent from that one. These $r$ replies are distinct. Each contradiction has at most $4-(r-1)$ further replies. Their union has at most $r+r(5-r)=r(6-r)\le9$ replies. One correction still cannot save that union.

This is the two-hit case of [the tolerant Helly bound](../037-directions/upper.md). The nine answers also have a [geometric interpretation](../037-directions/vectors.md). Use $n=4,p=3,k=2$, put $z_i=x_i$ for $i\le3$ and $z_4=3-\sum_i x_i$. Asking for the nine dot products to be nonpositive gives exactly the inequalities above. We found this description after trying a different nine-answer example.

## Check the survey calculation

[Round 22](../../research/rounds/022/results.md) uses all nine questions per Swiss menu. A one-price fit can extend from any partial record to a full sheet. Consequently we may flip one bit of every feasible full sheet **before** hiding questions. A flip on a hidden answer costs nothing on the observed part. A sheet that still fails has at least two differences from every old fit on those visible answers.

[The first calculation](tolerance.py) uses the [price cones](design.md) and bit sets. It asks whether two parts of a partition each fail even without any corrections. Any two disjoint contradictions extend to such a partition, since adding more answers cannot restore a fit.

[The second calculation](tolerance_check.py) reads the source table again, builds the two systems of inequalities and tests prefixes with exact linear arithmetic in Z3. It compares all feasible sheets with the first result. For every newly fitted sheet it lists the differences from each old fit. A witness must meet each difference set twice. Two disjoint contradictions exist if both sides of some partition meet every difference set. The two calculations share a pinned input, a parser and the model assumptions.

From this directory run

```sh
set -eu
scratch=$(mktemp -d)
curl -fLsS 'https://raw.githubusercontent.com/cran/apollo/82ef716d8b0467efb2a87e24df119456ab8518a5/data/apollo_swissRouteChoiceData.RData' -o "$scratch/rail.RData"
uv run --no-project --python 3.14 --with rdata==1.1.0 --with numpy==2.5.5 python -B tolerance.py "$scratch/rail.RData"
uv run --no-project --python 3.14 --with rdata==1.1.0 --with numpy==2.5.5 --with z3-solver==5.5.0 python -B tolerance_check.py "$scratch/rail.RData"
```

Run `make check` at the repository root for the invented example, including the reader test. The standard checks use no passenger records.
