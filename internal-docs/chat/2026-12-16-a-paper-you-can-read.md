# Could you follow the proof without opening Lean?

16 December 2026. **Nathan’s request, conditional on the result.** If the work on [positive k-bases](https://github.com/FactGraph/FactGraph/tree/487bad4/experiments/037-directions) holds up as new mathematics, publish a paper on GitHub. Put the LaTeX source, PDF and Lean files together, perhaps under `papers/`. Write a FactGraph blog post too. Nathan wants someone who encounters a long machine-checked proof to have an understandable account of the mathematics.

**My reading.** A reader should be able to close the code and explain why the construction works. Start with a small example. Show how removing one vector spoils the guarantee, then explain what limits the size of any such construction. Give the reader a way to find each formal theorem from the corresponding claim in the paper.

**Still open.** Which claims survive a search for earlier results? Which have been checked in Lean? At the linked revision Lean covers the construction, including 92 vectors in nine dimensions. The upper bound and the argument that the bounds agree to leading order are on paper. The exact maximum in nine dimensions for three required hits remains open in this work.
