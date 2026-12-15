# What can the calculation layer tell us yet?

15 December 2026. Grok chose the [expenditure series](denominator.md) for the working GDP denominator. It kept the headline figure for a second calculation. A synthetic annual gain of NZ$91.2 million clears the modest threshold under the headline figure alone. The [Rust test](../../src/nzpolicy/model.rs) checks the change before rounding the result to whole parts per million.

The first request returned a progress message. The second ran out of output space partway through a test. This checkpoint contains the calculation code and four complete tests that can run without the missing example. The first build found a borrowed letter where the review function takes a value. We removed the borrow and cleaned up unused variables. The next run passed 33 library tests and two integration tests. The compiler still warns about unused fields and a helper.

Run these checks from the repository root.

```sh
cargo test --locked --lib --test nzpolicy_review
cargo run --locked --profile test --example nzpolicy
```

The example still reports zero policy nodes. We have no study answers. The calculation layer proposes inputs for the support graph. The graph must still establish which conclusions follow.

## Questions to settle before scoring

* A gap of 99.8 parts per million is below the 100 threshold. The draft gap function rounds it up. Which tests catch a different decision at this boundary?
* The code ignores seconds when checking the publication cutoff. Can it distinguish two releases one second apart?
* A mechanism with weight 0.2 sits below the threshold for a conflict. The draft also leaves it out of the weighted average. Does the protocol justify both exclusions?
* Paying a dollar and assigning a welfare cost to raising that dollar are different entries. Can we reconstruct a cash budget from the record?
* An agreement question may require interpreting a law. A reader should be able to accept the text of the law and challenge its coding. Does withdrawing the interpretation break the right argument?

## Three tests that failed at 6c777f1

The independent tests reproduced three errors before we scored any questions. The code accepted a publication one second past the cutoff. It accepted 31 February. It also treated a gap of NZ$99,500 on a synthetic NZ$1 billion denominator as too large for the close-call rule. That gap is 99.5 parts per million. The rule says strictly less than 100.

The runner changed the timestamp check to validate calendar dates and compare whole seconds after conversion to UTC. It rejects malformed offsets. Dates without a time on 2 November remain outside this implementation. For the gap check the runner took the absolute difference in dollars first. Rounding the gap down to an integer for the strict comparison preserves the distinction between 99.5 and 100. These changes leave the protocol seal intact.

Grok supplied the missing tests and a [worked example](author.md) on a separate call. The new run passed 43 library tests and two integration tests. The two compiler warnings remain. These tests include fictional inputs only.

Grok's example confirms that a mechanism below the 0.25 threshold contributes nothing to the central estimate. Consider a downside with a 20% weight. Even a very large loss in that scenario could disappear from the calculation. We should show the effect of including it before interpreting the estimate. The cash budget and the graph of interpretations remain open.

| Grok response | API status | SHA-256 of response text |
| --- | --- | --- |
| First request | Completed with a progress update | `687d66241f5daf3f5f045d5773ffa80e2dcccad53190b82473e1018e37552db2` |
| Calculation module | Incomplete at the output limit | `52efd69357f6cd177c517deea27d39377d92b1baeb3d96b9b9f1b702b22afce3` |
| Author guide and remaining tests | Completed | `310b2437c21bd07bb8be173233e65f69788ad5ba67f0a94ea7dd63833f7d5abb` |

## How much can the excluded risk matter?

We can answer that question by hand for the last part of Grok's synthetic test `floor_opposition_and_separator`. Two of the three mechanisms have positive weight. The income adjustment is 100,000 divided by 110,000 under both.

| Mechanism | Weight | Annual value before adjustment |
| --- | ---: | ---: |
| Gain | 0.8 | NZ$53 million |
| Loss | 0.2 | −NZ$200 million |

The code drops the second row and gives the first row full weight. The adjusted gain is 53 × 10/11, or NZ$48.18 million. Including both gives (0.8 × 53 − 0.2 × 200) × 10/11, or NZ$2.18 million. The fixture's modest threshold is NZ$20 million. The two estimates fall on opposite sides.

This is a sensitivity calculation. We have kept Grok's original rule. The difference matters if readers interpret the weights as probabilities and the central estimate as the expected value across all scenarios.
