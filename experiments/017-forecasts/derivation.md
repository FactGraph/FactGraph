# Which forecasts fit?

The [depot example](README.md) is a small instance of probabilistic satisfiability. Assign nonnegative weights to the possible stories, then check whether each event gets the claimed probability. [Hansen, Jaumard, Douanya Nguetsé and Poggi de Aragão, section 2](https://ijcai.org/proceedings/1995/0239.pdf#page=2) describe the method and the related problem of finding sharp bounds.

We use percentages throughout. Each percentage describes a belief about the same incident.

| Symbol | Chance of this event |
| --- | --- |
| *t* | The gate clock used UTC |
| *p* | The van came first |
| *z* | All three papers misquoted the guard |
| *m* | At least one paper quoted faithfully and at least one didn’t |

## The whole region

A forecast exists exactly when all four lines hold.

```text
0 ≤ z ≤ 10               t ≥ 0
60 − z ≤ p ≤ 100
70 ≤ t + p ≤ 130
(30 − 3z)/2 ≤ m ≤ 30 − 3z
```

Each paper fails 10% of the time. Even if all three fail together whenever possible, that gives at most 10% for *z*. The guard can be reliable without a faithful quote in at most *z* percent of cases. In every other case where the guard is reliable the van came first.

Whenever the log is good, exactly one of “UTC” and “van first” holds. In the remaining 30% of cases, anywhere from zero to two of them can hold. That gives the bounds on their sum.

Count missed quotes per hundred cases. There are 30 in total. The cases where all three fail account for 3*z*. Each mixed case accounts for one or two more.

Combining the bounds gives *t* ≤ 80. At a fixed *t* from 0 to 80, *p* ranges from max(50, 70 − *t*) to min(100, 130 − *t*). The largest possible *m* is min(30, 3(80 − *t*)). The smallest is zero if we can choose *z* freely. This requires *z* = 10, so every time a paper fails all three fail. Holding *z* at 9 fixes the range for *m* at 1.5 to 3.

### Building a forecast

Pick any allowed *t*, *p* and *z*. Use a uniform point on a strip of length 100.

1. Put “van first” on the leftmost *p* units. Put UTC on the rightmost *t* units.
2. Put good logs where exactly one of these holds. The available length is min(*p* + *t*, 200 − *p* − *t*). Fill 70 units from the two ends.
3. Put three failed quotes on the rightmost *z* units. Give each paper a separate stretch of length 10 − *z* where only that paper fails. All three pass elsewhere.
4. Put reliable guard accounts on the leftmost 60 − *z* units and the rightmost *z* units. Whenever a faithful quote meets a reliable guard, the van came first.

This gives the largest *m*. For the smallest, replace each mixed stretch. For half its length let every paper pass. Split the rest equally between the three ways exactly one paper can pass. The total failure rate of each paper is unchanged. Both versions have at least one faithful quote throughout the stretch. Mix the two forecasts in any proportions to fill the interval for *m*.

[forecast.py](forecast.py) uses integer ticks for the strip. [Lean](../../proof/Forecasts.lean) takes another route. At *z* = 0 and *z* = 10 it checks explicit tables at the five corners of each region in (*t*, *p*). It interpolates between those tables and then redistributes the mixed rows. The theorem `joint` gives all four lines in both directions.

## What if the estimates don’t move much?

Choose a paper. In the UTC cases, it can’t pass alongside a reliable guard and a good log. The three rates must fall by at least 20 points in total. If each rate can change by at most *e* points in either clock setting, any positive *t* requires 3*e* ≥ 20.

The sum of the local rates must rise enough to compensate. The paper can rise by at most 10 points before reaching 100%. The guard can rise by 40 and the log by 30. Write

```text
S = min(e,10) + min(e,40) + min(e,30).
```

The local share can absorb at most S × (100 − *t*). The UTC share needs at least 20 × *t*. So if *e* ≥ 20/3 the greatest possible *t* is **100S/(20 + S)**.

To attain it, let the papers succeed and fail together. Make the three failure categories disjoint in each setting. In UTC start each category at its original failure rate. Divide the extra 20 points in proportion to each category’s contribution to S. All the UTC cases now belong to exactly one failure category. Lower each local failure rate by the corresponding share times *t*/(100 − *t*). Each rate stays in bounds. Leave the remaining local cases free of failures. In UTC the van comes first exactly when the log fails. On local time the van always comes first in this construction.

When *e* ≥ 10 and *t* reaches its limit, the papers **must** agree on fidelity. The local rates have to use every point of room. Every paper passes on local time. In UTC the three rates for each paper, guard and log add up to exactly 200%. Each paper fails exactly when the guard and log both pass. This explains why just a ten-point tolerance can force agreement at *t* = 60.

The Lean theorems `conditional`, `jump` and `at_limit` cover these claims. They use weights scaled by 100 so we never need a conditional rate on an event with zero probability.

## Which independence?

| Added assumption | Greatest *t* | Why |
| --- | ---: | --- |
| None | 80% | All quote failures can coincide |
| Every pair of papers passes independently | 71% | Two papers fail together 1% of the time, so *z* ≤ 1 |
| All three papers pass independently | 70.1% | *z* = 0.1 |
| The five accuracy flags are jointly independent | 58.042% | At least one faithful report meets both a reliable guard and a good log in 0.999 × 0.6 × 0.7 of cases |
| UTC is independent of the Wire, of the guard and of the log separately | 0% | Given UTC the three rates would still sum to 220% |

In the middle three rows the clock setting may depend on the flags. The last row is a separate assumption. It needs only the three individual independence conditions.

For the pairwise case use the strip with *z* = 1. Each pair fails together only in the 1% where all fail. For three independent papers subdivide the rest of the strip according to their product probabilities. For five independent flags, put the clock on UTC whenever the guard route and log don’t both pass. [The Python calculation](forecast.py) gives all three forecasts. These comparisons use exact arithmetic in Python and separate numerical checks in SciPy.

## If you start at 90% for UTC

Each paper gives one impossible conjunction. A faithful report, a reliable guard, a good log and UTC cannot all hold. Their rates must sum to at most 300%. They add up to 310%.

You can cut ten points from the clock estimate, the guard or the log. If you want to change just the papers, all three have to lose ten points apiece. These four choices are minimal in the sense that no proper subset will do. Each matches one [repair](../../src/support.rs) for the graph’s UTC conflict. Dropping a leaf from an argument and changing a probability have different meanings. [The tests](test_forecast.py) verify the probability changes by constructing forecasts.

Distributed changes work too. Five points off the guard plus five off the log does it. So does six off the guard plus four off each paper. Which change costs least depends on what you value.

Checking each conflict separately happens to give the right clock limit here because the three papers may fail together. Under independent quotes the same check still allows 80%. The actual limit is 70.1%. Even without independence, three mutually exclusive events at 40% each pass every pair check. Together they demand 120%.

## If the estimates were rounded

Allow each accuracy estimate to move by half a point. The four rates in any one of the three impossible conjunctions now require *t* ≤ 81.5. At the lower ends of all five estimates the strip construction reaches 81.5. At *t* = 80 it allows 4.5% mixed reports. The three failure rates now sum to 31.5%, and at least 9% of cases must have all three fail. That leaves 4.5 points. The half point is a sensitivity test. We don’t know the precision of anyone’s real estimates.

The [numerical cross-check](independent.py) uses only the 75 exported stories and the five credences as input. The uniqueness check at 80% first tries to put any weight outside the four displayed rows. It then checks that the constraints on those rows have full rank. The argument in the [opening example](README.md) explains why.
