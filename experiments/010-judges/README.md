# Two judges and a missing total

A panel forecasts how two judges will vote on a proposal. Each judge has a 20% chance of voting against, a 10% chance of calling a draw and a 70% chance of voting for it. A vote scores −1, 0 or +1. The proposal loses if the mean is negative.

**Can the chance of losing exceed 8%?** The panel says the judges’ scores are uncorrelated. It says the same about the two yes-or-no answers to “Did this judge vote against?” Both statements can be true and the proposal can still lose 8.5% of the time.

These are invented forecasts. Nothing here estimates the behaviour of any actual judge.

## Three tables you can check by hand

Read each entry as a probability multiplied by 400. Rows give the first judge’s vote and columns the second judge’s. The three losing combinations are two votes against, against and draw, or draw and against. They occupy the top left corner.

| Forecast | First judge | Against | Draw | For |
| --- | --- | ---: | ---: | ---: |
| Many double draws | Against | **16** | **0** | 64 |
| | Draw | **0** | 36 | 4 |
| | For | 64 | 4 | 212 |
| Independent | Against | **16** | **8** | 56 |
| | Draw | **8** | 4 | 28 |
| | For | 56 | 28 | 196 |
| No double draws | Against | **16** | **9** | 55 |
| | Draw | **9** | 0 | 31 |
| | For | 55 | 31 | 194 |

Every table has the same totals along both edges. The expected mean score stays at +0.5. The chance of two votes against stays at 4%. The chance of losing moves from 4% to 8% to 8.5%.

Call the three diagonal cells AA, DD and FF. Write L for the total in the three losing cells. If the signed scores X and Y have zero covariance, the expected product of (1 − X) and (1 − Y) is 0.25. Multiplying by 400 and expanding the four contributing cells gives

```text
2L + DD + 2AA = 100.
```

If the two indicators for a vote against also have zero covariance, AA is 16. So **2L + DD = 68**. Four double draws per 400 is exactly the dividing line. FF works too. The individual forecasts give L = FF − DD − 160, so under both tests L + FF = 228.

Drop the second test and DD can mislead you. The rows `[0,24,56]`, `[24,4,12]` and `[56,12,212]` give four double draws and 48 losses. That is 12%.

## How the calculation enters the graph

[The solver](solve.py) finds the lowest and highest values under five sets of conditions. [The receipt](run.json) identifies the program, input and output by their exact bytes. A match establishes file identity. Anyone could write a new receipt for a bad result.

[The Rust check](verify.rs) reconstructs all 1,447,341 whole-number tables with those margins. It checks the conditions on each row, every endpoint and all 20 tables offered as evidence. One [test](../../tests/judges_bounds.rs) gives 32 as the maximum under both tests and supplies a genuine table that reaches 32. Even a fresh digest cannot get that answer through. Another table reaches 34.

[The graph](case.rs) records the calculation once. Each use requires the assumptions for that result. Withdraw the scoring rule and the expected score loses support. The chance of two votes against still follows from the individual forecasts and the indicator condition on the grid. Withdraw the calculation and both conclusions lose that route. The panel’s rules survive. The merits of the proposal stay open throughout.

The two columns of ranges in [the checks](CHECKS.md) describe separate events. Their extremes can occur in different tables. The ranges place no weight on any point inside them.

## Which question would settle it?

On the grid, 190 tables pass both tests. Of these, 153 fall at or below the 8% threshold and 37 above. Counting tables tells us nothing about the odds of either class.

The [planner](../../src/questions.rs) compares six questions about the forecast. The answers are exact and the costs are illustrative. With these costs, asking about DD wins. With a possible missing answer to every question, no bundle guarantees a decision. Removing or adding a condition can change the reply sets, so the example rejects reuse under a different view.

The grid matters here. A real forecast can give DD = 3 and L = 32.5 per 400. Neither class of integer tables offers 3 as a reply.

