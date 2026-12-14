# What counts as returning home?

Sora has lived in one country all her life and has no nationality. Marek is a citizen by descent who has never been there. They are both outside the country and want to enter. Which of them would you describe as returning to their country?

The wording comes from [Article 13(2) of the Universal Declaration of Human Rights](https://www.un.org/en/about-us/universal-declaration-of-human-rights). The people, facts and readings are invented. We ask whether the last clause covers each example under stated assumptions. This exercise gives no legal advice. It makes no finding about anyone's rights under the Declaration or any law.

## Two words to interpret

First decide which country counts. We tried three rules.

* **N** uses nationality alone.
* **T** accepts either nationality or an enduring home.
* **H** uses an enduring home alone.

Then decide what *return* means. The three readings accept re-entry after a previous stay. For Marek, the base readings leave open whether a first entry can count as a return. Grant that extra assumption under N and Marek qualifies while Sora does not. Under H the answers reverse.

## What the code says

Here X is the country each person wants to enter. **Yes** means the reading supports coverage. **No** means it supports the opposite. **Open** means neither conclusion has support. If both have support, the answer is **Contested**.

| Case | What the records say | N | T | H |
| --- | --- | --- | --- | --- |
| S1 Amina | Citizen who has always lived in X | Yes | Yes | Yes |
| S2 Bruno | Visitor for ten days without nationality in X | No | No | No |
| S3 Sora | Stateless with a lifelong home in X | No | Yes | Yes |
| S4 Nadia | Records lost in a fire | Open | Open | Open |
| S5 Tomas | Naturalized citizen with four years of residence. An unreviewed decree claims to revoke his nationality while he is abroad. | Open | Open | Open |
| S5a Lina | Four years living in X without nationality there. She retains ties elsewhere. | No | Open | Open |
| S6 Marek | Citizen by descent who has never been to X | Open | Open | No |
| S7 Elena | Two registries disagree about nationality. X has always been her home. | Open | Yes | Yes |
| S8 Petra | Her hometown was in X. A border change put it in another country. She has papers from neither. | Open | Open | Open |

### Three reasons a question stays open

Nadia's three record checks are open. For Tomas and Petra all three checks are closed, yet the two cases need different work.

For Tomas we can try an assumption already on the list. Does the decree take effect? Are his four years in X enough to establish a home? For Petra none of the listed readings says how to treat a border that moved. No listed view settles her case. The base verdict and the number of closed checks look identical for both people. Those two fields alone cannot explain the difference.

### Which facts can we lose?

* Take away Amina's border record. If her home record establishes that she lived in X, we still know she was there. If the address is only an administrative designation, the presence check reopens and reading N leaves the case open.
* Trust both of Elena's registries. Her nationality becomes contested. So does the answer under N. Under T the home record still supports coverage even after both registry reports disappear.
* Remove the passage. The coverage question stays open across all cases and readings. The registries still disagree.

## Reproduce the comparison

From the repository root, with Python 3.10 or later and Rust installed, run

```sh
cargo build --locked --example rehearsal_graph
python3 -B experiments/011-readings/readings.py
python3 -B -m unittest discover -s experiments/011-readings -v
```

Use `--json` for the full report. The script respects `CARGO_TARGET_DIR`. Set `FACTGRAPH_REHEARSAL_GRAPH` or pass `--rust-runner` to use a particular binary.

The [Rust example](../../examples/rehearsal_graph.rs) evaluates each graph. A separate Python evaluator checks the verdicts and the minimal sets of premises, including after eight withdrawals. The two programs read the same rules. Agreement checks the computation and leaves the choice of rules open to criticism.

[SOURCE.json](SOURCE.json) contains the English sentence and references to Articles 13(1), 15 and 29(2) for context. The script checks the sentence against a fixed SHA-256 digest before applying the rules. The file also records the digest of the UN page at retrieval. The checks run offline and cannot verify today's web page.
