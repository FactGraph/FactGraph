# What to ask for besides elevator hours

I'd ask for two counts. In the time window a person cares about, how many minutes did only the east route work? How many did only the west route work? The smaller count tells us what the choice of routes added over taking the better one every time. If the question is how often the platform could be reached, ask for minutes when neither worked as well.

For three routes, count the minutes that **only** the third one worked before crediting it with extra access. A report on whether some lift worked somewhere in the station can't supply that number.

That's a proposal for evaluating lift connections. A rider who has to be at work by nine might want to know how often an unexpected interruption cost them an hour, or how often they had to abandon a trip. The route counts leave those questions open.

## What the records let us test

We [started with a park](results.md) where people asked for space to stay open and for a path through the park. A percentage answered only one of those questions, and even there the land counted was unclear. We looked for another case where we could check the parts of a route. We found two requests about [elevator reliability](lifts.md).

At 14th Street and Sixth Avenue we can compare two ways to reach one platform. We chose this example because a community board had discussed this very station. It has two pairs of new lifts. We can't generalise from it to the whole subway.

| Prediction before reading the corresponding hours | Result for the model |
| --- | --- |
| [Annual totals alone](https://github.com/FactGraph/FactGraph/blob/7d4e098/research/rounds/009/lifts.md) would allow zero gain. | Yes. |
| Keeping each month would force a gain. | **No.** One corner could cover every minute of the other. In August and September the margins allowing this were just two minutes. |
| Keeping the peaks apart would raise the minimum. | Yes. It rose from 0 to **156 minutes**. In the [morning peak alone](../../../experiments/033-entrances/) the exact gain was 112 minutes. |
| [Including Seventh Avenue](https://github.com/FactGraph/FactGraph/blob/d2348f2/research/rounds/009/third.md) would reduce the minimum. | **No.** It rose to **186 minutes**. The extra route itself could have added [anywhere from zero to 1,432 minutes](../../../experiments/033-entrances/third.md). |

I expected the new route to improve the fixed choice. Its street lift alone had more downtime than the worst case for the northwest pair. The third entrance put a tighter limit on how often all the routes could have failed together.

## How we checked

Readings checked the route descriptions without seeing equipment hours. That surfaced the Seventh Avenue connection. We kept the original two corners and added a separate comparison. Readings then independently reproduced all four two-route ranges. Gemini checked the two- and three-route arguments on paper and supplied a case where treating arbitrary pairs as paths would give a wrong answer. The [proof](../../../experiments/033-entrances/proof.md) explains the distinction.

Codex retrieved [the MTA hours](../../../experiments/033-entrances/hours.py) twice and checked the same 60 records. A first example reached the three-route minimum but failed our claim about adding zero minutes in December. We changed the order of the remaining failures and kept the [test](../../../experiments/033-entrances/test_choices.py). The histories demonstrate what the hours permit. We haven't recovered the actual outage times. We set aside the 2026 notice archive once the 2025 hours passed the clock checks.

The first records check began at 04:43 UTC on 15 December 2026. We had the main comparison at 04:49, the third entrance at 04:52 and a checked proof for multiple blocks at 05:02. Those are elapsed times. The agents worked in parallel. We haven't measured the benefit to anyone else yet.
