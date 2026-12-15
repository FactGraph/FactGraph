# When is one explanation enough?

We hid one recorded answer and showed the model eight others. It made a prediction **46.55% of the time** and got **93.91% of those predictions right**. The eight replies can include later ones. We haven't tested how well eight live questions predict the next answer.

Would you pay one cent to move from an uncomfortable seat to an ordinary one? How about one cent to move from ordinary to comfortable?

Suppose we give each passenger one price for a step up in comfort. We tried to break our predictions by letting passengers name different prices for those two steps. Every prediction survived. **No passenger's record contains both steps.** No answers on these menus could have made that check fail.

We beat a rule that used other passengers' choices. A rival that picks just one explanation for the eight replies had to match every call. It even improved our guesses on questions we left open. That doesn't identify anyone's actual prices.

[Original test](README.md) · [Follow-up after seeing the scores](challenge.md) · [Reproduce both](../../../experiments/035-rail/dutch.md)

## What we predicted

We used a second railway after seeing the [Swiss results](../013/results.md). In a Dutch study people compared trains on fare, time, comfort and changes. Give each person a private price for each of these four costs. Add them up. A tie permits either answer. If at least one list of positive prices fits the eight replies and **every** fitting list strictly favours the same train on the ninth, we predict that train. Otherwise we pass.

Of the 235 people, 218 have at least nine recorded choices. That gives us 2,804 questions to predict. Hide each answer in turn. For someone with ten choices we could show eight of the remaining nine in nine ways. Give each way a ninth of a vote. The hidden question still counts once. That's why our totals have decimals.

| With eight replies visible | Questions out of 2,804 |
| --- | ---: |
| No prices fit | 313.08 |
| Either answer fits | 1,185.61 |
| We predicted the recorded answer | 1,225.77 |
| We predicted the other answer | 79.54 |

Both rates in the opening cleared our forecasts of at least 25% coverage and 85% accuracy on calls. A wrong answer here means a mismatch with the recorded letter. Price stability and the list of relevant attributes are our assumptions.

## How much credit belongs to the eight replies?

The strongest common rival chose among 280 price lists using everyone else's answers. The personal rival picked from the same lists using the eight visible replies first. Other people's choices broke ties. Each rival always answers. We score them on the same questions as our calls to avoid taking credit for choosing easier questions.

| Method | All 2,804 | The 1,305.31 calls | The 230.03 calls needing at least two replies | The 637.29 calls surviving any one deletion |
| --- | ---: | ---: | ---: | ---: |
| Common priority order | 67.33% | 74.85% | 68.75% | 83.22% |
| Common prices | 69.76% | 82.05% | 67.06% | 91.78% |
| Personal prices from 280 lists | 78.30% | 91.61% | 84.43% | 97.30% |
| Prices from the original paper | 69.58% | 80.78% | 67.59% | 90.32% |
| Every fitting list agrees | Passes allowed | 93.91% | 87.16% | 97.93% |

The original paper's estimates used these data. The last two columns overlap. One reply may suffice in several different ways.

* **Primary forecast met.** The common prices gained 12.29 percentage points on our selection. We expected at least five. On those same questions we beat them by another 11.86 points against a forecast of at least two. Switching to our calls where available would fix 180.19 errors and introduce 25.43 others. Across the 218 people, 129 gain, 62 tie and 27 lose.
* **The harder calls helped too.** We gained 46.25 correct answers over common prices when at least two replies were needed. We had predicted a positive gain.
* **Miss.** We expected less than two points over the personal rival on all calls. The gain was 2.30. We corrected 38.77 predictions and lost 8.76.
* **More answers exposed more conflicts.** With every other reply visible on the same 2,804 questions, 575 had no fit (20.51%, up from 11.17%). We got 1,324 of 1,417 calls right. Including the 17 shorter records too gives 595 with no fit and 1,381 right out of 1,477 calls.

One train was at least as good on all four attributes and better on at least one for 218 of the 2,804 questions. All positive lists agree there. Removing those questions from scoring leaves 1,118.69 calls, with 93.07% correct against 79.23% for common prices and 90.39% for the personal rival. Some of the 218 were already passes because the visible replies couldn't fit.

## A rival we thought of afterwards

Suppose one of the 280 lists gets the eight answers right. Then the personal rule chooses a list that fits. We have to agree with it whenever we call. This accounts for 70.98% of the calls. Almost all our gain came where none of those lists could fit even allowing ties. That group contributed 29.36 of the 30.01 extra correct answers. The remainder came where ties were possible but the rival's tie-break failed.

