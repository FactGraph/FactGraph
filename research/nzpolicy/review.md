# Does the midpoint describe current practice?

Grok's [first implementation](../../src/nzpolicy/contract.rs) prefers the answer closer to the scale midpoint when adjacent answers are close enough for clause 15. The [protocol](protocol.md) says to prefer the one closer to current policy. A survey can ask whether a programme should continue. If it already exists, agreeing that it should continue can be closer to current practice than a neutral answer.

Grok’s [review](../../src/nzpolicy/review.rs) records the original answer and a second calculation based on an observation of current policy. If they disagree, the review leaves the case unresolved. A missing baseline also blocks the comparison. The original protocol, input checks and decision rules remain unchanged. No policy data went into these tests.

For example, suppose both neutral and somewhat agree have support. The gap is 99 parts per million of annual GDP, just under the threshold of 100. Clause 15 is active.

| Case | Original rule | Proposed rule | Review result |
| --- | --- | --- | --- |
| Current practice matches the proposition | C | D | X |
| Current practice rejects the proposition | C | C | C |
| Current practice unknown | C | X | X |
| Quantity question with an observed current amount | C | C | C |

Here C is neutral on an agreement question and unchanged on a quantity question. D is somewhat agree or somewhat more. X means unresolved. The activity or cost of continuing a policy can itself change over time. These checks cannot establish that keeping a policy is safer or easier to reverse.

The first request for a review produced a progress message. A follow-up obtained the code. We limited imports used only by tests to the test build and ran the Rust formatter. An [independent test](../../tests/nzpolicy_review.rs) covers 64 possible sets of answers, three states of knowledge about current practice, five gaps and two settings of clause 15. Reversing the proposition and the description of practice should preserve the substance of the result. Repeating the same support in reverse order should have no effect.

```sh
cargo test --locked --lib --test nzpolicy_review
cargo run --locked --profile test --example nzpolicy
```

## What remains to check

This review has no connection to an actual policy score yet. In a later study run, retain the original reading alongside any proposed revision. Adopting a different rule requires a separately recorded version. A count of sensitivity tests cannot tell us whether the same test was repeated twice. Check the identities of the bounds and rival mechanisms against the registered list before relying on a robustness result.
