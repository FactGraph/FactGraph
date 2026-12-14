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
