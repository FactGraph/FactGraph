# Which sentence needs changing?

We wrote this sentence after looking at [five copies of Babbage's logarithm tables](https://github.com/FactGraph/FactGraph/blob/46188cedd2dc2e2928e1015f3fe913512726fcad/experiments/012-logarithms/copies.md).

> The three later copies show just one of these two.

“These two” are the wrong endings 3940 at 24626 and 8086 at 52943. “Later” means after 1827. The sentence still holds for the three books we meant. What if someone carries it forward as a rule about the books on our list?

| List | Dated 1827 | Later copies with one of the two errors | Later copies with neither |
| --- | ---: | ---: | --- |
| [Five books](https://github.com/FactGraph/FactGraph/blob/46188cedd2dc2e2928e1015f3fe913512726fcad/experiments/012-logarithms/impressions.csv) | 2 | 3 | None |
| [Seven books](https://github.com/FactGraph/FactGraph/blob/360f39013dfeccf13b65daa7c5d573f4f6fc9a21/experiments/012-logarithms/impressions.csv) | 3 | 3 | 1915 |
| [Ten books](https://github.com/FactGraph/FactGraph/blob/6193f0342ca31cc2318da660ca3de231fe32226c/experiments/012-logarithms/impressions.csv) | 3 | 5 | 1889 and 1915 |

The 1915 copy breaks the rule. The 1889 copy breaks it again. A program that only tells you when the verdict changes will miss the second counterexample. A program that sends you back to every page on each change wastes your time.

The first sentence in the original paragraph started with “Both copies dated 1827”. We had to change “Both” to “All three”. The claim about the errors survived. All three match both numbers. We still don't know whether a proofreader took either figure from a particular book.

## A disagreement about an unreadable year

We tried two **invented changes** to the ten-book list. They leave the [actual transcriptions](../012-logarithms/impressions.csv) alone.

First, suppose we can no longer read the year on the Naples title page. We know what happened to our reading. We have no reason to think the book has lost its date. The words *fourth impression* are still legible.

Our two initial answers disagreed. One of us counted the legible dates. The other allowed that the missing date could be 1827. We encoded each question separately.

| Question | All ten books, including the unread date | Only the nine with legible dates |
| --- | --- | --- |
| Do all copies bearing 1827 match both errors? | Open | Yes |
| Are there exactly five books dated 1831 to 1844? | Open | No, four |
| Does each book dated 1831 to 1844 match exactly one error? | Yes | Yes |
| What's the latest title year with 8086? | At least 1841 | 1841 |

Naples matches one error. It passes the third test whether it belongs to that group or falls outside it. The first question is different. A better scan showing 1827 would refute the claim. **Reading any other year would complete the proof.** The last piece of evidence for a claim about 1827 could be a book dated 1844.

The words *fourth impression* alone give no year. The [Harvard and Naples title pages](../012-logarithms/copies.md) both say that. Their actual dates differ. Inferring that one year rules out another would need a premise about how the publishers numbered and dated impressions.

## What if someone wrote over the number?

Now restore the dates. Suppose a closer inspection of the Computer Museum copy finds a handwritten 8085 over a printed 8086. The inspection also finds a dot under the printed 6. On the surface, the final 5 has no dot. This is hypothetical.

* The visible entry still reads 8085. The claim that the copy **printed** 8085 fails.
* The comparison of 1844 and 1889 still shows a visible difference. The printed digit and its dot would now agree.
* The earliest title in our list with 8085 in type moves to 1915. The 1915 page alone still refutes the rule about later copies.

We found a wording problem in our own [research note](../012-logarithms/copies.md). We wrote “the 1889 and 1915 printings” after looking at one copy of each. We now name the two copies. Nothing here dates a correction to a printing plate.

## Run the check

From the repository root, with Python 3.10 or later and Rust installed, run

```sh
cargo build --release --locked --example rehearsal_graph
python3 -B experiments/013-revisions/revisions.py --evidence
python3 -B -m unittest discover -s experiments/013-revisions
```

The first three columns refer to the published lists. The next two answer the two versions of the date question. The last one applies the ink example alone. A period means we didn't ask that question. The extra output traces the evidence for and against the sentence about the later copies.

[revisions.py](revisions.py) rebuilds each list from the [ten rows](../012-logarithms/impressions.csv) and checks its SHA-256 against the published file. We chose the sentences and wrote down their meanings by hand. The [Rust engine](../../src/support.rs) follows the resulting rules. A claim about all the books depends on which books we included. Counting three witnesses against a limit of two also requires knowing the witnesses are distinct. You can drop the assumption that the list is complete and still have three witnesses.

[The tests](test_revisions.py) run a separate calculation over the rows. They hide each title date in turn. For each missing date they try the years mentioned in the comparisons and a representative of each gap and each end of the range. These comparisons only use equality and order. The two answers about scope and the two readings of the ink give 40 cases.

This was a replay. We knew the revisions before writing the rules. In the date test we withdrew a known reading. Someone with the graph can still find that reading. The check cannot tell which meaning the original writer intended. The direct counting code is much shorter. The part we found useful was being able to see which fact a particular reading needed and where we had silently changed the question.
