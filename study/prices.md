# A harder check of the price model

The first run tested one June. I went back and withheld each June from 2021 through 2026 in turn. For each prediction I fit only the preceding annual changes since 2017, conditioning on the first. I used the same prior throughout. This is a retrospective rolling check. I chose the other cutoffs after seeing 2026. They do not enter the survey choices.

The data come from the June 2026 [hlpi0](<https://www.stats.govt.nz/information-releases/household-living-costs-price-indexes-june-2026-quarter/>) and [weights0](<https://www.stats.govt.nz/methods/household-living-costs-price-indexes-review-2024/>). Each [panel](panel.tsv) row gives group, category, expenditure weight percent, 2024 weekly dollars and group income, then June indexes from 2016 to 2026. I use the released group income column without equivalisation. The household counts and totals differ across groups. Never add them.

## Mean squared error on crossing 3%

Lower is better. Each cell averages 169 rows. The fiscal stress in the original model used only three household groups. All groups test the price predictions.

| June | Mixture | One rate | Markov | Repeat last | Coin |
|---|---|---|---|---|---|
| 2021 | 0.3058 | 0.3200 | 0.2975 | 0.5207 | 0.2500 |
| 2022 | 0.2132 | 0.2222 | 0.2157 | 0.4438 | 0.2500 |
| 2023 | 0.3167 | 0.3044 | 0.3261 | 0.3373 | 0.2500 |
| 2024 | 0.2047 | 0.2567 | 0.1727 | 0.3314 | 0.2500 |
| 2025 | 0.2143 | 0.2476 | 0.2060 | 0.3195 | 0.2500 |
| 2026 | 0.2093 | 0.2502 | 0.2032 | 0.4320 | 0.2500 |

## All six Junes, by cutoff

| Annual increase above | Mixture | One rate | Markov | Repeat last | Coin |
|---|---|---|---|---|---|
| 2% | 0.1984 | 0.2096 | 0.1952 | 0.3136 | 0.2500 |
| 3% | 0.2440 | 0.2669 | 0.2369 | 0.3974 | 0.2500 |
| 4% | 0.2852 | 0.2899 | 0.2862 | 0.4467 | 0.2500 |
| 5% | 0.2500 | 0.2547 | 0.2493 | 0.3718 | 0.2500 |

## All six Junes, by category at 3%

| Group of goods or services | Mixture | One rate | Markov | Repeat last | Coin |
|---|---|---|---|---|---|
| 1 · Food | 0.2881 | 0.2899 | 0.2857 | 0.8333 | 0.2500 |
| 2.2 · Cigarettes and tobacco | 0.0454 | 0.0430 | 0.0484 | 0.0513 | 0.2500 |
| 4.1 · Rent | 0.2257 | 0.2559 | 0.2043 | 0.1667 | 0.2500 |
| 4.3 · Property maintenance | 0.2843 | 0.2764 | 0.2904 | 0.5641 | 0.2500 |
| 4.4 · Rates and related services | 0.1582 | 0.1460 | 0.1743 | 0.2821 | 0.2500 |
| 4.5 · Household energy | 0.2488 | 0.3616 | 0.2043 | 0.1667 | 0.2500 |
| 6.2 · Outpatient services | 0.3041 | 0.3545 | 0.2836 | 0.3462 | 0.2500 |
| 7.2 · Private transport supplies and services | 0.2473 | 0.2853 | 0.2215 | 0.8333 | 0.2500 |
| 7.3 · Passenger transport services | 0.2801 | 0.2758 | 0.2884 | 0.6282 | 0.2500 |
| 10.2 · Primary and secondary education | 0.2813 | 0.2812 | 0.2874 | 0.3718 | 0.2500 |
| 10.3 · Tertiary and post-school education | 0.2488 | 0.3616 | 0.2043 | 0.1667 | 0.2500 |
| 11.4 · Insurance | 0.2565 | 0.2483 | 0.2673 | 0.4231 | 0.2500 |
| 13.1 · Interest payments | 0.3036 | 0.2899 | 0.3191 | 0.3333 | 0.2500 |

The mixture beats the one-rate comparator in 6 of 13 categories. Omitting one category at a time, the pooled loss difference (mixture minus one rate) ranges from -0.02589 to -0.01536. Groups overlap, price series share common shocks and the training windows overlap. I do not report an independent-sample significance test.

## How well did predicted frequencies match 2026?

| Prediction band | Rows | Mean forecast | Observed share |
|---|---|---|---|
| 20 to <40% | 10 | 0.346 | 0.600 |
| 40 to <60% | 42 | 0.471 | 0.238 |
| 60 to <80% | 91 | 0.694 | 0.879 |
| 80 to <100% | 26 | 0.861 | 0.500 |

## Fixed-basket exposures

The five-category subtotal uses food, actual rentals, energy, outpatient services and passenger transport. The wider total adds the other eight categories above, keeping decreases. Both columns give annualised NZ dollars from price changes only. The next stress assumes exactly 5% growth on a hit and zero otherwise after updating through 2026. This artificial two-point law does not estimate the distribution of actual growth sizes.

| Household group | Weight of 13 | Five categories | All 13 | Income points | Next stress $ |
|---|---|---|---|---|---|
| allhh | 71.0% | 926.36 | 1840.69 | 2.22 | 1495.60 |
| benef | 77.3% | 664.90 | 1371.91 | 3.28 | 952.72 |
| disq1 | 71.8% | 545.53 | 1271.29 | 4.91 | 810.13 |
| disq2 | 74.6% | 784.34 | 1745.96 | 3.14 | 1245.83 |
| disq3 | 72.1% | 959.49 | 1921.72 | 2.23 | 1591.48 |
| disq4 | 69.7% | 1031.54 | 1806.00 | 1.63 | 1839.05 |
| disq5 | 66.4% | 1290.72 | 1915.55 | 1.15 | 2369.72 |
| expq1 | 78.1% | 452.82 | 991.42 | 2.26 | 614.12 |
| expq3 | 72.8% | 882.01 | 1698.23 | 1.97 | 1520.25 |
| expq4 | 67.9% | 1045.73 | 2085.74 | 2.05 | 1865.10 |
| expq5 | 62.1% | 1324.11 | 1600.26 | 1.21 | 2642.34 |
| maori | 72.8% | 945.76 | 1855.88 | 2.12 | 1487.73 |
| super | 68.9% | 576.05 | 1613.65 | 3.93 | 926.13 |

The codes disq1 to disq5 run from lower to higher income. The expq codes order expenditure. The post-cutoff correction excludes expq2. The other codes identify all households, beneficiaries, Māori and superannuitants. A basket average can conceal non-payers and households facing extreme costs. The insurance category cannot identify the value of national defence. Interest payments cannot establish how heavily a wealthy family is taxed. I rejected those links as decision criteria.

[Model and priors](uncertainty.md) · [Cross-policy calculations](connections.md)
