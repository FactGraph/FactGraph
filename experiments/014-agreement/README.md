# Can the towns agree before they settle the forecast?

Two fictional towns want to build a shared flood project. It costs 12 credits. Neither town knows how much it stands to gain. They disagree about the forecast but accept the same three possibilities.

Each town wants to come out ahead, even under the least favourable of those possibilities. Can they sign a deal now?

| Possible outcome | Benefit to North | Benefit to South | Possible meter readings |
| --- | ---: | ---: | --- |
| South benefits more | 5 | 11 | S |
| Equal benefits | 8 | 8 | S or N |
| North benefits more | 11 | 5 | N |

The benefits are in credits before either town pays. The numbers and the meter are invented. It takes an hour to get the reading. A four-hour assessment would tell the towns exactly which row applies. They have separate budgets for staff hours and construction.

No fixed split works. North needs to pay less than 5 in the first row. South needs to pay less than 5 in the last row. Together those contributions couldn't cover 12.

Open [One river, two towns](index.html) from a local checkout in a modern browser. Switch the meter from S to N. Try the same deal with whole credits.

## What do they need to find out?

Try asking whether both would accept paying 6 each. The middle row says yes. The other two say no. Either meter reading leaves both answers possible.

Try any question about the outcome. Write down its answer for each row before you read the meter. **If you can always recover the answer from the meter, you wrote the same answer three times.** S can mean either of the first two rows, so their answers must agree. N connects the last two rows in the same way.

The towns can use the meter to agree on a payment rule.

| When the meter reads | North pays | South pays | Smallest gain for either town |
| --- | ---: | ---: | ---: |
| S | 4.5 | 7.5 | 0.5 |
| N | 7.5 | 4.5 | 0.5 |

On S, North gets at least 5 and South gets at least 8. Subtract the payments. Both towns gain at least half a credit in every case. On N their positions reverse.

Each reading rules out one row. Which fact you learn depends on which reading you get. The question “Is there a deal here?” has the same answer in all three rows. Yes. The meter lets the towns choose a deal that works in both remaining rows. They can still disagree about which row applies.

## Where the deal breaks

If the towns can transfer only whole credits, **the meter stops being enough**. On S, North must pay strictly between 4 and 5. On N it must pay strictly between 7 and 8. Allow payments in half credits and the rule above is the only one on that grid.

If each town accepts breaking even, North can pay 4 or 5 on S and 7 or 8 on N. That's four rules. The meter hasn't improved. The terms have changed.

| Terms | No reading | One-hour meter | Four-hour assessment |
| --- | ---: | ---: | ---: |
| Breaking even allowed, whole credits | 0 | 4 | 125 |
| Breaking even allowed, half credits allowed | 0 | 9 | 729 |
| Both must gain, whole credits | 0 | 0 | 27 |
| Both must gain, half credits allowed | 0 | 1 | 343 |

Each number counts complete rules for paying the bill. A rule picks a split for every possible reply. Having more ways to pay doesn't make any one of them fairer or more likely.

Change one assumption at a time.

* A blank reading possible in all three rows leaves no guaranteed way to build. If all the towns want is to avoid a loss, they can agree to cancel. They could also have cancelled without buying a reading.
* Suppose the meter has an extra fee that comes out of the same budget as the project. To guarantee a gain of at least *g* for each town, **fee + 2g ≤ 1**. The two towns always gain 16 in total before paying. On S, North can count on only 5 and South on only 8. Those two worst cases occur in different rows. The payment rule has to cover both, so the towns can commit only 13 between them before allowing for their gains. On N the same bound applies. This condition is also sufficient when the fee, gain and payments are in multiples of half a credit. Any positive fee on that grid uses up the room for a strict gain. If the towns pay a nonrefundable fee before a blank reading, cancellation costs them the fee.
* A reply outside the list sends the decision back to the towns. Nothing in the model establishes that the list covers every possibility. We assume the meter is public, the parties accept the reading and neither can change it to get a better price. The example says nothing about honest reporting of benefits.

## What the graph did

We used the [question planner](../../src/questions.rs) to ask whether the two towns can each pay 6. It correctly picked the four-hour assessment. Then we tried a different question. For each reply, is there **some** split with support from both towns in every compatible row? The [example](../../examples/agreement.rs) gives the [decision checker](../../src/decisions.rs) a list of proposed splits. It checks them under the same forecasts.

Each row is a view. One town's valuation can be enough to veto a split. Both valuations are needed to support it. If a valuation goes missing, an offer can lack support without anyone vetoing it. The tests check which extra assumption would settle that offer. They also check that a valuation from an incompatible row can't supply it.

For one payment on a common grid, it suffices to compare the largest minimum with the smallest maximum. A different menu can defeat that shortcut. Suppose three rows permit {A, B}, {B, C} and {A, C}. Every pair has a deal in common, yet the three together have none.

Suppose a meter can show a letter. Try these two meters on the same set of offers.

| Forecast | Both councils would accept | First meter | Second meter |
| --- | --- | --- | --- |
| 1 | A or B | x or y | x or blank |
| 2 | B or C | y or z | y or blank |
| 3 | A or C | x or z | z or blank |

Both meters have two possible replies per row. Pick any two rows. Each meter has exactly one reply that could come from either row. **Neither meter can reliably distinguish even one pair of forecasts.**

With the first meter the councils can still sign. On x, choose A. On y, choose B. On z, choose C. With the second, try writing a rule for a blank. All three rows are possible. No offer works.

This is a different menu from the river project. The [tests](../../tests/decisions.rs) try both meters. [How the check works](decisions.md) explains what happens when a council hasn't said which offers it would accept.

## Check it

From the repository root, run

```sh
cargo run --locked --release --example agreement
cargo test --locked --release --example agreement
python3 -B -m unittest discover -s experiments/014-agreement
make proof-agreement
```

[The page test](test_payments.py) reads the amounts in the HTML. For all 36 settings, it checks the displayed bill, the available splits and the count of complete rules. Each payment has to be on the selected grid. If the bill is 12.5 credits and the councils can only pay whole credits, even a perfect forecast cannot help.

Pass `-- --json` after `--example agreement` on the first command to see every permitted share. That output uses half credits and a zero fee. The [Rust tests](checks.rs) also enumerate complete payment rules directly from net gains. They try fees from zero through three credits. [Lean](../../proof/Agreement.lean) checks the argument about fixed questions, the payment inequalities, the fee limit and the result for intervals. It uses the Lean version pinned in experiment 004. The proof and the Rust program are separate encodings. The proof doesn't check the program or the forecasts.

## Related work

[Contingent agreements](https://www.pon.harvard.edu/daily/dealmaking-daily/contingent-contract/) let parties specify what they'll do if a particular outcome occurs. [Javdani and colleagues](https://proceedings.mlr.press/v33/javdani14.html) study how to choose tests when several hypotheses admit the same decision. Our example compares a short menu and assigns no probabilities. The middle row also illustrates the connected components behind [Gács and Körner's common information, as explained by Prabhakaran and Prabhakaran](https://arxiv.org/pdf/1206.1282#page=6). We use only the pattern of possible replies.
