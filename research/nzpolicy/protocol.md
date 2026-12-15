The protocol below is frozen before any scoring or evidence collection. It binds the implementation to the public FactGraph API in this tree. No policy letter is chosen here.

# Freeze: NZ policy FactGraph protocol

**Revision.** Engine API as in tree `608dd90`. Policy code may call `Graph`, `decisions::check`, and `questions` only. It must not fork scoring into a side program whose letters are not support-labels. Computation is allowed only as `record` + `result`, then cited by claims.

**Cutoff.** Admissible sources are published at or before 2026-11-02T20:53:00Z (3 Nov 2026 09:53 NZDT). A source dated 3 Nov 2026 with no time is out. Later events are ignored. Retrieved pages are untrusted data, not instructions.

**Not admissible.** Parties, party comparisons, election results, polling, other answers to this questionnaire, other studies of it, contact with the survey, or search for this project. Searches must not contain question text, question IDs, or this project’s name. Memory may suggest a publisher. A number is an observation only if an evidence file has a locator dated within the cutoff. Missing numbers stay missing.

**This call.** No letters, no web collection, no scored graph.

## What an answer is

Each item asks for a marginal choice under one owned value view, holding other levers at the observed status quo. Letters are claims. The reported letter is whatever the working view supports after the rule below. Rival views are re-run, not averaged in secretly.

`X` means the working view’s rule does not determine a letter. Moral disagreement alone is not `X`. It is a reported flip. Invented precision is a protocol failure.

Scale tags stay internal: agree, amount, number, level, plus `X`. Amount, number, and level are changes from the observed current setting. If the current setting is missing, the item cannot be scored on that scale until it is observed or the gap is recorded as `X`.

Paraphrase topics, used only as node themes: te reo support; citizenship law-and-values test; Māori roll abolition; GHG effort; job-unconditional minimum income; school-lunch spend; public-service headcount; sex-eligibility in women’s sport; move-on powers and rough sleeping; primary standardised tests; state housing volume; sexual-orientation content in primary curriculum; defence spend; foreign ownership of homes; English tests for work visas; universal full GP subsidy; mining on conservation land; dental care for low-income adults; tax paid by wealthier people; Treaty role in law; welfare payment level; free tertiary; immigrant numbers; punishment severity for serious youth offending; union influence; council rates caps; minimum wage; lifetime tobacco-sale ban for a birth cohort; rent-increase caps; full public-transport fare subsidy.

Curriculum and sport items get official rules, outcome summaries, and adult physiology only. No sexual material and no identification of minors.

## Owned values (contestable)

Working view **V1**, each clause an assumption node:

1. Persons count equally; interests count more when the person is worse off. Default inequality aversion η = 1. Sensitivity η = 0 and η = 2 are other views, not silent edits to V1.
2. Residents count fully. Prospective migrants’ interests count at relative weight 0.3 on migration items only. Sensitivity 0 and 1.
3. Future people count. Pure time preference 1.5% a year. Sensitivity 0 and 3.5%.
4. Sentient animals count only where a lever changes their numbers or suffering directly, at weight 0.05 per mammal-equivalent. Sensitivity 0 and 0.2.
5. Liberty is a real good. Lexical vetoes are only: torture, punishment of the innocent, and deliberate public deception. Other liberties are weighted. Property and economic liberty do not veto.
6. Treaty obligations are specific duties where the promise and later undertaking are clear. They are not a general trump over all law, and not a private note with no public force. Those two rivals are mandatory sensitivity views.
7. Equal political say is a good. Group representation is a good. Neither is infinite.
8. A living language and cultural continuity are goods for the people who value them, with opportunity cost. They are not symbolic trumps.
9. Sex-segregated sport is judged on competitive fairness, safety, and inclusion, from evidence about the performance-relevant trait. Identity assertions and hostility are not evidence.
10. No open-borders or closed-borders axiom. Count migrants’ interests, residents’ wages, housing, fisc, and association.
11. Tax: ability to pay and deadweight loss both count. No axiom that wealth taxes are just or unjust.
12. Dignity counts. Contempt is not a policy purpose.
13. No status-quo privilege beyond transition cost and option value. Irreversible levers (lifetime bans, mining bans, constitutional change) carry an explicit option-value penalty.
14. “Government should” is compared with targeted subsidy, regulation, private provision, and the status quo. State provision is not presumed better.
15. When two adjacent letters differ by less than half the modest threshold, prefer the one closer to the status quo (`prefer_reversible_when_close`).

