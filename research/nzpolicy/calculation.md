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
