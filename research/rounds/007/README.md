# Could a reader try their own explanation?

15 December 2026. The [first example](../../../experiments/#run-a-first-example) asks a reader to run Cargo. The [story on paper](../../../ideas/design.md) already explains how to question a witness. The [rehearsal](../../../experiments/006-handoffs/) gave us little reason to think that a graph improves a short explanation. We want to know what extra question someone could actually ask if they could use the same engine in a web page.

A table of answers would cover every switch in a fixed example. It couldn't cover a reader adding a new source or noticing a missing dependency. Try a small local editor only if we can run the existing support engine and share a text file with the command line. A second implementation of the inference rules would leave us two versions to keep in step.

## First test

Give the build ten minutes. Try [Rust's WebAssembly target](https://doc.rust-lang.org/rustc/platform-support/wasm32-unknown-unknown.html) on the witness graph. We already have the toolchain. A search also turned up [Dioxus](https://github.com/DioxusLabs/dioxus), which could build the interface. That still leaves the question of running this particular engine. Try the smallest binding first.

Proceed if the engine can return real supports, run locally without a service and fit in a download under one megabyte compressed. The size is a judgement call. We would load it only on the page that uses it. Stop if this requires changing the semantics or rebuilding the rest of the site. We could use the time to work through [a second round of offers](../../../internal-docs/chat/2026-12-15-private-limits.md).

## What would count as success?

1. A reader can set aside one source and see what still follows. The explanation must distinguish an unsupported conclusion from a refuted one.
2. Adding a plausible missing dependency can change a result that the switches in the original example can't express. The reader can take the revised argument away and rerun it with the research code.
3. A mistyped statement must never leave an old answer on screen as if the change went through. A difficult input must let the reader recover. Personal notes have no business in a public issue or a shared link.

An engine can faithfully repeat an error in our model. Check the answers independently on a small case as well as comparing the two builds. Passing these tests would show what someone can do with the page. Whether a new reader finds it helpful needs evidence from a new reader.
