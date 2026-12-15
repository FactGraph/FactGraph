# The second elevator comes later

A rider reaches the second elevator after using the first. Does the [156-minute guarantee](README.md) survive if we check the two elevators two minutes apart?

**Nine minutes survive on the hours alone.** With an extra assumption about what counts as one outage, **146 survive**. Just three entries in the outage table make the difference.

## What we counted

Keep the same two corners on Sixth Avenue at 14th Street. Check the street elevator at the start of a minute and the platform elevator $d$ minutes later. Use the same delay for both routes. Skip starts whose second check would fall in 2026. We use the [same reporting clock](README.md#what-goes-into-the-numbers) as before.

Count the starts when either route works. Subtract the starts when the better fixed route works over the year. Here are the smallest and largest differences the records permit.

| Delay | Minimum with just the hours | Minimum assuming a limit on interruptions | Maximum either way |
| ---: | ---: | ---: | ---: |
| None | 156 | 156 | 2,858 |
| One minute | 46 | 151 | 2,858 |
| Two minutes | 9 | 146 | 2,858 |

These delays are examples. We haven't measured travel time. We still assume someone can pick the working corner in advance. The result could change if the routes take different times. A successful pair of checks says little about a queue, a missed train or a return trip.

## Find the nine

Suppose you always start at the northwest corner. Consider December mornings and the hours outside both peaks. Leave out the evening peak.

* The west street elevator EL612 lost 58 + 114 = 172 minutes in those hours. At most two start too late for our test.
* The east street elevator EL611 lost 0 + 101 minutes in those hours. Its platform elevator EL609 lost just 60 minutes in **all** of December. Each lost platform minute can block only one start two minutes earlier.
* That leaves at least 172 − 2 − 101 − 60 = **9** starts when the west route fails and the east works.

To see that always starting on the east side also misses opportunities, take all of February. Its street elevator lost 327 minutes. The two west elevators lost at most 136 + 37 between them. Allow two more for a platform check in March. That leaves 152 starts. The same comparison in June gives 251 − 71 − 95 − 2 = 83. Together that's more than we need for every lower bound in the table.

## Where could 147 minutes go?

The original 156 came from just four peaks. In each case the east elevators lost no time during the peak. Look at which elevator failed on the west.

| Month | West elevator | Minutes lost | How east could fail too at a delay of two minutes |
| --- | --- | ---: | --- |
| March | Street | 37 | East platform down just after 10 a.m. |
| August | Platform | 17 + 44 | East street down just before 6 a.m. or 3 p.m. |
| December | Street | 58 | East platform down just after 10 a.m. |

For example, a 9:59 a.m. start needs the platform at 10:01. That check falls outside the morning peak. Each of these months has 31 days. At a one-minute delay at most 31 minutes can escape through each boundary. That leaves 6 in March, 0 + 13 in August and 27 in December, or **46**. At two minutes there’s room at each boundary for all the losses in that peak. The nine from December still hold because the morning and the rest of the day have to share the 60 minutes.

## A stronger result with one more assumption

Assume that the number of separate stretches of downtime **wholly inside the month** is at most the [MTA’s reported outage count](outages.csv) for that elevator. Only three counts matter.

* EL609 had **two** reported outages in March and **one** in December. A continuous stretch of downtime can hit only one morning boundary. To hit two, it would have to last through a morning peak when the elevator worked throughout.
* EL611 had **two** reported outages in August. Here too, a stretch can hit only one boundary. Both peaks had zero downtime.

An interruption crossing a month boundary can't reach any of these windows. Even the closest window starts at 5:58 a.m., 358 minutes from midnight. The three records show only 205, 60 and 127 minutes of downtime respectively.

At most five stretches can each hide two starts. That leaves 156 − 10 = **146**. At one minute the same argument gives 151.

The [data dictionary](https://data.ny.gov/api/views/rc78-7x78/files/68a4a206-c582-484b-84ac-45a8529397d6?download=true&filename=MTA_SubwayElevatorAndEscalatorAvailability_DataDictionary.pdf) doesn't tell us whether one recorded outage can include several interruptions. Readings found a reason to be careful about counting interruptions across months. [EL195 in February 2015](https://data.ny.gov/resource/rc78-7x78.json?equipment_code=EL195&month=2015-02-01T00%3A00%3A00.000) has zero reported outages and 45 minutes down. A carryover could explain that row. We don't know the cause.

**A smaller request for data.** For the two-minute case, count EL609 minutes down from 10:00 through 10:01 a.m. in March and December. Add EL611 minutes down at 5:58 and 5:59 a.m. and 2:58 and 2:59 p.m. in August. If the sum is at most ten, the 146 follows without interpreting any outage counts. Above ten we’d ask which failures overlapped.

## Check both ends

[delay.py](delay.py) makes calendars attaining each end. In the cases with a limit, the examples even match the exact numbers of reported outages for each of the four lifts in all twelve months. We count each continuous stretch as one. With just the hours, the example that reaches nine uses 30 separate EL609 interruptions in December.

For the upper bound, the west elevators lose at most 1,527 + 1,331 = 2,858 starts together. Put each elevator’s interruptions on separate days so the other route always works. The east route then loses 3,271 starts. That makes west the better fixed route and attains the upper bound.

Run these commands in this directory. [test_delay.py](test_delay.py) checks the result a second way by walking all the start minutes in order.

```sh
python3 -B delay.py
python3 -B -m unittest discover
```

To check the [outage counts](outages.csv) against the same release of the hours, run the following. The download must match our 15 December 2026 digest. The checker removes the three count fields and compares the remaining bytes with our earlier download.

```sh
file=$(mktemp)
curl -fsSL "$(python3 -B outages.py)" -o "$file"
python3 -B outages.py "$file"
```

[Our guesses before checking the counts](../../research/rounds/009/delay.md) · [What changes if a third entrance is available at the same instant?](third.md)
