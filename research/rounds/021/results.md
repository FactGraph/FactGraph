# What does a first change of train cost?

Someone might pay a lot to travel direct. Once they have to change trains, a second change might bother them less. Can an interview tell us if that distinction matters?

In **218 of 235 Dutch interviews**, no possible set of answers could distinguish a single price per change from separate prices for the first and later changes. We skipped the Dutch prediction test. In Switzerland the distinction let us explain eleven more answer sheets. Shuffling the first and later labels explained about fourteen more on average.

## Start with the questions

Take two decisions. Imagine a passenger chooses to spend one extra minute on a train to avoid a change. They also choose to make a change to save two minutes. One price between one and two minutes could explain both choices.

Turn that around. The passenger will add a **second** change to save one minute but will spend two minutes to avoid the **first**. A constant price would have to be at most one minute and at least two. Separate prices could fit. Both prices could be positive even if the passenger had a slight preference on each question.

We tested every interview separately. Give travel time and fare positive prices too. Keep those prices fixed within each person's interview. Do the same for the gap between services in Switzerland or discomfort in the Netherlands. Allow either choice on a tie. We asked how few replies, made up any way we liked, could fit the two-price model and rule out the single price.

| Shortest example possible on that menu | Dutch interviews | Swiss interviews |
| --- | ---: | ---: |
| Two replies | 16 | 229 |
| Three | 1 | 124 |
| Four | 0 | 3 |
| None possible | 218 | 32 |

One reply can never do it under these rules. A theorem about intersecting convex sets [explains why four suffice](../../../experiments/035-rail/design.md#why-four). The guarantee covers the four prices in the simpler model. It says nothing about the chance that someone will actually give those replies.

In the Netherlands 56 people never had a difference in changes between trains. For another 162 the proportions of first and extra changes were fixed whenever the trains differed in changes. For each person a suitable average price would always give the same comparison. In Switzerland all 388 interviews varied those proportions. Even so, 32 couldn't distinguish the rules.

Both counts fell on the [side of half we expected](README.md). We had previously worked with the files. The screen ignores which trains people picked.

## Would any second price have worked?

We knew the constant price model already fit 311 of the 388 Swiss answer sheets. It could never get worse by allowing two prices. Of the 77 remaining sheets we predicted [at least ten more would fit](choice.md). We got **eleven**.

Was it important to know which change was the first? Keep the difference in the total number of changes on each pair of trains. Leave jumps of two alone. Shuffle the labels *first* and *extra* over each person's comparisons that differed by one change. Keep the number of each label. This preserves how often the extra price can enter. It can put the first-change label on a comparison where both trains already require a change.

* On six sheets every labelling worked. On 57 none did.
* The labels mattered for **14 sheets**. The real labels fit five of them.
* Counting the six guaranteed fits, the shuffles fit **13.59** of the 77 on average. **95.88%** of joint shuffles fit at least eleven. We expected the real labels to beat the mean. They lost.

This checks what the extra freedom could buy on these menus. We have no reason to think someone randomised the labels in the study. The fraction describes our comparison. It gives no probability that the first change matters to a passenger.

## What happens when we have to predict?

We hid each of the 3,492 recorded Swiss choices in turn. Predict only when every positive price list consistent with the other eight answers gives the same strict preference.

| Outcome on one hidden reply | Constant price | Separate prices |
| --- | ---: | ---: |
| Correct prediction | 1,345 | 1,231 |
| Wrong prediction | 121 | 112 |
| Both choices possible | 1,454 | 1,667 |
| Can't fit the eight visible replies | 572 | 482 |

The second price changed **169 correct answers and 23 errors into passes**. It also made predictions possible on 69 questions where we couldn't fit the other eight before. Of those new predictions 55 were right and 14 were wrong. In total we avoided nine errors and lost 114 correct predictions. If a pass is worth zero and every error costs the same, avoiding an error would have to be worth more than 12⅔ correct predictions for that trade to pay.

**Decision.** Keep the check on the questions. We wouldn't use the eleven extra fits to recommend collecting a second price. The same people and questions supplied several comparisons. None tests a new passenger's next choice. We have no evidence here about actual purchases.

[Did we save time?](budget.md) · [Run or inspect the checks](../../../experiments/035-rail/design.md) · [Swiss data and limitations](../013/results.md#what-we-know-about-the-choices) · [Dutch data and limitations](../018/results.md)
