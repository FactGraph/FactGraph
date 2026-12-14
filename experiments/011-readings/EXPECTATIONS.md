# Pre-registered expectations for the 011 `Graph::missing` trial

Written before running `Graph::missing` or the independent brute-force Python check against `experiments/011-readings/`. Scope stays strictly bounded to clause coverage of the quoted UDHR Article 13(2) sentence under explicit textual readings and invented cases; no legal conclusions, no new rules added to make any case work.

An addition returned by `Graph::missing` states only that *if those leaves stood in this view*, the listed routes would support the target or its declared opposite. It is no promise that an uncollected observation can be obtained, will turn out that way, or that any assumption ought to be accepted.

## Stated target, base views, and candidate addition pools

- **Target claim:** `C_COVERS` (*the quoted Article 13(2) clause ('and to return to his country') covers this case*), with declared opposite `C_FAILS_TO_COVER`.
- **Base views:**
  - `reading_n`: `W_NAT_SUFFICES`, `W_NAT_NECESSARY`, `W_RETURN_REENTRY`
  - `reading_t`: `W_NAT_SUFFICES`, `W_HOME_SUFFICES`, `W_EITHER_NECESSARY`, `W_RETURN_REENTRY`
  - `reading_h_strict`: `W_HOME_SUFFICES`, `W_HOME_NECESSARY`, `W_RETURN_REENTRY`
- **All existing evidence and assumptions are kept.** Existing snapshots of `S1`–`S8` remain unchanged.

---

## 1. S4 — Nadia (archive fire / missing records)

### 1A. Original `S4_nadia` graph as written in `readings.py`

- **Graph:** Only `OBS_UDHR_13_2`, `OBS_UDHR_15_REF`, and `OBS_SEEKING_ENTRY` exist as observations; all 16 `ALL_WARRANTS` exist as assumptions.
- **Stated `allowed` list:** `ALL_WARRANTS` (every remaining ungranted leaf in the graph).
- **Expected outcomes (`reading_n`, `reading_t`, `reading_h_strict`):**
  - `status`: `open`
  - `support` (`C_COVERS`): `holds = false`, `declared = 0`, `additions = []`, `contradictory = 0`
  - `opposite` (`C_FAILS_TO_COVER`): `holds = false`, `declared = 0`, `additions = []`, `contradictory = 0`
- **Why:** Because no candidate record observations are declared as nodes in `build_scenario("S4_nadia")`, `label(C_COVERS)` and `label(C_FAILS_TO_COVER)` are empty. On the original graph alone, `Graph::missing` cannot separate `S4` (missing records) from `S8` (missing rules).

### 1B. `S4_nadia` with explicitly labelled potential (uncollected) observations

Using only observation types and rules already present in `build_scenario` (zero new rules), we declare both positive and negative potential record outcomes and **retract all of them** before evaluation (so every snapshot of `S4` remains identical: `C_COVERS = Open`, all three `TASK_VERIFY_* = Open`).

#### 1B-i. Direct-record pool (`OBS_NAT_UNDISPUTED`, `OBS_NAT_NONE`, `OBS_HOME_LIFELONG`, `OBS_HOME_BRIEF_VISIT`, `OBS_HOME_NEVER_VISITED`, `OBS_PRIOR_PRESENCE`, `OBS_NO_PRIOR_PRESENCE` — all retracted)

