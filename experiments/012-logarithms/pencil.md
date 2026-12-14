# Which entry would you change?

On [page 35 of the Bombay copy](https://archive.org/details/india.history.resource.37569/page/n56/mode/1up), two short sums disagree with what a correctly rounded table permits. Here are the last four digits at five consecutive arguments. They share a prefix, so we can leave it out.

| Argument | 24624 | 24625 | 24626 | 24627 | 24628 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Printed | 3586 | 3762 | 3940 | 4115 | 4291 |

Take the left and right numbers and subtract twice the middle. Call this difference **D**. In this part of a seven-place table, D must be **−2, −1, 0 or 1** for entries one to four steps apart. The proof is below.

* The first three give 3586 + 3940 − 2 × 3762 = **2**.
* The middle three give 3762 + 4115 − 2 × 3940 = **−3**.
* Take every second entry. 3586 + 4291 − 2 × 3940 = **−3**.

Only **24626** occurs in all three failed checks. If there’s just one wrong entry, it has to be that one.

## The position and the value are different questions

All the triples one and two steps apart in our [30 entries on page 35](bombay.csv) admit two replacements for 3940. Both 3938 and 3939 pass.

Now take three steps each way from 24626. At 24623 and 24629 the printed digits are 3410 and 4468. With 3938 between them, D is 2. With 3939 it is 0. Of the two candidates **only 3939** survives. It agrees with [the errata](https://archive.org/details/india.history.resource.37569/page/n13/mode/1up). We used no logarithms to choose it.

Try [page 91](https://archive.org/details/india.history.resource.37569/page/n112/mode/1up). Among our 30 entries only one triple fails, even if we look four steps away. Its values are 8086, 8167 and 8250. D is 2. Two different edits pass every check.

| Change one entry | 52943 | 52944 | 52945 |
| --- | ---: | ---: | ---: |
| First possibility | **8085** | 8167 | 8250 |
| Second possibility | 8086 | **8168** | 8250 |

The table [from 1628](copies.md#how-many-of-vlacqs-errors-were-still-in-the-book) gives a way to choose between them by addition. [Four gaps on page 91](page91.md) let us choose without a second book.

## How far can we trust this?

We tried the same 379,998 single changes as in [the test of Sang’s rule](sang.md). The search sees the changed table. We never tell it how big a change to look for. A replacement can be any whole number of units that passes every check. One failed triple limits each of its three entries to at most four possible values.

| Result | Consecutive only | Spacings 1 through 4 |
| --- | ---: | ---: |
| No alarm | 158,802 | 66,905 |
| Several single replacements work | 221,196 | 111,191 |
| Exactly one single replacement works | 0 | 201,902 |

For consecutive triples, 15,405 edits leave only one position common to all failures. Every one of those still permits more than one replacement. With all four spacings, 261,308 edits leave just one common position. The 201,902 in the table are a subset of those.

**Two errors can fool the check into recommending a third.** Take the 30 correctly rounded entries from 10060 to 10089. Add one to the last place at 10072 and 10073. Now the only single change that passes all four spacings is to add one at 10074. That entry was right. This is a constructed example. Nobody has to have made these mistakes in a book.

## Why those four integers?

Write S(n) = 10⁷ log₁₀(n). Before we round, the difference for spacing h is

```text
S(n−h) + S(n+h) − 2S(n) = 10⁷ log₁₀(1 − h²/n²).
```

It is negative. Its magnitude is at most 10⁷ h² / ((n² − h²) ln 10), using ln(1+x) ≤ x. For n ≥ 10000 and 0 < h ≤ 4 this is less than one. Rounding the two outside entries changes their sum by at most one. Rounding the middle can change twice its value by at most one more.

That puts D strictly between −3 and 2. It has to be an integer. Passing this test is necessary for a correctly rounded table. Many other sequences pass too.

## Reproduce the checks

```sh
cargo run --release --locked --example sang
cargo test --release --locked --test sang
make proof-tables
```

[The search](pencil.rs) starts with every violated triple. It considers only positions common to all failures. A proposed change must fix the first failure and pass every triple it touches. No other triple can change. For speed, when injecting a slip into a clean table the experiment only collects failures touching the edit. The solver receives the full failure list.

[The tests](../../tests/sang.rs) also check all 262,144 strings of nine numbers drawn from 0 to 3. Whenever a check fails, they try every replacement from 0 through 11 at every position. [The Lean proof](../../proof/Tables.lean) establishes the four-integer rule for real logarithms and the specified rounding error. The Rust implementation and the reading of the scans get separate checks.
