# Does hearing eight answers help on another railway?

15 December 2026, 09:20 UTC. [In Switzerland](../013/results.md), we predicted 1,466 hidden choices from eight replies each. A common set of prices did much better on those questions than it did overall. We beat it by 62 answers on the ones we called. On the 227 calls that needed at least two replies the gain was 16. We chose the comparison after seeing the Swiss results.

Would we spend someone's time collecting several replies to get that gain? Try it in the Netherlands before recommending another study. A fast rival can personalise a prediction too. If it does as well, the reason to keep our method might be the explanation of a prediction, or the decision to pass.

## What we know already

The [mlogit 2.0-0 documentation](https://raw.githubusercontent.com/cran/mlogit/9299242ef2590eb7955a43d784636c371936459d/man/Train.Rd) describes 2,929 paired choices from 235 people. [Ben-Akiva, Bolduc and Bradley, printed pp. 90–91](https://onlinepubs.trb.org/Onlinepubs/trr/1993/1413/1413.pdf#page=94) describe the 1987 intercity experiment and give the same counts in Table 1. We've read the attribute definitions, the design and the published aggregate estimates. We have not opened the choice file or seen the results of this test. The bets below are informed by the Swiss results and those published estimates.

Use `Train` at CRAN mirror commit [9299242](https://github.com/cran/mlogit/tree/9299242ef2590eb7955a43d784636c371936459d/data). Check the number of rows and people, question keys, A/B labels, missing values and units before scoring. If unexpected, document it before changing the plan. Use the IDs only to group and check questions. Keep the source file out of the repository. Publish aggregates only.

## Hold the amount we learn fixed

For each recorded pair hide the response. Take **eight** other pairs from the same person uniformly without replacement. Average over **every** way of taking those eight. Each hidden question gets weight one regardless of the number of subsets. Ignore the order in the file. Exclude people with fewer than nine questions from this test. For a second comparison give us every other reply instead, both on the matched sample and on all panels.

Use [the Swiss rule](../../../experiments/035-rail/method.md). Each person gives a strictly positive cost to a minute, a cent of a guilder, a step down in comfort and a change of trains. They minimise the sum. Allow ties on every question. Test both completions. If both fit, pass. If neither fits, say so and pass. If just one fits, call it. Report right and wrong separately. Count a call as extra if it takes at least two visible replies to force it. Count how many would still be forced after dropping any one visible reply.

Try breaking one assumption while holding the questions fixed. Give the first and second steps down in comfort separate positive costs. This preserves the published ordering. It gives a fifth price. The new model can make calls on questions the old one declined as inconsistent. If both call they must agree. Count calls kept, gained and lost. Check the direction of this last prediction on paper as well as in code.

## What would we have got anyway?

Take attributes in order of time, price, discomfort and changes. The first differing cost in that order breaks ties in a sum. Use A only if identical. Count identical pairs separately. The common rules use all the other people's answers. Never use a reply from the person we are testing to choose a common rule.

1. Choose the most accurate of the 24 orders of priority. Pick the first differing cost in the chosen order.
2. Choose the most accurate of 280 sets of prices. Give one price point to one cent. For a minute try 3, 6, 12, 24, 48, 96 and 192 points. For a step down in comfort try 75, 150, 300, 600 and 1,200. For a transfer try 25, 50, 100, 200, 400, 800, 1,600 and 3,200. Choose the first maximum in lexicographic order for both rivals.
3. Let a personal rival pick among those same 280 lists. Maximise hits on the visible replies first, then on the other people. Resolve any remaining tie as above. This rival can make a prediction even when no prices quite fit.
4. As a descriptive comparison only, use the printed fixed coefficients in Table 1. The costs in the same order are 2,870, 149, 94,600 and 32,600 after converting hours to minutes and guilders to cents and multiplying by 100,000. Those estimates already used the data.

Score common rules on all eligible questions and on the ones we call. Score all rivals on the same calls and on the extra calls. For a rule that always answers, using our calls where available and falling back to that rule elsewhere changes its total hits by exactly the difference on the calls. Count the people who gain, tie and lose by replacing the common prices this way.

## Bets before opening the file

* The main test will call at least a quarter of eligible questions and get at least 85% of its calls right.
* **Primary comparison.** It will beat common prices by at least two correct answers per 100 calls. I expect the common prices themselves to gain at least five percentage points from being scored on our selection.
* I expect a positive gain over common prices on the extra calls. Against the personal rival I expect a gain of less than two percentage points on all calls. That includes losing.
* I expect at least 90% of calls to survive as calls when we free up the two comfort prices. I expect using all the other replies to increase the share with no fit.

These are comparisons on one released file. We can't tell whether a real interview would go the same way after skipping or reordering questions. Each person supplies many related tests. Don't count the subsets as independent interviews.

Spend up to 35 minutes getting a first exact count. Stop earlier on an unresolved problem with choice direction or person keys. If even the common prices keep up, investigate the failure before spending time on another survey. If the personal rival keeps up, ask whether explaining a mistake justifies the extra work. The competing use of this time is to test whether an institution could justify a change in priorities in the absence of new funding. That needs evidence about a decision as well as competing rules for counting.
