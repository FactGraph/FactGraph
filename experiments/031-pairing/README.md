# Would knowing one answer help you guess another?

A survey asked people to choose between saving a life and giving cash to others. The researchers varied the amount of money. They also varied the age of the person whose life would be saved.

Suppose we know how someone answered for a child under five. We could copy their answer when asked to predict what they'd say for a 16-year-old. Or we could guess the most popular answer for age 16. Which guess would get more right?

**In one possible set of replies, copying wins by 13 correct guesses. Score the very same replies in more detail and it loses by 11.** The published charts allow this example and one where the result goes the other way. We don't know who would win on the real replies.

## A hand check

IDinsight published [four charts](https://www.idinsight.org/wp-content/uploads/2021/04/IDinsight_BeneficiaryPreferencesFinalReport.pdf#page=111) in its 2019 report on preferences in Ghana and Kenya. They show the number of cash transfers offered when someone switched. Here are the [counts](counts.csv) in chart order. The last row counts people who chose to save the life at every offer.

| Bracket | Under five | 16 | 30 | 60 | Last three together |
| --- | ---: | ---: | ---: | ---: | ---: |
| 1 · Always cash | 22 | 9 | 14 | 23 | 46 |
| 2 · 1 to 10 | 34 | 12 | 11 | 11 | 34 |
| 3 · 10 to 100 | 17 | 7 | 5 | 8 | 20 |
| 4 · 100 to 1,000 | 12 | 0 | 1 | 1 | 2 |
| 5 · 1,000 to 10,000 | 8 | 3 | 3 | 2 | 8 |
| 6 · Above 10,000 | 87 | 24 | 17 | 29 | 70 |
| **Total** | **180** | **55** | **51** | **74** | **180** |

We assume each person answered about a child under five and **one** of the other three ages. [Page 110](https://www.idinsight.org/wp-content/uploads/2021/04/IDinsight_BeneficiaryPreferencesFinalReport.pdf#page=110) says everyone got the first age and about a third got each of the others. The counts add up. We can't check the links. “First” here describes how we score the predictions. We don't know the order of the questions.

Start with a yes or no. Did this person always choose to save the life? At each of the three other ages the most popular answer is no. Guess no every time and get **110** right.

Suppose 50 people said yes for both ages. Fill in this table by subtraction.

| Under five | Yes for the other age | No for the other age | Total |
| --- | ---: | ---: | ---: |
| Yes | 50 | 37 | 87 |
| No | 20 | 73 | 93 |
| Total | 70 | 110 | 180 |

Copying gets 50 + 73 = **123** right. That's 13 more than the popular answer.

Now ask for the exact bracket. Bracket 6 is the most frequent at each of the three other ages. Guess 6 every time and get **70** right. Here is one way the same people could have answered. Rows give the bracket for the child under five. Columns give the bracket for the other age.

| | 1 | 2 | 3 | 4 | 5 | 6 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | **7** | 14 | 1 | 0 | 0 | 0 |
| 2 | 9 | **2** | 16 | 0 | 2 | 5 |
| 3 | 4 | 3 | **0** | 2 | 3 | 5 |
| 4 | 4 | 0 | 0 | **0** | 3 | 5 |
| 5 | 3 | 0 | 0 | 0 | **0** | 5 |
| 6 | 19 | 15 | 3 | 0 | 0 | **50** |

The six numbers in bold add up to **59**. Copying loses by 11. Of the 73 people who answered no twice, only nine gave the same exact bracket.

We let the popular guess change with the question. Even if we freeze it at bracket 6, it gets 70 right both ways. Copying still wins the first comparison and loses the second.

## What if a different set of people gave those answers?

Both examples below give **all four charts** above. The same made-up breakdown of under-five answers by comparison age works for both. Each entry in that breakdown differs by less than one person from a proportional split.

| Ways of scoring the target | Popular guess | Copy in example `cycle` | Copy in example `exact` |
| --- | ---: | ---: | ---: |
| Always save the life or anything else | 110 | **123** | 103 |
| Exact bracket | 70 | 59 | **80** |
| Always cash, switched, always save the life | 73 | **88** | **87** |

The last row is a follow-up. A second reader suggested keeping both extremes separate. In this comparison the popular guess at age 30 changes to “switched”. The other two stay at “always save the life”.

The popular guess uses the answers we're trying to predict. It measures how many this sample lets us get right with one fixed guess per age. We haven't tested a prediction on new people.

## Why a shuffle can give the wrong impression

Imagine mixing up the replies within each comparison age. The average copy score in these examples falls to 90.66 for yes or no and 48.19 for exact brackets. Both examples beat that average on both questions. Yet each loses once to a guess that ignores the person's other reply entirely.

There is another way to check whether these examples depend on matching opposites. Take any cutoff for one answer and any cutoff for the other. In each age group, the two answers fall above their respective cutoffs together at least as often as we'd expect after a shuffle. Both examples pass all 75 checks. [See the calculation and its limits](methods.md#the-shuffle).

## Which way did people move?

The number in bracket 6 twice settles the first comparison. The number of exact matches gives the second score. Neither tells us whether more people gave a higher bracket for the younger child or for the other age.

Even if someone sent us **every pair** of brackets without saying which age went with which bracket, we could still get the direction wrong. [Switch three labels](labels.md) and see the result change from 60 against 61 to 61 against 60. Every agreement score in the table stays the same.

## If we can only ask for counts above two cutoffs

One option is to ask for the whole table. [Eight of the 25 possible counts](cuts.md) suffice to settle which age more people placed higher. Thirteen settle all three original questions. We checked that asking one question at a time can't improve either number in the worst case.

## Check it

Use Python 3.10 or later from the repository root. There are no package dependencies for these checks.

```sh
python3 -B experiments/031-pairing/pairing.py
python3 -B -m unittest discover -s experiments/031-pairing
```

The [fictional tables](synthetic.csv) include the comparison ages. The [reader](pairing.py) checks every example against the four charts. The [tests](test_pairing.py) check the scores, age groups and [bounds](methods.md). [Round five](../../research/rounds/005/) explains why we picked these questions.

IDinsight used this exercise as a [secondary check](https://www.idinsight.org/wp-content/uploads/2021/04/IDinsight_BeneficiaryPreferencesFinalReport.pdf#page=105). The authors cautioned against using its monetary values directly. The prediction contest and the examples are ours. A different answer for a different age can make perfect sense. Nothing here establishes what a respondent would agree to do or what anyone should value.
