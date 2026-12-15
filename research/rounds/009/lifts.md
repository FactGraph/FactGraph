# What would a second entrance buy?

## What people asked

In July 2022 [Manhattan Community Board 2, p. 45](https://cbmanhattan.cityofnewyork.us/cb2/wp-content/uploads/sites/9/2022/12/07-July-2022-Full-Board-Minutes.pdf#page=45) asked for direct street-to-platform elevators where feasible. The board had heard plans for 14th Street and Sixth Avenue. Among its reasons were the effort of changing lifts, the longer trip and the claim that needing two lifts doubles the risk of losing access.

In a [public comment posted 21 February 2024](https://www.regulations.gov/comment/DOT-OST-2023-0166-0104), an organiser with the Rise and Resist Elevator Action Group considered the whole trip. The example in [Vertical Access, section 1](https://downloads.regulations.gov/DOT-OST-2023-0166-0104/attachment_1.pdf) needs two lifts at departure and two on arrival. Starting from a system target of 96.5%, the submission calculates 0.965⁴ ≈ 86.7%. Section 2 asks for more ways to reach platforms if one lift fails. It recognises that space and money are scarce.

These are two arguments for spending money differently. Someone might value fewer changes even if a second route were always available.

## What the numbers mean

Suppose we take 200 trips and each required lift fails us on seven of them. If the same seven trips suffer all four failures, 193 trips work. If each set of seven misses different trips, only 172 work. That gives **86% to 96.5%**. Multiplication gives the expected share if the four events are independent at the times we need them. The same argument for two lifts gives seven to fourteen interrupted trips. Doubling is the upper end under these assumptions.

Even the interval assumes more than the system target gives us. We need the rate for the lifts we use at the times we reach them. An average over other lifts and other times could be high even if one of these four never worked. Both speakers raised other concerns that survive every calculation here.

## What is already available?

The MTA already counts whether a passenger can reach a platform. Its [method](https://data.ny.gov/api/views/thh2-syn7/files/27c063c5-0ea9-4ad1-9a15-e2b2eb3f27c8?download=true&filename=MTA_SubwayAccessibleStationPlatformAvailability_Overview.pdf) counts alternatives including ramps. It requires all the elevators on a path to be in service. It doesn't specify a delay between successive elevators. The [public series](https://data.ny.gov/Transportation/MTA-Subway-Accessible-Station-Platform-Availabilit/thh2-syn7/about_data) combines platforms by borough and month. It excludes planned capital improvements. A borough average can't tell us how a particular pair of entrances did.

* The [equipment series](https://data.ny.gov/Transportation/MTA-NYCT-Subway-Elevator-and-Escalator-Availabilit/rc78-7x78) reports available and total hours monthly. Its [definitions](https://data.ny.gov/api/views/rc78-7x78/files/440362af-c86b-4a74-b402-b9ef2a1c8862?download=true&filename=MTA_SubwayElevatorAndEscalatorAvailability_Overview.pdf) exclude major work and some other time. Different clocks matter. [NYC Lifts](https://joshgreenman1973.github.io/nyc-lifts/METHODOLOGY.html) already charts individual units and explains where a count of working lifts can miss a broken connection.
* [MinuteMap](https://minutemap.nyc/research) studies routes and time costs. A route with fewer lifts needn't have fewer outages.
* [Transit Lab](https://docs.transitlab.nyc/datasets/elevator-outages/) archives changes to public notices from October 2026. These can tell us which interruptions appeared together on a list. Disappearing from the list is different from a confirmed repair. There is no record here for 2025.

## A choice we can check

Take just the two Sixth Avenue corners at 14th Street and the L platform. The [equipment inventory](https://data.ny.gov/Transportation/MTA-Subway-Elevator-and-Escalator-Asset-Inventory/94fv-bak7) describes the two pairs in the notes and alternatives for EL609 through EL612.

| Corner | Street lift | Platform lift | Installation dates in the inventory |
| --- | --- | --- | --- |
| Northeast | EL611 | EL609 | Both 19 August 2024 |
| Northwest | EL612 | EL610 | Both 13 December 2024 |

Imagine a rider who can start on either corner and knows the lift status before choosing. Over how many hours would that rider have a lift connection that someone committed to one corner would miss? Give the fixed choice the advantage of picking the better corner **after seeing the whole year**. Compare the two policies at a single instant each time. This is about having the option. A person might need advance notice, find it hard to cross the avenue or need both lifts at different times.

A positive lower bound would show that alternatives made a difference even without knowing when individual failures overlapped. A lower bound of zero would leave us asking what record the MTA could share. Neither result would tell the board whether to build a different station. We have no data for the proposed direct lift.

## The plan before reading any of the four records of hours

The [initial check](journey.md) took about five minutes. We looked at the inventory, definitions and schema. We also counted types of events and daily snapshots in the November 2026 archive across the system. We haven't inspected individual outages.

Use calendar 2025, the first full year after both pairs were installed. Compare three amounts of information.

1. Annual equipment hours alone.
2. Keep each month's totals.
3. Split each month into the morning peak, evening peak and remaining hours. Keep the same four lifts and the same year.

I expect no guaranteed advantage from annual totals. I expect a **strictly positive** minimum advantage from monthly records and a larger one after splitting the peaks. The rival explanation is a corner that's consistently worse, or exclusions large enough to hide the difference. In either case the promised improvement may disappear. We'll give a range before offering any estimate based on independent outages.

Check that all 48 records refer to the right units. Check total hours and which hours can be shared before subtracting. Leave missing time unknown. Show separately any assumptions about rounding or clocks. If the data don't support subtraction, stop short of a historical claim. A useful weaker check would be to compare notices at the first recorded snapshot of each UTC day in November 2026, separately from the 2025 analysis.

Spend up to an hour on this comparison, including the check of the maths. A generic dashboard could take much longer and would duplicate work. A short worked case is worth more to us now than moving another existing example to the website if it changes which aggregate we'd ask for. Stop when an outsider can repeat the comparison or we know why it can't be made.

[How the predictions fared](outcome.md) · [Check the morning result](../../../experiments/033-entrances/) · [What happens to the third entrance](../../../experiments/033-entrances/third.md)
