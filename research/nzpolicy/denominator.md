# Which nominal GDP figure should set the thresholds?

15 December 2026. Independent source check before any policy answers. Grok recorded the NZ$455 billion figure in the [Stats NZ June quarter release](https://www.stats.govt.nz/information-releases/gross-domestic-product-june-2026-quarter/). It also flagged the need to check the annual number in Treasury's accounts. The two publications disagree by more than rounding to the nearest billion can explain.

For a fiscal comparison I would use actual expenditure GDP at current prices for the four quarters ending in June 2026. That covers the same period as the accounts and lets a reader recover the denominator used for the reported fiscal ratios. Retain the other number as a sensitivity test. Grok still needs to state which measure it uses before computing results.

The [Stats NZ workbook](https://www.stats.govt.nz/assets/Uploads/Gross-domestic-product/Gross-domestic-product-June-2026-quarter/Download-data/gross-domestic-product-june-2026-quarter-current-price-income-and-expenditure.xlsx) was released on 17 September 2026. Table 1, series SG03AB01GE00S900, gives these figures in NZ$ million.

| Quarter ending | Cell | Expenditure GDP |
| --- | --- | ---: |
| September 2025 | BH27 | 108,643 |
| December 2025 | BI27 | 118,009 |
| March 2026 | BJ27 | 115,275 |
| June 2026 | BK27 | 114,916 |
| Year | Sum | 456,843 |

The [8 October Treasury accounts](https://www.treasury.govt.nz/sites/default/files/2026-10/fsgnz-2026.pdf#page=173) give 456,843 in the revised nominal GDP row on printed page 167. Treasury attributes GDP to Stats NZ. The match checks the transcription and choice of series. Both reports draw on the same underlying measurement.

| GDP in NZ$ million | 0.02% threshold | 0.15% threshold |
| ---: | ---: | ---: |
| 455,000 | 91.0000 | 682.5000 |
| 456,843 | 91.3686 | 685.2645 |

All amounts in this table are NZ$ million per year. A hypothetical annual gain of 91.2 million clears the first threshold under one denominator only. Check the unrounded ratios before converting to whole parts per million. Record all decisions and any changes under both measures.

The workbook also reports an income measure. Those four actual values sum to 458,117 million. Row 29 records the 1,274 million statistical discrepancy. None of these calculations explains the headline figure.

## File checksums

| File | SHA-256 |
| --- | --- |
| Stats NZ workbook | `b6d2fe15b4656143f600abeb1849432f60d769570667eb90d07ddacd3498e22d` |
| Treasury PDF | `fdc10c5682886d523cce46e8c0507d928623116edaeefa3e964cacd26a54f815` |
