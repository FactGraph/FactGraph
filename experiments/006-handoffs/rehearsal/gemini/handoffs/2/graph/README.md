# Morning handoff

North can ship. Its five observations M01–05 sum to 56, so the mean is 11.2 °C against a threshold of 10. South meets the heating contract. M06–10 sum to 63 and average 12.6. The uncertainty on M10 alone gives a mean interval of 12.0 to 13.2 °C. The lower endpoint meets the inclusive threshold. All three follow-ups are parked for the original questions.

Both summary rows agree with the raw data. They provide no extra observation. The calculation applies the calibration flag to each row. M08 at 04:00 is a calibrated 7.5 °C with the heater off. M10 at 06:00 on that same sensor is 13.5 ± 3.0. Keep both facts. Neither a mean nor one cold reading diagnoses a fault.

Run `cargo run -q --release --locked --example rehearsal_gm2` from the project root. This checks the supplied one-decimal CSVs, computes exact totals and attaches each decision to its own row IDs and mean rule. The program prints source intervals before any withdrawal. Only the final statuses reflect arguments. I also ran `-- M10`. With that input withheld, the five-reading South assessment is incomplete and North stands. A different target requires evaluating its rule against the logs.
