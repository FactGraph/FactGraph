# How to check a proposed lottery

Suppose a sender must name one offer from a menu. The sender knows which row holds. Every row has at least one offer and tells us whether a particular fact holds. An observer knows the menus and the lotteries and hears the chosen offer.

Write P for the row probabilities given that the fact is true. Write Q for those given that it is false. We allow the observer to choose any prior odds for the fact. P and Q stay fixed.

## A check on two rows

For each offer, total up its probability on each side. Divide the true total by the false total to get the likelihood ratio. An offer that can occur only on the true side gets infinity. Set aside offers that nobody ever announces, but **keep them on the menus**.

Pick any true row and any false row that have an offer in common. Check all the announcements the two rows actually make.

> The true row must never announce an offer with a higher likelihood ratio than one the false row announces.

Check every such pair. This suffices even if the rows never use the offer they share.

For [the five calendars](README.md), suppose the team chooses Monday one time in four on AB. Monday has a likelihood ratio of 8. Tuesday has a ratio of 4/3. The true row AD and the false row AB both allow Monday. AD always says Monday and AB sometimes says Tuesday. The check fails.

Choose Monday two times in three instead. Both ratios are 3. The only other reply is Wednesday and the two rows that can say it have no alternative. The check passes.

## Why it works

Pick a threshold t. A guesser says “true” on the set of replies where the likelihood ratio exceeds t. This maximizes the chance of a true positive given the fact, less t times the chance of a false positive given the opposite. Each reply adds its own term. Include it when that term is positive.

Mark every true row that ever prompts a guess of true. Now collect **all allowed replies** on those marked rows, including replies with zero tickets. Call the resulting set E.

* Under any competing rule, every marked true row still has to use E.
* Any false row that could use E shares an offer with a marked row. By the pair check, every reply it actually gives under the original rule already prompts a guess of true.

So against any competitor, guessing true on E gets at least as many true positives and no more false positives than the best guesser got against the original rule. The original rule minimizes the observer’s best score. This is true for every threshold. The observer can even specify different rewards and penalties for the two kinds of error.

At prior probability p of a true fact, the chance of guessing correctly on a set F is

```text
p × P(reply in F) + (1 − p) × (1 − Q(reply in F)).
```

For 0 < p < 1 the threshold is (1 − p) / p. When p is zero or one the observer already knows the answer. Randomizing a guess can’t improve it. For each reply a mixture of the two guesses does at best as well as the better one.

## How the planner finds a lottery

The [earlier calculation](../023-calendar/methods.md) gives us the event with the largest difference in probability between the two sides. With equal prior odds this also gives the observer’s best guess. We can use the same calculation again on part of the table.

1. If all rows are on one side, pick any supported offer on each row.
2. If the gap is zero, keep the earlier lottery. It gives identical distributions on the two sides of this smaller table.
3. Otherwise split off the true rows forced into the event and the false rows able to enter it. Repeat on this group and on the rows left over. Within each group use the original weights and normalize the two sides separately.

A positive difference puts at least one true row in the first group and one false row in the second. Each split makes both tables smaller. The [Rust code](../../src/decisions/odds.rs) takes at most 31 calls for 16 states.

For the five calendars, the first group is AD, BD and AB. It accounts for 3/4 of the true side and 1/4 of the false side. Inside this group the mix of AD and BD forces two Mondays per Tuesday, so AB copies the mix. The other group always says Wednesday.

The rule lists **bands** of replies with the same likelihood ratio. Each band gives two weights. Divide each by its side’s overall weight to get that band’s conditional probability. Keep the tickets for a row together. They tell you how to draw on that row and have no common unit across bands.

## An older question in statistics

Statisticians study **least favourable pairs** of distributions. Suppose you have two possible explanations and a range of distributions for the data under each. Which two distributions make the explanations hardest to tell apart?

[Huber and Strassen](https://doi.org/10.1214/aos/1176342363) developed a theory for this problem in 1973 ([correction](https://doi.org/10.1214/aos/1176342630)). [Kaido and Zhang](https://arxiv.org/pdf/1910.04610#page=12) apply it when a hidden state admits a set of possible outcomes. Here that set is the row’s menu. For any set E of messages, its largest possible probability is the weight of the rows that can use it. Its smallest is the weight of the rows that have to. [Fauß, Zoubir and Poor](https://arxiv.org/pdf/2105.09836#page=7) give the weighted error criterion in their survey of robust testing.

Our example gives the sender the choice of a message. The sender can use the state, including the fact itself. If two rows have to use the same lottery because the sender cannot distinguish them, the calculation can fail.

## What was checked

* [Odds.lean](../../proof/Odds.lean) proves the pair test sufficient for all real nonnegative weights on the two outcomes. It starts from a legal table of tickets. A rival can use arbitrary real probabilities.
* [The bridge](check.py) checks four calendar policies and four policies for the [eleven lists](../021-counts/). It rebuilds the allowed replies and checks the bands. To clear denominators it scales all weights by one common integer. This preserves the original conditional probabilities. Lean checks the resulting tables, including the rule that passes at equal odds and fails the pair test.
* [The tests](test_odds.py) compare the scores with the best guaranteed guess over all subsets of the replies. [Rust](../../tests/announcement.rs) repeats that comparison at nine different odds on 9,604 four-state inputs. Neither proof assumes that the search routine gets the flow right. We have not verified the Rust implementation for arbitrary inputs in Lean.

Knowing more about the rows is different from changing the prior. The [colleague who knows Monday is busy](../023-calendar/) can rule out individual calendars. One rule need not be best for everyone in that room.
