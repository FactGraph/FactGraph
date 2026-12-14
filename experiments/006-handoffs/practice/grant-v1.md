# Is the 60-life disagreement worth settling?

Public practice case after Gemini's round 6 example. These are invented estimates. The figures describe two hypothetical plans in a single decision. No recommendation about a real grant follows.

Plan A saves L lives and lifts zero households out of poverty. Plan B saves 20 lives and lifts 10,000 households out of poverty. The only available actions are A and B. This exercise uses the score `w × lives / 200 + (1 − w) × households / 10000`, maximised. Compare one weight and one factual scenario per view. Record ties explicitly. Missing weights or estimates leave the ranking open.

## Four original views

| w | L | A score | B score | Preferred |
| --- | ---: | ---: | ---: | --- |
| 1/5 | 100 | 1/10 | 41/50 | B |
| 1/5 | 160 | 4/25 | 41/50 | B |
| 4/5 | 100 | 2/5 | 7/25 | A |
| 4/5 | 160 | 16/25 | 7/25 | A |

1. Change L alone. At either listed w the scores can move without changing the decision. Change w alone. At either L the preferred plan changes. The physical outcomes stay fixed when we rescore either plan. The consequences of the selected plan can change if we run the choice again.
2. Add w = 2/3. Now L matters. B wins at 100 and A at 160. Keep the earlier result scoped to the original views. The tie thresholds are 5/7 for L = 100 and 10/17 for L = 160. At a tie neither plan is strictly preferred. A known tie differs from an unanswered question. Use exact arithmetic or a declared numerical tolerance.
3. For a sensitivity check, divide every score in the 1/5 view by three. Keep the 4/5 view unchanged. All four original within-view choices survive. A comparison across the views must not count votes or manufacture probabilities.

## Optional calculation under additional assumptions

Only for this paragraph, assume uniform independent draws over the original two weights and the two L values. Assume the scores are comparable across weights, perfect costless answers, and a choice made after the answer. Compare the expected score of the optimal choices under each policy.

| Scale | Choose now | Learn L first | Learn w first |
| --- | --- | --- | --- |
| Original | B, 11/20 | 11/20 | 67/100 |
| Divide scores for w = 1/5 by three | A, 169/600 | 187/600 | 238/600 |

So in the first model learning L adds 0 and learning w adds 0.12. In the other, learning L adds 0.03 and learning w adds 0.115 in its units. Changing relative scales changes an assumption about comparisons. Nobody changed which plan they prefer in any original view. These figures cannot by themselves establish how much research to fund.

A small hand-coded model plus the existing comparison is enough. No policy scheduler or new graph primitive is required for this case. State who chose the score, the alternatives and the aggregation rule whenever presenting a result.
