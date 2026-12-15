# How far can you zoom out from one theorem?

16 December 2026. **Nathan’s sketch.** Make a map of as much Lean mathematics as possible for the pleasure of exploring it. Pull back until entire specialities come into view. Pick a speck and fly down to a theorem, an illustration, a video or the proof itself. Nathan wants every proof on the map to stand without gaps and to use at most Lean’s three standard axioms. This is an idea for discussion.

**My reading.** A visitor could follow two proofs of the same result and watch different parts of the sky light up. A line can tell us which earlier theorem this proof used. It takes a separate argument to show it had to. Keep the exact dependencies accessible even where the view groups several proofs under a familiar name.

**What exists.** [Miroslav Lžičař’s map](https://github.com/mireklzicar/riemann-proof-map) follows over a million declarations from one result. [LeanAtlas](https://github.com/VANvonZHANG/LeanAtlas) maps Mathlib. [MathGalaxy](https://bingyingzizz.github.io/mathgalaxy/en/) organises concepts for exploration. The [lev experiments](https://robertboy18.github.io/lev/checking.html) already reuse external checks of parts of a Lean build.

**Open.** Can two projects from different library versions share a place on the map without implying their proofs can be combined? What could a visitor recognise on the journey back out?

## Watching mathematics appear

**Nathan’s follow-up.** He particularly likes a time slider that shows discoveries over the history of mathematics. He would keep the full data on a server and load the details of a proof when someone selects it. A longer-term experiment might trace connections from formal mathematics to questions about morality. Whether those links exist and what they establish are open questions.

**My reading.** Give a result and its proofs separate histories. Someone might discover a result centuries before anyone writes down the proof a visitor sees today. A date might record the earliest surviving account, with other discoveries known independently. Keep positions stable while the date changes so a visitor can watch a familiar result acquire a surprising new connection. At a distance the browser could show the density of discoveries in a region and fetch individual points as the visitor approaches.

**Decision, 16 December 2026.** Nathan wants to try a few interactive prototypes before deciding whether to make a public version. The first question is whether exploring a small piece of mathematics makes him curious enough to keep going. Publication and the full scale of the map are still open.
