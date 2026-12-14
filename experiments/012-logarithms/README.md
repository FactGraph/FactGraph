# Two digits in Vlacq's 1628 table

[Charles Babbage reported the two wrong entries in 1827](https://locomat.loria.fr/babbage1827/babbage1827doc.pdf#page=12). He suggested that two pieces of type had fallen out during printing. In 1834 [Dionysius Lardner](https://www.gutenberg.org/files/71292/71292-h/71292-h.htm#:~:text=35875) described a way to test that idea. He expected some copies to have the right digits.

We [compared six copies](copies.md). One has corrections in the margin. Following those marks led us to an account of a meeting in March 1827. It lists six values as correct. The first one is wrong. [A reader pointed this out in May 1827](letters.md).

[Could a reader spot a bad digit with only one book?](sang.md) In 1873 Edward Sang gave a rule of thumb and named a single exception. We checked every entry from 10000 to 200000. The exception is exactly where he said. A mistake can also set off an alarm next door.

A dot under the last digit of 7101 helps settle a different entry in Babbage’s table. [Try withdrawing it](page91.md) to see which conclusions still hold. The [pencil test](pencil.md) shows how a second mistake can fool a reader into making a third.

Adriaan Vlacq's *Arithmetica logarithmica* (Gouda, 1628) prints logarithms to ten decimals. Beside each pair of rows the table also prints the difference between them. That second column lets a reader check the first with addition alone.

Five rows from one scanned copy are typed into `check.py`. The scan is at [e-rara](https://www.e-rara.ch/i3f/v20/2808630/220,1915,675,380/full/0/default.jpg). The copy is [ETH-Bibliothek Zürich, Rar 9662: 3](https://doi.org/10.3931/e-rara-9467).

| Number | Printed logarithm | Difference of the printed logarithms | Printed difference |
| --- | --- | ---: | ---: |
| 57626 | 4.7606184749 | 75364 | 75364 |
| 57627 | 4.7606260113 | 75762 | 75362 |
| 57628 | 4.7606335875 | 74561 | 75361 |
| 57629 | 4.7606410436 | 75760 | 75360 |
| 57630 | 4.7606486196 | | |

The printed differences fall by one or two each row. Subtract the printed difference from each gap between the printed logarithms. The remainders are 0, +400, −800 and +400. So the two columns of this copy disagree with each other.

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

## What would settle the history?

Lardner thought loose pieces of type had stuck to the balls used to ink the press. He suggested a pressman put them back in the wrong order. In that account, a sheet printed before the accident could have the digits in the right order. He cited no such sheet.

The arithmetic is also consistent with a printer setting the digits in the wrong places from the outset. Even a correct printed pair in another copy would leave open which came first. We would need to distinguish the original impression from corrections in ink and find evidence about print order.

The programs take the transcription as given. A reader can check it against the linked page.
