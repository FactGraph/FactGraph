# What to keep when the rule may change

Imagine two colleagues working from the [same list of votes](votes.csv). They agree they need at least two votes. They disagree about which kinds of edits should carry an earlier approval forward. What record would let either of them decide later?

Number the patch sets in order. Keep only the people on the final +2 list and take one reviewed patch number per person. This is the patch named by that person’s last +2 message through submission. The rule is the same for everyone. A vote survives exactly when **every step after its patch** belongs to an allowed set of kinds.

For two votes, find the second highest patch number. Keep the set of kinds seen after that patch. A colleague gets a yes if their policy allows every kind in the set.

## Why this is enough

For any fixed positive quota $q$, sort the numbers from largest to smallest. Keep both entries if two people reviewed the same patch. If there are fewer than $q$ voters, record “too few”. Keep this separate from the empty set. A vote on the final patch has no later steps and survives even the strictest policy.

Otherwise take the set $S$ of kinds after the patch in position $q$. Every voter ahead of that position has at most those kinds to cross. Everyone behind it has at least those kinds to cross. Allow all of $S$ and at least $q$ votes qualify. Disallow any member and fewer than $q$ qualify.

No two different records can be combined if we want the answer for **every** allowed set. A policy allowing everything distinguishes “too few” from every set. For two different sets, take a kind that occurs in just one. A policy forbidding just that kind distinguishes the two. If colleagues can choose only among a few policies, they may need less.

## What it forgets

On [438601](https://gerrit-review.googlesource.com/c/gerrit/+/438601) and [437821](https://gerrit-review.googlesource.com/c/gerrit/+/437821), two voters each approved patch set 1. Both records say `{NO_CODE_CHANGE}`. One had a single later upload and the other had two. A colleague who accepts one such upload and wants a fresh vote after the second needs a different record.

The question also changes if one voter must be a particular maintainer or if the group needs both two surviving votes and one on the final patch. The short record omits those distinctions. Keep the sources for anyone who wants to challenge the inputs.

## A check against the long way

[The test](test_replay.py) starts at patch set 1 and adds votes as it goes. On a disallowed transition it clears the count before adding votes on the new patch. It uses each listed voter once at the patch we matched. We tried all 64 subsets of six transition kinds on every change. For a list of $m$ voters we tried quotas 1 through $m+1$. That gives $64(150+163)=20{,}032$ comparisons with the short record. They agree throughout.

We chose this summary after looking at [the two failures of the last step test](results.md). The argument above gives the general result under the stated rule.
