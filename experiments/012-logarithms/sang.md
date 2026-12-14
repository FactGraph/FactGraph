# Can a careful reader spot a wrong digit without another book?

In a [letter printed on page 300, January 1873](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/ADFB0A4C4DAA3970A9A0E01452C2B668/S2046167400044219a.pdf/div-class-title-mr-sang-s-seven-figure-logarithms-div.pdf#page=3), Edward Sang described how someone might have spotted an error at 52943 in a table of common logarithms.

The three printed endings are 8003, 8086 and 8167. The outer two have an exact whole-number average of **8085**. The middle entry misses it by one. Could a correctly rounded table ever look like that?

## Prediction recorded before the sweep

Sang gives one exception centred at **12736** and says there is no further one through 200000. We will test the following reading, including the exception even if the prediction fails.

1. Calculate log base 10 of every integer from 10000 to 200000 inclusive. Round each value to the nearest unit in the seventh decimal place. Retain the whole number and all seven places. Carry across column and page boundaries.
2. Test every consecutive triple entirely in that range. The middle argument runs from 10001 through 199999. Record a hit when the outer entries sum to an even number of units but the middle entry differs from half that sum.
3. Expect exactly one hit at 12736. Sang’s three endings there are 9989, 0331 and 0671. The first step crosses a multiple of 10000 units. Ignoring that carry would test a different rule.
4. Repeat with just the wrong ending 8086 inserted at 52943. Expect one extra hit there. Also check both adjacent triples, which share the altered entry. Report any other change.
5. Check the previously transcribed error at 24626 separately. Its two neighbours in the 1827 book end in 3762 and 4115. The sum is odd, so Sang’s rule cannot flag the middle of that triple. Inspect the neighbouring triples too.

Use upper and lower bounds to settle the rounding at every number. If an interval is too wide, report it or refine it. An independent implementation should check the entire sequence of rounded values before comparing the list of hits.

This tests Sang’s numerical observation. It cannot establish how the error came to anyone’s attention or whether they used this rule. A correct triple that triggers the rule is a false alarm. A changed digit can pass undetected.

## Results

We kept [the original prediction](https://github.com/FactGraph/FactGraph/blob/f8681fd/experiments/012-logarithms/sang.md). We got point 4 wrong. Our version of Sang's test flags **two** extra entries when only one has changed.

| What we put in the table | Where the test raises an alarm |
| --- | --- |
| Correct rounding throughout | 12736 |
| 8086 instead of 8085 at 52943 | 12736, **52943**, 52944 |
| 3940 instead of 3939 at 24626 | 12736, 24625 |

The test flags 52944 because the average of 8086 and 8250 is 8168. The correct entry there is 8167. It flags 24625 because the average of 3586 and 3940 is 3763. The correct entry there is 3762.

An alarm tells a reader where to look. Changing each flagged entry to the average would introduce errors. At 24626 the reader would even leave the original mistake in place.

We transcribed [three lines on each page](bombay.csv) from the Bombay copy. Check the digits on [page 35](https://archive.org/details/india.history.resource.37569/page/n56/mode/1up) and [page 91](https://archive.org/details/india.history.resource.37569/page/n112/mode/1up). Each line supplies ten entries. The prefix includes the whole part of the logarithm and the first three decimal places. Append the four digits in the chosen column to get the integer used by the programs.

## How often would a slip escape?

After the first sweep we tried adding one unit to each interior entry in turn. We then tried subtracting one. We restored the original value between trials. We counted only alarms absent before the change, so the pre-existing hit at 12736 never earns credit.

| Outcome | Edits |
| --- | ---: |
| New alarm at the changed entry, possibly elsewhere too | 191,168 |
| New alarm only on one or both neighbours | 94,404 |
| No new alarm | 94,426 |
| Total | 379,998 |

About a quarter of these edits pass without a new alarm. This is a count of trials we chose. We have no estimate of how often printers made each kind of mistake.

## Two ways to check all 190,001 values

Run from the repository root. Neither program fetches data.

```sh
python3 -B experiments/012-logarithms/series.py
cargo run --locked --release --example sang
```

[series.py](series.py) starts with the natural logarithm of 10000. It adds the logarithm of each successive ratio using a power series. Integer bounds keep track of the accumulated rounding error and include the tail of the series.

[sweep.rs](sweep.rs) raises each input to the tenth power eight times. The decimal exponent of the result gives the first eight places of its common logarithm. The program keeps the exponent separate and rounds the two bounds outward after every multiplication. It refuses an entry if the two exponents disagree about the answer at seven places.

Both runs gave the same SHA-256 digest. Each value is an integer in ten-millionths, written as ASCII digits followed by one line feed.

```text
85e718212c2a277665dbe696dc5f44296da89574fdff443253131e703718ebbd
```

[The follow-up](pencil.md) uses the change in the spacing to find a suspect digit. It also shows how two errors can lead to a confident but wrong correction.

[Python tests](test_series.py) and [Rust tests](../../tests/sang.rs) check the digest and the locations of the alarms. The two calculations start from the same definition of the table. Agreement cannot tell us what anyone printed. See [the scans and errata](copies.md) for that question.
