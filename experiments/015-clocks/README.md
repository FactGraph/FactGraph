# The hour that happened twice

The gate log says a van entered at 02:04. A second log says the bell rang at 02:30. Could the bell have rung first?

Yes. In Auckland on [5 April 2026](https://www.nrc.govt.nz/media/1etee1qz/tide-tables-2025-2026.pdf#page=2) the clocks [went back from 03:00 to 02:00](https://www.timeanddate.com/time/change/new-zealand/auckland?year=2026). The first 02:30 came 34 minutes before the second 02:04.

We invented the logs. Assume each one gives the right local date and time for the event. Both clocks followed [Auckland’s rule](https://www.timeanddate.com/time/zone/new-zealand/auckland?year=2026). We take the seconds as zero for the gaps below. No order is known from the files themselves.

| Van’s hour | Bell’s hour | Same hour? | Van in UTC | Bell in UTC | First event |
| --- | --- | --- | --- | --- | --- |
| First | First | Yes | 13:04 | 13:30 | Van by 26 min |
| First | Second | No | 13:04 | 14:30 | Van by 86 min |
| Second | First | No | 14:04 | 13:30 | Bell by 34 min |
| Second | Second | Yes | 14:04 | 14:30 | Van by 26 min |

All the UTC times fall on 4 April. The first hour uses UTC+13 and the second uses UTC+12.

## What if the reports clash?

Open [index.html](index.html) from a local checkout. The controls change three reports about the first three columns. The dates and clock readings stay fixed.

The initial reports say **first, second, same**. At least one is wrong. Drop any one report and the remaining two always put the van first. We still don’t know whether the gap was 26 or 86 minutes.

Allow up to two wrong reports. Even then the van came first. Look at the only row with the bell first. It disagrees with all three reports.

Now change just “same” to “different”. The reports agree exactly with the second row. Under the same two-error limit **every row fits**. Any two rows differ in exactly two of the first three columns. With complete reports that agree, there can be zero or two errors. With complete reports that clash, there can be one or three.

Only one of the four possible clashes settles the order this way. Try **second, first, same**. Two ways to set aside a single report put the van first. One puts the bell first. We have no grounds for odds of two to one.

The error limit is an assumption. Discovering a contradiction could give you a reason to change it. One damaged file could corrupt all three reports. If you calculate the third answer directly from the first two as you read them, a clash is impossible.

## What can we say for sure?

Say we want to publish just one accurate statement. It can say which hour the van arrived in, which hour the bell rang in, whether those hours match or which event came first. Each question has two possible answers, so there are eight statements to choose from.

The [decision checker](../014-agreement/decisions.md) tests all eight. The first three columns of any two histories agree in exactly one place. That gives us something to say for any pair. Can we say anything for three?

With at most two errors, **first, second, same** leaves rows 1, 2 and 4. The only statement that works in all three is “the van arrived first”. Change the reports to **second, first, same** and rows 1, 3 and 4 survive. Every one of the eight statements is wrong in at least one of those histories.

We give the checker the three answers together. Treating each field as a separate question would allow three wrong replies when the limit was two.

## Which records should we ask for?

For this question, assume every reply we obtain is accurate. Each request costs one unit. We choose the requests up front and want a guarantee across all four histories.

| What could go missing? | Fewest requests that guarantee the order |
| --- | --- |
| Nothing | Two. Any pair works |
| At most one field | All three |
| A lost hour field takes the comparison with it | No guarantee |
| All fields could be missing | No guarantee |

A comparison saved separately can survive the loss of an hour field. A comparison computed on demand from the two hour fields cannot. The numerical relation between the answers is identical in both cases.

The [graph](../../examples/clocks.rs) also gives a smaller answer to a different question. One true reply can suffice if it says the van was in the first hour, the bell was in the second or the two offsets matched. It always takes at least two replies to establish that the bell rang first.

## What the code checks

* The [Rust tests](checks.rs) compare the graph with all completions of the 27 ways to supply or omit the three fields. Four combinations clash. For those, the tests check each minimal withdrawal. With a consistent set of reports there is nothing to repair, even when two of the reports could be wrong.
* The example counts mismatches with each full history separately from the graph’s repairs. Missing fields cost no errors. No history fits when the reports contradict the error limit. An unsettled order means at least one history fits each order.
* The [question planner](../../src/questions.rs) treats the allowed patterns of loss as part of each view. The one-loss case has 16 views. We assume no probabilities.
* [Python](clock.py) walks forward minute by minute in UTC and finds both occurrences of each local time. It checks all 108 report and error settings by setting fields aside. It also checks every subset of requests against the full reply tuples.

The Python check illustrates a trap. With one shared `ZoneInfo` object, [local comparison and subtraction ignore the repeated-hour flag](https://peps.python.org/pep-0495/#temporal-arithmetic-and-comparison-operators). Subtraction gives the same 26 minutes in all four cases. A set of the local timestamp pairs has **one** member. Once you know which occurrence a record describes, converting each timestamp to UTC preserves all four pairs. [The default value of `fold`](https://docs.python.org/3/library/zoneinfo.html#using-zoneinfo) cannot tell you which occurrence a missing field meant.

## Run it

Use Python 3.10 or later with the IANA time zone database available to `zoneinfo`. From the repository root with the default Cargo target directory, run

```sh
cargo test --locked --release --example clocks
cargo run --locked --release --example clocks
python3 -B experiments/015-clocks/clock.py --check target/release/examples/clocks
python3 -B -m unittest discover -s experiments/015-clocks
```

Use `--json` on the compiled binary for the full table. Zero means first hour or same hour. One means second hour or different hours. A missing report is `null`. The indices in `possible` start at zero and follow the table above. The claim tested in each history is “the van arrived before the bell”.

To regenerate [rules.css](rules.css), add `--css experiments/015-clocks/rules.css` to the Python check. The tests compare that file with the checked cases.
