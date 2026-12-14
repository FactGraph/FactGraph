# Can the first correction possibly work?

In April 1827 the *Philosophical Magazine* [reported a meeting of the Astronomical Society of London](https://books.google.com/books?id=fyBKAQAAMAAJ&pg=PA299). On [page 300](https://books.google.com/books?id=fyBKAQAAMAAJ&pg=PA300) the magazine gave readers six numbers to correct their logarithm tables. A reader caught a mistake in the first one.

The middle column gives seven places after the decimal point. The last column gives the last five of the ten places printed by Adriaan Vlacq in 1628. Look at the small bar over the 9 in **39751** on the first line.

## A check without a logarithm

Suppose the bar identifies the only digit to change. To go from ten places to seven, keep the first two digits of 39751 and round up because the next digit is 7.

* Leave the 9 alone and 39 rounds up to **40**, just as the middle column says.
* Replace the 9 by any digit from 0 to 8. The endings now run from 30 to 38 before rounding and **31 to 39** after it.

So the change called for by the bar cannot produce the answer beside it. This check alone leaves nine answers. It cannot tell us that 39 is right. And if we misread the bar by one position and change the 7 instead, four replacements allow 40.

We tried all 54 substitutions. Bold type indicates where we read the bar on the [April page image](https://archive.org/download/philosophicalmag01lond/philosophicalmag01lond.pdf#page=316). Each row tries every digit except the one in print.

| Number | April middle column | Last five | Replacements that fit the last two places |
| ---: | ---: | ---: | --- |
| 24626 | 3913940 | 3**9**751 | None |
| 38962 | 5906412 | 1**3**420 | 2 |
| 57628 | 7606335 | 35**8**75 | 0 to 4 |
| 57629 | 411 | 10**4**36 | 5 to 9 |
| 63747 | 8044598 | 97**4**12 | 5 to 9 |
| 67951 | 8321959 | 58**4**24 | 5 to 9 |

Only the second line tells us exactly which digit to put in. The magazine abbreviates the entry for 57629 to **411**. That’s enough for this check because we need only the last two digits of the middle column. The [Society's report](https://archive.org/download/monthly-notices-of-the-royal-astronomical-society_1827-03-09_1_2/monthly-notices-of-the-royal-astronomical-society_1827-03-09_1_2.pdf#page=1) gives **7606411** in full.

## What the reader wrote

A [letter to the editors on page 353](https://archive.org/download/philosophicalmag01lond/philosophicalmag01lond.pdf#page=369) refers explicitly to page 300. On [page 354](https://archive.org/download/philosophicalmag01lond/philosophicalmag01lond.pdf#page=370) the writer gives all six ten-place corrections and points out that 24626 should end in **939** at seven places. The writer credits Taylor's table with the correct ending. We checked [the type and handwritten corrections in a copy of Taylor](../013-revisions/taylor.md). The letter is signed *N. R. D.* and dated 12 April. It appeared in the May issue. All six corrected values agree with our calculation.

The writer took the wrong answer to be Charles Babbage's. [Babbage's own comparison](https://books.google.com/books?id=q9eOeHc5pc8C&pg=PA65) gives the right ending for his table. The [printed row](https://books.google.com/books?id=sTPQsLhmQ5sC&pg=PA35) has the wrong one. The [errata in that copy](https://books.google.com/books?id=sTPQsLhmQ5sC&pg=PP20) give the right one.

In June [an unsigned note on pages 470 and 471](https://archive.org/download/philosophicalmag01lond/philosophicalmag01lond.pdf#page=486) defended the book on the grounds that it contained the correction. It describes a change to the proofs. The April issue establishes that the wrong answer was in print in 1827 even though we [cannot date the surviving Society sheet](copies.md#a-correction-that-would-put-the-error-back). We still don’t know who supplied the wrong figure for the report.

## A second check by addition

Vlacq printed a difference between each pair of rows. In the [Zürich copy](https://www.e-rara.ch/i3f/v20/2808410/120,1740,890,595/full/0/default.jpg) you can work forward from 24625 or backward from 24627.

```
4.3913762392 + 0.0000176359 = 4.3913938751
4.3914115104 - 0.0000176353 = 4.3913938751
```

That gives **8** in place of the 9. Rounded to seven places, the number ends in **39**.

Assume the two outside entries and the printed steps are right. We can recover every correction in the May letter from five short runs in that same book. The steps are in units of the tenth decimal place.

| Outside rows | Steps in order | Recovered rows |
| --- | --- | --- |
| [24625 and 24627](https://www.e-rara.ch/i3f/v20/2808410/120,1740,890,595/full/0/default.jpg) | 176359, 176353 | 24626 |
| [38961 and 38963](https://www.e-rara.ch/i3f/v20/2808505/1550,760,1015,615/full/0/default.jpg) | 111467, 111465 | 38962 |
| [57627 and 57630](https://www.e-rara.ch/i3f/v20/2808630/220,1915,675,380/full/0/default.jpg) | 75362, 75361, 75360 | 57628 and 57629 |
| [63746 and 63748](https://www.e-rara.ch/i3f/v20/2808670/1510,3140,1090,625/full/0/default.jpg) | 68128, 68128 | 63747 |
| [67950](https://www.e-rara.ch/i3f/v20/2808698/1530,3100,820,500/full/0/default.jpg) and [67953](https://www.e-rara.ch/i3f/v20/2808699/220,165,1120,530/full/0/default.jpg) | 63913, 63912, 63912 | 67951 and 67952 |

The last run crosses a page. On the new page, **both** of the first two printed logarithms are 100 units too low. Subtract them and you get exactly the difference printed between them. A reader who checks only that pair has no warning. The steps on either side expose the discrepancy. You can spot it at the foot of the preceding page or by continuing one more line to 67953.

Even reaching the expected endpoint cannot certify the steps. Increase the first step at 24625 by 1000 and decrease the next by 1000. The sum still lands on 24627 and the middle row now repeats Vlacq's mistake.

## Repeat the checks

```sh
python3 -B letters.py
python3 -B -m unittest test_letters
```

[letters.csv](letters.csv) keeps the April abbreviation and both columns of the May letter. The bar position counts from the decimal point. [letters.py](letters.py) uses integer arithmetic for the substitutions and the additions. [The tests](test_letters.py) separately check the results at ten and seven places with [rational bounds](check.py). They also compare the transcriptions with the Zürich book and the Society report in [entries.csv](entries.csv). The agreement tells us what a reader could work out. It does not tell us how N. R. D. did it.
