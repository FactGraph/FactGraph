# Did the approval travel with the revision?

[Read the result](results.md) · [Check the sources](sources.md) · [Try another policy](short.md)

## First check

15 December 2026. During the [roundtable](../../../internal-docs/collaboration.md) both second readers asked for an actual rule about how long approval lasts. We postponed another hour on the fictional river talks. This is a ten-minute check for a better case.

In [Gerrit](https://gerrit-review.googlesource.com/Documentation/config-labels.html), a proposed change can go through many revisions called patch sets. A project can specify which votes carry forward after a new one arrives. A reviewer can also vote on an earlier patch set after a later one exists. What should a maintainer put in the record if a colleague wants to know which version received an approval?

## First prediction

Take the first 50 changes the public API returns for `project:gerrit status:merged before:2025-01-01`. It's a convenience sample ordered by activity. We have already looked at the field names for one change, 446342. It had two patch sets. We haven't looked at the votes or outcomes below. Record the identifiers so somebody else can recover the same set later.

I expect to find at least one change whose current Code-Review list includes a +2 dated before the final patch set was created. Exclude votes marked as cast after submission. Compare the two times to the precision released. Treat missing times and exact ties as unresolved. For any hit, see whether we can identify an earlier patch set and a review event. A name on the final list alone doesn't tell us which patch set a reviewer saw.

A second question is how much changed. A message edit can give the same files a new revision number. For at least one hit, try to compare the old and new Git trees. Look for a counterexample to the view that the same patch set number is necessary to have the same files.

## Stop or continue

Stop if the data can't establish an earlier vote, if the first 50 contain no hit or if we can't give a reader a direct way to check one. If the test succeeds, consider a larger comparison of rules on public review histories. Compare the simplest time check with a check that knows which revision each person approved and what changed between versions. Do not infer how carefully anyone read a change or how they would have voted under a different rule.

Budget the ten minutes from 04:00 UTC including the source search. The next decision is whether this deserves a research hour. Keep the records about revisions. There is no need to publish names, email addresses or review comments.
