# What if we ask the questions in a different order?

07:30 UTC, after trying [two orders](README.md). The even split rule filled in 92 choices incorrectly. File order gave 106. Both hid a contradiction on exactly 77 people's sheets until we checked the guesses. Checking half the skipped questions on each sheet instead of all on half the sheets gave us 4.6 extra discoveries in expectation under the even split rule. I had bet on at least five.

This suggests a way to use the [support graph](../../../src/support.rs) to check adaptive interviews. Our graph already finds every minimal way to set aside conflicting premises. Give it one observation per answer and one conflict for each minimal group that can't fit positive prices. Compare the repairs with the possible guesses when we let the interviewer pick the order freely.

## Prediction

The final guesses we can get are **exactly** the ways to make the record fit by changing an inclusion-minimal set of replies. “Minimal” means that no proper subset works. There may be a shorter way that changes different answers.

The guessed sheet agrees with everything we asked. If changing a strict subset works, that sheet also agrees and we couldn't have finished. Conversely, try all the questions where one desired sheet agrees with the person. Skip any on which the surviving sheets agree. The desired sheet stays possible. When we finish those questions, any other survivor would need strictly fewer changes inside the same set. That would contradict minimality.

We know from the first replay that none of the pairs is forced in isolation. So for **every** question there is an order in which we can ask it and get it right. This even applies to the 27 mistakes in round thirteen that survived losing any one other answer.

## Test and stopping point

* Use FactGraph on all incompatible records and compare every repair with the possible outcomes from actually branching on the choice of next question. Test that the order constructed above gives each one. A mismatch takes priority over more analysis.
* Count people for whom the number of possible errors varies. Among the 27 people above, how many errors can we make on one sheet? Report the sum of minima and maxima when we can choose the order separately for each completed sheet. These are hindsight limits.
* I expect a spread of at least 50 errors between those limits. I expect at least one of the 27 to allow a different outcome with four or more errors.
* Give this twenty minutes before a public illustration. A useful illustration should let someone see how the same replies make two incompatible guesses seem inevitable. Leave survey records out. If the price of verifying a repair is prohibitive, show the smallest real obstacle first.

[What happened](results.md) · [What a check can guarantee](checks.md)
