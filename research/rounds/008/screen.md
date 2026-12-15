# The date pointed to one vote and missed eight more

We [predicted](README.md) at least one earlier date. Among the 50 changes there were 54 current `Code-Review+2` entries. One date was earlier than the last upload. Eight matched the upload time exactly. The other 45 came later. None lacked a date or had a post-submission flag.

## A check that takes two minutes

Open [change 134334](https://gerrit-review.googlesource.com/c/gerrit/+/134334). The +2 on patch set 6 was recorded on 30 October 2017 at 14:17:31 UTC. Set 7 arrived at 14:23:55, six minutes and 24 seconds later. The final list kept the earlier time. Compare the [earlier commit](https://gerrit.googlesource.com/gerrit/+/4b96c11feed446b67f55862ba7abab3294e47e59) and [later commit](https://gerrit.googlesource.com/gerrit/+/b2e1f0e3c658cb7d6756cde394d65eaa11ac2ba5). The tree identifiers differ. The five file changes against each commit's parent agree on the paths, modes and old and new object identifiers. You can keep the same edit while the rest of the repository moves on.

The only strict hit is seven years older than the cutoff. The query orders by activity. Only 42 of the 50 changes were submitted in December 2024. Limiting ourselves to those 42 would have lost the hit.

## The ties

We looked at these after seeing the dates. On [446521](https://gerrit-review.googlesource.com/c/gerrit/+/446521), the +2 appeared on patch set 2 at 10:41:26 UTC on 20 December 2024. The date beside the final +2 was 10:45:34, exactly when patch set 3 arrived. Open the [metadata log](https://gerrit.googlesource.com/gerrit/+log/refs/changes/21/446521/meta?format=JSON) and search for `83eaf0d31738`. That upload says `Copied-Label` for the +2. We found a copy record on each of the eight tied uploads.

Two of those eight had identical Git trees across the revisions we compared. Compare [set 1](https://gerrit.googlesource.com/gerrit/+/caa52ec72fc888b8fd43d44b2616dcc94372fc14) with [set 2](https://gerrit.googlesource.com/gerrit/+/ee97eaafdee913e8a53f5765fd193c0d8371eda0) of [445621](https://gerrit-review.googlesource.com/c/gerrit/+/445621). Requiring a new vote on every patch set would distinguish some identical sets of files. A review can also cover the commit message.

## Decision at 04:09 UTC

Spend up to one hour comparing the records a maintainer could keep. A bare yes to “is there a +2?” hides which revision received the vote. A timestamp comparison left eight cases open. A competing explanation is that every tie is easy to recognize as a copy once you know this system. Test that on a separate sample before recommending more bookkeeping.

This check started at 04:00 UTC. We recorded the first prediction in [7d8039c](https://github.com/FactGraph/FactGraph/commit/7d8039c). We used one list of 50 changes and inspected nine histories. One request needed a later retry. These are records of votes. We can’t infer what a reviewer read or whether a different rule would have changed a merge.
