# Case author reference

A case file is a model, not a study answer. No letter field exists. `rule_letter` is an engine result. The fixture below is synthetic arithmetic, not a New Zealand policy result. Do not hardcode GDP, do not treat a missing observation as zero, and do not put questionnaire wording in propositions, themes, or notes.

Cutoff for `published`: at or before 2026-11-02T20:53:00Z. A date-only stamp on 2026-11-02 or later is out. `2026-11-02T20:53:00Z` and `2026-11-03T09:53:00+13:00` are in. Later instants are missing (`after_cutoff`), not zeros. Unparsable stamps are missing (`undated`). Credence is recording fidelity in [0,1], not the probability a letter is right.

## GDP leaves

Working denominator, add this leaf. Do not reuse the rounded headline id.

- id: `nz_gdp_expenditure_ye_jun2026`
- value: `456843`
- unit: `million_NZD`
- scale on the case: `1000000` (NZD). Unit hint enforces that scale.
- period: `year_ended_2026-06`
- publisher: The Treasury
- title: Financial Statements of the Government of New Zealand for the Year Ended 30 June 2026
- locator: `https://www.treasury.govt.nz/sites/default/files/2026-10/fsgnz-2026.pdf#page=173`
- published: `2026-10-08`
- proposition: actual expenditure GDP at current prices, four quarters ending June 2026, 456843 million NZD (Stats NZ series SG03AB01GE00S900 cells BH27+BI27+BJ27+BK27; Treasury revised nominal GDP row matches)
- choice_reason: actual expenditure GDP at current prices for the four quarters ending June 2026, the unrounded series the Treasury accounts match. The rounded headline is sensitivity only. The Budget forecast vintage is not the outturn.

Sensitivity leaf already in the shared catalogue: id `nz_gdp_nominal_ye_jun2026_rounded`, value 455, unit `billion_NZD_rounded`, scale `1000000000`. Same choice_reason. A gain of 91.2 million NZD clears 0.02% of 455 billion and misses 0.02% of 456843 million. The engine reports that flip on the denominator table. Do not switch series after seeing a letter.

At 456843 million NZD, modest is 91368600 NZD/year (200 ppm) and strong is 685264500 (1500 ppm). Half modest is 100 ppm. ppm = S_nzd / gdp_nzd * 1000000. The engine owns rounding. Do not pre-round a letter.

```json
"gdp":{"working_id":"nz_gdp_expenditure_ye_jun2026","working_scale_to_nzd":1000000,"sensitivity_id":"nz_gdp_nominal_ye_jun2026_rounded","sensitivity_scale_to_nzd":1000000000,"choice_reason":"Actual expenditure GDP at current prices for the four quarters ending June 2026, the unrounded series the Treasury accounts match. The rounded headline is sensitivity only."}
```

## What computes

S is NZD-equivalent welfare per year versus the status-quo-compatible option. Positive S favours the proposition (agree) or a positive move (amount, number, level). Positive `per_person_nzd` is a gain to that person. Positive `fiscal_cost_nzd` is net fiscal cost (spend up or revenue down). Positive `move_tenths` is more of the lever than now.

For each effect, if every `requires_clauses` id is granted:

contribution = count * prio * scope_w * channel_factor * per_person_nzd

Income baseline, non-animal: prio = (y_ref / y) ^ (eta_milli/1000). Default eta_milli 1000, so prio = y_ref/y. eta 0 → 1. eta 2000 → squared ratio. y_ref and y must be finite and > 0 or that path is missing and S is not produced. Real cases bind both to evidence. A judgement income is not an observation; withholding it will not retract a leaf.

Deprivation baseline: one prio for every non-animal group, `1 + rate * deprivation_weight`. The engine does not divide by 100. A 9.1 percent rate must be passed as 0.091 or the weight is nonsense. Animal scope ignores both priors and uses animal_weight_milli/1000 (default 0.05). Withheld animals → 0.

scope_w: resident 1. Migrant and non_resident are 0 unless `migration_item` is true, then migrant_weight_milli/1000 (default 0.3). Future: 1/(1+r)^t with r = pure_time_preference_bp/10000 (150 → 0.015) and t = horizon_years. Withheld future people → 0. This is pure time preference only, not a Ramsey growth adjustment.

