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

We ran `Graph::missing` (via `examples/rehearsal_graph --missing`) on S4, S5, S8 and Elena's S7 registry dispute without adding new rules. Expected outcomes were written down in [EXPECTATIONS.md](EXPECTATIONS.md) before running the query, and an independent brute-force check over the Python evaluator matched all 27 queries. An addition names only premises that would give support if they stood in that view; it is no promise that an uncollected record can be found or will turn out that way, or that any assumption ought to be accepted.

* **S4 Nadia (records lost in a fire).** On the original S4 graph, no record observations exist as nodes, so `declared = 0` on both sides and `Graph::missing` cannot tell S4 apart from S8. Declaring both positive and negative existing record outcomes as retracted leaves keeps every original S4 snapshot unchanged while separating the case: `declared > 0`, assumptions alone yield no additions, and allowing the potential records returns minimal observation sets on both sides (under N, two records to support vs one `no nationality` record to refute; under T, two records on either side; under H, two to support vs one to refute). Replacing direct nationality records with registry reports (`OBS_REG_A_NAT`, `OBS_REG_B_NO_NAT`) separates having a document and what it says from whether it settles nationality: under N, adding a registry report alone leaves both sides empty until a reliability warrant (`W_REG_A_RELIABLE` or `W_REG_B_RELIABLE`) is also allowed.
* **S5 Tomas (revocation abroad, four years of residence).** With all factual checks closed, sub-warrant assumptions alone settle both directions: N needs one sub-warrant either way (`W_REVOCATION_IGNORED` vs `W_REGISTRY_CONTROLS`), H needs one either way (`W_FOUR_YR_ENOUGH` vs `W_FOUR_YR_NOT_ENOUGH`), and T takes either single warrant to support coverage but both negative sub-warrants together to refute it. Allowing all 16 warrants counts cross-reading clashes as `contradictory` and leaves them out.
* **S8 Petra (border change, no papers).** Even with every leaf in S8's graph allowed, `declared = 0` on both sides across every view. No existing rule connects her known facts to the clause predicates.
* **S7 Elena (disagreeing registries).** Under N with Registry B trusted (`Refuted`), allowing `W_REG_A_RELIABLE` and `W_HOME_SUFFICES` drops `W_HOME_SUFFICES` as a pure-assumption contradiction (`contradictory = 1`) and returns `W_REG_A_RELIABLE` with the observation-bearing conflict flagged (`status = contested`, 3 conflicts, `disputed = [C_HAS_NAT, C_IS_COUNTRY]`, `avoids_contested_steps = false`). With both registries already trusted and the dedicated border record retracted, restoring presence under T gives `status = supported`, `disputed = [C_HAS_NAT]` and `avoids_contested_steps = true` (the lifelong-home route bypasses the disputed nationality step); under N the same addition gives `status = contested` and `avoids_contested_steps = false`. When S7 under N is already `contested`, `missing` returns empty additions on both sides: clearing a standing conflict needs `repairs`, not additions.

Limitations seen in the trial:

* Uncollected observations must exist as retracted nodes to appear in additions, and each leaf's name carries a specific hypothetical outcome rather than a neutral question.
* Pure-assumption conflicts are filtered (`contradictory`), while observation-bearing conflicts are kept and flagged. Offering mutually incompatible hypothetical residence records (`OBS_HOME_LIFELONG` and `OBS_HOME_BRIEF_VISIT`) in the same allowed list therefore returns that pair under T (`supported`, `disputed = [C_HAS_HOME]`, `avoids_contested_steps = false`) and H (`contested`, `avoids_contested_steps = false`).
* Direct record leaves (`OBS_NAT_UNDISPUTED`, `OBS_NAT_NONE`) bundle possession, content and predicate truth; only the report-plus-reliability pattern keeps those three apart.
* `Graph::missing` minimizes over missing leaves for an unheld side; it does not search for clean routes and does not suggest repairs once a claim is already `contested`.

## Reproduce the comparison

From the repository root, with Python 3.10 or later and Rust installed, run

```sh
cargo build --locked --example rehearsal_graph
python3 -B experiments/011-readings/readings.py
python3 -B experiments/011-readings/open_trial.py
python3 -B -m unittest discover -s experiments/011-readings -v
```

Use `--json` for the full report on either script. Both scripts respect `CARGO_TARGET_DIR`. Set `FACTGRAPH_REHEARSAL_GRAPH` or pass `--rust-runner` to use a particular binary.

The [Rust example](../../examples/rehearsal_graph.rs) evaluates each graph (and supports `--missing TARGET [--allow NAME]... [--json]` without changing its plain flags or output). Separate Python evaluators check the verdicts, minimal supports after eight withdrawals, and every `Graph::missing` query by brute force. The two programs read the same rules. Agreement checks the computation and leaves the choice of rules open to criticism.

[SOURCE.json](SOURCE.json) contains the English sentence and references to Articles 13(1), 15 and 29(2) for context. The script checks the sentence against a fixed SHA-256 digest before applying the rules. The file also records the digest of the UN page at retrieval. The checks run offline and cannot verify today's web page.
