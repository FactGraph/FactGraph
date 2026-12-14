# Would the counts always tell us if a deal exists?

Keep the [54 drafts](../020-packages/packet.md). This time each delegation can choose **any** list of drafts it would let pass. We get exact answers for each delegation separately. The four lists can be quite different from the [river example](README.md).

Suppose we ask about drafts that ban an audit and set Day 30. There are two questions we could ask.

- **Count.** How many such drafts would you let pass?
- **Yes or no.** Would you let any such draft pass?

Both questions specify two choices. Leaving a subject out of a draft counts as a choice too. We can specify different numbers of choices in the two kinds of question.

## What’s enough?

Give the chair every count specifying up to *k* choices and every yes or no specifying up to *j*. A tick means the answers will **always** settle whether all four lists have a draft in common.

| Counts ↓ / Yes or no → | 0 | 1 | 2 | 3 | 4 | 5 |
| --- | --- | --- | --- | --- | --- | --- |
| 0 | · | · | · | · | · | ✓ |
| 1 | · | · | · | · | · | ✓ |
| 2 | · | · | · | · | · | ✓ |
| 3 | · | · | · | · | ✓ | ✓ |
| 4 | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| 5 | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |

At zero choices the count is the list size. Omitting that information wouldn’t change the table.

**Every tick also lets the chair reconstruct each delegation’s entire list.** Specifying all five choices asks about a whole draft directly. To see why fewer can suffice, fix the audit, peer review and deadline. Joint review needs a summary. That leaves just three drafts.

| Draft | Summary | Joint review |
| --- | --- | --- |
| First | No | No |
| Middle | Yes | No |
| Last | Yes | Yes |

Ask about drafts without a summary. Only the first qualifies. Ask about drafts with joint review. Only the last qualifies. That’s two yes or no answers specifying four choices each. Subtract both answers from the count for the original three choices and you know whether the middle draft is on the list. Four-choice counts alone also work, since a positive count gives a yes.

Repeat this for each of the 18 ways to set the first three choices. You can see why a question about four choices might disclose more than it seems.

## Why the other answers can fail

Change just one delegation’s list. Have the other three accept only a draft that’s on the first version of the list and missing from the second. The answers below stay the same while the deal disappears.

**Even all the counts for three choices can fail.** Take four switches.

1. Require an audit or leave it out.
2. Include the summary and joint review together or omit both.
3. Include peer review or leave it out.
4. Set Day 30 or Day 60.

Write down the eight drafts that use the second option an even number of times. Then write down the eight that use it an odd number of times. Any question that specifies at most three choices leaves a switch free. Flipping it pairs every matching draft on one list with a matching draft on the other.

**Add every yes or no for four choices, but keep counts to two.** Use switches 1, 3 and 4. For each of their eight settings, put the first and last drafts from the table on **both** lists. Put the middle draft on one list for even settings and on the other for odd settings. Each list now has 20 drafts.

The counts still match because at least one switch is free. A yes or no question could distinguish a middle draft only if it specified both the summary and joint review. Otherwise the first or last draft gives the same yes. But specifying both leaves room to fix only two of the three switches. Again one switch is free.

These two examples cover every dot in the table. Asking fewer questions can’t distinguish the two lists either.

## What if joint review didn’t need a summary?

Allow all 72 drafts. Make the summary and joint review separate switches. Splitting the 32 switch settings into two lists of 16 now defeats even four-choice counts. You need five choices in at least one kind of question to guarantee an answer.

This is a claim about complete lists and exact replies. It tells us nothing about why a delegation might let a text pass or how it would vote on a clause alone.

[Run the comparisons](limits.py) · [Check the cases](test_limits.py) · [Back to the chair’s question](README.md)
