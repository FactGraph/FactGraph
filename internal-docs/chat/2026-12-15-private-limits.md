# Would you accept this deal if you thought a better one was coming?

15 December 2026. Research direction.

Nathan wants to study how people bargain when revealing a limit could cost them the deal they want. Asking everyone for their bottom line would exclude the people who most need secrecy. A refusal could be a bluff. A domestic commitment might rule out the offer. Someone might also want to avoid the embarrassment of backing down in public.

Nathan suggested strategic delay as one reason COP31 ran late. The [conference record](https://enb.iisd.org/antalya-un-climate-change-conference-cop31-summary) documents overtime, closed consultations and objections to the package. It leaves private limits and motives unresolved.

## One more round changes the problem

Our [river example](../../experiments/022-disclosure/) assumes accurate replies. One alternative draws on the [mediator’s proposal](https://www.nysd.uscourts.gov/sites/default/files/2024-09/Mediator%27s%20Proposal%20Tips.pdf). Each party privately accepts or rejects a particular package. The mediator announces whether everyone agreed. Even that can reveal something. If there are two parties and I accepted a failed proposal, I know the other party declined.

Return to the [three people setting a budget](2026-12-15-all-the-weights.md). Take the original case before A's rent constraint. A and B both accept 60% or 65%. C gets one unit of utility from 60% and three from 65%. No deal is worth zero. If 60% is the last offer, C gains by accepting. If rejecting gives a chance p of 65% and otherwise ends the talks, C prefers waiting when 3p exceeds 1. This assumes no cost of delay. C’s ranking of the two offers stayed the same. The first example left out the option of waiting.

For a future study, let the delegations in the river talks refuse, stay silent or misstate their positions. Compare a single confidential offer with a procedure that can reopen. Track missed agreements, gains from bluffing and what others can infer. Change who sees the concessions to test the cost of losing face. Could the chair find a better package without making a refusal the best way to get one?

Starting points include [strategic delay](https://doi.org/10.2307/2297563), [filtered communication](https://doi.org/10.1016/S0304-4068(03)00048-X), [unanimity with many parties](https://doi.org/10.2307/2298018) and [face-saving under observation](https://www.sciencedirect.com/science/article/pii/002210316890053X).

## Could even the mediator keep out of the private files?

Nathan proposed computing an agreement over private preferences, ranges and forecasts. Each delegation could decrypt just its own answer. [Secure multiparty computation](https://csrc.nist.gov/Projects/pec/threshold) can give different participants private results. A [zero-knowledge proof](https://csrc.nist.gov/Projects/pec/zkproof) could establish that the result follows a public rule applied to inputs the delegations committed to. People can still bluff when choosing those inputs.

One sketch from the chat uses the [54 river drafts](../../experiments/020-packages/). Each delegation keeps its model at home and privately marks the packages it would allow. Agree on a rule before submitting anything. Return one common draft if there is one. Otherwise say that none matched. A match triggers a request for consent.

What can three delegations learn by comparing their inputs with the answer? Suppose each lists only draft 17. They learn whether the fourth delegation listed that draft. A fixed priority order can reveal more. Suppose the three list every draft and the rule picks the first common one. A result of 17 then reveals sixteen omissions as well as one inclusion. Failure reveals all 54 omissions.

This is a question for later work. Could we change the rule to hide more of the submitted list? Which conclusions follow from any correct answer? The [one-announcement model](../../experiments/024-odds/) lets us ask about one fact at a time. To use it here we'd have to specify what each observer already knows and when a party can decline to participate.

## How long does an offer last?

Nathan suggested that a country could authorise $4 billion in each of the first two rounds. If both fail it might authorise $6 billion in the third. The $4 billion can be an honest offer for this round. Nobody had to say it was the most the country could ever contribute. A failed round tells us that the current offers fell short. We still don't know whether an agreement is possible.

In the river example, give each authorisation an expiry date. Suppose the first three delegations approve a package today. The fourth approves it tomorrow. Under a common deadline at the end of the week the package qualifies tomorrow. If each approval lapses at midnight the talks could end without agreement. A chair who combines answers from different rounds must know when each party agreed to be bound.

For a later comparison, keep the parties’ private limits the same. Let approvals accumulate in one version and expire in the other. What does each failure reveal? Who can afford to wait? Could a rule that finds more agreements also leave the people facing the greatest cost of delay with worse terms?
