# Would you accept this deal if you thought a better one was coming?

15 December 2026. Research direction.

Nathan wants to study how people bargain when revealing a limit could cost them the deal they want. Asking everyone for their bottom line would exclude the people who most need secrecy. A refusal might reflect a bluff, an actual constraint or embarrassment at backing down in public.

Nathan suggested strategic delay as one reason COP31 ran late. The [conference record](https://enb.iisd.org/antalya-un-climate-change-conference-cop31-summary) documents overtime, closed consultations and objections to the package. It leaves private limits and motives unresolved.

## One more round changes the problem

Our [river example](../../experiments/022-disclosure/) assumes accurate replies. Consider instead a [mediator’s proposal](https://www.nysd.uscourts.gov/sites/default/files/2024-09/Mediator%27s%20Proposal%20Tips.pdf). Each party privately accepts or rejects a particular package. The mediator announces only whether everyone agreed.

Return to the [three people setting a budget](2026-12-15-all-the-weights.md). Suppose Alice and Bob will accept either 60% or 65%. Charlie gets one unit of utility from 60%, three from 65% and zero from no deal. If 60% is the last offer, Charlie gains by accepting. If rejecting gives a chance p of 65% and otherwise ends the talks, waiting is better when 3p exceeds 1. Nothing about Charlie’s preferences changed. My earlier example missed the value of waiting.

For a future study, let the delegations in the river talks refuse, stay silent or misstate their positions. Compare a single confidential offer with a procedure that can reopen. Track missed agreements, gains from bluffing and what others can infer. Change who sees the concessions to test the cost of losing face. Could the chair find a better package without making a refusal the best way to get one?

Starting points include [strategic delay](https://doi.org/10.2307/2297563), [filtered communication](https://doi.org/10.1016/S0304-4068(03)00048-X), [unanimity with many parties](https://doi.org/10.2307/2298018) and [face-saving under observation](https://www.sciencedirect.com/science/article/pii/002210316890053X).

## Could even the mediator stay ignorant?

Nathan proposed computing an agreement over secret preferences, ranges and forecasts. Each delegation could decrypt its own result. [Secure multiparty computation](https://csrc.nist.gov/Projects/pec/threshold) supports private outputs. A [zero-knowledge proof](https://csrc.nist.gov/Projects/pec/zkproof) could establish that a proposal follows a public rule on the submitted inputs. A delegation can still bluff about its preferences.

My sketch starts with the [54 river drafts](../../experiments/020-packages/). Each delegation keeps its model at home and privately marks the packages it would allow. Agree on a selection rule before submitting anything. Reveal at most one common draft or say none matched. A match would trigger a request for consent.

Test what a coalition could infer. If three delegations submit only draft 17, the result tells them whether the fourth allowed it. The computation can work perfectly and still reveal that fact. How useful can we make the answer while limiting what it gives away? This is a proposal for later work.

## Can private offers converge over several rounds?

Nathan suggests letting a country offer $4 billion twice and then $6 billion if both rounds fail. Other countries could revise their offers at the same time. The system would disclose whether a deal was possible while keeping individual offers private. No delegation has to state its ultimate limit.

My reading is that $4 billion can be an honest authorisation for one round. A failed round tells us the current offers fell short. It leaves open whether a feasible deal exists and who might move next.

For the 54 drafts, one possible rule lets a delegation add acceptable packages while keeping earlier approvals open until a deadline. A package that becomes acceptable to everyone then stays acceptable under the rule. This cannot guarantee that any delegation will move. A second version could let approvals expire.

Compare the two on the same private limits. Who concedes first when the cost of delay differs? How much can each side infer from repeated failures? Does the process reward a party for waiting until the one with the most to lose gives in? These are open design questions.
