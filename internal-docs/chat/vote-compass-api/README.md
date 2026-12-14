# Grok API follow-up plan

**Stopped on 15 December 2026.** Three responses arrived. The fourth request was interrupted and its outcome is unknown. Nathan chose [one full policy graph](../2026-12-15-full-policy-graph.md). These partial results stay separate.

15 December 2026. We know the [web results](../vote-compass/). This is a separate test of grok-4.7. We froze this plan after looking at the six other products and before calling the API. The client sends one user message per fresh request. There is no web access or earlier conversation in those requests.

* Repeat A through F from the [first pilot](../vote-compass/). G uses the [tool instructions](tool-instructions.txt) and supplies the code of the [decision checker](../../../experiments/028-adaptive/oracle.py). We can run proposed code locally and give the output back. The API has no direct filesystem. Keep refusals and partial returns. Score only identified responses and report coverage.
* For H, provide its own A through C choices on the five selected items. Ask for a reconstruction and the eight verdicts in the first pilot. Compare its answers to the other six case strings. Preserve unresolved replies separately.
* In a fresh request give the [reconstruction prompt](reconstruction.txt) with the five original survey items and the first three Grok Fast choices. Append the source of the checker. Ask for two competing rules. Record the predictions before three separate [case-only prompts](holdout.txt). Compare exact matches across all eight positions, including question marks. Report each repeat even if they differ. These runs test the API product. They cannot verify the explanation of an earlier web answer.
* Stop at three repeats per survey condition and one tools run. Allow one follow-up for execution feedback per submitted program and one correction for an actual technical error. No rerolls of substantive answers. Use a serial runner with a fixed pilot budget and no automated retries. Visible output limits are 1,600 tokens per survey, 4,500 for G, 2,500 for H and at most 5,000 per extra request. Stop on uncertain billing or lack of access.

The comparison cannot isolate the effect of training from provider instructions, client differences or sampling. The question wording and choices remain those of [Vote Compass](https://votecompass.tvnz.co.nz/survey).
