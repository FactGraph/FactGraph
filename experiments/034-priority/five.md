# One answer holds up four arguments

Here is a record we made up to try the [short calculations](short.md). Four letters stand for four benefits. Each goes to a different person. XX gives X to two people. HL gives H to one person and L to another. All six replies come from one person. The letters could describe quite different benefits from the ones in the [opening question](README.md).

| Reply | Preferred | Other option |
| --- | --- | --- |
| A | XX | HL |
| B | XY | H |
| C | YL | X |
| D | XL | YY |
| E | LL | Y |
| F | H | LL |

Would this person choose five Ls over one H? What if they took back reply E? [Try the six replies in your browser](https://factgraph.org/try/?case=five).

## A calculation you can do by hand

Assume that each letter keeps the same positive value and that we add across people. Reply E puts Y below two Ls. Reply C now puts X below three Ls. By B, H falls below X plus Y. That puts H below five Ls.

Drop E. Add C and D.

$$
Y+L>X \qquad X+L>2Y
$$

Cancel X and one Y. That leaves $2L>Y$ again. We can also do without B. Reply A says $H+L<2X$. Since $X<3L$, we still get $H<5L$.

Here are all the smallest sets of replies that establish the bound. Coefficients tell us how many copies to add. For each row, add the preferred baskets and subtract the others. The result should be five Ls minus one H.

| Replies | Calculation |
| --- | --- |
| A C D | A + 4C + 2D |
| A C E | A + 2C + 2E |
| B C D | B + 3C + 2D |
| B C E | B + C + 2E |

F was worth recording. It tells us what the person prefers at two. At four the replies leave the choice open. The first two lists below fit every answer and choose differently at four. A list can make H worth as close to five Ls as we like. Move from the third list towards either of the others by any positive fraction.

| Values | H | X | Y | L |
| --- | ---: | ---: | ---: | ---: |
| Choose one H over four Ls | 4.3 | 2.7 | 1.8 | 1 |
| Choose four Ls over one H | 3.5 | 2.7 | 1.8 | 1 |
| At the limit, allowing ties | 5 | 3 | 2 | 1 |

## How do we know we found every way?

If none of the four calculations survives, at least one of these three changes has happened. Start with either of the first two lists. Add as much as you like to each letter named in the right column. Give each named letter the same increase.

| Replies set aside | Increase |
| --- | --- |
| C | H and X |
| Both A and B | H |
| Both D and E | H, X and Y |

Every remaining reply still holds and L stays fixed. H can go above five Ls or any other multiple. If you can check those three lines, you can check that the four calculations cover every case. With the full record, C is the only reply whose removal alone changes the answer at five.

## What should travel with the conclusion?

There are 64 possible subsets of the six replies. In 18 of them the ceiling is five. If you kept just the shortest sum, B + C + 2E, you could justify the ceiling in only eight. Any one of the other sums also covers eight. A table of the four sets is enough to recover all 18.

[Open the argument at five](https://factgraph.org/try/?case=five). Expand **Add A + 4C + 2D** to see what cancels. Take away one reply or set aside the rule for adding while keeping all six replies. FactGraph also shows what those changes do to the claims about X and Y. The rule for adding is a separate premise. Without it, we still have the answers to E and F.

The [graph](../../docs/try/five.graph) records which replies each argument needs. It doesn't record that C occurs four times in the first calculation. Using it only three times gives the same list of premises and the wrong sum. The [arithmetic check](five.py) catches that error. The [page](../../docs/try/five.js) also adds each sum from the original replies before showing it. Edit a rule and the page leaves the arithmetic to you. A second test removes one of the two final rules in the graph. The conclusion still stands on the full record. Two of the reasons disappear, which the [comparison](test_five.py) catches.

Run from the repository root.

```sh
python3 -B experiments/034-priority/five.py
cargo build --locked --release --no-default-features --example rehearsal_graph
python3 -B -m unittest discover -s experiments/034-priority
```

The first command uses only Python 3.10 or later. The comparison checks six claims under all 128 settings of the six replies and the rule for adding. Turning a reply off means setting it aside. Reversing the choice would give us a new record to check.

To check the displayed terms and sums, [serve the site locally](../032-reader/#check-the-reader) and run [the browser check](browser.cjs) with Playwright installed.

```sh
node experiments/034-priority/browser.cjs
BROWSER=webkit node experiments/034-priority/browser.cjs
```
