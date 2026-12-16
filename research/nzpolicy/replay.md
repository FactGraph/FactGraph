# First sealed replay, 16 December 2026

The replay ran on the inputs frozen in commit 3850438. It read 26 models. Four of the 30 questions have no model: adult dental care, the minimum wage, rent caps and public transport fares.

## Result

The rule supports a letter for two questions.

| Question | Letter |
| --- | --- |
| Restore free tertiary education | B, somewhat disagree |
| Limit annual council rates increases | C, neutral |

The other 24 return X. `replay-results.json` lists each case with its point value of S in NZD, its letter and the reason for an X.

| Reason for X | Cases |
| --- | --- |
| Grok's recorded arithmetic disagreed with the live calculation | 9 |
| Rival mechanisms at or above the weight floor support different letters and no observation separates them | 8 |
| A required input is missing, usually the gap between two adjacent supported letters | 7 |

Neither supported letter is robust under the protocol's test.

## Deviation after the freeze

The first replay ran for six hours and printed nothing. The status routine called `Graph::snapshot`, which lists every minimal support of every node. That listing did not finish on 26 real models. The protocol covers this: "If labels blow up, status comes from `Graph::check`, and the failure to enumerate labels is preserved."

The engine now has `Graph::status` and `Graph::any_conflict`. Each runs the same forward chaining as `Graph::check` once and builds no witness. The scoring path uses them. A new test compares both with `check` and `snapshot` in every view of the depot case. The frozen inputs, the freeze file and the manifest did not change. No support labels or cut sets exist for this run.
