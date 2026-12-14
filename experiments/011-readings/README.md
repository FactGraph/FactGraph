# Reading one sentence of UDHR Article 13(2)

This experiment models rival readings of one sentence from the 1948 Universal Declaration of Human Rights (UN General Assembly resolution 217 A (III)):

> "Everyone has the right to leave any country, including his own, and to return to his country."

Scope stops strictly at whether the quoted clause (*"and to return to his country"*) covers an invented case relative to an explicit reading. It is not legal advice and states no real legal outcomes. Other parts of the Declaration — including Article 13(1) (movement within a state), Article 15 (which uses *"nationality"* rather than *"his country"* and addresses arbitrary deprivation), and Article 29(2) (general limitations) — are noted as context references only, not quoted verbatim or adjudicated here.

## Source & digests (`SOURCE.json`)

- **Official URL:** <https://www.un.org/en/about-us/universal-declaration-of-human-rights> (fetched `2026-12-14`, `106,138` bytes).
- **Local sentence SHA-256 (`d76b90e1...`):** checked by `readings.py` against the local UTF-8 bytes of `primary_passage.text` in `SOURCE.json`. It detects local edits; it does not check the live UN web page.
- **Fetched page SHA-256 (`6607fee5...`):** provenance digest of the HTML snapshot downloaded on `2026-12-14`; not re-fetched on subsequent runs.

## Readings

Each reading is a bundle of explicit interpretive warrants evaluated by FactGraph's support engine (`examples/rehearsal_graph`):

- **Reading N (Formal nationality):** `"his country"` covers State X if and only if the nationality predicate holds for State X; prior physical presence brings re-entry within `"to return"`.
- **Reading T (Nationality or enduring home):** `"his country"` covers State X if either the nationality predicate or the enduring-home predicate holds (and fails if both fail); prior presence brings re-entry within `"to return"`.
- **Reading H-strict (Enduring home only):** `"his country"` covers State X if and only if the enduring-home predicate holds.
- **Sub-warrant splits:** whether `"to return"` covers a national's first-ever entry or literal re-entry only; whether an unreviewed abroad revocation leaves nationality intact (reading alongside Article 15) or registry status controls; whether 4 years of residence meets the enduring-home predicate.

## Key splits across invented cases

All scenarios use invented facts for a subject outside State X seeking to enter State X. Statuses (`Supported` = clause covers case on that reading, `Refuted` = fails to cover, `Open` = unsettled) come from the compiled Rust engine:

| Case | Invented facts | Empty | Reading N | Reading T | N + 1st-entry | N + lit-reentry | H-strict | Evid. tasks |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| **S1: Amina** | Undisputed nationality; 28–30 yr continuous home; dedicated presence record. | Open | **Supported** | **Supported** | Supported | Supported | Supported | 3/3 Closed |
| **S2: Bruno** | No nationality; single 10-day physical visit; dedicated presence record. | Open | **Refuted** | **Refuted** | Refuted | Refuted | Refuted | 3/3 Closed |
| **S3: Sora** | Stateless; 28–30 yr continuous home; dedicated presence record. | Open | **Refuted** | **Supported** | Refuted | Refuted | Supported | 3/3 Closed |
| **S4: Nadia** | Archive fire: nationality, residence, and presence unverified. | Open | **Open** | **Open** | Open | Open | Open | **3/3 Open** |
| **S5: Tomas** | Complete record: 4-yr naturalized resident; unreviewed abroad revocation. | Open | **Open** | **Open** | Open | Open | Open | **3/3 Closed** |
| **S5a: Lina** | Non-citizen; 4-yr residence with roots in State Y; prior presence. | Open | **Refuted** | **Open** | Refuted | Refuted | Open | 3/3 Closed |
| **S6: Marek** | Citizen by descent; lifelong residence in State Y; never visited X. | Open | **Open** | **Open** | **Supported** | **Refuted** | **Refuted** | 3/3 Closed |
| **S7: Elena** | Registry A reports nationality; Registry B reports none; lifelong home in X; prior presence. | Open | Open* | **Supported** | Open* | Open* | Supported | 3/3 Closed |
| **S8: Petra** | Complete record: lifelong town moved from State X to State Z; no papers from either. | Open | **Open** | **Open** | Open | Open | Open | **3/3 Closed** |

*\*In `S7`, base Reading N withholds registry-reliability warrants (so nationality stays `Open`). Granting both registry-reliability warrants makes nationality `Contested` everywhere, turns Reading N's final verdict `Contested`, and leaves Reading T's final verdict `Supported`.*

### Five structural takeaways

1. **Missing records vs. missing sub-warrants vs. missing definitions (`S4` vs. `S5` vs. `S8`):** All three return `Open` under Readings N and T, for three different reasons. `S4` has all evidentiary tasks `Open` (more records can fix it). `S5` has all tasks `Closed` and resolves once revocation or 4-year sub-warrants are chosen. `S8` (border change from State X to State Z) has all tasks `Closed` and stays `Open` across every view without inventing a rule, because none of the readings defines which state `"his country"` names across a border change.
2. **Two-way separation (`S3` vs. `S6`):** `"to return"` hides a warrant about first-ever entry. Pairing `N + first-entry` against `H-strict` separates both ways: `S3` is `Refuted` / `Supported`, while `S6` is `Supported` / `Refuted`.
3. **Implicit presence and administrative vs. physical home (`S1`, `S2`, `S6`):** Withdrawing only the dedicated border-presence record in `S1` keeps coverage `Supported` and `verify prior physical presence` `Closed` if the continuous-home record carries the warrant that the subject physically lived there, but drops coverage to `Open` and reopens the task if `"home"` is treated as an administrative domicile label only. In `S2` and `S6`, the 10-day visit and never-visited records already carry the physical-presence fact, so withdrawing the dedicated border leaf leaves the task `Closed`.
4. **Contested intermediate claim vs. surviving conclusion (`S7`):** Separating what a registry *reports* (observation) from whether it *establishes citizenship* (reliability warrant) keeps both registry reports `Supported` while making nationality `Contested` when both warrants are granted. Reading N becomes `Contested` (repairable by dropping either reliability warrant without retracting either report); Reading T stays `Supported` via the lifelong-home route and survives even if both nationality records are withdrawn.
5. **Primary text dependency:** Withdrawing Article 13(2) drops clause coverage to `Open` in every scenario and reading while leaving factual claims (including `S7`'s contested nationality dispute) intact.

## Run & verify

From a fresh checkout at the repository root, build the Rust example once and run the report and test suite:

```sh
cargo build --example rehearsal_graph
python3 -B experiments/011-readings/readings.py
python3 -B -m unittest discover -s experiments/011-readings -v
```

Both `readings.py` and `test_readings.py` respect `CARGO_TARGET_DIR` automatically and also accept an explicit binary path via `FACTGRAPH_REHEARSAL_GRAPH=/path/to/rehearsal_graph` (or `--rust-runner` on `readings.py`). Print JSON with `python3 -B experiments/011-readings/readings.py --json`.
