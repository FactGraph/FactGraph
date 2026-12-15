# Was the van early?

[Try the argument](https://factgraph.org/try/) in your browser. Three newspapers quote the same guard. He remembers a van arriving before the bell. The gate log reads 21:04. If it uses UTC, the van arrived at 22:04 local time, 34 minutes after the bell.

Start with one question. If the guard identified the wrong van, how much of the story survives?

1. Set aside **The guard identified the right van**. The three papers still tell us what he said. The log supports a late arrival, so the early arrival reads **Refuted**.
2. Set aside **The log uses UTC** too. We started with the local time assumption off. Now neither reading of the clock has support. The early arrival reads **Open**.
3. Restore UTC. Choose **Try this edit** and then **Check argument**. Suppose the clerk asked the guard which van to record. The gate log is still on. We can still read the time. We have lost the reason to connect that time to this van.

The last step changes a rule. No switch in the original argument makes the log depend on the guard. [Compare the two files in Rust](#compare-the-files) to find a setting where that matters.

This is a fictional case. We trust the quotations and the guard's memory of the order of events. We also take the clocks to be accurate. These choices are built into the rules. If you doubt one, give it a switch by adding an assumption.

For a different question, [try six choices](https://factgraph.org/try/?case=five). Take back answer E. An argument for five Ls still works. Open the addition under it. The numbers tell you how often to use each answer in the sum. This [extra check](../034-priority/five.md) works on that example only.

[How many arrows can all be necessary?](https://factgraph.org/try/?case=arrows) Set aside the tilt on page 6. See [which bound changes and why](../037-directions/#what-depends-on-the-tilt).

## Write a graph

Choose **Edit text**. Paste this example, then choose **Check argument**. Try turning off the assumption. Can you add a second reason to think the shop is open?

```text
observation | A light is on in the shop
assumption | The light is on only during opening hours
claim | The shop is open
support | The shop is open | A light is on in the shop ; The light is on only during opening hours
```

One statement goes on each line. Use UTF-8 text. Blank lines and lines starting with `#` are comments. Give each item a unique name. Declare a name before using it and match its spelling exactly. Leave `|` and `;` out of names. The [van file](../../docs/try/depot.graph) shows how to put the pieces together.

| Statement | Effect |
| --- | --- |
| `observation \| A` | Record something you saw or read. |
| `assumption \| B` | Grant a premise someone else might question. |
| `claim \| C` | Give a conclusion a name. |
| `task \| T` | Keep a check open until a reason to close it holds. |
| `support \| C \| A ; B` | A and B together support C. Another line for C gives an alternative. A task can have support too. |
| `oppose \| Clash \| C \| D` | Declare C and D opposite claims. Each can have just one opposite. |
| `conflict \| Clash \| A ; B` | Flag a conflict whenever all the listed items have support. Use a fresh name for each conflict. |
| `without \| B` | Set an observation or assumption aside throughout this file. |

Observations and assumptions start on. Turning one off withdraws a reason. It doesn't assert the opposite. The reader reports active conflicts and keeps following the rules. If you turn on both clock settings it will flag the clash. It won't pick one for you.

A claim is **Supported** if it has a reason and its opposite has none. When both have reasons the claim is **Contested**. When only the opposite has a reason the claim is **Refuted**. When neither has a reason the claim is **Open**. Without a declared opposite a claim can only be supported or open. All of these judgements depend on your rules. A circle of citations needs a starting premise.

**Save file** saves the text, including the switches. While editing, it saves the draft even if a check has failed. To return to a file, choose **Edit text**, **Open file** and **Check argument**. The page runs the calculation in a local worker. It has no upload or sharing feature. Keep private material out of public bug reports.

## Compare the files

From the repository root, use Rust and Cargo to run the same [parser](../../src/document.rs) and [support engine](../../src/support.rs). The first command builds the reader without the astronomy dependencies. The second shows the change when you withdraw a premise.

```sh
cargo build --release --locked --no-default-features --example rehearsal_graph
reader=target/release/examples/rehearsal_graph
"$reader" docs/try/depot.graph --without "The guard identified the right van"
```

To compare the two arguments, start on a fresh page. Leave all the switches as you found them. Choose **Try this edit**, **Check argument** and **Save file**. Put `argument.graph` in the repository root or substitute the path to the download.

```sh
"$reader" argument.graph --reading-json
"$reader" docs/try/depot.graph --compare argument.graph \
  "The van arrived before the bell" \
  --grant "The log uses UTC" \
  --grant "The guard identified the right van" \
  --vary "The guard identified the right van"
```

Both arguments start at **Contested**. Withdrawing the identification gives **Refuted** in the original and **Open** in the edited copy. The comparison also identifies the two premises needed to see the difference. The gate log must be present and the UTC assumption must hold.

In ordinary use the starting view includes the file's `without` lines. `--reading-json` gives the final reading. `--compare` starts with every observation and only the assumptions you explicitly grant in both files. Remove a saved withdrawal if it conflicts with that start. The [command line](../../examples/rehearsal_graph.rs) can also ask what's missing. That search rejects a starting view with contradictory assumptions.

## Check the reader

The [browser](../../docs/try/) accepts 16 KiB of text, 96 statements and 12 premises in total. The worker has a three-second calculation limit and 64 MiB of WebAssembly memory. Explanations can grow quickly. A reading over 1 MiB stops the check. The page shows up to twelve minimal reasons per list. Use the command line for the full list.

```sh
node --test experiments/032-reader/reader.test.js
node experiments/032-reader/compare.cjs
python3 -m http.server 8000 --bind 127.0.0.1 --directory docs
```

[Open the local page](http://127.0.0.1:8000/try/). With Playwright and its browsers installed, run the optional interface checks in another terminal.

```sh
node experiments/032-reader/browser.cjs
BROWSER=webkit node experiments/032-reader/browser.cjs
```

The [independent calculation](reader.test.js) checks the seven switches. The [comparison](compare.cjs) checks complete readings against the native executable built above. Neither check rebuilds the distributed file. To rebuild it and the [software notices](../../docs/try/notices.zip), use a Rust installation with local documentation and the `wasm32-unknown-unknown` target. Run `make reader` and repeat the checks. See [what we tested](../../research/rounds/007/results.md).
