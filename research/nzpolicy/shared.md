# Fourteen models use one income figure

15 December 2026. Each of the first fourteen cases takes NZ$962 a week as the starting point for its reference income. [Stats NZ](https://www.stats.govt.nz/information-releases/labour-market-statistics-income-june-2026-quarter/) reports that figure as the median weekly income from all sources for individuals in the June 2026 quarter. Each case starts with 52 weeks, so the reference is NZ$50,024 a year. That is our conversion of a weekly median. Stats NZ did not measure a median annual income of NZ$50,024 in this table.

One consequence is easy to miss. Under [Grok’s working rule](protocol.md), the income weight is reference income divided by the income assigned to an affected group. When both incomes use the same weekly figure and the same number of weeks, both terms cancel. Counting how often a figure appears in the graph can exaggerate how much it matters.

## Whose income does the model use?

Four cases start from a second number in the same release. NZ$486 was the median weekly amount from government transfers among people who received them. A household might have several earners or no transfer at all. The release cannot tell us the total income of a family whose children receive school meals.

| Group in the model | Factor applied to NZ$486 | Range Grok chose | Income weight at the central factor |
| --- | ---: | ---: | ---: |
| School meal recipients | 1 | 0.7–2 | 1.98 |
| People in hardship in the emissions case | 1 | 1–1.8 | 1.98 |
| People exposed to a move-on order | 0.45 | 0.2–1 | 4.40 |
| State housing tenants | 1.35 | 1–2 | 1.47 |

For example, 962 ÷ (486 × 0.45) gives 4.40. The 0.45 is Grok’s judgement. Stats NZ supplied neither that factor nor the group income it implies. The weights above isolate one part of the model. They tell us nothing by themselves about the direction or size of a policy effect.

A useful test for the replay is to vary an income field across all cases that use it. Then vary the four assumptions separately. Withdrawing the whole release also removes wages and hourly earnings. That would answer a different question.

## What changed during intake?

The [request log](case-requests.csv) covers the first 14 compact replies. They cost US$6.698292. The 55 receipts through case 034 total US$37.764036 including evidence collection and earlier attempts. No compact request used search tools. The API counts reasoning tokens in reported output. The log gives the requested limit and both reported counts separately.

Nine of the 14 replies needed punctuation repairs before the parser could read them. The log records character offsets from zero in the original text. It gives hashes before and after those repairs. Removing the closing square and curly brackets from both texts leaves identical strings in every pair. The runner then expanded the algebra and applied the [earlier corrections](binding.md). In case 009 two capital amounts came in thousands of dollars. The runner converted both to dollars. They appear only as a ratio, so the scale cancels.

All 56 Rust tests passed, then the actual case files exposed a problem. The foreign purchase case used `Regulation` twice where Rust requires `regulation`. The runner corrected the capital letters in the working copy. Grok also said it had removed a placeholder called `y_weeks_check`. It was still present. The runner confirmed that no expression referred to it and removed it from the working copy. The original reply remains in the archive.

## Which school food budget?

The [2025/26 Estimates, printed page 6](https://www.treasury.govt.nz/sites/default/files/2025-08/est25-v2-full.pdf#page=26) support the NZ$232.203 million Grok used. The [following year’s Estimates, page 9](https://www.treasury.govt.nz/sites/default/files/2026-05/est26-v2-educ.pdf#page=9) give two later figures for that same financial year.

| Food Programme for Schools and Early Learning, 2025/26 | NZ$ million |
| --- | ---: |
| Original budget | 232.203 |
| Final budget | 229.625 |
| Estimated actual expenditure | 197.625 |

The dash in the 2026/27 column could easily be mistaken for a funding cut to zero. [Page 36](https://www.treasury.govt.nz/sites/default/files/2026-05/est26-v2-educ.pdf#page=36) shows the transfer into a broader category. [Pages 84–85](https://www.treasury.govt.nz/sites/default/files/2026-05/est26-v2-educ.pdf#page=84) list school lunch funding across several initiatives.

Grok multiplies 43 million lunches by NZ$3.58 to get NZ$153.94 million. The [December 2025 bulletin](https://www.education.govt.nz/bulletins/ka-ora-ka-ako-panui/11-12-25) says the count exceeded 43 million. The [May 2026 statement](https://www.beehive.govt.nz/release/healthy-school-lunch-programme-saves-more-money) gives a weighted average supplier cost. The product mixes dates and the budget also covers early learning. Dividing the product by the three numbers above gives 66.3%, 67.0% and 77.9%. None establishes what share of the appropriation actually paid for lunches.

We kept Grok’s original input for this check. Before scoring, we need to ask whether the case models a change to a planned allocation or a change to what the programme spends.

## Can Rust load all fourteen cases together?

The next run stopped on the income floor case. Nine formulas exceeded the [authoring guide](author.md) limit of 128 expression nodes. The largest needed 139. The runner raised the size limit to 256 and kept the depth limit at 32. This preserves the authored arithmetic. A new test accepts 139 and 256 nodes, rejects 257 and checks both sides of the depth limit.

The final run passed 55 library tests and two integration tests. Rust loaded 14 cases, 48 interpretations and 128 observations. All 639 named parameters resolved. The compiler reported four warnings about unused code. These checks establish that the calculator can read the inputs. We have yet to evaluate the policies.

| Working file | SHA-256 |
| --- | --- |
| Cases | `3950d922a9bb1e708c391c13aab26b3707f6d3a38c8903309a54102e5f19cfd2` |
| Interpretations | `8560bbc2c15b7ae1708dbe4262d8b1b10cbcd596092f3ae9e41cc9891092340f` |
| Observations | `80aebe4cd328416fe838498ff200e9b93704cc2f3175caa8265601ec7683226d` |
