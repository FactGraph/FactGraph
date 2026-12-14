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

## Which title pages would you ask for?

Take both numbers in each scan as printed. We’ll reconsider that assumption below. Erase all ten years before building the graph. Here are two possible sentences for an editor.

1. Every listed book dated 1827 has both errors.
2. There is at least one listed book dated 1827, and every such book has both errors.

To establish the first sentence, **skip the three books with both errors**. Those books pass the test whatever their dates. Check the other seven. They must all bear a year other than 1827. A single 1827 title among those seven refutes the sentence.

The second sentence needs an eighth reading. One of the three matching books must bear 1827. We also gained a way to refute the sentence. If those three books all bear other years, there's no possible witness. We can stop without inspecting any of the seven.

This depends on a closed list. Allow an extra book and a single counterexample still refutes both sentences. Even ten readings can't establish either. We also have to trust that each title page belongs to the book we attach it to.

[The graph](titles.py) lists ways to support or refute each sentence. Try dropping any reading from one of the options. The rest of that option no longer suffices. The graph only knows the rules we wrote. We deliberately dropped the rule about having no possible witness in one test. The eighth way to refute the second sentence disappeared without a warning.

We ask the graph four times with all the dates hidden. We try both sentences on a closed list and again on an open one. [An independent count](test_titles.py) tries all 1,024 assignments of the ten dates to “1827” or “another year”. It also allows for an extra book when the list is open.

Now consider all **59,049 partial lists**. Each title can fall in either category or still be unread. For each list we check which options from the four queries we’ve satisfied. The answers agree with what holds in every completion of that list.

We assume a legible year goes in the right category. A reader could still mistake 1837 for 1827. The count assumes one true year per title page. If we ask the graph again after supplying a reading, it can offer an option that contradicts that reading. It marks the conflict. Such an option falls outside this count.

## What if someone wrote over the number?

Now restore the dates. Suppose a closer inspection of the Computer Museum copy finds a handwritten 8085 over a printed 8086. The inspection also finds a dot under the printed 6. On the surface, the final 5 has no dot. This is hypothetical.

* The visible entry still reads 8085. The claim that the copy **printed** 8085 fails.
* The comparison of 1844 and 1889 still shows a visible difference. The printed digit and its dot would now agree.
* The earliest title in our list with 8085 in type moves to 1915. The 1915 page alone still refutes the rule about later copies.

We found a wording problem in our own [research note](../012-logarithms/copies.md). We wrote “the 1889 and 1915 printings” after looking at one copy of each. We now name the two copies. Nothing here dates a correction to a printing plate.

## What if the ink is real?

[Five mistakes in six rows](taylor.md) follows corrections in the margin of Michael Taylor’s 1792 table. Two audits give the same total and disagree about which five rows to fix. Use the marginal corrections and the two lists of mistakes agree. Cover one digit and only one audit needs another look.

## Run the check

From the repository root, with Python 3.10 or later and Rust installed, run

```sh
cargo build --release --locked --example rehearsal_graph
python3 -B experiments/013-revisions/revisions.py --evidence
python3 -B experiments/013-revisions/titles.py
python3 -B experiments/013-revisions/taylor.py
python3 -B -m unittest discover -s experiments/013-revisions
```

In the output of `revisions.py`, the first three columns refer to the published lists. The next two answer the two versions of the date question. The last one applies the ink example alone. A period means we didn't ask that question. The extra output traces the evidence for and against the sentence about the later copies.

[revisions.py](revisions.py) rebuilds each list from the [ten rows](../012-logarithms/impressions.csv) and checks its SHA-256 against the published file. We chose the sentences and wrote down their meanings by hand. The [Rust engine](../../src/support.rs) follows the resulting rules. A claim about all the books depends on which books we included. Counting three witnesses against a limit of two also requires knowing the witnesses are distinct. You can drop the assumption that the list is complete and still have three witnesses.

[The tests](test_revisions.py) run a separate calculation over the rows. They hide each title date in turn. For each missing date they try the years mentioned in the comparisons and a representative of each gap and each end of the range. These comparisons only use equality and order. The two answers about scope and the two readings of the ink give 40 cases.

We knew the revisions before writing the rules. There's a difference between withdrawing a reading and never entering one. In `revisions.py` we withdrew a known reading for Naples. The graph can suggest restoring 1844. In `titles.py` we remove the date before making the graph and supply two possible answers instead. Neither answer predicts what the next scan will show. The book identifiers still point to public scans.

The check cannot tell which meaning the original writer intended. The direct counting code is much shorter. The part we found useful was being able to see which fact a particular reading needed and where we had silently changed the question.
