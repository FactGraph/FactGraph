# Two digits in Vlacq's 1628 table

This misprint is not our discovery: Dionysius Lardner described these two numbers in 1834 in ["Babbage's calculating engine"](https://www.gutenberg.org/files/71292/71292-h/71292-h.htm#:~:text=35875), and what follows reproduces his observation from a scan with a check anyone can run.

Adriaan Vlacq's *Arithmetica logarithmica* (Gouda, 1628) prints logarithms to ten decimals. Beside each pair of rows the table also prints the difference between them. That second column lets a reader check the first with addition alone.

Five rows from one scanned copy are typed into `check.py`. The scan is at [e-rara](https://www.e-rara.ch/i3f/v20/2808630/220,1915,675,380/full/0/default.jpg). No image is kept here.

| Number | Printed logarithm | Difference of the printed logarithms | Printed difference |
| --- | --- | ---: | ---: |
| 57626 | 4.7606184749 | 75364 | 75364 |
| 57627 | 4.7606260113 | 75762 | 75362 |
| 57628 | 4.7606335875 | 74561 | 75361 |
| 57629 | 4.7606410436 | 75760 | 75360 |
| 57630 | 4.7606486196 | | |

The printed differences fall by one or two each row. The differences of the printed logarithms jump by 400, then 800 the other way, then 400. So the two columns of this copy disagree with each other.

## What the check does

1. It rebuilds each row from the first printed logarithm and the printed differences. No logarithm is computed. The rebuilt rows match the print for 57626, 57627 and 57630, which means the sum of the differences closes on the last row. For 57628 it gives 4.7606335475 and for 57629 it gives 4.7606410836.
2. Separately, it bounds log10 of each number between two exact fractions and shows both bounds round to the same tenth decimal. The intervals are about 10⁻⁴⁰ wide. The certified values equal the rebuilt ones in all five rows.
3. As a cross-check only, it computes the same values with Python's `decimal` module and with floating point. Both agree.

The two wrong rows differ from the right values in one place each, the eighth decimal. 57628 has an 8 where a 4 belongs. 57629 has a 4 where an 8 belongs. Exchanging those two digits corrects both rows.

```sh
python3 check.py
python3 -m unittest test_check.py
```

`results.json` holds every number above, including the `decimal` and floating-point values, for anyone who wants to compare against another source.

## What this cannot tell us

Lardner gave a cause. He wrote that the type was first set correctly, that the 4 and the 8 came loose and stuck to the inking balls, and that the pressmen put them back in each other's places. He also wrote that later tables copied the error, and he wished someone could compare every copy of the 1628 edition. He expected that some copies of the edition would show the digits in the right order, and he cites none.

Our arithmetic shows that the two digits are exchanged in the page this scan shows, given our reading of the scan. It supports none of Lardner's account of how that happened.

- It cannot say when the digits changed places. The exchange could have been set that way from the start, or two sorts could have been pulled and put back wrong during the print run. One copy cannot separate those.
- It cannot say whether other copies of the 1628 edition have the same error, or whether later editions and reprints do.
- It cannot say who made the error or why.
- It does not show that Vlacq's calculation was wrong. The printed differences and the rebuilt values are right to the last digit. Lardner took the error for a printing accident, and this is consistent with that reading without proving it.
- The readings were typed by hand from an image. A misreading by us would look the same as a misprint. Two of us read the crop and agree on all five rows, and the rows that matter can be checked against the link above.

In the scan the 8 in row 57628 sits slightly higher than its neighbours. We note it and draw nothing from it.
