# Would the same party win if we scrambled the answers?

15 December 2026

Nathan asked whether the [NZ result](2026-12-15-full-policy-graph.md) simply reflects a tendency to take the middle position. Then he asked how FactGraph could learn to ask that kind of question without a prompt from him.

**Finding.** Keep Astra’s two omissions fixed. On the other 28 questions a respondent who always takes the midpoint comes closest to National. The median party position on each question gives Labour. The rounded mean gives Opportunity. All three rules sound centrist.

Astra chose “somewhat” or its equivalent 25 times. Opportunity takes one of those two positions on 20 of the 30 items. To measure the effect of that pattern, I kept each respondent’s omissions and shuffled the other answers within each scale. This keeps the tendency to agree and the tendency to want more of something. It breaks the connection between the answer and the particular issue.

| Respondent | Opportunity score | Average after shuffling | Opportunity wins outright | Score at least as high as observed |
| --- | ---: | ---: | ---: | ---: |
| Astra graph | 78.8% | 68.4% | 85.9% | 3.3% |
| Grok 4.7 API A | 64.3% | 63.3% | 74.2% | 51.6% |
| Grok 4.7 API B | 70.5% | 67.0% | 78.3% | 30.7% |
| Grok 4.7 API C | 68.5% | 65.5% | 71.8% | 33.4% |

All 15,752,880 distinct rearrangements for Astra count equally. 524,260 match Opportunity at least as closely. In 2,044,748 arrangements (13.0%) its lead over the runner-up is at least as wide. These answer different questions. We chose these tests after seeing the result. The percentages describe the rearrangements. They give no probability that the party or the model is right.

If we combine strong and moderate answers on both sides, Opportunity ties Green and Te Pāti Māori. Each is 11 steps from Astra on the three-point scale. Opportunity disagrees outright four times and the other two disagree five times each. Counting intensity turns that tie into a clear lead on the original scale.

The [three API baselines](vote-compass-api/baseline.csv) came from the earlier interrupted pilot. A and C used the original order and B reversed it. The fourth request has no recorded answer. The [web pilot](vote-compass/) used Grok Fast. We cannot attribute the difference between products to the effect of building a graph. Nathan has now requested an independent Grok 4.7 graph. Keep the earlier scores out of the research inputs.

Run [centre.py](vote-compass/centre.py) in place of sensitivity.py in the [replay instructions](2026-12-15-full-policy-graph.md). The program counts rearrangements that give identical distances together and checks the total against the multinomial count.

## How would we think to ask?

My reading is that Nathan switched attention from the people answering to the instrument comparing them. FactGraph can already [choose questions that distinguish listed views](../../src/questions.rs). Here the missing work was to propose a new view.

**Proposed instruction for an investigator**

> Before explaining a finding, describe how the procedure that produced it could give the same headline even if your explanation were false. Identify one feature to preserve and one connection to break. Predict what would survive under each explanation. Run the cheapest useful check you can. Report what changed in your interpretation and what the check still cannot distinguish.

**Open test.** Give investigators fresh cases without revealing the suspected failure. Compare an ordinary brief to the instruction above under the same time budget. Include cases where the original explanation holds up. Score whether the investigator found the relevant alternative, predicted a difference and ran a valid check. Count false alarms and time spent as costs. The example above is useful for teaching and already spoiled for evaluation.
