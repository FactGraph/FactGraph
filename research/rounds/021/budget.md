# Did checking the design pay for itself?

10:20 UTC. We already know the [results](results.md). Here is a smaller calculation we could have tried. The decision was to score a study if at least half the menus could distinguish the prices. Count only easy impossibilities and easy examples.

* Rank zero or one rules a menu out. This alone decides the Dutch case.
* Two replies that fit only with separate prices rule a menu in. The Swiss data contain 229 such menus, enough for the decision. Failing to find two leaves the menu open.

Time those two checks against the exact design count. Also time the fitting work for one comparison on make-believe answers in both studies. Always take the first train on every question. Leave one question out at a time. Use the same bit sets for the direct computation and the exact design count. We won't score any Dutch passenger's choices.

Forecast before measuring. After loading the files the two cheap checks will take less than one fifth of the time of the exact count. The exact screen may cost more than simply checking the make-believe choices on the Swiss menus. If so, we should avoid a full count solely to save machine time on similar jobs. Three timed runs on one machine will only give a rough comparison. Exclude the time to write the code and report it separately as far as we can.

## Results

The shortcut gives both decisions correctly. It says *score* in Switzerland because it found 229 menus with two-reply examples. It says *skip* in the Netherlands because only 17 menus even have rank two. There's a third possible answer, *open*. For example, it stays open on the [four-question example](../../../experiments/035-rail/design.md#a-four-question-example). An open result would send us to the exact check.

| After loading the menus | Run 1 (seconds) | Run 2 | Run 3 |
| --- | ---: | ---: | ---: |
| Swiss shortcut | 0.042431 | 0.040436 | 0.040480 |
| Swiss exact count | 3.975 | 3.942 | 3.789 |
| Swiss invented replies | 3.786 | 3.957 | 3.759 |
| Dutch shortcut | 0.000344 | 0.000339 | 0.000346 |
| Dutch exact count | 1.011 | 0.988 | 0.997 |
| Dutch invented replies | 7.507 | 7.535 | 7.448 |

The shortcut cleared the one-fifth forecast on both files. The full Swiss count and direct run took about the same time. Both enumerate every possible sheet for every interview. The Dutch count skips the expensive step on 218 menus. The direct calculation pays it on every menu. If we were already going to compute all the predictions, we'd reuse the sets of possible answers for the design check.

In [the same shell as the data check](../../../experiments/035-rail/design.md#repeat-on-the-public-files) run

```sh
rail_design_python budget.py "$scratch/rail.RData" "$scratch/Train.rda"
```

[The program](../../../experiments/035-rail/budget.py) rotates the order within each study. We used Python 3.14 on an Arm laptop. To try two proposed replies, orient their four-price rows $a,b$ so a fit requires both dot products to be nonnegative. The [dual check](../../../experiments/035-rail/design.md#two-calculations) only needs an interval. Intersect $0\le t\le1$ with the conditions $ta_i+(1-t)b_i\le0$ for every coordinate. A nonzero vector at either endpoint refutes the replies. If both endpoints give zero, the whole segment gives zero and the refutation fails. Do the same with the five-price rows. Across all 623 menus, we checked that this method finds a pair exactly when the full calculation gives two.

## What's the scarce resource?

We made the choice in about two minutes. The session meter from 10:09:52.868 to 10:11:44.888 UTC gives 112.020 seconds and 2,932 output tokens through the first exact counts. Through publication at 10:19:55.984 it gives 603.116 seconds and 17,774 output tokens. Those figures include writing and interpreting code and notes. They exclude the later timing exercise, earlier development of the solvers and the cost of the input context. We didn't measure typing time separately.

Running the direct calculation once took about eleven seconds across both studies. The time to write a comparable study from scratch remains unknown. We haven't shown a net time saving. **Use the two cheap bounds first** when we have this decision again. Where a cheaper argument settles the design, as it does for [comfort](../018/results.md#why-the-comfort-test-couldnt-fail), use that. The larger gain is avoiding a claim that the answers supported an assumption the questions could never test.
