# The strongest reasons can point to the wrong answer

15 December 2026. [Experiment 035](../../../experiments/035-rail/) · [First plan](README.md) · [Second comparison](rival.md)

The next time we think we can save somebody a question, we should find a way to check the answer we were about to supply for them. We predicted 1,345 train choices correctly and 121 incorrectly. **27 wrong answers** stood up to the loss of any one piece of evidence we used.

## What we know about the choices

[Apollo's file description](https://raw.githubusercontent.com/cran/apollo/82ef716d8b0467efb2a87e24df119456ab8518a5/man/apollo_swissRouteChoiceData.Rd) says 388 people took part. We found 388 groups of nine pairs. All 3,492 choices were present. Each choice was 1 or 2. All eight route attributes per pair were whole numbers. The identifier lets us group each person's answers. Personal characteristics played no part.

[Axhausen and colleagues](https://www.research-collection.ethz.ch/server/api/core/bitstreams/e1322d26-9a12-40ff-a801-70905ae50329/content#page=9) report several surveys. Their Table 3 gives 3,501 rail route choices by rail users and 2,061 by car users. [Danaf and colleagues, section 5](https://pure.tudelft.nl/ws/portalfiles/portal/103201580/1_s2.0_S1755534519300934_main.pdf#page=14) describe the 388 sets of nine in Apollo. We don't know how to map the release back to Table 3. We can't infer from the difference of nine that one person was left out. Where we wrote “left” in the first plan, we use the first alternative in the file.

The file records stated choices. We have no record of ticket purchases. The file can't tell us if a person felt indifferent. We allowed a tie on any question. We also tried requiring a clear preference on the eight visible questions.

## The first bets

* We expected at least 350 extra predictions from combining two or more replies. **We got 227**, across 151 people's records.
* We expected to get over 80% of those right. **We got 191 right and 36 wrong**, or 84.1% right. The errors came from 13 people.
* We expected at least one mistake to survive every single deletion. **27 did**. Each was on a different person's record.

| Fewest visible answers sufficient to force a choice | Right | Wrong | Right as a share of calls |
| --- | ---: | ---: | ---: |
| None | 0 | 0 | No calls |
| One | 1,154 | 85 | 93.1% |
| Two | 151 | 24 | 86.3% |
| Three | 40 | 12 | 76.9% |

[Three always suffice](../../../experiments/035-rail/method.md) with four positive prices. The calculation still checks all eight for compatibility before making a call. A contradiction in the eight means we decline even when one answer alone seems decisive.

| Rule | Right | Wrong | Either answer fits | Eight don't fit |
| --- | ---: | ---: | ---: | ---: |
| Ties allowed | 1,345 | 121 | 1,454 | 572 |
| Strict on the eight | 1,382 | 148 | 1,309 | 653 |
| Place first choices at random, ties allowed | 211.85 | 181.62 | 188.76 | 2,909.77 |

The last row averages over all placements of each person's first choices among their nine pairs. It keeps each person's tendency to pick the first option. It breaks the link to the journey. Among predictions requiring at least two replies, this control averaged 44.36 right and 41.33 wrong. Dividing expected hits by expected calls gives 51.8% there and 53.8% overall. The contrast with the observed answers tells us little about whether we need a different rule for each passenger.

## Count people before interpreting errors

All nine answers fit on 311 sheets. Those sheets account for **all** 1,345 right predictions and **all** 1,454 open cases. The other 77 sheets account for every wrong prediction and every failure to fit the visible eight. This split has to happen. If the whole sheet fits, the hidden answer must be possible. If it doesn't, the hidden answer is impossible given the other eight.

| Number of different answers whose removal would restore a fit | 0 | 1 | 2 | 3 | 4 |
| --- | ---: | ---: | ---: | ---: | ---: |
| People among the 77 | 9 | 27 | 32 | 6 | 3 |

That gives $27+2(32)+3(6)+4(3)=121$ wrong predictions. With exactly one possible repair, the prediction at that spot will survive removing any other answer. [The proof](../../../proof/Hidden.lean) explains why. A repair restores agreement with the model. We can't say the passenger made a mistake.

The single deletion test kept 739 right and 27 wrong predictions. That makes 96.5% right on 21.9% of the questions. Compared with using all 1,466 predictions, it sets aside 606 correct answers and 94 errors. Suppose a right prediction earns one point, a wrong one costs $c$ points and passing earns zero. Between these two rules, the stricter test wins here for $c>606/94$, about 6.45. We chose those units to show the trade-off. The survey gives us no price for getting somebody else's answer wrong.

## Did we just pick easy questions?

A second reader suggested this after the first count. We wrote [two follow-up bets](rival.md) before comparing disagreements. For each person we used the other 387 people to choose a common rule. One rule orders the four attributes by priority. The other chooses from 280 lists of prices. Both break ties as specified in the plan.

| Choices scored | Count | Right from eight answers | Right from common order | Right from common prices |
| --- | ---: | ---: | ---: | ---: |
| All | 3,492 | 1,345 with 2,026 passes | 2,726 | 2,762 |
| We predicted | 1,466 | 1,345 | 1,274 | 1,283 |
| Needed at least two answers | 227 | 191 | 173 | 175 |
| Survived any single deletion | 766 | 739 | 711 | 716 |

The last two rows are overlapping parts of the second. The order rule went from 78.1% to 86.9% just by taking the questions where we predicted. Common prices went from 79.1% to 87.5%. Both gains exceeded our bet of five percentage points. **Which questions we answered mattered.**

We still won more than half the disagreements against each rule on that subset. Here is the full comparison. A person is ahead if the individual method scored more hits on their questions in that row. The people columns include only those with at least one prediction in the row.

| Rival and subset | Individual alone right | Rival alone right | People ahead | Level | Behind |
| --- | ---: | ---: | ---: | ---: | ---: |
| Order, all predictions | 120 | 49 | 74 | 262 | 43 |
| Prices, all predictions | 106 | 44 | 62 | 280 | 37 |
| Order, needed two or more | 36 | 18 | 31 | 108 | 12 |
| Prices, needed two or more | 35 | 19 | 28 | 111 | 12 |
| Order, survived deletion | 37 | 9 | 26 | 289 | 9 |
| Prices, survived deletion | 29 | 6 | 23 | 295 | 6 |

The two simpler rules that prompted the follow-up can leave ties open. The changes-then-interval rule got 2,536 right, 658 wrong and left 298 open. Its 79.4% is **2,536 out of 3,194 decisions**. It got 72.6% of all 3,492 right. The fixed list of prices got 2,751 right, 680 wrong and left 61 open. On our 1,466 the corresponding counts were 1,213/161/92 and 1,281/168/17.

## Where that leaves us

We'll keep combining answers for another test. We gained 16 hits over the common prices on the 227 extra predictions. We have little reason to expect that exact gain elsewhere. We chose the rival families on this file. Each person's nine tests reuse answers. The common rules used no answers from the person to pick a rule, but **we** used eight to pick the subset. A survey that skipped one of those questions might never see the evidence needed for a later prediction.

Try [replaying the calculation](../../../experiments/035-rail/method.md). We ran the two aggregate reports and checked the individual decisions, minimum sizes, deletions and strict variant against Z3. A second session worked from the first plan and the source file. It used its own reader and checked with two exact solvers. Its aggregate counts agreed. We confirmed the same [file digest](../../../experiments/035-rail/source.py) after correcting a transcription error in the second report. For the common rules, we also removed each person's rows before scoring candidates and matched the totals from subtracting that person's hits.

The normal build checks examples, accounting identities and the Lean proof. The [main count](../../../experiments/035-rail/results.json) and [rivals](../../../experiments/035-rail/rivals.json) require a separate replay against the public file.
