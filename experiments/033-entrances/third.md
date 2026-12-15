# How can a third entrance raise the minimum without ever helping?

In [our first comparison](README.md) a person could start at either of two corners on Sixth Avenue. Suppose they can get to Seventh Avenue too, in time for the same trip. We also give the person who always uses one entrance the same three options to choose from.

Here are three different questions about the same [36 rows of equipment totals](minutes.csv).

| Choice | Compared with | Least extra time | Most |
| --- | --- | ---: | ---: |
| Either Sixth Avenue corner | Better fixed Sixth Avenue corner | 156 | 2,858 |
| Any of the three | Best fixed entrance of the three | 186 | 2,858 |
| Any of the three | Either Sixth Avenue corner, chosen each minute | **0** | 1,432 |

All times are minutes in the 2025 reporting year. Seventh Avenue could never have won as a **fixed** choice. Its street lift alone lost 3,257 minutes. Even if the two northwest lifts never failed together, they'd have lost only 2,858. So the first two comparisons have the same benchmark in every history.

## The evening peak in December

Both platform lifts had zero downtime in this block. That leaves just three street lifts. The northeast one lost 96 minutes, the northwest one 37 and the Seventh Avenue one 20.

* The northeast lift could have missed all 37 minutes when the northwest one was out. So we can give someone committed to the northwest corner **zero** lost opportunities against a choice of those two.
* Seventh Avenue can cover at least **17** of those 37 minutes. It has only 20 minutes of downtime. So someone committed to the northwest corner now misses at least 17 opportunities.
* What if the two Sixth Avenue lifts were out together for just 20 minutes? Put all 20 minutes of Seventh Avenue downtime there too. The remaining 17 minutes that the northwest corner loses are already covered by the northeast corner. In this history Seventh Avenue adds **zero**.

Those 17 minutes belong in the second row of the table. We can't put them in the third row.

## The other 13 minutes

In September, outside the peaks, the northwest street lift lost 153 minutes. Its platform lift lost 80. The east pair could lose as many as 65 + 90 = 155, enough to miss all 153. The Seventh Avenue pair could lose at most 60 + 80 = 140. That leaves at least 13 of the 153 minutes when the third pair works.

No other block raises the northwest minimum. The resulting lower bound is 156 + 17 + 13 = **186** minutes. The minimum against the northeast corner is 535 and against Seventh Avenue 2,070. [The construction](proof.md) attains all three at once.

## Three histories that fit every entry

[choices.py](choices.py) makes a calendar for each lift. [A test](test_choices.py) counts the minutes again on those calendars. The totals below compare each policy with the best fixed corner in the same history.

| How we arranged the same missing minutes | Two options | Three options | Third alone adds |
| --- | ---: | ---: | ---: |
| Minimise the advantage of having two options | 156 | 284 | 128 |
| Minimise the advantage of having three options | 186 | 186 | 0 |
| Put every lift outage at a different time | 2,858 | 2,858 | 0 |

Subtract across one row and you learn what the third entrance added in that history. Subtract the two column minima and you compare different histories.

For the upper end of the **third alone** calculation, notice that both western entrances use EL610. If Seventh alone works, EL610 must work and the northwest street lift EL612 must fail. At least one east lift must fail too. In each block take the lesser of EL612's downtime and the sum of the two east downtimes. Put the east failures one after another and start EL612's downtime at the same time as the first. Keep EL610 and EL615 failures clear of that stretch. There's room in every block. This gives 1,432 minutes over the year. Slide EL612's stretch away from the east failures one minute at a time. That gives every intermediate count too.

The MTA's published hours don't tell us which of these made-up calendars comes closest. Nothing here prices the effort of reaching Seventh Avenue or the time spent in the passage.
