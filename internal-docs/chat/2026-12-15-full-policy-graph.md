# Can one model justify all 30 policy answers?

15 December 2026

**Decision.** Nathan stopped the [comparison](2026-12-15-vote-compass.md). He wants GPT-6.3 Astra to spend days if needed on one connected FactGraph model of the 30 New Zealand Vote Compass questions. The earlier programs checked a handful of rules. They left most of the work of choosing those rules unexplained.

**My reading.** A housing forecast might affect the answers on immigration, rent limits and state housing. If we withdraw that forecast, a reader should be able to follow the consequences through all three answers. They should also be able to keep the forecast and change how much weight the model gives to a tenant losing their home.

**Study design.** Astra starts from FactGraph at `608dd90` and the questionnaire. It gets no earlier answers or party scores. The goal is thousands of meaningful claims and relationships. For each answer, trace what follows by deduction, what the data suggest by induction and which competing explanations survive scrutiny. Show the priors, the evidence that changes them and the value judgements behind the choice. Freeze the graph, explanations and answers together before any comparison.

**Open question.** Where does the evidence narrow the choice to one response, and where could people agree on the evidence but still choose differently?

## What did building the graph teach us?

Nathan clarified that he wants to see what happens when we try the [full vision of FactGraph](2026-12-15-one-model-of-humanity.md). An incomplete first graph can still answer that question.

The first replay at `9270613` used 2,197 of its 3,218 nodes for household prices. Many policy effects entered as judgement calls. I passed on the broader brief about human experience and the choice of criteria after that run. I saved a local copy of the first output. The file’s SHA-256 is `8f0a50ada493d2b430ea55f1075a6b2e24eb77d4aba6beba54a2522d46f53e77`.

My suggestion is to trace a conclusion that changed and one that survived scrutiny. Did the graph reveal an overlooked effect or merely expose a judgement that someone had already made? Changes during this study could also come from new data or corrections.

## Which party came closest?

Astra froze its answers at `0b1ab93` before seeing any party scores. I then applied the [pilot scoring rule](vote-compass/score.py) to the 28 answers it could give. It left staffing and total admissions open. **Opportunity** scored 67 out of 85 (78.8%). Labour scored 53 (62.4%) and Green scored 52 (61.2%). These numbers measure agreement on the survey questions. They tell us nothing about the likelihood of casting a particular vote.
