# How much of the import log do we need?

Someone can look up one line at a time. Was the original brightness kept or was the correction applied?

Suppose a job to import a catalogue could have skipped any rows. We have time to inspect one of [two flags](README.md). Every possible import puts 1997bq or 2009dc on the list, sometimes both. We want to name one that’s definitely there.

This is a puzzle about access to evidence. If we trust an answer about the fit itself, we can simply ask whether it flagged 1997bq. If the importer kept each supernova’s observations together, we already know 2009dc is flagged. The same goes for an import that stopped partway through the file. The puzzle is hard only when individual rows can go missing anywhere and we have to rely on the log.

| What can we ask? | Fewest answers needed in the worst case |
| --- | ---: |
| Which of these lines did the importer change? Choose all the lines in advance. | 7 |
| Did it change this line? Choose the next line after each answer. | 6 |

Here we count one answer per line. To recover the complete import we would need 113. We give no probabilities to the different imports. The object is to pick a flagged row under our rule. We make no claim about which check would be most useful.

## Try the questions

Put [questions.py](questions.py), [families.py](families.py), [checklist.py](checklist.py) and [handoff.json](handoff.json) together. Run the first command and append `y` or `n` to the answer string each time.

```sh
python3 questions.py --answers ''
python3 questions.py --answers y
python3 questions.py --answers yy
```

The first question is about line 616, an observation of 2005ku. If the importer changed it, ask about line 167, an observation of 2007ca. Two yeses guarantee a flag on 2009dc. Two noes lead to a third question.

There are 19 ways through [the tree](questions.py). No path is longer than six questions. Collect all the questions used anywhere in the tree and we get a form of seven lines.

| Line | Observation |
| ---: | --- |
| 166 | 2007ca |
| 167 | 2007ca |
| 616 | 2005ku |
| 618 | 2006gt |
| 670 | 2006py |
| 711 | 2007jd |
| 721 | PS15bif |

The two entries for 2007ca have opposite effects on each row we might inspect. If you know that those corrections travel together, you can’t use every path through the tree.

## Checking a recommendation

Run `python3 questions.py` without arguments to check both results.

At the end of a path we know the changes on the lines we asked about. For an upper bound on the chosen residual, apply those replies and add every remaining positive effect. If we’re below −3 at both possible grid points, the choice is safe.

Four paths need a closer look. On each one the crude bound allows 1997bq to clear at point 152. But we can use that point only if its score is at least as high as the score at 153.

Let $g$ be the score at 153 minus the score at 152. Whenever 152 wins, $g$ is at most zero. An upper bound on the residual at 152 **minus** $g$ therefore also bounds the residual there. Both quantities are sums over the same choices. Subtract the effect on the score gap from the effect on the residual for each change. Only then take the positive contributions. Allow for rounding on both sums.

This settles all four paths. Across the 19 paths the chosen residual is always below −3.00039.

## Why a shorter form can’t work

Try to keep two possible imports consistent with every reply. In the first, 1997bq clears. In the second, 2009dc clears. As long as both imports fit the replies, either recommendation can be wrong.

Start each import by choosing every correction that brings its residual closer to zero. Even these starting choices leave both residuals negative. The two imports agree on 62 choices. For the other 51, each reply costs one of them some of its margin.

If we give up the preferred choice on a line, the cost is the size of its effect. We can spend 0.03244σ on 1997bq and 0.00833σ on 2009dc even at the less favourable grid point. If we change at most two choices in the second import, it still picks point 152. That raises its budget to 0.01034σ. These figures round down. The checker works in integers and subtracts the rounding allowance first.

For a fixed form, replace a question by an unused one that costs at least as much in **both** imports. Any way to pay for the harder question pays for the easier one by charging the same import. Repeat until there are no such replacements, breaking ties by a fixed order. This leaves 26 forms of six questions to check. On every one, at least one way to split the costs between the two imports stays within both budgets.

For questions asked one at a time, that shortcut is unsafe. A tree can use different expensive questions on different branches. The checker considers every remaining disputed line as the next question. For each one, at least one answer keeps both imports possible through the remaining turns. The check stops early if one import can afford every remaining question on its own. This works for five turns. The two completions can depend on which questions were asked.

## The guarantee has a small margin

Answer `nnnnyy`. The tree picks 2009dc. Apply every unasked correction that brings 2009dc closer to zero. Its residual is −3.00040σ.

Now move each original magnitude by 0.000049 mag in the direction that increases that residual. Keep the same corrections. The same six replies lead to the same recommendation, but the residual is −2.99899σ. The flag is gone.

So this tree depends on the printed inputs. It’s still true that at least one row is flagged under these changes to the magnitudes. We haven’t established the shortest questionnaire for that wider problem. [Allowing changes to redshifts too](README.md#try-to-break-it) can leave us with neither flag.
