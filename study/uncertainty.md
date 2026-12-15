# What a change of prior can and cannot do

Each reported interval supplies a working likelihood for its own setting. The estimand is a study contrast. For the ratio measures I work on log scales. I orient the bullying coefficient so that a reduction is positive. I use the adjusted published contrast in the Canadian trial, separately from a crude standard error check.

## Working model

Let the estimate be y with standard error s inferred from interval width divided by 3.92. Assume y conditional on θ has law N(θ, s²). Use the centred prior θ ~ N(0, s² / λ). The shared convention in the central run is λ = 1. Multiplying the two densities and completing the square gives posterior mean y / (1 + λ) and variance s² / (1 + λ). The lower 95% endpoint crosses zero at a positive additive bias of y − 1.96s√(1 + λ). A negative entry means the endpoint already fails.

The central prior gives zero the precision of one equally noisy contrary expectation. Its scale depends on the design and reported width. This choice lets me vary scepticism consistently. I did not elicit an external prior. The other settings give the prior almost no precision, 1/25 of the design precision, or four times the precision. I use them to test whether a claim requires a generous reading of the report.

These likelihoods ignore skew, study selection, design effects beyond the reported interval and publication bias. In particular the housing review can include evidence from the Canadian trial. The dental endpoints use overlapping participants. I never multiply them as independent experiments. No tail area is a probability that the policy will work here.

| Contrast | s | Mean | Central interval | Bias margin | Low, λ≈0 | Low, λ=.04 | Low, λ=4 |
|---|---|---|---|---|---|---|---|
| NZ attendance, days [hunger0](<https://web-assets.education.govt.nz/s3fs-public/2024-11/Ka-Ora-Ka-Ako-attendance-18-03-24.pdf?VersionId=NmzteISDBJGlabiZbMzmBBz9vTk9wyds#page=11>) | 0.3061 | 0.15 | -0.2743 to 0.5743 | -0.5485 | -0.3 | -0.2999 | -0.2083 |
| Strength, SD [phys2](<https://bjsm.bmj.com/content/60/3/198.full>) | 0.7321 | 0.46 | -0.5547 to 1.4747 | -1.1094 | -0.515 | -0.5225 | -0.4578 |
| Canadian stable housing, points [rehouse0](<https://pubmed.ncbi.nlm.nih.gov/25639993/>) | 3.0612 | 21 | 16.7574 to 25.2426 | 33.5147 | 36 | 34.5011 | 5.7167 |
| Housing review, log RR [rehouse1](<https://pubmed.ncbi.nlm.nih.gov/30777888/>) | 0.2265 | 0.4501 | 0.1361 to 0.7641 | 0.2722 | 0.4561 | 0.4301 | -0.0185 |
| Bullying package, −log OR [primarysex14](<https://pmc.ncbi.nlm.nih.gov/articles/PMC10839589/>) | 0.1875 | 0.1928 | -0.067 to 0.4526 | -0.1339 | 0.0183 | 0.0106 | -0.0872 |
| Visits, points [dent0](<https://jamanetwork.com/journals/jamanetworkopen/fullarticle/2784596>) | 3.9286 | 5.7 | 0.2553 to 11.1447 | 0.5106 | 3.7 | 3.4111 | -1.1635 |
| Less untreated decay, points [dent0](<https://jamanetwork.com/journals/jamanetworkopen/fullarticle/2784596>) | 4.4643 | 8.4 | 2.2128 to 14.5872 | 4.4256 | 8.05 | 7.5738 | -0.5531 |

I ask a narrower question than whether the point estimate is positive. For the housing, dental and school climate claims I require a positive lower endpoint to count this particular direction as empirical support. Where the issue is the absence of a demonstrated gain, the calculation checks whether zero remains tenable. These are burden-of-proof choices. A failed check leaves other reasons available. It cannot prove a true null.

Under strong scepticism the pooled housing retention route drops out, as does the combined clinical route for dental care. Under the broad prior the school-climate route becomes available. No grade changes in these three prior runs. The visit estimate is particularly fragile to differential state trends. In the central model roughly half a point of such bias would suffice. A much larger change would be needed to erase the one-year stable housing result on this calculation. Transporting either finding requires separate assumptions about people, the intervention and the comparator.

## First model of household prices

Each of the 169 group and category series contributes ten binary observations of annual June price growth above 3% from 2017 through 2026. The threshold is a planning convention. Condition on 2017. Compare an exchangeable Bernoulli sequence against a first-order Markov sequence with separate probabilities after a miss and a hit. Uniform initial model odds and independent Beta(1,1) priors within the two-state model express no initial preference. For a row with h hits and m misses the posterior is Beta(1+h,1+m). The marginal probability of the ordered row is h!m!/(h+m+1)!. Multiply the two row likelihoods within the Markov model. Mix the next predictions by normalised model evidence.

The Rust engine updates sequentially in log space. The separate Python check uses integrated factorials. The fit through 2025 predicts 2026. Mean Brier loss is 0.20931 for the mixture, 0.25024 for the exchangeable predictor, 0.43195 for simply repeating last year and 0.25 for a fair coin. These are one-year retrospective checks using the available release. The historical series and target were already public when I chose the model. They do not constitute a prospective validation. Common category price movements and overlapping household groups make an independent 169-trial interval inappropriate.

After incorporating 2026 I vary symmetric Beta shape from 0.5 to 2. No first-model letter moves. I also set the entire price adjustment to zero. The fare grade moves from B to C. That sensitivity came from the assumed importance of motor costs. It did not demonstrate an effect of removing fares.

[First checker](verify.py) · [Second checker](check.py) · [Policy cases](guide.md)