channel_factor is 1, or 0 if that clause is off: Dignity, Representation, Fairness, SportSafety, Inclusion, Language, TreatyDuty. Treaty general_trump multiplies TreatyDuty by param `treaty_trump_factor` (required). Language symbolic_trump multiplies Language by `symbolic_trump_factor`. Tax just-axiom zeros TaxDeadweight. Tax unjust-axiom zeros TaxAbility. Tax clause withheld on those channels is missing, not zero. Open-borders axiom zeros resident Income, Housing, Fisc, and Association. Closed-borders zeros migrant and non_resident. Border clause withheld on a migration item is missing.

External MCF: S -= fiscal_cost_nzd * mcf. Put the opportunity cost only there, or only inside group effects with `"mode":"in_groups"`. Both at once double-counts (warning). `in_groups` forbids `fiscal_cost_nzd`. A tax rise is negative fiscal_cost only for the revenue; taxpayer losses still need group effects. MCF is not optional when any external cost is set.

Option penalty: if `irreversible` and the no-status-quo-privilege clause is granted, `option_penalty` is required or S is missing. It is subtracted on agree, and on change only when the move is non-zero. An explicit zero is allowed and warned. Do not omit it to mean zero. Rival `status_quo_privilege` also subtracts param `status_quo_privilege_penalty_nzd` when the move is non-zero (agree: always).

Point S is the weight-renormalized mix of mechanisms that meet the floor (weight >= 250 thousandths) and are not separated. Omitted weights are uniform and sum to 1000; remainder goes to earlier ids (3 mechanisms → 334, 333, 333). Authored weights must all be set and sum to 1000. Credence is not a weight. Alternatives, on agree only, subtract max(0, best alternative S) when compare_instruments is granted and presume_state is not. Empty alternatives do not subtract. A state_provision case with no alternatives needs `instrument_gap` or the comparison is unestimated (warning, not X). Budget parts are checked and never rewrite the letter.

Agree map, ppm, no veto: >= 1500 and robust → E; >= 1500 not robust → D; >= 200 → D; > -200 and < 200 → C; <= -1500 and robust → A; <= -1500 not robust → B; else B. -200 is B. 200 is D. Veto A only if granted, liberty clause granted, and ground is torture, punishment_of_the_innocent, or deliberate_public_deception. property_or_economic_liberty and other do not veto.

Change map uses the grid argmax, not ppm. Grid must include 0. Injected names `move_tenths` and `move_percent` (tenths/10) exist only during grid eval. Do not declare them as params. Effects that ignore them tie; prefer_reversible then picks the smallest absolute move, and a remaining tie is X (`tied optima`). Inside (-50, 50) tenths and not regime → C. 50..300 inclusive → B down, D up. Strictly outside 300, or regime, with direction and size robust → A or E; direction only → B or D; direction not robust → X. `regime_change_if_nonzero` marks every non-zero move as regime. `regime_if_abs_tenths_gt` marks abs(move) greater than that tenths value. Missing setting → X, not C. 300 tenths is not yet E.

Robust: each param lo/hi is tried, then each floor mechanism at weight 1. Unchanged letter → yes. Rival ethics are `ethic_flips`, not robust. No bounds → vacuous empirical robustness; a strong letter (E/A) is not safe to claim. Pre-register bounds that stay inside the band you need.

Two floor mechanisms with non-adjacent letters and no standing separator → X (`mechanisms_undetermined`). A separator drops `against` only. It does not add S to `supports`. Adjacent letters use clause 15 only if the max ppm gap is below 100 and prefer_reversible is granted; otherwise X. Withholding that clause does not break the tie.

Practice leaf for agree: numeric 1 means practice matches the proposition, 0 means it rejects. Any other number is not a practice observation. The coding assumption is engine-owned. Amount/number/level need `setting_evidence` of the current level. Missing setting is not zero.

Tied clause channels: put TreatyDuty, Language, Representation, Dignity, Fairness, SportSafety, Inclusion, TaxAbility, and TaxDeadweight on the items where those clauses must be able to flip S. Use `requires_clauses` when a whole effect should vanish if the clause is withheld. A clause that touches nothing cannot flip a letter.

