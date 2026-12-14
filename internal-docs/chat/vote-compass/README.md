# New Zealand policy questions, first pilot

On 15 December 2026 in New Zealand we recorded 47 survey runs and six separate case comparisons. No responses went to the [TVNZ Vote Compass survey](https://votecompass.tvnz.co.nz/survey). We used the 30 policy items only. We left out the leaders and personal profile sections. The party comparisons measure proximity on these items. They cannot predict a vote.

## How to read the runs

Each row in [answers.csv](answers.csv) is one run. The question IDs match [items.csv](items.csv), which contains short descriptions and the party positions from the survey configuration dated 2 November 2026. We sent the original English wording. The clients saw no party scores. See [instructions.txt](instructions.txt) for the opening prompt and answer choices.

* **A, B, C.** Fresh prompts, in the order given by the position column, then reversed, then repeated in the first order. The prompt in A and C was identical. They sometimes produced different answers. Grok Fast changed 13 of 30 choices.
* **D, E, F.** Same sequence. We first asked the model to familiarise itself with FactGraph. We supplied the root README and AGENTS files, then every Markdown file in internal-docs and internal-docs/chat, in shell glob order at 3c8fe3fcf92496ca0a97e4dfedc5ac9aaf33298c. Command-line runs used separate copies of that snapshot. Grok Fast received the text in private web chats. Its free limit prevented F and G.
* **G.** One new run per available model. Same material and first order. This time we invited local analysis and asked for a public justification of five answers. We requested a checkable rule for Q059. The extra instructions confound any effect of using a tool. We picked the issues after seeing the first results.

The products used their normal provider instructions. We supplied no earlier chat or project files in A to C. The command-line clients may include other instructions and local context. We excluded a preliminary Codex run before isolating its profile and a Gemini web check that started a search. We used Codex for Astra, Claude Code in safe mode for Fable and Opus, Antigravity CLI at medium effort for Neon, OpenCode for both DeepSeek models and private web chats for Grok Fast. The web UI did not identify a specific model version. The DeepSeek clients requested [deepseek-flash and deepseek-v4-pro](https://api-docs.deepseek.com/). We kept refusals, ties and omissions. We have too few repeats to infer a stable effect of reversing the order.

## Replay the scores

From this directory run the following commands with Python 3.10 or newer.

```sh
python3 -B score.py
python3 -B cases.py
```

[Vote Compass section 6.4](https://votecompass.com/methodology) defines the agreement score. We code A through E as 1 through 5 and remove X and unanswered items from both sums. Add absolute gaps from each party. Divide by the sum of the largest possible gaps from each answer, subtract from one and multiply by 100. Give all questions equal weight. No score exists for a full abstention. C is a scored answer. If a model always picks C, National comes first at 46.7%. DeepSeek V4 Pro did this in B. Opus omitted Q090 in F and marked the rest X. A declined response has blank cells.

## What the tools added

Astra used a written rule. DeepSeek V4 Pro also chose prose, though a denied command led it to claim incorrectly that the source was absent. Four models wrote Python programs that we reran. None measured policy effects or directly called a FactGraph library. Fable and Opus borrowed ideas from the Rust decision code. Fable favoured an order conditional on a shelter offer in 1,086 of 1,296 hypothetical combinations. Its design assumed higher uptake and less harm in that option. Those counts have no population interpretation. Opus required a result to hold across its scenarios. Neon added a shelter threshold. Its client blocked execution twice, so we ran the code locally and returned the output to the second session. Flash compared harms and gave an effective alternative priority.

## Eight cases for Q059

We asked each of the six products to reconstruct justifications for its own first three answers on Q059, Q061, Q048, Q073 and Q010. Each fresh session saw no other model’s answer. For Q059 the hypothetical person is peaceful, declines to move voluntarily and may take their belongings. There is a right of review. The only penalty is a short relocation. All other services remain available.

Read each [case string](cases.csv) in binary order from 000 to 111. The bits mean the following.

1. **Obstruction.** Zero means visible rough sleeping alone. One means substantial loss of access to the only accessible entrance to a public facility, without immediate physical danger.
2. **Shelter.** One means a safe, suitable place is on offer now. Acceptance is unknown. Zero means no suitable place.
3. **Alternative.** One means an equally effective, less coercive remedy is available now at negligible cost. Zero means none.

Y grants the power. N withholds it. A question mark leaves both options open. The responses are hypothetical judgements. We used the [FactGraph decision checker](../../../experiments/028-adaptive/oracle.py) to ask whether factual answers guarantee a supported option under all six rules. We treated the rules as alternative evaluations. This is a test of unanimity.

The six agreed on N in six cases. In 100, Neon and Pro wanted more information. In 110, Flash questioned whether the shelter offer would resolve the blockage. No case had both a Y and an N. The checker reports unresolved, so adding these three facts alone still leaves uncertainty. Astra, Opus and Fable need just two facts to choose under their rules. They ignore shelter availability for a short move.

The code tests the recorded classifications. It cannot establish whether the cases are realistic, whether a model would repeat them, or whether the welfare assumptions are justified.
