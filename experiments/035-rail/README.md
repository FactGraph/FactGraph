# When eight answers point the wrong way

[Try the interview](https://factgraph.org/blog/the-question-we-skipped/). Two fictional passengers agree on the cheapest and most expensive fares. Where would you start?

[A second survey](../../research/rounds/018/results.md) put the same prediction rule up against a rival that picks one explanation. [Check the Dutch results](dutch.md) from either of two public files.

[Is a first change of train special?](../../research/rounds/021/results.md) In most Dutch interviews the questions could never tell us. Try [four comparisons on paper](design.md).

Suppose a passenger would pay two francs to arrive a minute earlier. On another journey they'd pay three. Would they pay one?

We'd say yes if the passenger values time and money consistently and nothing else changes. Either earlier answer would be enough. Now imagine they actually said no. We can lose either of our reasons and still get the answer wrong.

We tried this test on [Apollo's Swiss rail choices](https://raw.githubusercontent.com/cran/apollo/82ef716d8b0467efb2a87e24df119456ab8518a5/man/apollo_swissRouteChoiceData.Rd). We found **27 people** for whom a wrong prediction survived the loss of any one of the eight answers we used. The three prices above are invented.

[What would it cost to check what we left out?](../../research/rounds/015/results.md) We tried a coin toss on all 388 menus. [Check two lotteries](lottery.md) with no survey download.

## What we let ourselves predict

Each of 388 people considered nine pairs of hypothetical rail journeys. We hid one answer at a time. We assumed the person gives a fixed positive cost to each minute on the train, each franc, each minute between services and each change of train. Add those costs and pick the cheaper journey. Allow either answer in a tie.

We tried **all** ways of setting those four prices that fit the other eight choices. Each person could have different prices. We only made a prediction when at least one set of prices fit and every fit gave the same clear winner.

| What happened when we hid an answer | Choices |
| --- | ---: |
| No prices fit the other eight | 572 |
| Either answer could fit | 1,454 |
| We predicted the recorded answer | 1,345 |
| We predicted the opposite | 121 |
| Total | 3,492 |

We answered 42% of the questions and got 91.7% of those right. Some questions were easy even for someone who knew nothing about this passenger. A rule trained on the other 387 people got 79.1% right overall and **87.5% on the same 1,466 questions**. We chose that comparison after seeing the first results.

## Can we afford to lose any one answer?

Try removing each visible answer in turn. Keep the prediction only if it stands every time. This test kept 739 right predictions and 27 wrong ones. It cost us 606 right predictions to avoid 94 mistakes.

The 27 have something in common. Take all nine answers from one of those people. The prices can't explain them. There is exactly one answer you could cover to make the rest fit. **That is the one we predict wrongly.**

Here's why. Cover that answer. Some prices now fit. Every fit must give the opposite answer or all nine would have fit to begin with. Cover any second answer too. Could we now give the recorded answer? If we could, covering just the second answer would have fixed the problem. We know there's only one way.

This reasoning works for any fixed model of binary answers. We [proved it in Lean](../../proof/Hidden.lean). It tells us where a prediction fails. It gives us no grounds to correct the passenger. Perhaps a minute made the difference between catching a connection and missing it.

## What if we only ask when the possible answers differ?

Then we can never hear a reply that rules out all our models. We tried this on the same rail choices. [Two question orders](../../research/rounds/014/results.md) let us finish every interview without seeing that 77 complete sheets were incompatible. FactGraph's [repairs](order.md) tell us exactly which guesses an interview can make.

## How much did combining answers help?

In 1,239 of the 1,466 predictions, a single visible answer would have done. Combining answers added 191 right predictions and 36 wrong ones. [The research log](../../research/rounds/013/results.md) gives the bets we made before the test and the comparisons we tried afterwards.

There is a reason to ask the passenger again even when all our calculations agree. A hidden answer can be the only evidence we have against the assumptions that made the prediction possible.

[Check the argument and repeat the calculation](method.md) · [Counts](results.json) · [Comparisons](rivals.json)

[How much evidence survives one correction?](tolerance.md) Try nine invented replies and check the [survey result](../../research/rounds/022/results.md).
