# Five mistakes in six rows. Which five?

Suppose two people check the same copy of Michael Taylor’s 1792 logarithm table. Each reports five wrong answers in six rows. They send their lists to a proofreader. The lists disagree.

You can get both results from [one book in Zürich](https://doi.org/10.3931/e-rara-9132). We used two historical lists to choose the rows and varied what counts as a correction. The audits are ours. We don’t know which copies the historical authors used.

* Babbage chose six numbers for [his comparison on page 65](https://books.google.com/books?id=q9eOeHc5pc8C&pg=PA65). One is 24626.
* Glaisher lists [six errors from Vlacq in Taylor on page 336](https://archive.org/download/monthly-notices-of-the-royal-astronomical-society_1873-03-14_33_5/monthly-notices-of-the-royal-astronomical-society_1873-03-14_33_5.pdf#page=70). His list has 52943 in place of 24626. He says on the same page that he ignored errata.

| How we read the book | Errors among Babbage’s six | Errors among Glaisher’s six |
| --- | ---: | ---: |
| Type alone | **5** | 6 |
| Apply the printed errata | 4 | **5** |
| Also use the two marginal corrections below | 4 | 4 |

The two fives share four rows. The first includes **38962**. The second includes **52943**. All six totals are comparisons with the correct last four digits at seven decimal places. They say nothing about how many mistakes the whole book contains.

## The ink makes a difference

At [38962](https://www.e-rara.ch/i3f/v20/2673002/1690,1740,1738,440/full/0/default.jpg), the type says **6413**. The [printed errata](https://www.e-rara.ch/i3f/v20/2673424/940,2145,1880,485/full/0/default.jpg) say **6412**. The 13 is underlined and someone has written 6412 in the right margin. [N. R. D.’s 1827 letter](../012-logarithms/letters.md#what-the-reader-wrote) explicitly credits Taylor’s errata with this correction.

At [52943](https://www.e-rara.ch/i3f/v20/2673012/1550,1470,1878,610/full/0/default.jpg), a stroke crosses the last digit of **8086**. There’s a **5** in the right margin. We read that as an instruction to change the 6 to a 5. Taylor’s printed errata give no instruction for this row.

Beside the heading *Errata* we read “All corrected”. The four errors common to both fives are outside that list. The handwriting could refer to the list alone. We don’t know who made the marks, whether they were all made together or what the writer meant by “all”.

## When even the same four rows aren’t enough

After those two changes, both audits flag exactly the same four rows. Now suppose we can no longer read the marginal 5.

* Babbage’s list still has four mismatches. It never asked about 52943.
* Glaisher’s list has four definite mismatches and one open question. Using the 5 requires both the reading and a reason to attach it to the last place of 52943.
* Decide to ignore handwriting instead and the second count rises to five. We’ve changed the instructions for the audit.

Cover up the handwritten 6412 instead. Both counts stay at four because the errata also give 6412. There are two places to read it. We can’t infer that two people calculated it independently.

Now cover the type at both entries and leave the handwriting visible. We can still read all four digits of 6412 in the margin. The 5 on its own tells us too little.

## Check the readings

The [title page](https://www.e-rara.ch/i3f/v20/2672899/full/1200,/0/default.jpg) says 1792. The shelf mark is ETH-Bibliothek Zürich, Rar 9074 q. In the table, use the last digit of the number to choose the column. For 38962, find 3895 and go one row down to 96, then across to [column 2](https://www.e-rara.ch/i3f/v20/2673002/1640,393,1360,455/full/0/default.jpg).

| Row in Taylor | Last four in type | Calculated | Babbage’s entry for Taylor, places 6 and 7 | In Glaisher’s six |
| ---: | ---: | ---: | ---: | --- |
| [24626](https://www.e-rara.ch/i3f/v20/2672992/405,3010,1370,730/full/0/default.jpg) | 3939 | 3939 | 39 | No |
| [38962](https://www.e-rara.ch/i3f/v20/2673002/1690,1740,1738,440/full/0/default.jpg) | 6413 | 6412 | 12 | Yes |
| [52943](https://www.e-rara.ch/i3f/v20/2673012/1550,1470,1878,610/full/0/default.jpg) | 8086 | 8085 | Outside list | Yes |
| [57628](https://www.e-rara.ch/i3f/v20/2673016/0,490,1690,540/full/0/default.jpg) | 6336 | 6335 | 36 | Yes |
| [57629](https://www.e-rara.ch/i3f/v20/2673016/0,490,1690,540/full/0/default.jpg) | 6410 | 6411 | 10 | Yes |
| [63747](https://www.e-rara.ch/i3f/v20/2673020/0,2690,1650,540/full/0/default.jpg) | 4597 | 4598 | 97 | Yes |
| [67951](https://www.e-rara.ch/i3f/v20/2673023/0,2730,1690,610/full/0/default.jpg) | 1958 | 1959 | 58 | Yes |

All six of Babbage’s entries for Taylor agree with this copy after applying the printed errata. The numbers alone cannot tell us how Babbage got them. Glaisher’s list picks out exactly the six mismatches in type among the seven rows we checked. We selected the rows from those lists, so the comparison could miss an error that both lists missed.

## Repeat the test

From the repository root, run

```sh
cargo build --release --locked --example rehearsal_graph
python3 -B experiments/013-revisions/taylor.py
python3 -B -m unittest discover -s experiments/013-revisions -p test_taylor.py
```

[taylor.csv](taylor.csv) preserves the single handwritten digit separately from the four printed ones. An empty correction cell means we apply no such change in this exercise. In the last two columns a blank means the row falls outside that list.

[taylor.py](taylor.py) computes the correct endings with [rational bounds](../012-logarithms/check.py). It gives the Rust graph the same seven rows under each policy. Python selects the six verdicts for each audit and sets aside open or contested readings. [The tests](test_taylor.py) also try a conflicting marginal note and check all 16 combinations of withdrawing the two margin readings, the erratum and the assumption about the 5. The graph can tell us how to restore a lost reading because we recorded it first. It cannot predict the contents of an unseen page.