[The event check](events.py) asks a separate question about arbitrary real probabilities. For each of the 510 nonempty proper subsets of the nine cells, would knowing its exact probability always settle the 8% question?

| Assumptions beyond the individual forecasts | Events that settle it | Single cells that settle it |
| --- | ---: | --- |
| None | 12 | None |
| Uncorrelated scores | 12 | None |
| Uncorrelated votes against | 24 | None |
| Both tests | 124 | DD and FF |

The tally includes complements and direct ways of asking for the loss rate. A successful event changes in a fixed nonzero proportion to L. For each failure the program constructs a second table with the same event probability as the independent forecast and a higher loss rate. [The tests](test_judges.py) check both kinds of evidence. These claims concern exact forecasts. A finite sample of votes can leave both answers possible.

## The missing total

Open [the interactive example](index.html) from a local checkout in a modern browser. It scales the probabilities to 1,600 proposals so every count is a whole number. Try all six possible totals. [A test](test_exhibit.py) checks the figures against every possible overlap of the two lists of votes against.

Suppose a bulletin omits every case with a vote against. For the remaining outcomes DD, DF, FD and FF it reports proportions of 1, 7, 7 and 49 parts out of 64. It gives no total. The original individual forecasts still apply.

Let R be the amount released per 400. Counting each judge’s votes against gives R = 240 + AA. So R can range from 240 to 320. Substitution into L = FF − DD − 160 gives L = ¾R − 160. Two forecasts with the same bulletin can therefore have loss rates of **5% and 20%**. The lower example needs fractional entries on this scale.

Either correlation condition on its own fixes this bulletin’s answer at 8%. The indicator condition fixes AA. The score condition gives R = 900 / (2 + 2r − q), where r and q are the shares of FF and DD among released cases. An assumed relationship can stand in for a missing measurement.

Sometimes the proportions alone settle the question. A bulletin showing 0, 1, 1 and 4 parts out of 6 forces R to 240. The draw row has only 40 available and DF alone takes R/6. The proposal never loses in that example.

## The two proofs

[Judges.lean](../../proof/Judges.lean) proves the five pairs of sharp ranges over real probabilities. It also proves the identities and both bulletin examples. [The translator](prove.py) turns the actual JSON numbers into Lean statements and checks the supplied tables and bounds against those statements. The proof and the grid calculation are separate. The graph imports the grid check only.

[Threshold.lean](../../proof/Threshold.lean) proves a general fact about exact measurements. Suppose your models allow arbitrary mixtures, your target and readings are linear and the cutoff lies strictly between achievable values. If the readings always settle whether the target exceeds the cutoff, they determine its exact value.

Take two models with equal readings but different target values. Mix each with the same third model in the same proportion until the lower value lands exactly on the cutoff. The higher one is now above it. Their readings still match. The theorem spells out the property of mixtures the proof uses.

Three limits matter.

* On the six whole-number pairs with a in {0, 1} and b in {0, 1, 2}, a tells you whether 3a + b exceeds 2.5. It leaves b unknown.
* On the unit square, x + 2y tells you whether x + y is zero. The reading 1 fits both (1, 0) and (0, ½). Here zero is at the edge.
* A single yes-or-no reply about whether DD is below 4 can settle the decision without revealing DD. That reply loses the mixing property.

## Reproduce it

From the repository root, use Python 3.10 or later and Rust. The example requires no data download.

```sh
python3 -B experiments/010-judges/solve.py
python3 -B experiments/010-judges/events.py
python3 -B -m unittest discover -s experiments/010-judges
cargo run --locked --release --example judges_bounds
cargo run --locked --release --example judges_bounds -- --json
cargo test --locked --release --test computation --test judges_bounds
```

For the optional Lean checks, install Lean via elan and run `make proof-judges`. This uses the [pinned Mathlib project](../004-cyrus/lakefile.toml) and fetches its cache. The checks cover the mathematical statements and their numerical examples. They cannot tell us whether a particular panel meets any of the assumptions.
