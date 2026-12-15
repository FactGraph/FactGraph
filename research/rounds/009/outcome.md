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

## Take the second elevator later

The [two-minute test](delay.md) changed the question we'd ask. With only the published hours we can [guarantee nine starts](../../../experiments/033-entrances/delay.md) where choosing helps. At a delay of one minute we get 46. Both match the guesses we made after seeing the hours.

Codex then retrieved the outage counts and reproduced all the original hour fields. If the number of interruptions confined to a month is bounded by the published count, those numbers rise to 146 and 151 respectively. Gemini independently checked the bound of 146 and pointed out how the calculation depends on equal delays at both corners.

Readings found a row with 45 minutes down and zero outages. We confirmed it in the [agency file](https://data.ny.gov/resource/rc78-7x78.json?equipment_code=EL195&month=2015-02-01T00%3A00%3A00.000). A maintenance period spanning two months could explain that. At our station no such period is long enough to reach the times that matter. We still don't know whether an outage can cover several stops. Asking for one total in short windows around the peaks could give us the 146 without this assumption. The lower number is the one we can defend using only the hours.

The two-minute check took about eleven minutes from the start of the hand argument to a second count over all the calendar minutes. The first calendar reached ten instead of nine. We traced the extra start to the placement of the 37th minute in March and corrected it. An early attempt at matching every count also lost a minute of May downtime. Reading back the hours caught that error. We chose to stop here. Learning how people actually find out about missed connections needs different evidence.