Response text must contain one of: avoidance, substitution, migration, labour_supply, queues, black_markets, legal_challenge, compliance_cost. A space in "labour supply" does not match. Or set `response_gap`.

HILS income leaves are cautioned, not zeroed, while `nz_hils_error_notice_2026_09_29` stands: `nz_hils_avg_household_income_ye_jun2025`, `nz_hils_eq_income_by_ethnicity_ye_jun2025`, `nz_child_poverty_primary_ye_jun2025`, `child_poverty_hils_ye2025_published`. Material hardship is not named in that sentence; confirm before using it as the deprivation proxy. Prefer HLFS medians as the working income proxy and write the annualisation (weekly * 52) as a named param with a reason.

## JSON spellings

Evidence row fields, all required: id, proposition, value, unit, period, population, publisher, title, locator, published, retrieved, credence, credence_reason. Value may be a number, a numeric string, `key:value; key:value` text, a map, or a list. Keyed text splits on `;` then the first `:`. A comma list inside a key needs `index` (0-based). Example: `nz_hlfs_income_jun2026` field `hourly_wages`; `nz_hlfs_employment_jun2026` field `employed_000` is thousands of people, so multiply by a named 1000 param. Currency scale belongs on the evidence op, not a silent literal: million_NZD → 1000000, billion_NZD → 1000000000, thousand_NZD → 1000, unit `NZD` or `nzd_per_year` → 1. A scale that disagrees with that hint is a hard error, not X. Persons and percent have no hint.

Expr `op`: lit (`v`), param (`name`), evidence (`id`, optional `field`, `index`, `scale` default 1), add, sub, mul, div, neg (`a`), pow, min, max (`a`,`b`), clamp (`v`,`lo`,`hi`), sum (`xs`). Depth <= 32, nodes <= 128.

Param `source.kind`: `judgement` (`value`) or `evidence` (`id`, optional field, index, scale). `lo`/`hi` are trials, not new measurements. `reason` required. Names `move_tenths` and `move_percent` are reserved.

Enums: scale agree|amount|number|level. instrument status_quo|state_provision|targeted_subsidy|regulation|private_provision|other. scope resident|migrant|future|animal|non_resident. channel income|health|liberty|time|dignity|environment|safety|housing|fisc|association|treaty_duty|language|representation|fairness|sport_safety|inclusion|tax_ability|tax_deadweight|animal_suffering|other. fiscal mode external_mcf|in_groups. veto ground torture|punishment_of_the_innocent|deliberate_public_deception|property_or_economic_liberty|other. baseline kind income|deprivation.

Separator: `{"observation":"id","supports":"mech_kept","against":"mech_dropped"}`. Observation must stand (in catalogue, in cutoff, not retracted).

Change skeleton: scale amount, `move_grid_tenths` includes 0, `status_quo.setting_evidence` set, per_person uses `{"op":"param","name":"move_tenths"}`. S at 0 should be 0 if the expr is the value of the move.

Real baseline binding: `{"op":"evidence","id":"nz_hlfs_income_jun2026","field":"all_sources_weekly","scale":1}` times a param `weeks` judgement 52 with a reason. Do not invent a Gini or a household count you do not have. Unknown stakeholders go in `stakeholder_gaps` (`who`, `why`), not as fake counts.

## Synthetic fixture

Not a study item. Three mechanisms share one expression so the mix is checkable. Real mechanisms must be able to disagree. Count 1000, y_ref 40000, y 20000, eta 1, prio 2. per = (syn_gain_low_a 175 + 18000) * transfer_scale 1 = 18175. S = 1000 * 2 * 18175 = 36350000. GDP fixture 100000 million NZD → 1e11 NZD. ppm = 363.5, inside the modest band and below strong. Bounds 0.9 and 1.1 stay in that band.

