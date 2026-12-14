# What can we promise before we see the reading?

The [two councils](README.md) want to promise that they'll build. They can wait for a meter reading to choose how to split the bill. They can't wait to decide whether to build.

Write down the offers. For each forecast, mark which ones **both councils** would accept. Each forecast is one possible state of the world. Both councils have a say in every state.

The [checker](../../src/decisions.rs) asks whether every possible reply leaves at least one offer with support in every remaining state. It gives three answers.

| Answer | What you learn |
| --- | --- |
| Covered | You can pick an offer for each reply. |
| Unresolved | There's a reply for which you can't yet justify a choice. At least one offer on each reply still has no veto. |
| Blocked | There's a reply after which every offer has a veto somewhere among the remaining states. |

On the river, let both towns insist on a gain. The meter covers the project if we let them pay half credits. It leaves them blocked if payments must be whole credits. Withhold the rule about gains altogether and we get Unresolved.

For that last case we can ask [what's missing](../../src/support.rs) for a particular offer. An open claim can mean a missing fact, a disputed definition or simply that nobody supplied a way to reach it. If the vetoes already block every choice, adding support while keeping the vetoes won't help. We'd need to change the menu, learn more about which state we're in or revisit a veto.

## Which groups need separating?

Suppose three forecasts allow {A, B}, {B, C} and {A, C}. Each pair of forecasts has a deal. We need the reading to rule out **at least one** of the three. Which one it rules out can depend on the reading.

Find the smallest groups that lack a common offer. Here “smallest” means removing any one state restores a common offer. These groups can differ in size.

* If every state in such a group can give the same reply, that reply defeats the guarantee. More states might also give that reply. Adding them can't restore the missing agreement.
* Conversely, take any reply that leaves no common offer. Keep removing states while the rest still lack a common offer. When you stop, you have one of the groups we looked for.

We do this twice. First we look for groups where no offer has everyone's support. Then we look for groups where every offer has a veto. The second list can have groups the first one missed.

| State | Offer A | Offer B |
| --- | --- | --- |
| 1 | Open | Refuted |
| 2 | Refuted | Supported |

State 1 on its own lacks a supported choice. It takes **both** states to veto every offer. A reading that distinguishes the two gets us from Blocked to Unresolved. It still can't tell us whether A is acceptable in state 1.

## What to put in the graph

* Use one claim per offer. Give it support when all the required parties accept. Support its opposite when someone vetoes. An offer with no declared opposite can never register a veto.
* Use one view per possible state. Start with [a comparison](../../src/support.rs) that has no active conflicts. The checker stops even on an unrelated conflict. A claim can otherwise look supported because a disputed step occurs further back in the argument.
* List every possible reply for each state. Include blanks if they can occur. If the answers to different questions constrain each other, supply their allowed combinations as one question. [Three reports with a shared error limit](../015-clocks/) are an example.

If you leave out a reply in one state but allow it in another, the checker can give you a false guarantee. The reply will look perfectly ordinary when it comes in. The same danger applies to leaving out a possible state. A reply that matches **no** state stops the process for review.

## Try the reports

From the repository root, run

```sh
cargo run --locked --release --example agreement -- --decisions
cargo run --locked --release --example clocks -- --decisions
cargo test --locked --release --test decisions
```

The first command prints 17 JSON reports. For each row of the [payment table](README.md#where-the-deal-breaks) it checks no reading, the meter, the assessment and the meter with a possible blank. Report 17 leaves the rule about gains open. Only building counts as success in these reports.

The second command prints four reports. The limit on wrong answers rises from zero to three. A report can be missing altogether. Even at zero errors the answer is Blocked because three blanks leave all four histories possible.

In Rust, call `decisions::check` on a comparison, a menu of claim names and a fixed list of questions. Pass no questions to see what all the states have in common. Call `after` with one label per question to see the choices for those replies. Indices start at zero.

* `gaps` and `vetoes` give the two lists of minimal groups. Each group's `separated_by` lists the questions that prevent a common answer. If it's empty, all those states can still give the same replies.
* `counterexample` gives one such combination when the guarantee fails. The [tests](../../tests/decisions.rs) replay the counterexample against every compatible state.
* `comparison_sha256` identifies the comparison. The report also includes the menu and the questions. A question with no digest of its own contains replies supplied by the caller. Recheck those when the model changes.

The Rust implementation visits all subsets of up to 16 states. It handles up to 20 questions without multiplying out the possible replies. The tests compare it with explicit replies for all 729 tables of three states and two offers. Each table is tested with 27 binary questions, first alone and then with a second question.

This is a small case of [decision region determination](https://proceedings.mlr.press/v33/javdani14.html). We check questions someone has already chosen. We assign no probabilities and make no claim about which tests would be best to buy.

## What the proof covers

Run `make proof-decisions` to check the 21 reports above and [four more for a chair choosing a draft](../021-counts/). The [Python check](prove_decisions.py) builds the table of offers and possible readings again from the net gains in credits and the four pairs of UTC times. It also checks which questions separate each group and replays each counterexample.

The [Lean proof](../../proof/Decisions.lean) uses a result about [missing files](../016-shared/). Write down the states where each offer fails. For the first test, an offer fails wherever it lacks support. For the second, it fails only where it has a veto.

An offer survives if we can rule out every state on its failure list. Think of each offer as a check that needs a list of files. A state left possible plays the part of a missing file. To defeat **every** offer, the remaining states must hit **every** list.

For each report, Lean checks that both lists of minimal groups are complete and that the verdict follows from the tables. It checks the translated numbers. It doesn't verify the translation, the Rust implementation of `after` or whether a real meter could produce an unlisted reading.
