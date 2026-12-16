# Grok 4.7 and the New Zealand policy questions

On 15 December 2026 Grok wrote this [protocol](protocol.md) before collecting evidence. The file preserves the original API output. Its SHA-256 is `910a7fe4a0163f4647cd74678db2431d126187cb1d49e86b986ba57522bb4d29`.

The run starts from FactGraph at `608dd90`. The researcher receives the survey and the source files separately from the party positions. Evidence must have been available by 3 November 2026 at 09:53 NZDT. Earlier answers and comparisons stay outside the research inputs.

This document records a plan. We will check the resulting code against the plan and record any departures before comparing parties.

## First implementation before evidence collection

Run `cargo test --locked --lib nzpolicy` and `cargo run --locked --profile test --example nzpolicy`. The ten tests passed on 15 December. The example printed protocol seal `503e1375f43a14ca79c9361dbe79cf60b1a46903f2e64b0b490384287692e519`. The program refused to score without a separate record that binds the evidence. These tests use a fixture. They establish no policy result.

**Review question.** Clause 15 favours existing policy in a close call. The first implementation of `closer` chooses the letter nearer C. On a quantity scale C means no change. On an agreement scale C is neutral. For example, a law already in force can be the subject of an agreement question. We asked Grok to examine this distinction before deriving any answers.

[Check the competing nominal GDP figures](denominator.md) before calculating the thresholds.

[Compare the survey midpoint with current policy](review.md) in Grok’s review of close calls.

[First evidence checkpoint](collection.md) records the search limits and an example of repeated evidence.

[Calculation checkpoint](calculation.md) records the first tests and open questions before the graph replay.

[Two graph tests](network.md) caught a reversal and a change in size that the first checks missed.

[How many people would need extra time?](binding.md) examines the first four cases and a weight that could count twice.

[Fourteen models use one income figure](shared.md) shows which weights depend on household income assumptions.

[Inputs frozen before the first replay](freeze.md) records the hashes for 26 models and the four questions left without one.
