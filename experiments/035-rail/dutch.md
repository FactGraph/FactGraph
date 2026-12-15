# Checking a prediction two ways

Start with [the results](../../research/rounds/018/results.md). We asked what eight recorded answers tell us about another choice between Dutch trains. This is a check on a public file. We don't know what each passenger would have done if we'd changed the interview.

## A check without the original program

From this directory, in a shell with `uv`, run the following. Use a temporary directory for the research files. The scripts print aggregates only.

```sh
set -eu
scratch=$(mktemp -d)
curl -fLsS 'https://journaldata.zbw.eu/dataset/0486bb9b-607f-42a1-8572-f0d17b5831c0/resource/b5f96395-6c6f-4921-9cc5-4042cbdb1c8d/download/mr-data.txt' -o "$scratch/mr-data.txt"
uv run --no-project --python 3.14 --with numpy==2.5.5 --with z3-solver==5.5.0 python -B recount.py "$scratch/mr-data.txt"
```

The [recount](recount.py) starts from [Meijer and Rouwendal's journal deposit](https://doi.org/10.15456/jae.2022319.0711039686). For each pair we compute the cost of each train separately. We follow the [archive key](https://journaldata.zbw.eu/dataset/0486bb9b-607f-42a1-8572-f0d17b5831c0/resource/31b7933d-1775-40af-8901-7c6fd58e5dd2/download/readme.mr.txt) for which one won. We keep the journal's column order and use a rational linear solver. Every candidate price list gets its own training score. The script checks twelve entries of [the saved results](dutch.json) and exits with an error on a mismatch.

These include the number of questions, the number with no fit, the number we called and how many we got right. Each of four rivals has a score on all questions and another on the calls. This route covers the main eight-answer test. It doesn't check the later single-list rival or counts such as how many calls survived dropping a reply. Both calculations share the published data lineage and our interpretation of the costs.

## Run both calculations

Keep the same shell for `scratch`. The R package [mlogit](https://github.com/cran/mlogit/tree/9299242ef2590eb7955a43d784636c371936459d) distributes `Train`. Its [documentation](https://raw.githubusercontent.com/cran/mlogit/9299242ef2590eb7955a43d784636c371936459d/man/Train.Rd) puts the highest comfort at zero. The journal key gives units for time and fare but doesn't specify which comfort level is best.

```sh
curl -fLsS 'https://raw.githubusercontent.com/cran/mlogit/9299242ef2590eb7955a43d784636c371936459d/data/Train.rda' -o "$scratch/Train.rda"
rail_python() {
    uv run --no-project --python 3.14 --with rdata==1.1.0 --with numpy==2.5.5 --with z3-solver==5.5.0 python -B "$@"
}
rail_python archive.py "$scratch/Train.rda" "$scratch/mr-data.txt"
rail_python transfer.py "$scratch/Train.rda" > "$scratch/dutch.json"
cmp dutch.json "$scratch/dutch.json"
rail_python dutch_check.py "$scratch/Train.rda"
rail_python one_fit.py "$scratch/Train.rda" > "$scratch/one_fit.json"
cmp one_fit.json "$scratch/one_fit.json"
```

Both readers check a SHA-256 digest before using a file. [archive.py](archive.py) checks all ten common fields in order. The journal numbers questions within people. The R file numbers them across the sample. We check each key in its own file. We use IDs only for grouping and checking. No individual records are needed for [the ordinary tests](test_transfer.py). Those tests use invented choices and check arithmetic on the saved aggregates. They cannot certify a replay of either release.

## How one calculation covers every subset

Each train has four costs. Subtract A's attributes from B's. A person choosing A can have any positive list of prices whose dot product with the difference is at least zero. Negate the row for B. Requiring strict positivity on the prices lets us call a clear winner even when the alternative could tie at a zero price.

For one visible set and one candidate answer, temporarily allow prices to be zero. The resulting cone sits inside the nonnegative orthant. Intersect it with prices summing to one. If this slice is nonempty it's a bounded polytope. Each vertex comes from `d−1` independent tight constraints plus the price sum. With four prices, those three tight constraints can be any mix of comparisons and coordinate planes.

[subsets.py](subsets.py) enumerates all such intersections for the whole menu and keeps the nonnegative rays. It uses integer minors and divides by the greatest common divisor. Each ray records which replies it can fit and which alternatives it allows. A ray can serve any subset of the replies it fits. We propagate these records from larger sets to smaller ones by dropping one reply at a time.

For **each candidate answer separately**, check whether each price can be positive on at least one compatible ray. This is necessary because every point in the slice is a convex combination of vertices. It's sufficient because adding those rays preserves the weak comparisons and makes every price positive. Extra intersections from hidden questions can't create a false fit. Every vector we accept actually satisfies the required inequalities.

[dutch_check.py](dutch_check.py) instead asks Z3 about strictly positive prices summing to one. A feasible set certifies all of its subsets. If a set fails, every feasible subset must drop at least one member of a conflicting group. Try each deletion in turn and cache the result. Check the recorded answer by adding it to the visible set. Check the alternative by requiring it throughout a separate search. The two methods agreed on the feasibility of each answer for **45,416,096** combinations of a target and a visible subset of any size. They also agreed on feasibility with no target. The four- and five-price tables matched in the ray calculation.

## Picking just one price list

There's a trap when choosing a representative list. An extra intersection from a hidden question could change the average even if it couldn't change feasibility. [one_fit.py](one_fit.py) insists that every ray in the sum comes from independent tight constraints among the **visible** questions and the axes. Count it once even if several triples give the same ray. Check it against every visible answer. This gives exactly the extreme rays of the closed cone for those answers.

A cent price `p` becomes `100p` per guilder. For a primitive ray `(t,p,c,x)`, divide `(t,100p,c,x)` by its new greatest common divisor `g`. To compare using cents again, multiply all prices by 100 and convert the second price back. The vector is now `100(t,p,c,x)/g`. Different rays can have different values of `g`. Adding these vectors may change the prediction on an open question.

We made five changes separately in disposable copies. The tests caught all five.

* Collapse both comfort steps into one even when we ask for two.
* Use the test passenger's replies to rank the population rules.
* Admit intersections from hidden questions when summing rays.
* Divide by the number of subsets of the whole menu for each target.
* Skip the new common divisor after the unit change.

The tests also compare every visible subset of small synthetic menus with the earlier [Swiss calculation](choices.py). Swapping out hidden answers leaves the rival's predicted choices alone. Pricing only the one comfort step a person encounters gives the same possible answers as the two-step model on that person's menu.
