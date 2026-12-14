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

### What would settle an open case?

We asked the graph what extra premises would support each answer. A suggestion means “this would suffice”. The graph can't predict what an unseen record says.

When we leave Nadia's missing records out of the graph entirely, neither answer has a route. She looks just like Petra. Give the graph a list of possible records and withhold them all. The verdicts and their supports stay the same in the four views we checked, but now the graph can tell us which records to look for. Under N a record establishing nationality and one establishing prior presence can support coverage. A record ruling out nationality can refute it. A report from a registry also needs a reason to trust that registry.

For Tomas under T, either of two judgements can support coverage. The reader could disregard the revocation or accept that four years made X his home. To rule out coverage, the reader has to decide both questions the other way.

For Petra no rule reaches either answer, even if we allow every available premise. All three checks are closed. We would have to propose a reading that deals with a change of border.

For Elena, suppose we trust both registries but withdraw the record of her earlier presence in X. Restore that one record. Under N the result is contested. Under T the result stands even if we set the disputed steps aside. Her lifelong home gives a second reason.

An option can contain its own contradiction. For example, one route for Nadia needs documents describing the same stay as both lifelong and brief. The graph flags this conflict. If a proposed addition clashes on assumptions alone, it leaves that option out and counts it separately. Once both sides already have support, the question is what to withdraw. The query offers no additions.

We [recorded our predictions](EXPECTATIONS.md) before running the [27 queries](open_trial.py). The predictions use “snapshot” loosely. Adding possible records changes the list of nodes and links. We checked the verdicts and supports in the empty view and the three base readings.

## Reproduce the comparison

From the repository root, with Python 3.10 or later and Rust installed, run

```sh
cargo build --locked --example rehearsal_graph
python3 -B experiments/011-readings/readings.py
python3 -B experiments/011-readings/open_trial.py
python3 -B -m unittest discover -s experiments/011-readings -v
```

Use `--json` for the full report on either script. Both scripts respect `CARGO_TARGET_DIR`. Set `FACTGRAPH_REHEARSAL_GRAPH` or pass `--rust-runner` to use a particular binary.

The [Rust example](../../examples/rehearsal_graph.rs) accepts `--missing TARGET [--allow NAME]... [--json]`. Separate Python checks compare the verdicts and minimal supports after eight withdrawals. For the new queries the Python check also tries sets of additions to see which ones work. All 27 results matched. Both programs use the same rules. Either could miss a reading the author left out.

[SOURCE.json](SOURCE.json) contains the English sentence and references to Articles 13(1), 15 and 29(2) for context. The script checks the sentence against a fixed SHA-256 digest before applying the rules. The file also records the digest of the UN page at retrieval. The checks run offline and cannot verify today's web page.
