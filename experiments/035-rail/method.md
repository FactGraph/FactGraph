# How many answers do we need?

[Experiment 035](README.md) asks what follows from **every** set of prices that fits the visible answers. We use a small case of robust ordinal regression. [Kadziński and colleagues](https://link.springer.com/article/10.1007/s00291-014-0361-z) study how to explain necessary preferences with small sets of comparisons. Here the costs add, we require all four prices to be positive, and a tie on the hidden pair leaves us unable to predict.

## Check one success and one failure by hand

These are examples we made up. Let $x,y,z,t$ be the costs of a minute on the train, a franc, a minute between services and a change of trains.

Suppose the choices tell us $x\ge 2y$, $y\ge 2z$ and $z\ge 2t$. We'd expect this person to save a minute on the train even at the cost of seven extra changes. Indeed $x\ge 8t>7t$. The first three replies together have more to say than any two. Drop any link and you can set $x=t=1$ and choose positive intermediate prices to meet the two remaining comparisons.

If the person chooses to avoid the seven changes instead, **all four** answers would be predicted wrongly in turn. Drop the fourth and we just saw why. Drop one of the first three and we can meet the other two along with $x\le 7t$, but adding the missing comparison back would make all four impossible.

Now take the example in the [opening](README.md). The replies mean $x\ge 2y$, $x\ge 3y$ and $x\le y$. Only dropping the last one works. This prediction survives the loss of either other answer. Both examples run in [test_choices.py](test_choices.py).

## Why three suffice here

For a pair of routes, subtract the four quantities for route one from the corresponding quantities for route two. Call the resulting vector $d$. Route one is possible when $d\cdot w\ge 0$ and route two when $d\cdot w\le 0$. The vector $w=(x,y,z,t)$ gives the four prices. Divide it by its sum. The positive prices now lie in a space of dimension three.

Say we can predict route one. The eight visible replies fit, but adding the inequality for route two makes a fit impossible. Intersect each of the nine half spaces with the open simplex of prices. These are convex sets. By [Helly's theorem](https://www.csun.edu/~ctoth/Handbook/chap4.pdf#page=1), four or fewer already have empty intersection. They must include the inequality for route two. That leaves at most **three** visible answers to explain the prediction. It could take zero if one route beats the other outright.

This also puts a limit on the number of mistakes on one person's nine pairs. If all nine fit, no prediction is wrong. Otherwise there is a group of at most four that don't fit together. Cover any answer outside that group and we still have no fit. We can predict wrongly at most four times. Both limits can be reached in the first example above.

## The calculation

1. [source.py](source.py) checks the file digest before parsing it. It uses the identifier to group nine questions and passes on only the integer differences and the nine choices.
2. [choices.py](choices.py) considers all 512 possible ways of answering those nine questions. For each sheet, temporarily allow a price of zero. The feasible set with prices summing to one is a bounded polytope. If nonempty, it has a vertex. At each vertex at least three independent boundary planes meet in addition to the sum constraint. The planes come from the four coordinate boundaries and the nine route comparisons.
3. Take every triple of planes. Their signed three by three minors give a perpendicular vector. Skip zero vectors and vectors with both signs. Turn the others nonnegative and divide by the greatest common divisor. This lists every possible vertex up to scale, even for fits that require ties. We can reuse the list for every sheet because a boundary stays put when a choice reverses.
4. For a given sheet keep the candidates that satisfy every comparison weakly. Each price must be positive at some surviving vertex. This is necessary because a linear function on the polytope reaches its maximum at a vertex. It also suffices. Add those vectors together to make all four prices positive at once. For the strict test also require a vertex with strict improvement for each visible reply. The same sum argument works.
5. To hide one answer, check which of the two sheets matching the other eight are possible. To forget more answers, allow either value in each forgotten position. We can always extend a fit to some answer at each unseen pair. This makes a table of possible sheets sufficient for all our subset tests. We try subsets by size from zero to three. The first to rule out the losing option gives the minimum size. Separately, we try each single deletion from the eight.
6. [rail.py](rail.py) counts the answers. For the placement control it also considers every way of choosing the first route as often as this respondent did. It divides by the number of placements for that person before adding the answers across people.

[reference.py](reference.py) checks each question directly using [Z3 over the reals](https://theory.stanford.edu/~nikolaj/programmingz3.html). It uses the same input reader. It can search past three answers, so the bound gets a separate check. Floating point tolerances are unnecessary in either calculation.

## What the proof checks

[Hidden.lean](../../proof/Hidden.lean) treats a model as any fixed collection of complete binary answer sheets. A prediction needs at least one possible completion. Call an erasure a repair when some model sheet agrees with every answer left visible.

* `wrong` proves that a wrong prediction at position $j$ is equivalent to a full sheet that doesn't fit but can be repaired by erasing $j$.
* `survives` starts with such a mistake. Erase a second set of answers $E$ that excludes $j$. The wrong answer stays possible. The recorded answer becomes possible exactly when $E$ alone repairs the sheet.
* `unique_repair` takes the sets $E$ of size one. The wrong prediction survives **every** such deletion exactly when $j$ is the unique one-answer repair of an incompatible record.

This last test needn't give two disjoint reasons. Different arguments for the same conclusion could overlap in pairs without any one answer occurring in them all. The proof assumes the same model after an erasure. Retraining a predictor can change what's possible. The proof covers neither the vertex calculation nor the survey data.

## Repeat it

From the repository root, the following checks work without the response file. The second command uses the project's Lean setup.

```sh
python3 -B -m unittest discover -s experiments/035-rail
make proof-hidden
```

To rerun the survey calculation, use a temporary directory outside the repository. The [Apollo file](https://raw.githubusercontent.com/cran/apollo/82ef716d8b0467efb2a87e24df119456ab8518a5/data/apollo_swissRouteChoiceData.RData) stays there. The output contains only totals.

```sh
set -eu
tmp=$(mktemp -d)
curl -fsSL 'https://raw.githubusercontent.com/cran/apollo/82ef716d8b0467efb2a87e24df119456ab8518a5/data/apollo_swissRouteChoiceData.RData' -o "$tmp/rail.RData"
for run in rail rivals
do
  uv run --no-project --python 3.14 --with rdata==1.1.0 \
    python -B "experiments/035-rail/$run.py" "$tmp/rail.RData" > "$tmp/$run.json"
done
diff -u experiments/035-rail/results.json "$tmp/rail.json"
diff -u experiments/035-rail/rivals.json "$tmp/rivals.json"
uv run --no-project --python 3.14 --with rdata==1.1.0 --with z3-solver==5.5.0 \
  python -B experiments/035-rail/reference.py "$tmp/rail.RData"
```

The two comparisons should print nothing. Z3 should report agreement on 3,492 choices. [The log](../../research/rounds/013/results.md) explains how we chose the competing rules and what we could check independently.
