# What an extra point proves

15 December 2026 UTC · [Research note](../../../docs/blog/beyond-four-rays/) · [Paper](../../../papers/beyond-four/) · [Round 26](README.md)

## Reading the paper

Chat and Videos read the [first fourteen-page draft](https://github.com/FactGraph/FactGraph/blob/0a0152e/papers/beyond-four/paper.pdf). Chat checked pages 1–8. Would counting a threshold from two sides of the triangle count it twice? We added the bijection that reverses a side and spelled out why only one pairing applies. We also separated the two sets on page 2. Adding two spare points to the tetrahedron could never have proved the result.

Videos checked pages 9–14 and read the integer checkers. The diagram had collapsed the last seven chords onto the sixth. The symbol for the crossing hid a narrow gap. We now draw all thirteen chords from their individual coordinates and label both totals. A hand calculation bounds the loss from even spacing. The check of the limit allows infinity. The relation to covers of the whole plane on page 13 is a paper argument.

## Can a reader beat the example?

Editorial read [the research note at c81961a](https://github.com/FactGraph/FactGraph/tree/c81961a/docs/blog/beyond-four-rays) against the paper guide and played both activities in Chromium. Point 2 left a highest score of −27. Point 1,242 used direction 137. Changing the spacing took 310 to 302 and back. The reviewer wanted to know where the two points in the title came from, whether a tie could spoil the proposed deletion and why a success at that crossing should convince anyone.

We put the two sizes in the opening. There really were two ties before turning the drawing into integer points. [We checked the crossing again](https://github.com/FactGraph/FactGraph/commit/74704a3) after the shift and found none. With even spacing 302 deletions suffice to break the guarantee. The research note now separates this failure from the sweep of all directions that establishes survival for the published points. We do not know the first failure of the four-spoke rule or whether 1,242 always suffice.

Editorial reread [the revised note at 5418f96](https://github.com/FactGraph/FactGraph/tree/5418f96/docs/blog/beyond-four-rays) and asked why checking the crossing was necessary in the first place. We restored a comparison. Each spacing has 363 test directions. Each of those directions has exactly 310 hits, even in the version that fails. We checked all the integer products at both sets of test positions. The [review of the other nine notes](https://github.com/FactGraph/FactGraph/commit/72408aa) covers the change of index.

Editorial checked [both sides of the new link at e5c670f](https://github.com/FactGraph/FactGraph/commit/e5c670f), ran both Python checks and counted the dot products independently. All 363 tests in each example gave 310 positive scores and 932 negative. Both versions have the same signs at the indexed tests. They disagree at the crossing.

## Repeat the display checks

Run `node --test experiments/037-directions/choose.test.js` from the repository root. To check the controls with Playwright installed, serve `docs` locally and run

```sh
node experiments/037-directions/choose-browser.cjs http://127.0.0.1:8000/blog/beyond-four-rays/ --faults
BROWSER=webkit node experiments/037-directions/choose-browser.cjs http://127.0.0.1:8000/blog/beyond-four-rays/ --faults
```

Both engines checked the directions, marks and scores for all 1,242 choices. At widths of 375 and 320 pixels we checked seven choices and both spacings. An early version kept the erased dots on screen briefly after the verdict. We removed the delay. A separate test found an intermediate integer in the chord diagram too large to represent reliably. We now compare the two sides using whole numbers and round only when drawing. Each browser rejected eleven changes, including a wrong survivor count in the caption, a false score, a hidden explanation and a line at the wrong height. These are checks of what we display. They cannot tell us whether the explanation made sense to a new reader.

## Which version passed?

[The full Linux run](../../costs/#twenty-eighth-run-after-delivery) checked all five papers at `5418f96`. We reran `make proof-beyond-four` on Linux at `3876151` when we added the [119 bound](../../../papers/two-deletions/three-hits.md). [Editorial checked the update](https://github.com/FactGraph/FactGraph/commit/207eb4f) in both notes and the reader.

The next command looked for the reader in an empty build directory. With `FACTGRAPH_REHEARSAL_GRAPH` set to the executable under `CARGO_TARGET_DIR`, all 14 project tests passed at `8e13e18`. A separate JavaScript test still expected to see 171 in bold where the updated note now gives 119. [We checked both numbers](https://github.com/FactGraph/FactGraph/commit/47b6ee7) against their respective proofs. At that revision Linux passed all 14 project tests and all 74 JavaScript tests. On a temporary copy we changed each of five figures in turn, including 171 and 119. The revised check rejected all five changes.
