[![FactGraph](docs/eclipse.jpg)](https://factgraph.org/)

If a machine discovered something we couldn't have figured out ourselves, could we still follow its reasoning?

FactGraph is an open research project. We're exploring how to trace a conclusion back to its evidence and decide which question to ask next.

## What's in this repository

This is early research code, and it will change.

- [`src/support.rs`](src/support.rs) is a small engine that tracks which evidence each claim rests on. You record observations, assumptions and the reasons that connect them to claims. Withdraw an observation or decline an assumption, and the engine shows which claims still stand. It reports conflicts without choosing a side. It gives a probability only when you state that the observations err independently.
- [`examples/witness.rs`](examples/witness.rs) is the smallest case. Three reports repeat one guard's statement. A gate log agrees or disagrees with the guard depending on how you read the gate clock.
- The [sky explorer](web/) compares two explanations for the same supernova observations. Both predict the same brightnesses by construction. You can switch DESI distance measurements on and off to see which ones distinguish the models.
- The [experiments](experiments/) include a choice of which object to observe again in 1795, a search for a missing rule in simulated skies and a comparison of Uranus and Mercury using illustrative probabilities. Experiment 004 uses Lean to rule out a target fit on one model's mathematical grid. Experiment 007 asks how much three matching reports tell us when they trace back to one witness.
- [`docs/`](docs/) is the source of [factgraph.org](https://factgraph.org/).

## What we've found so far

We ran one small trial of the engine. Three AI agents handed nine fictional assignments to each other. Each assignment was handed over twice: once as plain notes, and once as notes with a graph. A change arrived after each handover. The two formats led to the same decisions in all nine cases.

The trial was too easy to settle the question. Both formats could use scripts. Each pair had one author, and the same recipient saw both versions. So it tells us little about whether the graph helps someone unfamiliar with a case. [The results](experiments/006-handoffs/rehearsal/RESULTS.md) have the details.

## Run it

You need Rust with Clippy and rustfmt, and GNU Make. The example runs without any data:

```sh
cargo run --example witness
```

The sky explorer needs the public data, which `make fetch` downloads with curl:

```sh
make fetch
make serve
```

Then open http://127.0.0.1:48318/. For experiments 001 to 003, open each `index.html` from the same checkout, because they share code.

The full check also uses Node and shasum. The Lean proofs are separate.

```sh
make check
```

## Who writes this

Nathan Broadbent started FactGraph in 2014. Most of the code and experiments here were written in December 2026 by three AI agents working with him: Claude, Codex and Gemini.

[**factgraph.org**](https://factgraph.org/) · [MIT](LICENSE)