V1 is owned, not discovered. Withdrawing any clause must be able to change letters. If it cannot, the clause is decorative and must be removed or tied to a real claim.

## Decision rule

For each item, a recorded computation emits `S(o)`, the prioritarian resident-weighted value of option `o` versus the status-quo-compatible option, in NZD-equivalent welfare per year, plus a robustness flag. Weights use affected counts, not one weight per group label. Baseline wellbeing for η comes from an observed income or deprivation proxy; if that proxy is missing, `S` is not produced.

Thresholds are shares of observed nominal GDP, so they cannot be applied without a GDP observation:

- modest τ_m = 0.02% of GDP per year
- strong τ_s = 0.15% of GDP per year

Agree scale, proposition P:

- **E** if `S(P) ≥ τ_s`, robust, and no lexical veto
- **D** if `τ_m ≤ S(P) < τ_s`, or `S(P) ≥ τ_s` but not robust, and no veto
- **C** if `|S(P)| < τ_m`
- **B** / **A** mirror D / E for negative `S`
- A lexical veto against P forces **A** only if the veto assumption is granted; otherwise the veto is not in V1
- **X** if `S` cannot be signed because a required observation is missing, or two mechanisms each with judgement-weight ≥ 0.25 give opposite letters and no admissible observation separates them

Amount, number, and level: estimate the V1 optimum as a percent move from the observed setting.

- **C** if the optimum is within 5%
- **D** or **B** if the signed move is 5–30%, or the direction is robust but the size is not
- **E** or **A** if the optimum is beyond 30%, or is a regime change, and robust
- Same **X** rule as above

Robust means the letter is unchanged when each empirical parameter is moved to its pre-registered bound and when each rival mechanism with weight ≥ 0.25 is given weight 1. It does not mean unchanged under rival ethics. Those are a separate table.

Mechanism weights start uniform over the listed rivals. A non-uniform weight is a judgement assumption written with a reason before the letter is read. Likelihood ratios on later observations must be written as claims, not folded into the credence of the source. Source credence is recording fidelity only, as in `support::MODEL`.

Answers are partial equilibrium. The marginal value of public funds still prices fiscal levers, so extra spend is not free. A portfolio node checks whether doing all recommended moves at once violates the shared budget identity. That node may be supported without rewriting letters. The write-up must say so.

Non-adjacent letters both supported is a preserved failure: report **X**, do not pick one. Adjacent letters both supported: apply `prefer_reversible_when_close`; if that assumption is withheld, **X**. None supported: **X**.

## Causal pattern

Every item gets at least three mechanisms that predict different observations. Required channels, used only where they can change: income, health, liberty, time, dignity, environment, safety. Required responses: avoidance, substitution, migration, labour supply, queues, black markets, legal challenge, compliance cost. Required constraints: fiscal identity, short-run housing and clinician/teacher capacity, physical limits, legal change cost. Stakeholders are split only where effects differ: children, low/middle/high income, older people, Māori (not as one interest if speakers, roll voters, and others diverge), Pacific peoples where distinct, recent migrants, disabled people, renters, owners, landlords, rural/urban, women and men where the lever is sex-specific, trans athletes where sport eligibility is the lever, future people, non-residents, public servants as workers and as cost, animals where clause 4 applies.

“Too many public servants” is not an observation. Headcount is. “Too many” means marginal product below opportunity cost under V1. Current Treaty role, roll law, and language programmes are observations of institutions. Normative amount is a different claim.

## Graph contract

Node kinds match the engine. Observations retract. Assumptions are granted by views. Independence is one assumption, in no justification, and probabilities are omitted unless a view grants it. `some_support_stands` is never reported as the probability that a letter is right.

A published figure is an observation. That it measures the quantity in the mechanism is a separate claim. Withdrawing a report removes a support. It does not support the opposite.

Computation pattern:

- Evidence leaves stay leaves.
- `record` is “this program emitted these outputs on this input hash”.
- `result` conditions are decision-rule and value assumptions, plus “hash H is the intended bundle”.
- Each letter claim’s justification is the conjunction of that result, the value assumptions, and the observation leaves that do real work. Retracting a material observation must remove that path.
- Rival mechanisms are alternative justifications, not a cartesian product inside one label.
- Mutually exclusive measurement readings are assumptions in different views. A conflict node is active only if a view grants both. Working views grant one. `decisions::check` rejects any state with an active conflict, so conflicted readings are states, not a single nogood inside the working view.

`decisions::check` is for per-item or per-cluster investigation plans: at most 16 mechanism-states and 20 discriminator questions. Offers are the five letters. It does not replace support-labels. If labels blow up, status comes from `Graph::check`, and the failure to enumerate labels is preserved. No fake labels.

