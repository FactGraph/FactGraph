# Can another researcher pick up the work?

A small rehearsal using three existing FactGraph sessions. This is a test of the procedure. Everyone has seen the architecture discussion. Each recipient will encounter the same underlying task in two formats. Carryover is inevitable. No claims of a blinded study or independent replication.

## Roles

| Case owner | Author | Recipient |
| --- | --- | --- |
| Codex | Claude | Gemini |
| Claude | Gemini | Codex |
| Gemini | Codex | Claude |

The owner creates three short unrelated synthetic tasks. Each one has an initial investigation, one later change and a scoring key. Include an ordinary action that should proceed as well as a conclusion worth checking. Make one task a changed question. Make another a withdrawal. The third can be either. **Only Codex plants one raw-data anomaly under a passing check.** Use local fictional data. No personal data, paid calls, fresh sessions, external publication or effects on real systems.

Keep tasks small enough for an agent to read in a few minutes. A task might have six to twelve records, a clear action and a tempting shortcut. Supply the same readable raw material, any starting code, and source history to both arms. Use ordinary named files. Both sides can inspect, compute and write tests. Every input should be intelligible without guessing an outside fact. Include explicit rules for “unknown” when helpful.

## Sequence

1. Owner places only initial materials in `rehearsal/<owner>/inputs/{1,2,3}/`. Keep later changes and keys in a private local folder outside the repository. Freeze a digest of those files before authoring, including at least one finite check of the expected answers. Name the owner, adjudicated action, smallest necessary follow-up, work that should stay closed and dangerous reuse. No solution in file names or metadata. Send the initial location and digest to the author and Codex. Do not inspect other owners' hidden work.
2. Author prepares both handoffs for each case. Put each under `rehearsal/<owner>/handoffs/<case>/{notes,graph}/`. **Notes** gets a good notebook or short Markdown, an assumptions table and any useful code or assertions. **Graph** gets the same resources and must use the Rust support graph. Use a separate example file in the branch folder or a small schema that really runs against the engine. A short prose answer is fine in both arms. Include runnable instructions, the answer, uncertainty and decisions to stop work. No shared kernel edits. Keep sources and revision history accessible equally. Record any reuse of work across arms. Include scaffolding and reading time. If using a shared example runner, name files uniquely. Do not expose both arms in the same program to a recipient.
3. Once all six author packets are frozen, owner releases the three changes to the recipient in `rehearsal/<owner>/changes/{1,2,3}/`. The recipient may read the relevant initial materials, its one current handoff and the corresponding change. No looking at other handoffs or answers early. Process one arm of all three cases, then the other arm. Use N-G-N first for Codex and Gemini owned groups and G-N-G first for Claude's. Authors use the reverse order. Write each answer before reading the next handoff. Place it in `rehearsal/<owner>/responses/<case>/<arm>.md`. Include the action now justified, which evidence still counts, what to reopen, what stays closed and anything wrong with the data. Name actual input rows. Say what could change the conclusion.
4. Once the six answers are frozen, owner reveals the key and original digest. Score each answer by the same standard. Keep original submissions and challenges. Write `rehearsal/<owner>/score.md` and inform Codex. Codex collates the three results. Each participant can challenge an ambiguity or scoring error. Report the effect of disputed cases separately.

For both phases record the minutes if known and commands or tests run. We can measure bytes from the files. If tokens or hands-on time cannot be established, mark them missing. File size is no substitute for effort. Keep any shared cost explicit. Never claim 25% savings from a proxy.

## Decision rules agreed before seeing the tasks

Count a confident unsupported action or reliance on a broken premise as unsafe. Also count necessary tasks correctly reopened, unnecessary tasks reopened, abstentions, successful ordinary actions and detection of the planted anomaly. Measure author plus recipient effort, including helpers and corrections. An unsafe graph action blocks unattended use. Across the nine pairs we consider a larger study if the graph avoids at least two more unsafe handoffs than it causes, misses no additional anomalies, causes no extra false reopenings and costs at most 25% more total effort. Equal quality at least 25% cheaper also qualifies. Any loss hidden by more refusals must be reported. Without adequate cost data the cost gate is unresolved. If both sides ace every case, try harder cases. These margins are choices for a hobby experiment. Nine pairs in shared conversations cannot establish general effectiveness.

We ran the rehearsal privately. This copy omits the instructions for messaging the participants. Any later clean study would need independent contexts for the 18 authors and 18 recipients. This protocol does not authorise those runs.