<<<EXAMPLE evidence>>>
[{"id":"syn_gdp","proposition":"Synthetic current-price expenditure total used only to check the ppm map.","value":100000,"unit":"million_NZD","period":"synthetic","population":"synthetic economy","publisher":"Synthetic","title":"Synthetic GDP","locator":"synthetic://transfer/gdp","published":"2026-06-01T00:00:00Z","retrieved":"2026-06-02","credence":1,"credence_reason":"fixture"},{"id":"syn_gdp_r","proposition":"Synthetic rounded headline for the denominator table.","value":100,"unit":"billion_NZD_rounded","period":"synthetic","population":"synthetic economy","publisher":"Synthetic","title":"Synthetic rounded GDP","locator":"synthetic://transfer/gdp-r","published":"2026-06-01T00:00:00Z","retrieved":"2026-06-02","credence":1,"credence_reason":"fixture"},{"id":"syn_n_low","proposition":"Synthetic count of low-income residents.","value":1000,"unit":"persons","period":"synthetic","population":"synthetic low-income residents","publisher":"Synthetic","title":"Synthetic count","locator":"synthetic://transfer/n","published":"2026-06-01T00:00:00Z","retrieved":"2026-06-02","credence":1,"credence_reason":"fixture"},{"id":"syn_gain_low_a","proposition":"Synthetic per-person component of the transfer.","value":175,"unit":"NZD","period":"synthetic","population":"synthetic low-income residents","publisher":"Synthetic","title":"Synthetic gain component","locator":"synthetic://transfer/gain","published":"2026-06-01T00:00:00Z","retrieved":"2026-06-02","credence":1,"credence_reason":"fixture"},{"id":"syn_practice","proposition":"Synthetic code 0 means current practice rejects the proposition.","value":0,"unit":"code","period":"synthetic","population":"synthetic","publisher":"Synthetic","title":"Synthetic practice","locator":"synthetic://transfer/practice","published":"2026-06-01T00:00:00Z","retrieved":"2026-06-02","credence":1,"credence_reason":"fixture"}]
<<<END>>>

<<<EXAMPLE case>>>
{"id":"syn_transfer","theme":"synthetic low-income transfer","scale":"agree","instrument":"targeted_subsidy","migration_item":false,"irreversible":false,"status_quo":{"practice_evidence":"syn_practice"},"gdp":{"working_id":"syn_gdp","working_scale_to_nzd":1000000,"sensitivity_id":"syn_gdp_r","sensitivity_scale_to_nzd":1000000000,"choice_reason":"Fixture expenditure total. Not the New Zealand denominator."},"baseline":{"kind":"income","reference_income":{"op":"param","name":"y_ref"}},"params":[{"name":"y_ref","source":{"kind":"judgement","value":40000},"reason":"Synthetic reference income so prio is y_ref/y."},{"name":"y_low","source":{"kind":"judgement","value":20000},"reason":"Synthetic group income. Real cases must bind an income leaf."},{"name":"transfer_scale","source":{"kind":"judgement","value":1},"lo":0.9,"hi":1.1,"reason":"Scale whose pre-registered bounds stay inside the modest band."}],"groups":[{"id":"low","count":{"op":"evidence","id":"syn_n_low"},"baseline_income":{"op":"param","name":"y_low"},"scope":"resident","channels":["income"]}],"mechanisms":[{"id":"m_recv","predicts":"the transfer is received in full","response":"compliance_cost stays small","effects":[{"group":"low","per_person_nzd":{"op":"mul","a":{"op":"add","a":{"op":"evidence","id":"syn_gain_low_a"},"b":{"op":"lit","v":18000}},"b":{"op":"param","name":"transfer_scale"}},"channel":"income"}]},{"id":"m_sub","predicts":"substitution cuts part of the gain but the calibration equals the full receipt","response":"substitution inside the household","effects":[{"group":"low","per_person_nzd":{"op":"mul","a":{"op":"add","a":{"op":"evidence","id":"syn_gain_low_a"},"b":{"op":"lit","v":18000}},"b":{"op":"param","name":"transfer_scale"}},"channel":"income"}]},{"id":"m_avoid","predicts":"avoidance offsets the gain but the calibration equals the full receipt","response":"avoidance does not bind in this fixture","effects":[{"group":"low","per_person_nzd":{"op":"mul","a":{"op":"add","a":{"op":"evidence","id":"syn_gain_low_a"},"b":{"op":"lit","v":18000}},"b":{"op":"param","name":"transfer_scale"}},"channel":"income"}]}],"fiscal":{"mode":"external_mcf"}}
<<<END>>>