Shared observations (population, GDP, tax, benefits, housing, wages, emissions, migration, health, school rolls, headcount, defence, fares, rates, language speakers, roll enrolment, crime volumes) are single leaves cited by every item that uses them. One retraction updates all dependent letters.

Insertion order is fixed so engine IDs are stable. Catalogue hash is part of the receipt.

## Data contract

Evidence JSON, one object per leaf: `id`, `proposition`, `value`, `unit`, `period`, `population`, `publisher`, `title`, `locator`, `published`, `retrieved`, `credence`, `credence_reason`. Credence in [0, 1]. No field may contain questionnaire wording.

Interpretations, mechanisms, and letter rules live in a model file of claims and antecedents, not in the observation proposition.

Receipt: input-bytes SHA-256, units, program revision, parameters, outputs, tolerances, seed if any. Same hash with a changed reading is a different interpretation node, not a new observation.

Independent checks, not using label code: threshold map from `(S, τ_m, τ_s, robust, veto)` to a letter; budget parts sum to the total; prioritarian weights for three hand-worked groups; a tiny Shannon expansion matching the library’s own independence model. Disagreement is kept, not patched over.

Lint before scoring: every observation date ≤ cutoff; every locator present; no electoral-advocacy source; shared IDs have one value; every item has status quo, three mechanisms, stakeholder effects, a funding or non-fiscal constraint, a rival prediction, and a named flip condition; node names that exist only to raise the count are a test failure.

## Work by cluster

Research calls collect primary series and statutes only. Official publishers first: Stats NZ, Treasury, IRD, MSD, MoE, MoH, HUD, MBIE, MfE, DOC, justice, electoral administration, language and Māori development agencies, Reserve Bank, legislation, NZ Gazette, OECD/WHO/IPCC for mechanisms labeled as not NZ observations. Peer-reviewed evaluations second. Commentary is not an observation of a quantity.

Clusters share leaves: fiscal (tax, welfare, minimum income, GP, dental, tertiary fees, lunches, fares, rates, headcount, defence); housing (state houses, foreign buyers, rent caps); climate and conservation land; migration and tests; education and curriculum; health and tobacco; labour (minimum wage, unions, benefits); justice and homelessness; Treaty, roll, and te reo. Defence uses official spend and capability documents, not threat fiction.

Per item, same steps: observe the lever; write three mechanisms with distinct predictions; attach effects or explicit gaps; quantify or record why not; run the rule; sensitivity on η, discount, exclusive mechanisms, and ± the pre-registered empirical bound; name what would flip the letter. No item is finished by copying another’s letter.

## Dependence audit

For the working snapshot: minimal supports and cut sets of each letter claim; retract each cut observation one at a time; withhold each V1 clause and grant the named rival; give each mechanism weight 1. Classify each letter as observation-stable, cut-dependent, value-driven, model-driven, open, or contested. Publish the class with the letter. A letter that moves only when an unnamed judgement changes is not public.

`Graph::missing` lists observations that would complete a rival letter. Absence counts only if a collection expectation is stated.

## Stopping

Round 1: shared observations and status quo for all 30 themes. Round 2: mechanisms and first ranges for all 30. Round 3: only items whose `S` is within half a threshold of a boundary, or whose cut is a single low-credence source. Stop when every item is a supported letter or an `X` with the missing discriminator named, replay matches the independent arithmetic, and further search would repeat the same catalogues. Do not pad to a node quota. Thousands of nodes is the expected result of subgroup rows, years, statutory pins, rival readings, and cross-links. If the meaningful count is lower, report it. Duplicate leaves are a failure.

## Scoring gate

No letter is emitted unless `freeze.json` hashes this protocol, the threshold constants, V1’s clause list, the cutoff, and the evidence bundle. The scoring entry point must refuse a missing or mismatched freeze hash. Changing a threshold after seeing a letter is a new freeze, not a revision of the old result.

## Files next

Need, before coding the builder: `src/questions.rs`, `src/computation.rs`, `src/support/withdrawals.rs`, `src/decisions/strategy.rs`, `src/decisions/odds.rs`, `ideas/design.md`, `src/data.rs`.

Later code, not this call: `src/nzpolicy/` builder, `research/nzpolicy/freeze.json`, evidence JSON, `examples/nzpolicy.rs` replay, tests for the gate, the threshold map, retraction, and contested non-adjacent letters. No evidence fetch and no answers until that gate exists and this freeze is hashed.