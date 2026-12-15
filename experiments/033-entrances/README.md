# Two entrances to the L platform

At 14th Street and Sixth Avenue in Manhattan there are two pairs of elevators to the L platform. How often did one pair work when the other didn't?

**For 112 minutes during the morning peaks of 2025, the northwest pair was down and the northeast pair was available.** The reverse held for 147 minutes. We can work out both counts from the MTA's monthly hours without knowing the time of a single outage.

These numbers count minutes of availability. We don't know how many riders arrived during those minutes or how much time anyone saved. We check both lifts at the same instant. We allow a person to know which lifts work and reach either corner without losing time. The calculation omits the train, the trip home and the effort of crossing Sixth Avenue. For current service see the [MTA](https://www.mta.info/).

## Check it by hand

Each route needs a street lift and a platform lift. Here are all the recorded minutes of morning downtime for the four lifts from the [MTA hours](https://data.ny.gov/Transportation/MTA-NYCT-Subway-Elevator-and-Escalator-Availabilit/rc78-7x78). The morning peak runs from 6 to 10 a.m.

| Month in 2025 | Northeast · EL611 then EL609 | Northwest · EL612 then EL610 |
| --- | ---: | ---: |
| February | 103 + 0 | 0 + 0 |
| March | 0 + 0 | 37 + 0 |
| May | 10 + 0 | 0 + 0 |
| August | 0 + 0 | 0 + 17 |
| October | 34 + 0 | 0 + 0 |
| December | 0 + 0 | 58 + 0 |
| Other six months | 0 + 0 | 0 + 0 |
| **Minutes without the pair** | **147** | **112** |

Pick the northwest corner for the year and lose 112 minutes. The northeast pair had a clean morning record in all three months when the northwest pair failed. Someone with both options loses zero of the 87,600 morning minutes in this account.

Erase the months and the same annual morning totals allow all 112 minutes to fall inside the 147. Then choosing adds nothing. Keeping the month makes the difference.

## Now take the whole year

Compare the time with a connection by either route against the time with a connection by one fixed route. Give the fixed choice the better corner for the year in hindsight. Call the extra minutes with a lift connection the gain.

Our [prediction](../../research/rounds/009/lifts.md) about monthly records failed.

| Information kept from the 2025 hours | At least this much gained | At most |
| --- | ---: | ---: |
| Annual totals | 0 min | 2,858 min |
| Each month | 0 min | 2,858 min |
| Each month split into morning peak, evening peak and the rest | **156 min** | **2,858 min** |

The evening peak runs from 3 to 7 p.m. In August, the northwest pair lost another 44 minutes then. The east pair lost none. That accounts for 112 + 44 = **156** minutes that the west pair must have missed while the east pair worked.

Could the east pair be a better fixed choice? It already lost 147 minutes in the morning while the west pair worked. In January's evening peak it lost 96 minutes. The west pair lost only 24 then. Even if all 24 fell inside the 96, the west pair gained at least another 72. That's more than enough to prove that either fixed choice misses at least 156 minutes. [The proof and examples](proof.md) give the tight answers for both corners.

What if the rider reaches the platform elevator two minutes later? [The minimum falls to nine](delay.md) on these hours alone. An extra assumption about how the MTA counts outages brings it back up to 146.

## A third entrance

[Readings pointed out](../../research/rounds/009/third.md) that someone able to start an avenue west could reach the same platform by EL615, the passageway and EL610. We assumed the passage open. A rider who first learns of a closure at the lift may have no way to get there in time. The two western routes share a lift. We tried giving both people this option.

The minimum rose from 156 to **186**. We had predicted a fall. This still allows a history where the third entrance never helps. [How can both be true?](third.md)

## Try it

[Arrange December’s outages](https://factgraph.org/blog/the-third-entrance/#try). You can also take Seventh Avenue out of reach without changing the history.

Run `node --test entrances.test.js` to check all 588 slider settings against calendars built minute by minute. The check tries both answers about reaching Seventh Avenue. With Playwright installed, use `node browser.cjs https://factgraph.org/blog/the-third-entrance/` to check the controls and the display. The check moves one mark, hides one and changes a printed 37 to 38 in the browser. Only the first edit should pass.

## What goes into the numbers?

* The MTA [inventory](https://data.ny.gov/Transportation/MTA-Subway-Elevator-and-Escalator-Asset-Inventory/94fv-bak7) gives descriptions and alternatives by equipment code. Look up EL609 and EL610 for the two platform lifts. The alternative descriptions connect them to EL611 and EL612 respectively. See EL612 and EL615 for the passage. We used the inventory available in December 2026 as a model of 2025. The MTA [announced accessibility at the complex](https://www.flickr.com/photos/mtaphotos/54215081064/) on 19 December 2024. These new lifts tell us little about the typical station.
* The MTA [monthly equipment data](https://data.ny.gov/Transportation/MTA-NYCT-Subway-Elevator-and-Escalator-Availabilit/rc78-7x78) give available and total hours. We subtract. [The method](https://data.ny.gov/api/views/rc78-7x78/files/440362af-c86b-4a74-b402-b9ef2a1c8862?download=true&filename=MTA_SubwayElevatorAndEscalatorAvailability_Overview.pdf) includes routine maintenance and excludes some time such as capital work. We use only the hours. Counts of events, causes and repair times could rule out some of our examples.
* All five units report the full 24 hours per day and four hours per peak per day in each month. These are reporting minutes. March has 744 hours and November 720 despite the clock changes. We assume the units use the same clock, with the two peaks inside the day. We don't know how accurately the records time physical outages. A reported zero matters here.

## Reproduce it

Run these commands here with Python 3.10 or later. [minutes.csv](minutes.csv) contains the counts we derived from the MTA's figures. Each line is one block of time, such as all the morning peaks in February. The last five columns are minutes down in that block.

```sh
python3 -B choices.py
python3 -B -m unittest discover
```

To check the extract, [hours.py](hours.py) prints the exact query. The following commands put the download in a temporary file.

```sh
file=$(mktemp)
curl -fsSL "$(python3 -B hours.py)" -o "$file"
python3 -B hours.py "$file"
```

The check compares the download with the SHA-256 digest we recorded on 15 December 2026. It requires 60 distinct equipment-months at complex 601 and checks the station identifiers. It converts the six hour fields per row to minutes. All 360 are within 0.00000001 minute of a whole number. It checks every denominator and reconstructs all 36 lines. A changed source needs comparison before reuse.

[Why ask this question?](../../research/rounds/009/lifts.md) · [The proof](proof.md) · [The third entrance](third.md)
