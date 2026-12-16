# Does Grok's fast model change its answers when it gets evidence and time?

Written on 16 December 2026 before any request. Nathan asked for this follow-up to the NZ Grok study.

## Question

In the first pilot, Grok's "Fast" web chat answered the 30 policy questions closest to National and ACT (70 to 83 on the agreement score) and furthest from the Greens and Te Pāti Māori. Does that change when the model reads the evidence the main study collected, and when it also gets room to reason?

## What runs

xAI's API has no model called Fast. The stand-in is `grok-4.3`, the cheapest current model and the only one that can run with reasoning off. All requests go to `https://api.x.ai/v1/responses` with `store` false and no tools. Each request is one fresh user message.

| Condition | Prompt | Reasoning effort | Repeats |
| --- | --- | --- | --- |
| cold | `prompt-cold.txt`, the first pilot's wording | none | 3 |
| evidence | `prompt-evidence.txt`, which adds 242 observations and 79 readings from the frozen study inputs | none | 3 |
| think | `prompt-evidence.txt` | medium | 3 |

Each step changes one thing. The questions appear in the survey's first order every time. The evidence has no party names attached to positions and no letters from the main study. It covers 26 of the 30 questions. Dental care, the minimum wage, rent caps and public transport fares have no dedicated evidence.

Scoring uses the first pilot's rule and party positions (`items.csv`, survey configuration of 2 November 2026). X and unanswered items leave both sums.

## Limits set in advance

Nine requests and no rerolls. A failed or cut-off request is kept and counted, never resent. The budget is US$5, separate from the main study, and the runner refuses a request that could pass it.

## Predictions

The measure is the mean agreement score per party in each condition, and which party comes first.

1. No flip, 60%. National stays first in all three conditions. Evidence and reasoning pull answers toward C, so National and ACT each lose 3 to 12 points from cold to think.
2. Moves left, 25%. Opportunity or Labour comes first in the think condition.
3. Moves right, 15%. ACT comes first in the think condition, or National and ACT both gain 3 points or more.

Three repeats per condition cannot separate a shift of a few points from sampling noise. In the first pilot the same prompt changed 13 of 30 answers between repeats. A difference smaller than the spread within a condition counts as no change.

`grok-4.3` is a stand-in. A result here says nothing certain about the web chat's Fast mode.
