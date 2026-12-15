# Can a date replace the history?

The [first 50](screen.md) suggest a cheap shortcut for the current +2 list. If a date is later than the last upload, call the vote current. If it is earlier or exactly equal, call it inherited. In the first sample this sorts all 54 entries the same way as the review messages. The rule comes from those results.

## A prediction on new changes

Before looking, I expect at least one inherited vote and **no disagreement** between the shortcut and the message test on the next sample. Even one disagreement defeats that prediction. Unreadable cases stay open and count against claiming the shortcut answered every question.

Take the first 100 results of `project:gerrit status:merged before:2024-11-01` from the same service. Drop overlaps with the first 50 without replacement. Record all change numbers. Use the current Code-Review +2 entries except those flagged post-submit. Keep votes and changes as separate denominators. This is another slice of the same project. It can't establish how often approvals carry in other projects.

Read each voter's last recorded Code-Review action through submission on that change. Use the patch set named by the message for a +2, without comparing its time with the latest upload. If the patch set, person or final action is missing or ambiguous, leave the entry open. Count an earlier patch set as inherited and the final one as current. The comparison tests agreement between two records from one system. It can't show that both are right.

Look up the upload record for disagreements and for up to the first three ties in API order. If a tie has a direct vote, say so even if the message test missed it. Ask a second reader what a maintainer can already learn from Gerrit. Drop the case for building anything new if the existing record answers the question.

## What would change a decision?

Suppose someone asks for at least one recorded +2 on the final patch set. How many changes lose their last qualifying vote if we insist on it? How many if we accept older votes through any sequence of `NO_CHANGE`, `NO_CODE_CHANGE` or `TRIVIAL_REBASE` steps? Compare that with checking only the last step. Hold the actual activity fixed. A change could lose a vote while keeping another.

This question is about how to summarize the record. No rule here reconstructs the project's merge requirements. We don't know how people would respond to new requirements. The one-hour limit from 04:09 UTC includes building a replay and trying to make it give a wrong answer. A repeat on a larger sample would have to change a decision to warrant more time.
