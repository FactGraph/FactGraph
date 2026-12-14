# Would the clock change your mind about the guard?

Three papers quote a guard who says a van arrived before the alarm. The gate log reads 21:04. The alarm went off at 21:30 local time.

If the gate clock kept local time, the log puts the van **26 minutes before** the alarm. If it kept UTC, the van arrived **34 minutes after**. Local time was one hour ahead of UTC.

Here are five invented estimates for this incident.

| What you believe | Chance |
| --- | ---: |
| The Wire quoted the guard faithfully | 90% |
| The Herald quoted the guard faithfully | 90% |
| The Courier quoted the guard faithfully | 90% |
| You can rely on the guard’s account | 60% |
| The log records this van and the clock worked | 70% |

You give UTC an 80% chance. Treat the estimates as exact and assume that passing checks guarantee a true conclusion. Then someone checks the clock and tells you it was set to local time.

**Your forecast now puts the guard at 100%.** All three papers and the log reach 100% too. Are you happy with that? If it seems absurd, there’s a reason to revisit your numbers before anyone checks the clock.

Open [the interactive version](index.html) from a local checkout. Try moving the clock estimate from 79% to 81%.

## Where the other 20% went

Take one paper. It has a 10% chance of misquoting the guard. The guard might be unreliable (40%) or the log might fail (30%). Even if those failures never overlap, together they account for only 80%.

That leaves at least 20% where the paper, guard and log all pass. The clock has to be on local time in every one of those cases. The guard puts the van first and a good log must agree.

You’ve allowed exactly 20% for local time. That uses it all. Try the same argument with each of the other papers.

What about UTC? Here’s the only way to distribute the weight at 80%.

| Clock | Faithful papers | Reliable guard | Good log | First | Chance |
| --- | --- | --- | --- | --- | ---: |
| Local | All | Yes | Yes | Van | 20% |
| UTC | All | Yes | No | Van | 30% |
| UTC | All | No | Yes | Alarm | 40% |
| UTC | None | Yes | Yes | Alarm | 10% |

For any one paper the three failure events have to be disjoint to cover all 80%. The same guard and log appear in every calculation. Each paper has to fail in exactly the cases they leave uncovered. Nothing here tells us whether the newspapers copied one another.

## Move one number

At 79% for UTC there’s room for the papers to differ. In the table above, reduce the first row from 20% to 18% and the last from 10% to 9%. Add three local rows worth 1% each. In each one a different paper misquotes the guard. The other two papers, guard and log pass. The van arrives first. All five starting estimates still hold.

| Chance of UTC | Possible chance the van was first | Largest chance that some papers quote faithfully and others don’t |
| ---: | ---: | ---: |
| 0% | 70% to 100% | 30% |
| 60% | 50% to 70% | 30% |
| 75% | 50% to 55% | 15% |
| 79% | 50% to 51% | 3% |
| 80% | 50% | 0% |
| 81% | No forecast fits | |

If you allow 21% for local time, at least 20 of those 21 points still need a reliable guard. Learn that the clock kept local time and you’d give the guard **at least 20/21**, just over 95%. That’s a large change from 60%. We can ask about the size of the change directly.

## How far would you move?

Suppose you’d revise each of the five estimates by at most ten percentage points on learning the setting. This applies whichever setting you find. Now you can give UTC at most **60%**. At that limit the papers stand or fall together again.

| Most you’d move any estimate | Highest chance you can give UTC |
| ---: | ---: |
| 6 points | 0% |
| 6⅔ points | 50% |
| 10 points | 60% |
| 20 points | 5/7 (about 71.43%) |
| 30 points | 7/9 (about 77.78%) |
| 40 points | 80% |

Why the jump? Inside UTC, at most two of the paper, guard and log can pass. Their starting rates add up to 220%. They have to come down to 200% or less between them. Three changes of six points can’t get there. Three changes of 6⅔ can.

## What we assumed

All five rates describe one incident given the same background information. We give both clock settings a place in that forecast. The papers agree on the order but could be paraphrasing different remarks. We allow any dependence unless we say otherwise.

A reliable guard plus any faithful report means the van came first. A good log puts the van first on local time and the alarm first on UTC. A failed check alone tells us nothing about the order. We trust the alarm time and rule out ties.

These are stronger conditions than the [original graph](../../examples/witness.rs) imposes. Ask it to assume independent observations and fix the clock to UTC. It puts the chance of active support for the van first at 59.94% and for the alarm first at 70%. Both routes can have support at once. The two orders can’t both be true.

The figures are exact here. Lower the guard and log estimates by just half a point each and **81% for UTC becomes possible**. A clash between estimates can tell you to look at their precision. It can’t tell you which one to change.

## Check the calculations

[The calculation](derivation.md) covers the full range, independence, repairs and rounding.

From the repository root, using the default Cargo target directory, run

```sh
cargo run --locked --release --example forecasts
python3 -B experiments/017-forecasts/forecast.py
python3 -B -m unittest discover -s experiments/017-forecasts
make proof-forecasts
```

The [Rust example](../../examples/forecasts.rs) asks the graph which conclusions have support. The [Python tests](test_forecast.py) compare all 128 stories. For the clock, arrival order and chance all three papers misquote, they try 112,211 combinations in whole percentages. The script builds a forecast for 25,751 and rejects the other 86,460.

The [Lean proof](../../proof/Forecasts.lean) covers real probabilities. It checks both the bounds and that forecasts can attain them. The [bridge](prove.py) checks Lean’s rule against the compiled example’s list of 75 possible stories. Pass `--emit` to inspect the statements without running Lean. The proof makes no claim about the actual reliability of any source.

`make verify` also runs [a numerical check](independent.py) that assigns weights to the Rust stories using SciPy. The analytical and numerical checks use the same statement of the problem.
