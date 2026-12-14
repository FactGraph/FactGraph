# Reading one sentence of UDHR Article 13(2)

This experiment models rival readings of one sentence from the 1948 Universal Declaration of Human Rights (UN General Assembly resolution 217 A (III)):

> "Everyone has the right to leave any country, including his own, and to return to his country."

Scope stops strictly at whether the quoted clause ("and to return to his country") covers an invented case relative to an explicit reading. It is not legal advice and states no real legal outcomes. Other parts of the Declaration, including Article 13(1) (movement within a state), Article 15 (which uses "nationality" rather than "his country" and addresses arbitrary deprivation), and Article 29(2) (general limitations), are noted as context references only. They are not quoted verbatim or adjudicated here.

## Source and digests (`SOURCE.json`)

The primary text was fetched from <https://www.un.org/en/about-us/universal-declaration-of-human-rights> on `2026-12-14` (`106,138` bytes).

- The local sentence digest (`d76b90e1...`) is checked by `readings.py` against the local UTF-8 bytes of `primary_passage.text` in `SOURCE.json`. It detects local edits and does not verify the live UN web page.
- The fetched page digest (`6607fee5...`) records the SHA-256 of the HTML snapshot downloaded on `2026-12-14` and is not re-fetched on later runs.

## Readings

Each reading is a bundle of explicit interpretive warrants evaluated by FactGraph's support engine (`examples/rehearsal_graph`):

- Reading N (formal nationality) treats "his country" as covering State X if and only if the nationality predicate holds for State X, with prior physical presence bringing re-entry within "to return".
- Reading T (nationality or enduring home) treats "his country" as covering State X if either the nationality predicate or the enduring-home predicate holds, and as failing to cover it if both fail.
- Reading H-strict (enduring home only) treats "his country" as covering State X if and only if the enduring-home predicate holds.
- Additional sub-warrants separate whether "to return" covers a national's first-ever entry or literal re-entry only, whether an unreviewed abroad revocation leaves nationality intact (reading alongside Article 15) or registry status controls, and whether 4 years of residence meets the enduring-home predicate.

## Key splits across invented cases

All scenarios use invented facts for a subject outside State X seeking to enter State X. Statuses (`Supported` means the clause covers the case on that reading, `Refuted` means it fails to cover it, `Open` means unsettled) come from the compiled Rust engine:

| Case | Invented facts | Empty | Reading N | Reading T | N + 1st-entry | N + lit-reentry | H-strict | Evid. tasks |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| S1: Amina | Undisputed nationality; 28 to 30 yr continuous home; dedicated presence record. | Open | Supported | Supported | Supported | Supported | Supported | 3/3 Closed |
| S2: Bruno | No nationality; single 10-day physical visit; dedicated presence record. | Open | Refuted | Refuted | Refuted | Refuted | Refuted | 3/3 Closed |
| S3: Sora | Stateless; 28 to 30 yr continuous home; dedicated presence record. | Open | Refuted | Supported | Refuted | Refuted | Supported | 3/3 Closed |
| S4: Nadia | Archive fire: nationality, residence, and presence unverified. | Open | Open | Open | Open | Open | Open | 3/3 Open |
| S5: Tomas | Complete record: 4-yr naturalized resident; unreviewed abroad revocation. | Open | Open | Open | Open | Open | Open | 3/3 Closed |
| S5a: Lina | Non-citizen; 4-yr residence with roots in State Y; prior presence. | Open | Refuted | Open | Refuted | Refuted | Open | 3/3 Closed |
| S6: Marek | Citizen by descent; lifelong residence in State Y; never visited X. | Open | Open | Open | Supported | Refuted | Refuted | 3/3 Closed |
| S7: Elena | Registry A reports nationality; Registry B reports none; lifelong home in X; prior presence. | Open | Open* | Supported | Open* | Open* | Supported | 3/3 Closed |
| S8: Petra | Complete record: lifelong town moved from State X to State Z; no papers from either. | Open | Open | Open | Open | Open | Open | 3/3 Closed |

*\*In S7, base Reading N withholds registry-reliability warrants, so nationality stays `Open`. Granting both reliability warrants makes nationality `Contested` everywhere, makes Reading N's final verdict `Contested`, and leaves Reading T's final verdict `Supported`.*

## What the trial shows, and where the engine stops

1. In S4, S5, and S8, Readings N and T all return `Open`. The engine separates S4 from the other two through its evidentiary tasks (`3/3 Open` in S4 because records are missing, versus `3/3 Closed` in S5 and S8). Between S5 and S8, the engine gives the exact same output (`Open`, `3/3 Closed`). In S5, choosing a listed revocation or 4-year sub-warrant moves the verdict out of `Open`; in S8 (a lifelong town moved from State X to State Z after a border change), no listed view settles the case because none of the readings defines which state "his country" names across a border change. That distinction between an unchosen sub-warrant and a missing definition sits in this prose rather than in any status the engine reports, which is the sharpest limit the trial found.
2. In S3 and S6, the verb "to return" exposes an unstated warrant about first-ever entry. Pairing Reading N with first-entry coverage against Reading H-strict separates both ways: S3 is `Refuted` under N + first-entry and `Supported` under H-strict, while S6 flips to `Supported` and `Refuted`.
3. In S1, S2, and S6, withdrawing only the dedicated border-presence record tests implicit physical presence. In S1, coverage stays `Supported` and `verify prior physical presence` stays `Closed` when the continuous-home record carries the warrant that the subject physically lived there; treating "home" as an administrative domicile label only drops coverage to `Open` and reopens the task. In S2 and S6, the 10-day physical visit and never-visited records already establish the presence fact, so the task stays `Closed`.
4. In S7, separating what a registry reports (observation) from whether that report establishes citizenship (reliability warrant) keeps both registry reports `Supported` while making nationality `Contested` when both warrants are granted. Under Reading N, both the intermediate nationality claim and final clause coverage are `Contested`, and dropping either reliability warrant repairs the clash without retracting either report. Under Reading T, intermediate nationality is `Contested` while clause coverage stays `Supported` via the lifelong-home route and survives even if both nationality records are withdrawn.
5. Withdrawing Article 13(2) drops clause coverage to `Open` across every scenario and reading while leaving factual claims, including S7's contested nationality dispute, intact.

## Run and verify

From a fresh checkout at the repository root, build the Rust example once and run the report and test suite:

```sh
cargo build --example rehearsal_graph
python3 -B experiments/011-readings/readings.py
python3 -B -m unittest discover -s experiments/011-readings -v
```

Both `readings.py` and `test_readings.py` respect `CARGO_TARGET_DIR` automatically and also accept an explicit binary path via `FACTGRAPH_REHEARSAL_GRAPH=/path/to/rehearsal_graph` (or `--rust-runner` on `readings.py`). Print JSON with `python3 -B experiments/011-readings/readings.py --json`.
