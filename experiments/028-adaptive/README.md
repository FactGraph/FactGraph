# The one question that could settle it

You have an import log with 113 entries. You can ask whether the importer applied a correction on a particular line. Your job is to name one of two rows that the [calculation](../026-recheck/) must flag.

Only one reply can finish the job straight away. **If line 167 changed, you can name 2009dc.** Should you ask about it first?

If you care about the longest possible conversation, no. Start with 167 and you might need seven answers. Start with 616 and you can always finish in six. We have no distribution over imports. If you expect 167 to have changed, you might prefer to ask about it first.

This puzzle allows arbitrary partial imports. If the importer keeps all observations of each supernova together, 2009dc is always flagged. You need zero questions. If you trust the sender to run the calculation, one question about the result suffices. We're testing what you can guarantee from individual log entries alone.

## One exception

Consider these two instructions for the person reading the log.

* Always name 2009dc in an import where 167 changed, **even if nobody asked about it**.
* Allow one exception. If 167 and 711 changed and 166, 616, 618, 670 and 721 didn't, name 1997bq. In those imports we can guarantee **both** flags.

We keep the other recommendations unchanged. The two rules differ on one of the 128 patterns of answers to the seven questions. The other 106 log entries can have any values.

| Rule | Form sent in advance | Longest conversation with the best strategy |
| --- | ---: | ---: |
| Keep the shortcut | 7 | 7 |
| Allow the exception | 7 | 6 |

The weaker instruction to name 2009dc **after hearing** that 167 changed still takes six at worst. The [earlier tree](../026-recheck/questions.py) already does this. It sometimes finishes without asking about 167. The seventh question buys consistency with a policy, even where either answer would be safe.

## How we checked

[The short file](../026-recheck/handoff.json) gives signed effects on two residuals and the score difference that selects a grid point. We use the same two points, the same printed numbers and the same error allowance as the [earlier check](../026-recheck/questions.md). The answer can be sensitive to the last printed digits.

[The checker](first.py) considers both replies to each of 113 single questions. For each proposed flag, it either bounds the residual below the cutoff for every completion or supplies a completion that clears it. It then repeats the check for all 128 seven-answer patterns. We can guarantee 1997bq alone on 24, 2009dc alone on 82 and both on 22. “Alone” here means the other flag cannot be guaranteed from these answers.

[The groups](groups.json) compress these patterns. Each question mark allows either reply. Groups can overlap. Every matching group must give the same safe recommendation. We check both conditions and coverage. The first rule names 1997bq on 31 patterns. The exception makes that 32. A tree over these seven bits with depth at most six would assign an even number of patterns to each answer, since every leaf would leave a free bit. So the first rule needs seven even by counting.

[The Rust example](../../examples/adaptive.rs) constructs graph views from those groups. The [strategy](../../src/decisions/strategy.rs) chooses questions. A separate [Python solver](oracle.py) tries each possible reply to each unused question. It also checks fixed forms by trying every subset. [The tests](test_import.py) compare both costs and execute the Rust trees on all 128 patterns. This checks the two policies as supplied. The engine didn't discover the seven lines or the exception.

## Could any of the other 106 questions help?

[Experiment 026](../026-recheck/questions.md) rules out five adaptive questions and six fixed ones even with all 113 lines available. Here we need a stronger fact. **Fix 167 to original for free. Five more answers can still leave both names unsafe.** So asking about 167 first cannot achieve the six-question optimum. Seven suffice by asking the whole form.

To check that stronger fact, keep two possible imports alive. One clears 1997bq and the other clears 2009dc. Start each with every change that helps it clear. There are 50 remaining lines on which they disagree. When asked about one of these lines, give up the gain in one import or the other so they give the same answer.

* For 1997bq, we can spend 20,264,045 units before losing the guarantee of clearing at both grid points.
* For 2009dc, we can spend 11,112,777 if grid point 152 wins. The score gap starts at −5,032,017. Even the two largest increases leave it safely negative.
* If the gap gets too high, we reserve 368,574 for reversing some of five agreed choices in the second import. If the second import paid for *m* answers, at least *m* of those backups remain unasked. For each *m* from zero to five the smallest possible total drop on those *m* lines suffices to secure point 152. The reserve covers all five. This changes no reply already given.

All amounts use the file's units of 2⁻³⁰ and include an allowance of 4,096 on the sums. The recursion checks that every next question admits a reply preserving both completions. It can stop early when one import can afford every remaining answer. For that shortcut it charges the full reserve whenever the second import pays.

Now suppose a six-question strategy always names 2009dc where 167 changed. Restrict the tree to imports where 167 stayed original. Erase each question about 167 and take its original branch. Any path still six questions long never asked 167. Both replies to its last question also fit imports where 167 changed, so both must give 2009dc. Drop that last question too. We now have a five-question strategy on the restricted family. The check above rules it out.

## Run it

From the repository root with Python 3.10 or later and Rust installed, run

```sh
python3 -B experiments/028-adaptive/first.py
cargo run --locked --release --example adaptive
cargo test --locked --release --test decisions
python3 -B -m unittest discover -s experiments/028-adaptive
```

Set `FACTGRAPH_ADAPTIVE` to the example binary if you use a custom target directory. Append `-- --json` to the example command for the full reports and trees.
