# The interview that always agrees with its model

15 December 2026. [Plan](README.md) · [Second prediction](order.md) · [Methods and replay](../../../experiments/035-rail/order.md)

If we only ask people questions where our models disagree, **we can never hear an answer that rules out all our models**. We tried this on 388 sets of [Swiss rail choices](../013/results.md). We already knew that our model couldn't explain 77 of them. The interviewer got through all 388 without seeing a single contradiction.

## What went unheard?

Each person answered nine questions. For the replay, we hid the answers until the interviewer asked for them. We treated the recorded choices as fixed. We assumed each person put a fixed positive price on time, money, the interval between trains and changes of train. A tie allowed either answer. We call a sheet compatible if some set of prices explains all nine answers.

List every compatible sheet for the journeys this person saw. Choose a question that splits the list. Drop the sheets that disagree with the reply. Stop when there's just one sheet. Use that sheet to fill in all the unasked questions. **Either reply always leaves at least one sheet.** That's why the interviewer never sees the problem.

| Which split do we take? | Asked | Filled in | Right among those | Wrong among those | People with any wrong |
| --- | ---: | ---: | ---: | ---: | ---: |
| First in file order | 2,457 | 1,035 | 929 | 106 | 77 |
| Closest to an even split | 2,163 | 1,329 | 1,237 | 92 | 77 |

As expected, both skipped more than 600 questions. Choosing the more even split saved 294 more and made 14 fewer mistakes. For both, every mistake was on one of the 77 incompatible records. The other 311 always supplied an answer from a compatible sheet, so their actual sheet stayed on the list to the end.

## Equal numbers of checks can mean different things to the people being asked

Take half the skipped questions in expectation. Try a coin toss per person, a coin toss per question, or sampling half the guesses on each sheet. Round odd halves up or down with equal probability. If a check uncovers a wrong guess, flag the whole sheet for discussion.

| Order | What to check | People asked more | People spared | Sheets flagged | Wrong guesses on unflagged sheets |
| --- | --- | ---: | ---: | ---: | ---: |
| File | All or none | 179 | 209 | 38.5 | 53 |
| File | Each guess independently | 288.62 | 99.38 | 44.28 | 37.28 |
| File | Half per sheet | 331 | 57 | 45.68 | 33.86 |
| Even | All or none | 194 | 194 | 38.5 | 46 |
| Even | Each guess independently | 345.25 | 42.75 | 41.88 | 38.13 |
| Even | Half per sheet | 386.5 | 1.5 | 43.1 | 35.3 |

These are exact expectations shown to at most two decimals. For file order all three checks ask 517.5 extra questions on average. All three uncover 53 wrong guesses directly. For even splits the corresponding numbers are 664.5 and 46. Each guess has the same one-half chance to be checked. The difference is how often we find a second mistake on a sheet we already know needs attention.

I thought sampling half per sheet would uncover at least five more incompatible sheets on average than asking everything of half the people. The gain was 7.18 under file order but **4.6** under even splits. On that second ordering, an extra 192.5 people on average face at least one more question. And finding more incompatible sheets under file order partly reflects making more mistakes in the first place.

We haven't priced an interruption or a follow-up discussion. We also don't know if a person would make the same choices after a shorter interview or a change in order. This exercise tells us which of the recorded answers we'd miss.

## Which mistakes are possible?

We let the interviewer choose any question that splits the remaining list. We tried every branch for each of the 77 incompatible sheets. We separately gave the FactGraph reader a list of all the groups of replies that couldn't fit together and had no smaller such group. We asked which replies we could set aside to restore a fit. We kept only repairs with no smaller repair inside them.

The two calculations found exactly the same **197 endings**, counted separately for each person. All 77 records could end at more than one sheet. The number of mistakes depended on order for 34 of them. Every individual choice could be heard and recorded correctly in some order. There was no order that could get a whole incompatible sheet right.

| Fewest possible mistakes | Most 1 | Most 2 | Most 3 | Most 4 | Most 5 |
| --- | ---: | ---: | ---: | ---: | ---: |
| 1 | 39 | 19 | 7 | 2 | 1 |
| 2 | 0 | 3 | 3 | 0 | 0 |
| 3 | 0 | 0 | 1 | 1 | 1 |

Adding up the individual minima gives 89 errors. Adding the maxima gives 138. I expected a spread of at least 50. **It was 49.** Those extremes let us pick a different order for each person after seeing all the answers. Neither gives an interviewer a way to choose.

The earlier experiment found [27 mistakes that survived losing any one other answer](../../../experiments/035-rail/). In each case there was only one reply we could remove by itself to restore agreement. I expected at least one of those sheets would allow four or more mistakes under a different question order. Two allowed up to four. One allowed five. All 27 admitted an ending with more than one mistake.

## What would we do differently?

If our aim is to find out whether our account of a person's choices holds up, keep some questions whose answers seem obvious. If each new conversation has a cost, a lottery over people may be kinder than spreading the same number of questions across almost everyone. Let people challenge the interpretation of an answer. Agreement with the remaining replies gives us no right to speak for them.

A separate [three-question calculation](checks.md) shows when randomising the *first* question helps us hear a disagreement for less effort.

We built these checks on the previous round's reader and estimates. A second calculation listed compatible answers directly in Z3 and followed both rules. It agreed on every cell of the [joint counts](../../../experiments/035-rail/audits.json). The [repair replay](../../../experiments/035-rail/orders.json) shares the sheet calculation with the interviews. The [Lean proof](../../../proof/Hidden.lean) checks the general equivalence for binary replies. It doesn't verify the prices, input data or programs.
