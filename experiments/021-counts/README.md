# Which draft should the chair ask about first?

Four delegations can agree on a plan for monitoring a river. You can prove that from the numbers below. You can’t yet tell which plan they’ll accept.

The chair can ask one more question. Either of two drafts will do for the question. **Ask about the wrong draft and a single no can reveal everything one delegation was willing to accept.**

## Try it

Use the [54 drafts and meeting rules](../020-packages/packet.md) from the river exercise. The chair allows reservations. Breva, Corva and Dalen keep their positions. **Replace Arden’s entire statement** with the following counts. This is a different fictional negotiation.

Arden would let 25 drafts pass without a vote. Here’s how often each choice appears on that list.

| Subject | Counts |
| --- | --- |
| Independent audit | 8 require one, 9 say nothing, 8 ban it |
| Quarterly summary | 19 include it, 6 omit it |
| Joint review of that summary | 12 include it, 13 omit it |
| Voluntary peer review | 6 include it, 19 omit it |
| Filing deadline | 12 set Day 30, 1 sets Day 60, 12 set no deadline |

Both candidate drafts require a quarterly summary and set up voluntary peer review. Both say nothing about audits or deadlines. One includes **joint review**. The other leaves it out.

Which should you put to Arden? You need a draft all four will let pass. Whichever answer you get, you want to leave as many possibilities for the rest of Arden’s list as you can.

## Ask about the draft without joint review

“Would you let the draft with just the quarterly summary and voluntary peer review pass?”

If yes, offer it. If no, offer the draft that adds joint review.

| What Arden would let pass | Possible lists for Arden |
| --- | ---: |
| Only the draft with joint review | 8 |
| Only the draft without it | 1 |
| Either draft | 2 |
| Neither | 0 |

Asking about the first draft leaves ten possibilities on yes and **one** on no. Asking about the second leaves three on yes and eight on no.

Three is the best worst case. Take the single list where the draft without joint review is the only option. Whatever answer that list produces, the chair has to offer that draft. Only three lists allow it. This argument works even if the chair can ask a question with more than two answers.

The counts give no odds. Nor do three possible lists protect a particular confidence. A yes could reveal the very concession Arden wants to keep private. We also assumed a truthful answer. Silence leaves all eleven lists in play.

## Why there are eleven lists

Breva, Corva and Dalen will let just four texts through. Take the two candidates and allow Day 60 as well as no deadline.

Arden has 19 drafts without peer review. Only 18 such drafts set Day 30 or leave the deadline out. So Arden accepts all 18. Its one Day 60 draft also lacks peer review. That eliminates both Day 60 candidates.

Those 18 drafts already use up all six omissions of the quarterly summary. That leaves seven drafts with summaries. Six have peer review, split evenly between Day 30 and no deadline. The seventh is the Day 60 draft. Six of the seven have joint review.

**Case 1. The Day 60 draft leaves out joint review.** The six peer review drafts all have joint review. There are just six such drafts at the other two deadline settings. With those six in place, the audit counts force the Day 60 draft to say nothing about an audit. That gives one list.

**Case 2. The Day 60 draft includes joint review.** Pick one of the six peer review drafts from case 1 and drop joint review. You have to keep its deadline to preserve the totals.

The two drafts you changed must still have one silence on audits and whatever the chosen draft said about audits. For two of the six choices both were silent. For the other four, you can keep the audit language where it was or swap it between the two drafts. That gives 2 + 4 × 2 = 10 lists.

Only one of those changes removes the candidate with joint review. When it does, the replacement is exactly the candidate without it.

## If the chair can ask only for a count

Try “How many drafts would you let pass that leave out the audit, joint review and deadline?” Four drafts fit that description. The two without peer review are already among the 18. A third would have peer review without a summary, which the counts exclude. That leaves the draft we wanted to ask about. An answer of three means yes and two means no.

That count tells us exactly as much as the direct question. No single count specifying just one or two of the five choices guarantees a draft here. [What can counts tell us for arbitrary positions?](limits.md)

In either form we asked about letting a **whole draft** pass. Dalen would still vote against the summary on its own.

[What if Arden chooses the draft?](../023-calendar/methods.md#which-concession-matters) There we give the eleven lists equal weight and ask what the choice tells an observer about Arden’s other options.

## Check it

Run these from the repository root.

```sh
python3 -B experiments/021-counts/positions.py
python3 -B experiments/021-counts/limits.py
cargo run --locked --release --example chair
python3 -B -m unittest discover -s experiments/021-counts
make proof-counts
make proof-decisions
```

The [Rust example](../../examples/chair.rs) builds the eleven lists by the two cases above. The [Python check](positions.py) tries all ways to complete the 18 known drafts. The [tests](test_positions.py) compare the lists and the choices after each answer. They try all 2,048 ways a yes or no could divide the eleven lists.

The first [Lean proof](../../proof/Counts.lean) checks that the program lists every possibility allowed by the counts. The [second](../../proof/Decisions.lean) checks if the chair can guarantee an offer before asking, after asking about either draft and when silence is possible. Python translates the counts and checks the offer and reply tables. The proofs take those translations as given.

[The previous meeting](../020-packages/) · [Other experiments](../)
