# Can a small choice tell us what to do for a billion people?

Would you spare one person an hour of agony or give a billion different people a moment of mild pleasure each?

[Nathan raised a complication](../../internal-docs/chat/2026-12-15-objective-values.md#what-does-empathy-change). Knowing about someone else's pain can itself hurt. For our thought experiment suppose all other effects are the same on both sides. We don't know how Nathan would answer that version.

Suppose you choose relief. Someone concludes that you would choose relief over **any** number of people getting a moment of pleasure each.

They've gone too far. You might have chosen differently at two billion. The harder question is how much they could learn by asking about other benefits in between.

## Try two questions

Call relief H and one moment of pleasure L. Imagine a third benefit X. Each item goes to a separate person.

* Would you prefer one X to one H?
* Would you prefer two Ls to one X?

Two yeses put H below two Ls **if** the values are positive and add up the same way every time. Those answers would clash with the choice of relief over a billion Ls. You could reconsider a reply. You could also reject the arithmetic. For instance, the value of another moment might depend on how many people already got one.

Even a chain of comparisons can be hard to interpret. Suppose an investigator can put at most two benefits on either side of a question. The investigator has 29 replies about small groups. The choice at a billion is separate. How much can those 29 replies imply about the value of H in units of L?

| What the small replies allow | What follows under the additive model |
| --- | --- |
| No fit | The model and the replies already disagree. |
| Some fits and a finite upper limit | The limit is at most 536,870,912. Every fit favours the billion. If you picked relief, none fits all your replies. |
| Fits with no upper limit | Some finite values pick H at a billion. A rule that gives H absolute priority over L fits too. |

An investigator who finds a fit above 536,870,912 can stop looking for a finite ceiling in those 29 replies. The result holds however they picked the questions. They can mix several types of benefit on either side and reuse earlier types.

With 30 replies and 31 types there's a counterexample to that stopping rule. Tie one H with two of the next type, one of those with two of the next, and so on down to L. This pins the value of H at 1,073,741,824 Ls. Relief still wins at a billion. It loses at two billion.

## Could a clever interview settle it?

Let the next question depend on every earlier answer and allow questions of any finite size. Even then, an interviewer who finishes almost surely [can't reliably distinguish absolute priority from every finite value](interview.md). A single choice can rule out absolute priority. Confirming it is harder.

## General result

For $m$ replies on $n$ types with at most $k$ items per side, the sharp ceiling when there is a finite bound is $k^{\min(m,n-1)}$. An exact tie counts as one reply. “I'm unsure” doesn't imply a tie. A separate statement of a universal principle would give the investigator another kind of evidence.

Read the [proof](argument.md) or [check it in Lean](../../proof/Priority.lean) with `make proof-priority` at the repository root. `priority` builds a first set of weights for absolute priority. `unbounded_iff` checks the stopping rule. `sharp` checks the chain. The proof takes the descriptions of the benefits and the rule for adding them as given. It can't decide whether anyone should accept them.

## Which replies would you have to reconsider?

Ask for a [short calculation proving a particular ceiling](short.md). [Lean checks](../../proof/Certificate.lean) that one exists whenever the replies fit and there is a finite ceiling. A reader can also [check the values in whole numbers](lists.md). In [one example](five.md), six invented replies give us four ways to reach the same conclusion. A single answer matters to all four. [Try taking it back](https://factgraph.org/try/?case=five) and check the sum behind each remaining argument.

## Where the question came from

[The original conversation](../../internal-docs/chat/2026-12-15-objective-values.md#what-could-lean-settle) distinguished a billion from any number. We invented the small comparisons.

The idea of using intermediate cases has a long history. [Pummer's discussion of spectrum arguments](https://www.theronpummer.com/wp-content/uploads/2017/05/Pummer-Spectrum-Arguments-and-Hypersensitivity-May-2017-Philosophical-Studies.pdf) starts with exchanges between intensity and duration. [Chambers, Echenique and Shmaya](https://eml.berkeley.edu/~fechenique/published/uncaf_aer.pdf#page=3) explain why a finite record of lexicographic choices can look like ordinary utility maximisation. Our question imposes additivity and limits the size of each comparison. We ask how large a ratio the record could allow while still imposing a finite ceiling.

[Round ten](../../research/rounds/010/) records the prediction and our attempts to break it.
