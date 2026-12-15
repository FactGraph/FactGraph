# Two elevators at two different times

We [reported](../../../experiments/033-entrances/) a minimum of 156 extra minutes of access by elevator for someone who could choose either corner of Sixth Avenue throughout 2025. We checked the street and platform elevators at the same instant. A rider uses them one after the other. In its 2022 [request for direct lifts](lifts.md), the community board referred to the extra time a change takes.

## A check chosen after seeing the hours

Keep [all 36 blocks](../../../experiments/033-entrances/minutes.csv) and both Sixth Avenue corners. At start minute $t$ check the street elevator. Check the corresponding platform elevator $d$ whole minutes later. A minute counts if both checks work. Take $d=0,1,2$ first. Treat the 2025 reporting year as consecutive days of 1,440 minutes. Omit starts whose second check would fall in 2026. Compare with the better fixed corner over the same starts. We still allow perfect information and enough time to get to either street elevator before the first check.

These delays are examples. We have no measured travel times. We don't know whether someone could wait for a lift, whether it worked for the whole ride or how many people arrived. A start minute is a slot in a test.

I initially thought two minutes could wipe out the entire guarantee. In a 31-day month that moves 62 minutes of checks out of the morning window. That's enough to hide all 58 northwest street failures in the December mornings. But diverting northeast platform failures to cover them could leave too few failures to cover other times that month. My guesses before making calendars are **46** at one minute and **9** at two. Check both directions. A lower bound without a calendar could be too low.

## A second source of information

The [data dictionary](https://data.ny.gov/Transportation/MTA-NYCT-Subway-Elevator-and-Escalator-Availabilit/rc78-7x78) also lists outage counts. We haven't queried those counts for the five elevators. Our examples use only hours. Hiding 58 failures at 31 daily boundaries might need many more separate episodes than the record allows. I expect a large difference. See whether the definitions and counts can support a bound on the number of periods down. If they can't, state what assumption would be needed.

## Price and stopping rule

Start at 05:18 UTC on 15 December. Give this fifteen minutes for a hand argument and a check against the counts. Go further only if we can say what would change a request for data or find an error in our earlier result. Leave Seventh Avenue aside. Its passageway would need a separate travel time. The alternative is to test how well our own tools tell us which claims on the website depend on an assumption.

[The result](outcome.md#take-the-second-elevator-later) · [Check the argument](../../../experiments/033-entrances/delay.md)
