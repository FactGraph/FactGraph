# The dot under the 1

We read **8086** as the last four digits of the entry for 52943 in Charles Babbage’s table. In the [Bombay copy of 1827](https://archive.org/details/india.history.resource.37569/page/n112/mode/1up), you can find them in row 5294 and column 3. Can we work out what belongs there from the other numbers in the book?

![Part of page 91. In the row above 8086, the last digit of 7101 has a dot underneath.](../../docs/check/page91.jpg)

[Try the experiment in your browser](https://factgraph.org/check/) or open [index.html](../../docs/check/index.html) in a checkout. The page runs offline. Its controls use the [minimal sets of premises](page.rs) for each answer, including alternatives of different sizes. Removing any premise from one such set breaks that route to the answer.

1. Start with 7101, 8003, 8086 and 8167. Allow one bad entry. You should see **8085 without a dot**.
2. Ignore the dot under the 1 in 7101. There’s still a contradiction. We can no longer say which entry to change.
3. Add 6362. We can give the full correction again.
4. Lose the information about the mark under 8003 as well. The digits still follow. The question of the dot reopens.

## Two ways to rule out 8086

Work in units of the last printed place. The entries all start with 4.723, so we can leave that part out. The [rule on page x](https://archive.org/details/india.history.resource.37569/page/n11/mode/1up) says a dot below the last digit means the table rounded up.

* From 8167, step back a little over 82. Even starting at 8167.5 you come in below 8085.5. You can’t round to 8086.
* From 7101, step forward a little under 984.49. We know where to start because of the dot. The original value was below 7101, so we end up below 8085.49. Again we can’t round to 8086.

With at most one bad entry, the same entry must explain both clashes. It’s 8086. Now 8003 has to be right. There’s no dot below its 3, so the true value there is at least 8003. Step forward a little over 82. That leaves us above 8085 and below 8085.5. We need **8085 without a dot**.

Take away the dot evidence for 7101 and our starting point could be as high as 7101.5. The second argument no longer works. But we can step forward from 6362 instead. Even 6362.5 + 1722.99 falls short of 8085.5.

## What each reading buys us

Here are the ranges we use for the true ending at 52943. Each includes the lower end and excludes the upper end. The inequalities for the gaps are strict. We give up a little precision at the lower end so we can use the same convention throughout.

| Number | Ending | Allowed gap to 52943 | Digits alone | Including a mark reading |
| ---: | ---: | ---: | ---: | ---: |
| 52922 | 6362 | 1722.97 to 1722.99 | [8084.47, 8085.49) | |
| 52931 | 7101 | 984.47 to 984.49 | [8084.97, 8085.99) | [8084.97, 8085.49) |
| 52942 | 8003 | 82 to 82.04 | [8084.50, 8085.54) | [8085.00, 8085.54) |
| 52943 | 8086 | 0 | [8085.50, 8086.50) | |
| 52944 | 8167 | −82.04 to −82 | [8084.46, 8085.50) | |

The gap from an argument n is 10⁷ log₁₀(52943 / n). The [proof in Lean](../../proof/Tables.lean) bounds the four gaps using the first two terms of a series and an allowance for the rest. This takes more precision than [the check with addition alone](pencil.md). That check left us with two possible edits.

For every way to set aside up to the allowed number of entries we intersect the remaining ranges. A wrong digit and a wrong mark at the same number cost one entry. A mark only counts when its digits are in use. The readings clash if the ranges have no point in common before we set any entry aside. Without a limit on mistakes we can still report that clash.

The answer gives only what holds throughout the surviving ranges. If we lose the reading of 8086 itself, four other entries can still predict 8085 under the one-error limit. To challenge the reading of an entry, we need to have that reading. If 8086 fails the test, it still takes a look at the page to tell a printing error from a transcription error. We can also [compare three copies](copies.md#a-dot-below-the-last-digit).

An open answer means that the selected bounds do not settle a question. It might still have a unique answer from a more precise calculation. The question of whether this mistake descends from [an older table](copies.md#a-dot-below-the-last-digit) stays open even with all the figures in hand.

## A wrong number can still tell us something

With one mistake allowed, hide just the entry at 52943. Both of the following examples respect the exact gaps between the five numbers. Imagine shifting the whole row of underlying values up or down together. This is a test of what we can infer from differences alone.

| Possible ending before rounding at 52943 | What we would write there | What we would expect at 52942 | Visible mistakes |
| ---: | --- | --- | --- |
| 8084.99 | 8085 with a dot | 8003 with a dot | One. We read 8003 without a dot. |
| 8085.25 | 8085 without a dot | 8003 without a dot | None |

Both shifts give the same four visible endings and the dot under 7101. We can’t choose the mark at 52943. Bring back the reading **8086**. That’s a mistake under either shift. The first now needs two mistakes, so only the second of these two examples survives.

The true logarithm is fixed. These shifts are two solutions to the problem we gave the graph, which omits the absolute value. The [hidden theorem](../../proof/Tables.lean) checks both examples even if the gaps are known exactly. The upper and lower bounds above show why **every** surviving solution has the same digits and mark.

## Which missing readings would help?

Under the one-error limit we need **8003 without a dot** and **8086**. Add any two of these three checks to establish the full correction.

* 6362 at 52922
* 7101 with a dot at 52931
* 8167 at 52944

The three pairs give all the minimal ways to get the full correction from this list. If one mark is illegible, the query can tell us which alternative would suffice. It can’t promise that another scan will show it.

The [tests](../../tests/page91.rs) try three choices for each reading. We can use it now, consider restoring it, or leave it out entirely. Across three error policies that gives 6,561 cases. For each case we check all four claims against a separate search through every subset we’re willing to add. We also check that allowing two errors leaves the mark open even with every reading present.

## How do we know the graph didn’t miss a reason?

Imagine we forgot to tell the graph that dotted 7101 and 8086 clash. It would still list two ways to spot the problem. Check 8086 against 6362 or against 8167. It would say that hiding 6362 and 8167 removes the evidence of a clash. You could verify every step against the recorded rules and miss the omission.

We can check the graph against the arithmetic directly. Keep the logarithms at their exact distances apart and slide the scale up and down. Count an entry once if its digits, its mark or both are wrong. Only count a mark when you can see the digits too.

| Suppose the value at 52943 is | Each of these visible entries would have to be wrong | A value that gets every other entry right |
| --- | --- | ---: |
| At least 8085.50 | 6362, dotted 7101, 8167 | 8085.51 |
| Below 8084.50 | 7101, 8003, 8086 | 8084.49 |
| Below 8085 | Undotted 8003, 8086 | 8084.99 |

Take the first row. With one error allowed, seeing any two of those three entries rules out 8086. If you see just one, try 8085.51. It agrees with every other reading, including 8086. The middle row gives the other end of the rounding interval for 8085. The last row tells us when the digits fix the mark too.

The examples in the right column use the actual distances between entries. The [proof](../../proof/Page91.lean) goes further. Choose any four gaps strictly inside the original bounds. The example values may have to move slightly, but **the same three counts still work**. We check the program’s reasons against those counts for every selection of readings. We also check every minimal way to remove support under the selected assumptions.

In the example where we deliberately forgot about dotted 7101, the [check on the two lists](../016-shared/#can-the-list-itself-be-checked) passes. The comparison with the arithmetic fails.

## What if we cover 7101 instead?

Keep 6362, undotted 8003, 8086 and 8167. Allow one mistake. The clashes with 6362 and 8167 force the mistake to be 8086. Now we can trust 8003 and 8167.

We can work out that 52931 should end in **7101 with a dot**. We’d already seen that dot on the page. This checks the reasoning after the fact.

The four gap bounds used by the graph are precise enough for all four original questions. They’re too loose for this one. For example, try the following gaps from 52943. All four lie strictly inside the original bounds.

| Number | Starting at 8085.48 | Implied ending |
| --- | ---: | ---: |
| 52922 | subtract 1722.985 | 6362.495 |
| 52931 | subtract 984.475 | 7101.005 |
| 52942 | subtract 82.02 | 8003.46 |
| 52944 | add 82.01 | 8167.49 |

These invented gaps fit everything we kept except 8086 and give **7101 without a dot**. With [tighter bounds](../../proof/Tables.lean), 8167 puts the target below 8085.471. Step back more than 984.476 and you land below 7101. Undotted 8003 puts the target above 8085.031. Step back less than 984.481 and you stay above 7100.55. That fixes the rounding and the mark.

What did 6362 contribute? Without it, the error could be 8167. Both versions of 7101 fit again, even with the exact gaps. The extra question uses a separate proof. The offline page still uses the original four bounds.

## What the graph does

We chose the five entries after checking the value. The one-error limit is an assumption to try. We don’t use the example to estimate error rates in the book.

The [Rust example](../../examples/page91.rs) records the four proved bounds together. Their use requires the seven-place scale and the common prefix. A reason that depends on a mark also depends on the rounding convention. The two error limits are separate assumptions. There’s no probability model.

The interval calculation supplies the reasons once. FactGraph tracks which ones survive as we withdraw a reading. With all five numbers and both marks there are seven minimal ways to infer the digits under the one-error limit. Four disappear if the dot below 7101 becomes illegible. Losing 6362 as well breaks the other three. These reasons share inputs from the same page. Counting them gives no measure of confidence.

```sh
cargo run --locked --release --example page91
cargo run --locked --release --example page91 -- --missing
cargo run --locked --release --example page91 -- --reasons
cargo run --locked --release --example page91 -- --json
cargo test --locked --release --test page91
python3 -B -m unittest discover -s experiments/012-logarithms -p test_page91.py
make proof-tables
python3 -B experiments/012-logarithms/prove_page.py --emit > /tmp/page91.lean
```

`make proof-tables` runs the [proof and the checks on the actual output](prove_page.py). The last command only writes out the complete proof so you can inspect it. To check that file on another machine you need Lean and Mathlib at the [pinned version](../004-cyrus/lean-toolchain).

[The tests](../../tests/page91.rs) check all 384 combinations of seven readings and three error policies. A second calculation walks the number line and counts how many readings each point violates. The test checks the saved [display rules](../../docs/check/rules.css) against a fresh export. To regenerate them, run `cargo run -q --locked --release --example page91 -- --css > docs/check/rules.css` from the project root.

The [independent Python check](test_page91.py) calculates the absolute logarithms with rational bounds. It verifies the gap estimates and the correction. Those absolute answers never enter the graph. Lean checks the inequalities about real numbers. The certificate covers the four answers under the three stated policies. It fixes the prefix, rounding rule and meaning of the marks. It keeps the record of the gap bounds available while we vary the seven readings. Only the clash question is answered without an error limit. The reading of the scan, the translation into Lean and the Rust implementation in general are separate things to check.

The [original crop](https://iiif.archive.org/image/iiif/3/india.history.resource.37569%2F37569_jp2.zip%2F37569_jp2%2F37569_0112.jp2/317,2059,754,504/max/0/default.jpg) comes from the Bombay Branch of the Royal Asiatic Society’s copy on the Internet Archive. [readings.json](readings.json) lists exactly the evidence we took from it. A blank mark means we chose to use the digits alone for that entry. The 6 in 8086 has a visible dot. Leaving that mark out tests the reading 8086 either way.
