# What happens when a recommendation changes direction?

15 December 2026. We tested the [graph code](../../src/nzpolicy/network.rs) on fictional transfers. The original three graph tests passed after a compiler fix. Two additional examples caught a fault.

Imagine a model recommends increasing a programme by 40%. We change one assumption and run the model again.

| Second recommendation | Did the direction hold? | Did the size category hold? |
| --- | --- | --- |
| Increase by 10% | Yes | No |
| Decrease by 40% | No | Yes |

The original graph answered yes to all four questions. It kept the letter for each trial and discarded the size of the move. Its check of the size category accepted both possible values of the same condition. Its direction check could accept a reversal whenever each trial had a definite answer.

The two tests use a benefit of x(2p − x) for a proposed move x. This equals p² − (x − p)², so a grid containing p reaches its maximum there. The original peak is +40%. Moving p to +10% should weaken the recommendation. Moving it to −40% leaves no stable direction for a large change. Both tests failed on the first graph implementation. The runner kept the move in the graph’s record of each trial and applied the existing calculation module’s sign and size tests. Both examples then passed. The protocol seal stayed the same.

## What else ran?

The calculator and graph come from Grok. The runner moved a Rust closure below the last competing borrow of the evidence set so the code could compile. The runner also wrote the two tests above and corrected the graph check. In the final run 48 library tests and two integration tests passed. The compiler warned about unused fields and a helper. The example command still checks the protocol alone.

The synthetic graph tests cover two cases that use a common observation. Withdrawing the report about the law leaves the estimated benefit supported but removes the basis for coding current practice. The tests also change a number, withdraw a computation record and break a single link. A change in a budget total can fail the accounting check without changing the policy result. Matching a sum alone cannot establish that the government could finance a package.

Run these commands from the repository root.

```sh
cargo test --locked --lib --test nzpolicy_review
python3 -B -m unittest discover -s research/nzpolicy -p test_expand.py
```

## First attempt at a policy case

The first policy response reached its output limit in a nested expression. It also contained an earlier JSON syntax error. We kept the draft and asked for the same work in a shorter notation. The [runner’s translator](expand.py) maps arithmetic in named fields to the Rust expression types. For example, multiplication by a sum becomes a multiplication node with an addition node as one input. It never executes the supplied text. Three tests check the translation and rejection of unsupported inputs.

These checks give us no policy result. We still need to check actual sources and interpretations, inspect the graph’s dependencies and compare the arithmetic with an independent replay. The two size tests cover ordinary percentage changes. Changes that replace a whole policy regime need their own checks.

| Archived reply | SHA-256 of response text |
| --- | --- |
| Graph module | `7fe678e73a09c78313ebf496dad8991319f205d33d3b2c88174b594bb2b15bd7` |
| Incomplete first case | `6d436499cd88299c616fb24982552935ae4dba2ac084c56b2309675745554039` |

## What if 10% replaces the entire policy?

A further test used the same +40% and +10% moves. This time any nonzero move replaced the policy. Under the [frozen rule](protocol.md), both count as major changes. Both implementations originally checked that condition for the central estimate and skipped it for the sensitivity trial. The test failed at `8827f27`.

The runner applied the existing regime test to each trial in both implementations. The new test passed alongside the two earlier ones. The final run passed 49 library tests and two integration tests. The distinction depends on a judgement in the case file. A researcher must still justify why a particular proposal would replace the policy.
