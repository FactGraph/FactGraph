# Which comparisons could tell two prices apart?

[Results and decision](../../research/rounds/021/results.md) · [The original rail experiment](README.md)

## A four-question example

Each line describes a trade the person is willing to make. Take all four prices as positive. A tie is enough. Everything else stays the same.

1. Save a minute on the train for one extra franc.
2. Save a franc by accepting a one-minute longer interval between trains.
3. Shorten the interval by a minute at the cost of making a first change.
4. Avoid a second change even if it adds two minutes on the train.

Let $x,y,z$ be the costs of a minute on board, a franc and a minute between trains. Write $t,u$ for the costs of the first and second changes. The answers imply

$$x\ge y,\quad y\ge z,\quad z\ge t,\quad u\ge 2x.$$

They fit $x=4,y=3,z=2,t=1,u=9$. If $t=u$ they force $x\ge 2x$. Any three questions let us set the two sides of each remaining comparison equal under one price. Cutting an edge of this cycle leaves a path. Start from either end with a positive value and solve for each successive price. That works whichever answers we give to the three questions.

Try the example without the survey. From this directory run

```sh
python3 -B -m unittest test_design
```

[The tests](test_design.py) also change the last question to avoiding a first change. The number of changes on each side still differs by one but the distinction between *first* and *later* disappears. Another test reverses both offers and checks that the required answers reverse too.

## Why four

Write the costs of route B minus the costs of route A as a row. Choosing A requires its dot product with the prices to be nonnegative. Choosing B reverses the sign. All price vectors can be scaled by any positive number.

For the simpler model scale the **four** prices to sum to one. Each answer cuts out a convex set within the open three-dimensional simplex. If an interview fits the larger model but fails this one, [Helly's theorem](https://www.csun.edu/~ctoth/Handbook/chap4.pdf#page=1) gives at most four answers with empty intersection. The same five prices still work on those answers. Conversely, any such short example extends to a complete sheet. Choose either cheapest train on each remaining comparison at those five prices. In general the bound is the number of prices in the smaller model. This uses independent choices in ties.

A single reply can't separate these two models. When the trains differ in changes, divide the total cost difference due to changes by the signed difference in number of changes. It gives a positive rate that exactly reproduces that comparison. When they agree, any rate will do. The same argument works for a whole menu whenever every nonzero difference in first and further changes is proportional to the same pair. That's the test for rank at most one. Rank two by itself proves nothing. At equal prices, ties can sometimes fit all replies even at rank two.

## Two calculations

1. [design.py](design.py) makes the list of all sheets consistent with each model. A sheet occupies one bit of a Python integer. For each corner of the closed price simplex sliced by the questions, mark every compatible sheet. [The argument about sums of corners](method.md) checks positivity in all coordinates. Compare the two lists on one question, two and so on. Stop at the first differing set of possible answers. The largest supported menu has 19 questions.
2. [design_check.py](design_check.py) asks for a certificate that a set of replies fails. Take a signed multiple of each four-price row. Positive means A, negative means B and zero leaves the reply unspecified. Require five positive prices fitting those replies. Require the sum of the multiples to be nonpositive in every coordinate and strictly negative in at least one. Its dot product with any four positive prices would be negative, a contradiction.

For necessity in the second calculation, scale the four prices to be at least one. If the resulting weak inequalities are infeasible, [Farkas' lemma](https://web.stanford.edu/class/cs361b/files/cs361b-notes.pdf#page=38) gives a nonnegative combination with zero left side and positive right side. Only the four lower bounds can supply a positive right side. Move them to the other side and we have exactly the required sum of signed rows. The verifier tries limits on the number of nonzero multiples. It has no rank shortcut or four-reply cutoff.

Both routes use the same interpretation of the offered levels and the same menu loader. We compared the minima for all 623 interviews. On the Swiss file we also checked the collapsed costs against [the original reader](source.py). The verifier solves the price inequalities again for both possible answers at each holdout under both models. It permutes label lists to cross-check the subsets of questions used for the 718 shuffles. There were no disagreements.

## Repeat on the public files

From this directory use the [pinned Swiss inputs](source.py) and [Dutch inputs](dutch.py). The scripts check both hashes and print only aggregates.

```sh
set -eu
scratch=$(mktemp -d)
curl -fLsS 'https://raw.githubusercontent.com/cran/apollo/82ef716d8b0467efb2a87e24df119456ab8518a5/data/apollo_swissRouteChoiceData.RData' -o "$scratch/rail.RData"
curl -fLsS 'https://raw.githubusercontent.com/cran/mlogit/9299242ef2590eb7955a43d784636c371936459d/data/Train.rda' -o "$scratch/Train.rda"
rail_design_python() {
    uv run --no-project --python 3.14 --with rdata==1.1.0 --with numpy==2.5.5 --with z3-solver==5.5.0 python -B "$@"
}
rail_design_python design.py "$scratch/rail.RData" "$scratch/Train.rda"
rail_design_python design_check.py "$scratch/rail.RData" "$scratch/Train.rda"
```

In the 77 interviews where a single price failed, the observed labels beat a uniform shuffle on an expected $7/3$ interviews and lost on $517/105$. Ties make up the rest. A shuffle fits $1427/105$ interviews on average. To recover the fraction with at least eleven fits, let $p_i$ be the fraction of successful placements on sheet $i$. Multiply $\prod_i(1-p_i+p_i x)$ and sum the coefficients from degree eleven up. The fraction is $9136928/9529569$. Each person gets a draw. Weighting every placement equally across the 77 people would favour people with more placements.

## Related work

[Andreoni, Gillen and Harbaugh](https://www.bengillen.com/uploads/1/2/3/8/123891022/garppower.pdf) study the power of revealed preference tests under different designs and sampling models. We first ask a simpler question about whether the sets of possible replies differ at all. [Kadziński and colleagues](https://link.springer.com/article/10.1007/s00291-014-0361-z) study explanations using small subsets of preference statements. The four-question argument here is an application of the same convex geometry as [the original prediction test](method.md).
