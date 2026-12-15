# The right reasons can add up wrong

[Open the six choices](https://factgraph.org/try/?case=five). There are four arguments for preferring five Ls to one H. Try the first one. The crucial step is how often to use reply C.

| Reply | What it gives us |
| --- | --- |
| A | Two Xs beat H plus L. |
| C | Y plus L beats X. |
| D | X plus L beats two Ys. |

A and two copies of D put four Xs on the preferred side. We need four copies of C to cancel them. With only three copies the same replies would give us $X+4L>H+Y$. That leaves work to do.

## Two ways to see the mistake

We served an altered [calculation](../../../docs/try/five.js) to one browser tab. The first sum used C three times. The verdict was still **Supported**. All four sets of premises still appeared. The page refused to show that sum and the [browser test](../../../experiments/034-priority/browser.cjs) failed at the missing calculation. The other three sums still appeared. We also changed a zero to 99 on screen after the page had done its arithmetic correctly. The same test rejected the displayed row.

The distinction matters if someone saves [the graph alone](../../../docs/try/five.graph). It tells them which premises to revisit. They need [a separate argument](../../../experiments/034-priority/five.md) to check the arithmetic. Four uses of C amount to one answer from the person.

## What we ran

On [`69e2423`](https://github.com/FactGraph/FactGraph/commit/69e2423) we used Chromium and WebKit at widths of 360 and 1,280 pixels. Each combination gave the same result.

* Opening the link took us straight to the claim about five Ls. We checked all 128 settings of the switches. The claim had support in 18. Each of the four sums applied in eight. The sets overlap.
* We opened the addition under every surviving argument. We checked the coefficients against the visible reply names, multiplied out the two sides and checked every number in the table. We checked the page against the six invented answers. A change to the example itself needs a new review.
* Adding a comment left the example intact. Deleting one support rule left two reasons. The prepared calculations disappeared. A reader who changes a rule has to supply a new justification.
* In an early version of the test we tried to restore a damaged cell using the visible text of a closed table. The check failed even after the repair. We now save the underlying text for the repair and read the entries on screen with the table open.
* The [earlier browser comparison](../../../experiments/032-reader/browser.cjs) passed again on all 256 versions of the van story. The [native comparison](../../../experiments/034-priority/test_five.py) covered all six claims of the new example at all 128 settings.

For a replay, follow [these instructions](../../../experiments/034-priority/five.md#what-should-travel-with-the-conclusion). The browser tests serve a deliberate error to a local tab. They leave the distributed files alone.

## What a reader might tell us

The direct link removes the import and two steps through the claims. We can't infer that the explanation is easier to follow. We have no report from a reader yet. A useful test would be to ask someone to account for the four copies of C, then let them change the example. Can they spot the first step where the original calculation stops working?
