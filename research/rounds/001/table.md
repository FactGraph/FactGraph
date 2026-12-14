# A pencil check before writing the solver

Use the working bids and base frequencies. Charge the full time reserved. Treat each possible result of a job as exclusive.

| Attempt | Expected credit | Time | Net |
| --- | ---: | ---: | ---: |
| Literature screen | 0 | 5 | -5 |
| Theory comparison | 0.22 × 85 + 0.46 × 14 = 25.14 | 16 | 9.14 |
| Import check | 0.67 × 34 + 0.23 × 25 = 28.53 | 14 | 14.53 |
| Forecast runtimes | 0.58 × 14 + 0.32 × 4 = 9.40 | 7 | 2.40 |

Take the best immediate net that fits and repeat. That gives the import check first and the theory comparison second. Together they take exactly 30 minutes, 42,000 generated tokens and one build. Their expected net is **23.67**.

The screen has a real advantage. Its result can tell us which of those two jobs to choose. A candidate result raises the comparison's expected net to 31.05. Otherwise we'd take the import check. We can always fit timing alongside that choice. The expected net for screening first is 0.4 × 31.05 + 0.6 × 14.53 + 2.40 - 5 = **18.538**. Paying to choose would cost us the opportunity to do both.

This is the comparison the program must beat. On a tie for total return, break ties by higher immediate net and then by order in the input. Stop on a tie with stopping.
