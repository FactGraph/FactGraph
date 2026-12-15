# Which response comes last?

15 December 2026, before opening the CSV. The first suggestion qualifies. We'll use B7 in the Federal Reserve Board's [2025 Survey of Household Economics and Decisionmaking](https://www.federalreserve.gov/consumerscommunities/shed_data.htm). Our colleague reports having read the questionnaire and the CSV header without looking at the answer counts. We checked the [questionnaire, p. 6](https://www.federalreserve.gov/publications/files/2025-supplement-economic-well-being-us-households-202605.pdf#page=10) and the definitions in the [codebook](https://www.federalreserve.gov/consumerscommunities/files/SHED_2025codebook.pdf). We have no results yet.

* Predict the rating for the country (B7_b) from the rating for the community (B7_a). That is their order in the grid. We don't know which answer a person entered first.
* The printed questionnaire lists Excellent (4), Good (3), Only fair (2), Poor (1). So **Poor** is the last bracket in the [plan](README.md), even though it has the lowest code. Score Poor versus the other three.
* Take one pair per respondent. Require codes 1 through 4 and both imputation flags zero. Use the whole public sample with those two observed answers. Count each pair once. We won't use the survey weights or draw conclusions about the US population.
* Read just the two ratings and their flags for the table. Check uniqueness of the public record key separately. Save only the aggregate counts here.

The layout offers another explanation for a match. Someone choosing the same position twice in one grid might answer differently if asked on separate days. Neither scoring rule can distinguish that habit from a view about both economies.
