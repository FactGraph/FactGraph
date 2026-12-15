# The last edit looked harmless

An approval appears on the last version of a change. Which version did the reviewer approve? What happened in between? We asked those questions about the public record of [Gerrit Code Review](https://gerrit-review.googlesource.com/Documentation/config-labels.html), the system its developers use to review Gerrit itself.

On [change 439702](https://gerrit-review.googlesource.com/c/gerrit/+/439702), the last review message awarding a +2 was on patch set 12. A patch set is one revision of the proposed change. Here's what followed on 17 October 2024.

| UTC | Patch set | Gerrit's description of the step | What happened to the +2 |
| --- | ---: | --- | --- |
| 08:25:57 | 12 | Review | Awarded |
| 08:26:42 | 13 | `NO_CODE_CHANGE` | Copied |
| 08:35:01 | 14 | `REWORK` | Copied |
| 08:35:45 | 15 | `NO_CODE_CHANGE` | Copied |

Read the [upload records](https://gerrit.googlesource.com/gerrit/+log/refs/changes/02/439702/meta?format=JSON) from the review at `2e70253ba264` up to the last upload at `c5d20b717fd1`. The log runs newest first. Every upload shows `Copied-Label`. Set 12 had also inherited a vote from 11 before the new review.

Suppose you want a fresh vote after a rework. Checking only the last edit would let this one through. The step you need to see is 14. Gerrit lets a project choose its own [conditions for carrying a vote](https://gerrit-review.googlesource.com/Documentation/config-labels.html#label_copyCondition). We're asking what would qualify under **our** rule if the recorded activity stayed the same.

## Try changing the rule

Paste [this argument](439702.graph) into **Edit text** in the [FactGraph reader](https://factgraph.org/try/). Choose **Check argument**. The first claim says a vote qualifies. It starts out **Refuted** because set 14 calls for a new vote. The last step alone would accept the vote.

1. Set aside **Require a new vote after REWORK**. The first claim is open. Removing a requirement leaves us without a rule for rework.
2. Turn on **Carry through REWORK**. Now the vote qualifies.
3. Turn off **Set 14 is REWORK**. Without that part of the history we lose the reason to accept the whole path. The last step test still passes.

The claim about what Gerrit copied stands throughout. We can disagree about what to count and agree on what the system recorded.

## How often did this matter?

After the [first 50 changes](screen.md) we [wrote down a test](choice.md). We took another 100 from the same project. The lists didn't overlap. We start with the final list of +2 votes on each change. A change counts if at least one of its votes qualifies.

| Votes we accept | First 50, votes | Changes | Next 100, votes | Changes |
| --- | ---: | ---: | ---: | ---: |
| All listed | 54 | 50 | 109 | 99 |
| Review message on the final revision | 45 | 43 | 85 | 80 |
| Every later step allowed | 49 | 46 | 100 | 93 |
| Check only the last step | 50 | 46 | 102 | 95 |

We allowed `NO_CHANGE`, `NO_CODE_CHANGE` and `TRIVIAL_REBASE`. A vote on the final revision passes both step tests. A change with no listed +2 passes neither. One change in the second sample had none.

In the first sample the shortcut kept one extra vote on [444381](https://gerrit-review.googlesource.com/c/gerrit/+/444381). A second voter had already approved the final revision. In the second sample it kept two extra votes. Each was the only one on its change. One was 439702. On [437257](https://gerrit-review.googlesource.com/c/gerrit/+/437257), a rebase with a message update was followed by three `NO_CHANGE` steps. Adding that kind of rebase to our allowed set would save this vote.

## Would we use the date?

Our prediction held. In the second sample, 85 votes had dates later than the final upload. Their messages all named the final revision. The other 24 dates exactly matched the upload. All 24 had messages on earlier revisions. None was left open.

We'd still read the history. Gerrit lets someone [vote during upload](https://gerrit-review.googlesource.com/Documentation/user-upload.html#review_labels). An upload date alone can't tell us whether that happened. And the date comparison says nothing about an intervening rework.

We're keeping a [short record for one question](short.md) and stopping here. Gerrit already records what we needed. We found no reason to build a review tracker. These examples tell us nothing about who read the code carefully or how a change would have fared under a different policy.

[Check the data and formulas](sources.md) · [First prediction](README.md) · [How we chose this question](../../../internal-docs/collaboration.md)
