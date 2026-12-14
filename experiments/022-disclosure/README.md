# What can a count give away?

A delegation won’t hand over its list of acceptable drafts. It offers to answer one more question. The chair can ask either of these.

* How many drafts **with** voluntary peer review would you let pass?
* How many drafts **without** voluntary peer review would you let pass?

One answer leaves **8 possible lists**. The other leaves **179,640**.

If the chair knew the total, either answer would give away the other. The chair doesn’t know Arden’s total.

## What the chair already knows

We’re back at the [river talks](../020-packages/packet.md). There are 54 possible drafts. The chair allows reservations and keeps the blank draft. We use Arden’s original position here. The [previous experiment](../021-counts/) changed it.

Arden would let 12 drafts pass with a Day 30 deadline. It gives the same count for drafts with no deadline and for those without joint review. A draft can count towards two answers.

Of the 24 acceptable drafts in the first two answers, at most 12 can lack joint review. Only 12 drafts in those two groups have joint review. **Arden must accept all 12.** That uses up every acceptable draft without joint review as well. None of the Day 60 drafts without joint review can pass.

Assume the chair has no other information about Arden. Every list consistent with those counts is possible.

| Deadline | With joint review | Without joint review |
| --- | --- | --- |
| Day 30 | All 6 | Any 6 of 12 |
| No deadline | All 6 | Any 6 of 12 |
| Day 60 | Any subset of 6 | None of 12 |

That leaves 54,641,664 possible lists.

**Ask about drafts with peer review.** Arden says six. The chair already knows six such drafts that pass. Every other draft with peer review must fail. In each group of twelve the chair now knows which six to take. Only three Day 60 drafts can still go either way. That leaves eight lists.

**Ask instead about drafts without peer review.** Arden says eighteen. The chair can still find a list that says yes and a list that says no for each of the 30 uncertain drafts. Yet the number of possible lists falls by a factor of 304. The reply gives away something about how the choices fit together without settling a single extra choice. [Here’s the count.](methods.md#one-more-answer)

## How much do counts alone give away?

Suppose the chair starts from scratch. Each delegation can answer twelve questions like the ones above, one per possible value of each of the five clauses. Silence on an audit counts as a separate value from an audit ban. The thirteenth question asks for the total.

We took the replies from the four fictional positions in the packet. We then set the rules aside. A delegation can have **any** list that fits its replies. Can we choose a few replies that prove the four lists have a draft in common?

| Replies available | Fewest decisions revealed | Yes | No |
| ---: | ---: | ---: | ---: |
| 8 or fewer | No guarantee | | |
| 9 | 132 | 66 | 66 |
| 10 | 123 | 66 | 57 |
| 11 | 117 | 66 | 51 |

There are 216 decisions in all, one per delegation per draft. A decision is revealed if every possible list gives the same answer on that draft. The last two columns show one selection attaining the minimum in each row. A reader with other information could learn more from those answers.

We found **eight ways to do it in nine replies**. Each reveals at least fifteen more refusals than the eleven replies below. These are different sets of questions. Giving someone two more answers can’t take back anything they already know.

| Delegation | Which drafts to count | Replies in order |
| --- | --- | --- |
| Arden | Without joint review. Day 30. No deadline. | 12, 12, 12 |
| Breva | Silent on audits. Day 30. | 12, 0 |
| Corva | Audit required. Without joint review. With peer review. | 18, 18, 21 |
| Dalen | Audit required. Silent on audits. Without peer review. | 12, 12, 6 |

No selection that guarantees a common draft reveals fewer than 117 decisions. These eleven replies also leave the most combinations of four lists possible, about 45 times as many as the best nine. Another selection of **fifteen** replies gives away all four lists.

All three examples let the chair name the same draft. Keep the quarterly summary, joint review and voluntary peer review. Say nothing about audits or deadlines. Dalen would still vote against the summary on its own.

## Would you ask for counts?

If the chair has that draft in hand, four direct questions settle whether everyone would let it pass. Those answers reveal four decisions. Without other information the remaining 212 stay open.

Even if the chair chooses each question based on the replies so far, the limits hold. At the point of a guarantee the replies must form a sufficient set. That requires at least nine answers here. A chair who knows more at the outset may need fewer.

We chose the counts **after seeing the answers**. We haven’t shown how to pick the right questions in advance. We assume accurate replies and no outside knowledge about how a delegation chooses drafts. The lists carry no probabilities. A delegation may care more about keeping one particular concession quiet than about the number of lists left.

[How we checked the limits](methods.md) gives the proof and the distinction between guaranteeing a deal and being able to name it.

```sh
python3 -B experiments/022-disclosure/disclosure.py
python3 -B experiments/022-disclosure/disclosure.py --json
python3 -B -m unittest discover -s experiments/022-disclosure
make proof-disclosure
```