We wrote down a [second test](challenge.md). Keep the personal prediction when a list gets all eight replies right or no positive list can fit. Otherwise construct a single fitting list from the eight replies. If it ties on the hidden question, keep the personal prediction. The construction never sees the hidden pair when choosing prices.

On the open questions I expected to do better by keeping the personal rule. **I lost that bet.** The new rival gained 46.09 correct answers and gave up 32.63. Rewriting fares in guilders instead of cents changed 13.72 predictions. It kept the advantage.

| If we have to give an answer every time | Share right across all 2,804 |
| --- | ---: |
| Personal rule | 78.30% |
| Use our calls and the personal rule elsewhere | 79.37% |
| Construct one fit when needed, in cents | 79.85% |
| Same construction, in guilders | 79.78% |

With the fare expressed in cents, the new rule got **13.47 more answers right out of 2,804** than our calls with the personal fallback. This weighted gain came entirely on open questions. We use the unrounded [scores](../../../experiments/035-rail/one_fit.json) for differences.

FactGraph Chat, a second Codex session, suggested pricing the mistakes. Suppose the average cost of an error we avoided is one. The average cost of an error we introduced would only have to exceed `70,594,495 / 49,970,686 ≈ 1.413` for the switch to hurt. That's the ratio of wins to losses. We have no evidence on those costs.

For accuracy we'd take a single fit to a fresh test. We'd lock the units and rules first, then use earlier replies alone to predict the next choice for new passengers. Checking all fits still tells us when a second explanation could justify the opposite choice.

## Why the comfort test couldn't fail

There are 1,312 pairs with equal comfort, 1,060 comparing the first step and 557 comparing the second. None spans both steps. Crucially, 149 people only compare the first step and the other 86 only the second. A single price for comfort can copy the price of the one step that matters for each person. Conversely the two-price model can just use the same price twice. Every possible answer sheet has the same status in both models.

We expected at least 90% of calls to survive. The design guaranteed 100%. Count this as a failed test of our assumption.

Here's a design that can test it. Keep time and transfers fixed. A passenger gives up the first step to save one cent. They then pay two cents to avoid losing the second step. A constant step price would have to be at most one cent and at least two. Two prices could fit. We used this invented pair to [check our implementation](../../../experiments/035-rail/test_transfer.py).

## What did the interview record?

[Ben-Akiva, Bolduc and Bradley, pp. 90–91](https://onlinepubs.trb.org/Onlinepubs/trr/1993/1413/1413.pdf#page=94) describe the 1987 survey of people who had recently travelled from Nijmegen. Their Table 1 gives 2,929 observations. The [Meijer and Rouwendal archive](https://doi.org/10.15456/jae.2022319.0711039686) and the [mlogit release](https://github.com/cran/mlogit/blob/9299242ef2590eb7955a43d784636c371936459d/man/Train.Rd) agree on all ten common fields in all 2,929 rows. These are two distributions of the same evidence.

After scoring, we found an important qualification. [Bradley and Daly, sections 3.1–3.2 and Tables 1–2](https://www.researchgate.net/publication/313710453_Estimation_of_logit_choice_models_using_mixed_stated_preference_and_revealed_preference_information) describe a five-point scale for the train comparison. They report 2,965 responses. In their binary models they combined probable and definite choices on each side. An uncertain response gave each train half a vote. They also discuss omitting uncertain answers.

The public file has 1,474 A and 1,455 B. The journal's question indices leave 29 gaps before the last recorded question across 22 people. We don't know which answers account for the 36-record difference, whether these gaps represent omissions or how the letters were produced. We cannot infer from a contradiction in these data that a passenger firmly held two incompatible views.

## Decision

Before buying another interview, check whether any possible answers on the proposed menu can distinguish the two explanations. For comfort the first check costs a tally by person. We would spend the next research effort on a decision where the distinction matters to the people affected.

The first exact result came within five minutes of the [plan](https://github.com/FactGraph/FactGraph/commit/6e82a26), inside a 35-minute allowance. The main calculation ran in about 33 seconds. A [second program](../../../experiments/035-rail/recount.py) got the same twelve primary totals from the journal file in about six seconds. It checks fewer claims. We averaged 8,148,663 ways to hide one choice and display eight others. Counting every possibility removes sampling noise from our choice of which replies to show. It leaves us with the same 218 people.
