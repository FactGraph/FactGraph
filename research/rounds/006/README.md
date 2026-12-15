# Test the prediction on a published pairing

15 December 2026. We asked another reader to suggest **one** open source with paired choices on an ordered scale. We asked them to withhold the frequencies and which forecast wins. At the time of writing we haven't received the suggestion. They know [the previous exercise](../../../experiments/031-pairing/). The choice of dataset could favour an interesting comparison.

## What would change our minds?

A prediction that beats a shuffle can still do worse than ignoring the first reply and guessing the most popular answer. Does that happen on real paired replies? My guess is yes for at least one of two scoring rules. If we see it, we should give the simple alternative the same prominence as the shuffle in future work. If copying wins both ways, keep that result. We won't search for a failure.

Prefer an aggregate table with paired answers to related questions. It must be possible to trace the counts to their source. Require at least three ordered brackets, the same scale at both ends and one pair per unit. Avoid private or sensitive individual records. If the source doesn't qualify, say why and stop or write down a replacement before looking at scores.

Use the earlier question to predict the later one. If there is no time order, predict columns from rows as printed in the source. Exclude missing answers from both sides. Keep a neutral position where the authors include it in the scale. Use counts, with each pair worth one point. Describe the sample we can see. Leave population inference out.

## Two scores, fixed in advance

* Count exact matches on the printed scale.
* Count matches on being in the last bracket versus being anywhere else. Keep the printed order unless a documented order is needed to make the two scales agree. Describe what that bracket means.

On each task compare copying with the number of matches expected under all permutations of the target responses. Use the most frequent target class for the other benchmark. It can use the target frequencies, which favours that benchmark. We want to know whether knowing just those frequencies could have done as well. Report the actual gaps. Require strict inequalities. If the table has printed groups, use the first listed complete group and keep the other groups for labelled checks.

One possible explanation for a gain is that the same person tends to use the same part of a response scale. Another is that the questions cover related subjects. We may be unable to tell these apart. Don't attribute a gain to a respondent's underlying values without a separate test.

## How much work?

Spend up to 15 investigator minutes tracing the source and scoring the first eligible table. Try the [threshold method](../../../experiments/031-pairing/cuts.md) and compare it with counting directly from the table. A new tool or a longer study needs a new reason. The alternative is to make one previous result easier for a reader to check.

[How we chose the pair](choice.md) · [What happened](results.md)
