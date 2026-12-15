# Will we ever hear an answer that contradicts our model?

15 December 2026, 07:27 UTC. In [round thirteen](../013/results.md) we saw the whole Swiss rail file. We already know that 77 out of 388 people's nine choices can't be explained by our proposed prices. We have yet to try asking the questions one at a time. Do that before deciding what to show a reader.

Consider an interviewer who knows all the pairs of journeys and which of the 512 possible answer sheets fit some positive prices. Ask only when the remaining sheets disagree. Stop when just one sheet remains and fill in its answers. **No sequence of replies can ever disprove the model to this interviewer.** Both answers to any question we ask leave at least one sheet. An incompatible person will get at least one answer filled in wrongly. This is a property of the interview, even if the model is terrible.

## What price do we pay for a chance to find out?

Replay the recorded choices as fixed replies. Use [the first test](../../../experiments/035-rail/method.md) with ties allowed. Take two approaches.

1. Start at the first pair in file order for each person. Ask the first question on which the remaining sheets differ. Repeat until there is one sheet.
2. Choose the question which makes the larger of the two remaining groups as small as possible. Count distinct possible sheets equally. Break ties by file order.

For each, count how many questions we'd skip, how many answers we'd get wrong and the number of people with each combination of these counts. Count errors against what the person actually chose. Declaring a sheet incompatible says something about the assumptions. We'd have no grounds to change a person's answer.

Try three ways to check the answers we filled in. Keep the original guesses on paper. Complete each check even if the first reply exposes a problem.

* Toss a fair coin per person. On heads ask every skipped question. Otherwise ask none.
* Toss a fair coin for each skipped question.
* Select half the skipped questions uniformly without replacement. If the number is odd, flip a fair coin to round up or down.

We pay the same expected number of extra questions on each sheet. Compute the exact expected number of **people** on whose records we see a contradiction, the number of wrong guesses directly exposed and the number of wrong guesses left on records where we see no contradiction. Set aside the whole record for discussion if we find a contradiction. Leave the cost of any later discussion out of this comparison.

## Expectations and decisions

I expect both rules to save over 600 of the 3,492 questions before checks. I expect picking the more even split to save more. I expect the third check to find at least five more affected people on average than the first under both orders. All three should expose half the wrong guesses in expectation. If we see a gain, say who pays for it. How many people must answer an extra question? How many people avoid any further questioning?

We can't check the effect of changing the order on what people say. These are new calculations on a file whose first results we have seen. No new respondents. Keep output at the group level.

Give the replay fifteen minutes. If the way we allocate checks makes little difference, explain that before designing an interface. The alternative is to let someone try to find a mistake in the earlier rail calculation.

## A question the replay can't answer

For any fixed tree that asks only where possible sheets differ, checking each remaining answer with probability at least one half is necessary to catch every incompatible sheet with probability at least one half. At a leaf, flip just that bit. The path stays the same. We could never distinguish the resulting sheet without asking for that bit.

What if the interviewer also randomises the choice of questions **before** reaching the leaf? The respondent's whole sheet is fixed before the random draw. We still require exact identification on compatible sheets. Find a case where this saves questions over spending half the time asking everything, and a case where it cannot help. Compare worst expected cost over compatible sheets. Also check what happens if we count incompatible sheets in the cost. A colleague is trying this independently.

[What happened](results.md) · [What a check can guarantee](checks.md)