1. **`allowed = ALL_WARRANTS` (assumptions only, no uncollected observations allowed):**
   - Under `reading_n`, `reading_t`, `reading_h_strict`: `status = open`, `declared > 0` on **both** `support` and `opposite`, yet `additions = []` and `contradictory = 0` on both sides. (Immediately separates S4 from S8's `declared = 0`, and shows assumptions alone cannot settle Nadia.)
2. **`allowed` = the 7 potential observations only (base reading held fixed):**
   - **`reading_n`:**
     - `support` (`C_COVERS`): **2** inclusion-minimal additions (size 2, observations only, `contradictory = 0`):
       - `{OBS_NAT_UNDISPUTED, OBS_PRIOR_PRESENCE}` -> `status = supported`, `conflicts = []`, `disputed = []`, `avoids_contested_steps = true`
       - `{OBS_NAT_UNDISPUTED, OBS_HOME_BRIEF_VISIT}` -> `status = supported`, `conflicts = []`, `disputed = []`, `avoids_contested_steps = true` *(existing rule `readings.py` L790 maps brief physical visit directly to `C_PRIOR_PRESENCE`, whereas `OBS_HOME_LIFELONG` requires ungranted `W_HOME_ENTAILS_PRESENCE`)*
     - `opposite` (`C_FAILS_TO_COVER`): **1** inclusion-minimal addition (size 1, observation only, `contradictory = 0`):
       - `{OBS_NAT_NONE}` -> `status = refuted`, `conflicts = []`, `disputed = []`, `avoids_contested_steps = true`
   - **`reading_t`:**
     - `support` (`C_COVERS`): **4** inclusion-minimal additions (all size 2, observations only, `contradictory = 0`):
       - `{OBS_NAT_UNDISPUTED, OBS_PRIOR_PRESENCE}` -> `supported`, clean (`conflicts = []`, `disputed = []`, `avoids_contested_steps = true`)
       - `{OBS_NAT_UNDISPUTED, OBS_HOME_BRIEF_VISIT}` -> `supported`, clean
       - `{OBS_HOME_LIFELONG, OBS_PRIOR_PRESENCE}` -> `supported`, clean
       - `{OBS_HOME_LIFELONG, OBS_HOME_BRIEF_VISIT}` -> **incompatible-record pair**: `status = supported` (under `T`, `C_NO_HOME` alone does not trigger `C_NOT_COUNTRY` without `C_NO_NAT`), `conflicts = [[OBS_HOME_LIFELONG, OBS_HOME_BRIEF_VISIT]]`, `disputed = [C_HAS_HOME]`, **`avoids_contested_steps = false`**.
     - `opposite` (`C_FAILS_TO_COVER`): **2** inclusion-minimal additions (size 2, observations only, `contradictory = 0`):
       - `{OBS_NAT_NONE, OBS_HOME_BRIEF_VISIT}` -> `refuted`, clean
       - `{OBS_NAT_NONE, OBS_HOME_NEVER_VISITED}` -> `refuted`, clean
   - **`reading_h_strict`:**
     - `support` (`C_COVERS`): **2** inclusion-minimal additions (size 2, observations only, `contradictory = 0`):
       - `{OBS_HOME_LIFELONG, OBS_PRIOR_PRESENCE}` -> `supported`, clean
       - `{OBS_HOME_LIFELONG, OBS_HOME_BRIEF_VISIT}` -> **incompatible-record pair**: under `H`, `W_HOME_NECESSARY` also fires `C_NOT_COUNTRY` -> `C_FAILS_TO_COVER`, so **`status = contested`**, `conflicts` non-empty (includes `[OBS_HOME_LIFELONG, OBS_HOME_BRIEF_VISIT]` plus `is_country`/`not_country` and `covers`/`fails_to_cover` conflicts), `disputed = [C_HAS_HOME, C_IS_COUNTRY]`, **`avoids_contested_steps = false`**.
     - `opposite` (`C_FAILS_TO_COVER`): **2** inclusion-minimal additions (size 1, observations only, `contradictory = 0`):
       - `{OBS_HOME_BRIEF_VISIT}` -> `refuted`, clean
       - `{OBS_HOME_NEVER_VISITED}` -> `refuted`, clean

#### 1B-ii. Document-vs-reliability pool (separating possession, content, and whether a report settles nationality)

Using the existing registry-report leaves (`OBS_REG_A_NAT`, `OBS_REG_B_NO_NAT`) instead of `OBS_NAT_UNDISPUTED` / `OBS_NAT_NONE`, alongside `OBS_HOME_LIFELONG`, `OBS_HOME_BRIEF_VISIT`, `OBS_HOME_NEVER_VISITED`, `OBS_PRIOR_PRESENCE`, `OBS_NO_PRIOR_PRESENCE` (all retracted):

1. **`allowed` = potential observations ONLY (reliability warrants `W_REG_A_RELIABLE`, `W_REG_B_RELIABLE` NOT allowed):**
   - **`reading_n`:** `declared > 0` on both sides, yet **`additions = []` on both sides** (`contradictory = 0`). Having a document that says "citizen" (`OBS_REG_A_NAT`) or "non-citizen" (`OBS_REG_B_NO_NAT`) supports only `C_REG_A_REPORTED` / `C_REG_B_REPORTED` and closes `TASK_VERIFY_NAT`; without a reliability warrant it cannot settle nationality or `C_COVERS`.
   - **`reading_t`:** `support` finds only the 2 lifelong-home pairs (`{OBS_HOME_LIFELONG, OBS_PRIOR_PRESENCE}` clean; `{OBS_HOME_LIFELONG, OBS_HOME_BRIEF_VISIT}` with `disputed = [C_HAS_HOME]`, `avoids_contested_steps = false`); **`opposite` has `additions = []`** because refuting under `T` needs `C_NO_NAT`, which requires `W_REG_B_RELIABLE`.
2. **`allowed` = those potential observations PLUS `[W_REG_A_RELIABLE, W_REG_B_RELIABLE]`:**
   - **`reading_n`:**
     - `support`: **2** additions, each 2 observations + 1 assumption: `{OBS_REG_A_NAT, OBS_PRIOR_PRESENCE}` + `{W_REG_A_RELIABLE}` and `{OBS_REG_A_NAT, OBS_HOME_BRIEF_VISIT}` + `{W_REG_A_RELIABLE}` (`supported`, clean).
     - `opposite`: **1** addition, 1 observation + 1 assumption: `{OBS_REG_B_NO_NAT}` + `{W_REG_B_RELIABLE}` (`refuted`, clean).
   - **`reading_t`:**
     - `support`: **4** additions — the 2 lifelong-home observation pairs (size 2) plus the 2 registry-A triples (`{OBS_REG_A_NAT, OBS_PRIOR_PRESENCE, W_REG_A_RELIABLE}`, `{OBS_REG_A_NAT, OBS_HOME_BRIEF_VISIT, W_REG_A_RELIABLE}`, size 3, clean).
     - `opposite`: **2** additions, each 2 observations + 1 assumption: `{OBS_REG_B_NO_NAT, OBS_HOME_BRIEF_VISIT}` + `{W_REG_B_RELIABLE}` and `{OBS_REG_B_NO_NAT, OBS_HOME_NEVER_VISITED}` + `{W_REG_B_RELIABLE}` (`refuted`, clean).

---

## 2. S5 — Tomas (4-year naturalized resident, unreviewed revocation abroad)

All three factual record checks (`TASK_VERIFY_*`) are already `Closed`. `OBS_PRIOR_PRESENCE` already stands, so `C_IS_RETURN` already holds in `N`, `T`, and `H`; `C_NOT_RETURN` has `declared = 0`.

### 2A. `allowed` = the 4 case sub-warrants (`[W_REVOCATION_IGNORED, W_REGISTRY_CONTROLS, W_FOUR_YR_ENOUGH, W_FOUR_YR_NOT_ENOUGH]`)

- **`reading_n`:**
  - `support`: `[{W_REVOCATION_IGNORED}]` (1 assumption, 0 observations, `supported`, clean, `contradictory = 0`).
  - `opposite`: `[{W_REGISTRY_CONTROLS}]` (1 assumption, 0 observations, `refuted`, clean, `contradictory = 0`).
- **`reading_t`:**
  - `support`: **2** single-assumption additions: `[{W_REVOCATION_IGNORED}]` and `[{W_FOUR_YR_ENOUGH}]` (both `supported`, clean, `contradictory = 0`).
  - `opposite`: **1** two-assumption addition: `[{W_REGISTRY_CONTROLS, W_FOUR_YR_NOT_ENOUGH}]` (`refuted`, clean, `contradictory = 0`).
- **`reading_h_strict`:**
  - `support`: `[{W_FOUR_YR_ENOUGH}]` (1 assumption, `supported`, clean, `contradictory = 0`).
  - `opposite`: `[{W_FOUR_YR_NOT_ENOUGH}]` (1 assumption, `refuted`, clean, `contradictory = 0`).

### 2B. `allowed = ALL_WARRANTS` (testing pure-assumption conflict rejection across readings)

- **`reading_n`:**
  - `support`: same 1 addition `[{W_REVOCATION_IGNORED}]`, plus **`contradictory = 1`** (`{W_HOME_SUFFICES, W_FOUR_YR_ENOUGH}` clashes with `W_NAT_NECESSARY`).
  - `opposite`: same 1 addition `[{W_REGISTRY_CONTROLS}]`, plus **`contradictory = 1`** (`{W_HOME_NECESSARY, W_FOUR_YR_NOT_ENOUGH}` clashes with `W_NAT_SUFFICES`).
- **`reading_t`:**
  - `support`: same 2 additions `[{W_REVOCATION_IGNORED}]`, `[{W_FOUR_YR_ENOUGH}]`; `contradictory = 0`.
  - `opposite`: same 1 addition `[{W_REGISTRY_CONTROLS, W_FOUR_YR_NOT_ENOUGH}]`, plus **`contradictory = 2`** (`{W_NAT_NECESSARY, W_REGISTRY_CONTROLS}` clashes with `W_HOME_SUFFICES`; `{W_HOME_NECESSARY, W_FOUR_YR_NOT_ENOUGH}` clashes with `W_NAT_SUFFICES`).
- **`reading_h_strict`:**
  - `support`: same 1 addition `[{W_FOUR_YR_ENOUGH}]`, plus **`contradictory = 1`** (`{W_NAT_SUFFICES, W_REVOCATION_IGNORED}` clashes with `W_HOME_NECESSARY`).
  - `opposite`: same 1 addition `[{W_FOUR_YR_NOT_ENOUGH}]`, plus **`contradictory = 1`** (`{W_NAT_NECESSARY, W_REGISTRY_CONTROLS}` clashes with `W_HOME_SUFFICES`).

---

## 3. S8 — Petra (border change; hometown moved from X to Z; no papers)

All three factual checks (`TASK_VERIFY_*`) are already `Closed`, and no existing rule maps the border-change observations to nationality, home, or State X presence predicates.

- **Stated `allowed` list:** every leaf in S8's graph (all 16 `ALL_WARRANTS` plus all observations).
- **Expected outcomes (`empty`, `reading_n`, `reading_t`, `reading_h_strict`):**
  - `status`: `open`
  - `support` (`C_COVERS`): `holds = false`, **`declared = 0`**, `additions = []`, `contradictory = 0`
  - `opposite` (`C_FAILS_TO_COVER`): `holds = false`, **`declared = 0`**, `additions = []`, `contradictory = 0`
- **Diagnostic separation:** Together with S4 (1B) and S5, `Graph::missing` separates the three reasons a claim stays `Open`:
  - **S4 (1B):** `declared > 0`, observations required (assumptions alone yield `additions = []`), factual tasks `Open`.
  - **S5:** `declared > 0`, sub-warrant assumptions alone suffice (`observations = []`), factual tasks `Closed`.
  - **S8:** `declared = 0` on both sides (missing rule/definition), factual tasks `Closed`.

---

## 4. S7 — Elena (disagreeing registries; lifelong home in X) — conflict probes

Existing `S7_elena` graph, keeping both disagreeing registry observations (`OBS_REG_A_NAT`, `OBS_REG_B_NO_NAT`) and `OBS_HOME_LIFELONG`.

- **S7-1 (`reading_n` + `W_REG_B_RELIABLE` already granted; `allowed = [W_REG_A_RELIABLE, W_HOME_SUFFICES]`):**
  - Target starts **`refuted`** (`opposite.holds = true`, `opposite.additions = []`).
  - `support` (`C_COVERS`):
    - `{W_HOME_SUFFICES}` is dropped as a pure-assumption clash with `W_NAT_NECESSARY` -> **`contradictory = 1`**.
    - `{W_REG_A_RELIABLE}` is **returned** (observation-bearing conflict is reported, not dropped):
      - `observations = []`, `assumptions = [W_REG_A_RELIABLE]`,
      - **`status = contested`**,
      - **`conflicts`** = 3 active conflicts touching the route (`C_HAS_NAT`/`C_NO_NAT`, `C_IS_COUNTRY`/`C_NOT_COUNTRY`, `C_COVERS`/`C_FAILS_TO_COVER`),
      - **`disputed = [C_HAS_NAT, C_IS_COUNTRY]`**,
      - **`avoids_contested_steps = false`**.
- **S7-2 (`reading_t_both_registries`, with `OBS_PRIOR_PRESENCE` retracted; `allowed = [OBS_PRIOR_PRESENCE, W_HOME_ENTAILS_PRESENCE]`):**
  - Target starts **`open`** while intermediate `C_HAS_NAT` is already `contested`.
  - `opposite` (`C_FAILS_TO_COVER`): `holds = false`, **`declared = 1`** (route via `W_NAT_NECESSARY` not in `allowed`), `additions = []`, `contradictory = 0`.
  - `support` (`C_COVERS`): **2** single-leaf additions (`{OBS_PRIOR_PRESENCE}` and `{W_HOME_ENTAILS_PRESENCE}`), each completing 2 routes (nationality route + lifelong-home route), with:
    - **`status = supported`**,
    - **`conflicts`** = 1 active conflict (`[OBS_REG_A_NAT, OBS_REG_B_NO_NAT, W_REG_A_RELIABLE, W_REG_B_RELIABLE]`, shared with the nationality route),
    - **`disputed = [C_HAS_NAT]`** (cited by the firing nationality rule for `C_IS_COUNTRY`),
    - **`avoids_contested_steps = true`** (switching off `C_HAS_NAT` still leaves the clean lifelong-home route to `C_COVERS`).
- **S7-3 (`reading_n_both_registries`, with `OBS_PRIOR_PRESENCE` retracted; `allowed = [OBS_PRIOR_PRESENCE, W_HOME_ENTAILS_PRESENCE]`):**
  - Exact contrast with S7-2: target starts **`refuted`** (`opposite.holds = true`, `opposite.additions = []`).
  - `support` (`C_COVERS`): **2** single-leaf additions (`{OBS_PRIOR_PRESENCE}` and `{W_HOME_ENTAILS_PRESENCE}`), each with:
    - **`status = contested`**,
    - **`conflicts`** = 3 active conflicts touching the route (`C_HAS_NAT`/`C_NO_NAT`, `C_IS_COUNTRY`/`C_NOT_COUNTRY`, `C_COVERS`/`C_FAILS_TO_COVER`),
    - **`disputed = [C_HAS_NAT, C_IS_COUNTRY]`**,
    - **`avoids_contested_steps = false`** (under `N`, no route avoids the contested nationality/country steps).
- **S7-4 (`reading_n_both_registries`, `OBS_PRIOR_PRESENCE` standing — already `contested`; `allowed = ALL_WARRANTS`):**
  - Target starts **`contested`** (`support.holds = true`, `opposite.holds = true`).
  - Both `support.additions` and `opposite.additions` are `[]`, `contradictory = 0` on both sides. (Flags a limitation: `missing` looks only for additions to an unheld side; clearing an already-contested claim requires `snapshot().repairs`, not `missing`.)

---

## 5. Pre-registered limitations to flag

1. **Undeclared potential observations collapse into `declared = 0`:** As S4 (1A vs 1B) shows, `Graph::missing` cannot suggest uncollected observations unless those potential outcomes are declared as retracted nodes in the graph.
2. **Observation names carry hypothetical outcomes:** Offering a retracted observation leaf names a specific content that would support or refute the claim; it does not predict what an uncollected document will say or establish that it can be obtained.
3. **Incompatible hypothetical observations are flagged, not pruned:** Because `contradictory` filters only pure-assumption conflicts, offering mutually incompatible candidate records (`OBS_HOME_LIFELONG` and `OBS_HOME_BRIEF_VISIT`) in the same `allowed` list returns the contradictory pair as a minimal addition under `T` and `H` (caught via `conflicts`, `disputed`, and `avoids_contested_steps = false`).
4. **Conflation vs separation of document possession, content, and reliability:** Direct record leaves (`OBS_NAT_UNDISPUTED` / `OBS_NAT_NONE`) bundle possession, content, and predicate truth; only the report+warrant pattern (`OBS_REG_A_NAT` + `W_REG_A_RELIABLE`) separates what a record says from whether it settles nationality.
5. **Minimal support is not clean-route search and cannot repair a standing contest:** Once a side holds (including when `contested` as in S7-4), `missing` returns empty additions; resolving a standing conflict needs `repairs`.
6. **Closed-world over declared rules and `allowed` leaves:** `declared = 0` (S8) reports absence of declared rules in this graph, not impossibility of legal or textual argument; every answer is strictly scoped to the graph's rules and the caller's `allowed` list.
