# How many people would need extra time?

15 December 2026. The first four Grok cases passed a Rust check of their structure and references. We have yet to calculate any policy answers.

New Zealand received 32,013 adult applications for citizenship by grant in 2025. How many applicants would need extra time to prepare for a test? The [Department of Internal Affairs tables](https://www.dia.govt.nz/diawebsite.nsf/Files/OIA-Releases-2026/$file/OIA-2526-1288.pdf#page=10) give us an application count. They say nothing about how long people would study.

Grok assumes 15% would need extra preparation. At the 2025 volume that works out to about 4,802 applications. Grok’s range of 5% to 35% gives about 1,601 to 11,205. The same people appear in the general study time calculation. Only their extra hours belong in the second calculation. The three competing explanations in this case all use the same assumption. Agreement among them would tell us little about whether 15% is right.

## What the counts mean

| Case | Parameters from observations | Parameters from interpretations | Other parameters | Groups | Competing explanations |
| --- | ---: | ---: | ---: | ---: | ---: |
| Te reo Māori funding | 9 | 1 | 26 | 6 | 3 |
| Citizenship | 3 | 1 | 44 | 3 | 3 |
| Māori electoral roll | 3 | 4 | 34 | 5 | 4 |
| Greenhouse gases | 6 | 0 | 27 | 4 | 3 |
| Total | 21 | 6 | 131 | 18 | 13 |

The code calls all 131 other parameters judgements. That category includes 52 weeks per year and the conversion from thousands of dollars to dollars. It also includes guesses about future behaviour and the value people place on representation. Counting parameters tells us very little about which assumptions drive a result. For that we need to vary them.

Together the cases cite 38 observation records and nine interpretations. Some references establish current practice. Some supply several numbers. A single income record supplies both weekly income and hourly wages. The table counts named parameters, so it omits references elsewhere in a case. Groups can overlap.

## Checks against the documents

* In [Vote Māori Development](https://www.treasury.govt.nz/sites/default/files/2026-05/est26-v7-maodev.pdf#page=3), the 2026/27 budget column on pages 3 and 4 gives 50,259 + 38,264 + 10,914 + 19,423 in thousands of dollars. The four selected appropriations total NZ$118,860,000. Other public spending may also support te reo Māori.
* The citizenship tables give 32,013 adult and 6,938 child applications. Their sum matches the reported total of 38,951. Both tables come from one release.
* The [Electoral Commission](https://elections.nz/media-and-news/2026/new-media-and-news-page-2) reports that 309,601 voters of Māori descent were on the Māori roll and 255,491 on the general roll on 6 August 2026. Together they make 565,092. [Stats NZ](https://www.stats.govt.nz/information-releases/number-of-electorates-and-electoral-populations-2023-census/) gives electorate quotas of 74,367 for Māori electorates and 69,875 for North Island general electorates. These quotas measure electoral population. To compare enrolled voters per seat we would need different counts.
* The [Ministry for the Environment](https://environment.govt.nz/news/dry-year-a-key-factor-in-2024-emissions/) gives 75,811.6 kilotonnes of gross emissions in CO₂ equivalent for 2024. That checks the starting quantity. It leaves open how much a change in price would affect emissions.

## Changes between the replies and the Rust inputs

The runner removed one extra closing bracket in each of two working copies. Offsets count Unicode characters from zero. The archive retains the original text. The runner also adapted the four funding inputs. Rust requires conversion to dollars when it reads a row marked in thousands. Grok had put the conversion in the formulas. The adapter applies the required scale at input and divides by 1,000 at each use so Grok’s original conversion still works.

| Reply | Character removed | SHA-256 of original text |
| --- | --- | --- |
| Te reo Māori funding | None | `a3eed4a817432e4a9dc9d429c58ed3254ae12f3a82a6b953435433277f6addc5` |
| Citizenship | None | `46d1120f85d6cc9d9e6395c146551b25e55220108a4f7924696d225315055624` |
| Māori electoral roll | `]` at 27396 | `3d51011a99f9ce3bd05960ad7744cf367f6e650ad1c23823a2fb8ffb36d32c09` |
| Greenhouse gases | `}` at 23732 | `115b9692738049711af16cb8300a8baac172b34f0280a09976e6319303568e44` |

The first 45 API receipts through these four replies total US$32.821042. This includes the earlier incomplete attempt at the first case. The four compact replies cost US$1.755298 together. The runner made no further calls to repair them.

## What if a weight of two counts four times?

Grok explicitly intended a single multiplier for a view that gives Treaty duties overriding weight. Six terms in the electoral roll case contained that multiplier. The Rust calculator also applies it to the entire channel under that view. With a multiplier of two the affected terms would quadruple. The supplied value of one hides the error.

The runner removed the six multiplications from the working formulas. Rust still applies the multiplier once under the alternative view. A [check for repeated weights](expand.py) now flags this pattern for Treaty duties and language. Four Python tests passed. The correction leaves a substantive issue open. A multiplier of one gives no extra weight at all. We need an explicit choice from the researcher before we can claim to have tested the stronger view.

| Input | SHA-256 |
| --- | --- |
| First four cases before the weight correction | `fa19e6871cb3d515ab7bf8d76234872f26483468f8ec7117a5494a07289a5017` |
| Same cases after the correction | `5e45999e8d3cc2bd7d32707f7929c221c85e0134fc009e4d912300daa2ce8f4d` |
| Interpretations | `8da1bf6c268ae59b59a47be1c1c4dfebd77d0ec9ea3d6280df425d5a3fdc8293` |
| Observations | `b68702802a477e9e02f32febfe3029e52912463c21c87fcd8c5b4010c392a074` |

The hashes let us compare later work against this checkpoint. The research archive remains private. The public tests use small examples.

## Can the calculator read the number?

A pay record can contain weekly income and hourly wages. A reference to that record passes the first check even if the formula asks for annual income. The runner added `network::check_parameters` to look up each named parameter through the calculator before scoring. The new test asks for an absent field and expects the lookup to fail. A second test catches a missing conversion from thousands of dollars.

A separate problem arises when changing an observation. Suppose we raise one of the four appropriations but keep the old total as the starting point. We could then mistake a bookkeeping error for a policy effect. The runner changed `Network::replaced` to refuse a single-number edit when an interpretation depends on that source. It also refuses to overwrite a record containing multiple fields with one number. To test those changes we need to rebuild the affected records and interpretations together.

The corrected four cases passed the parameter check. All 158 named parameters resolved to finite numbers. This leaves open whether each formula uses the right quantity. For example, asking for weekly income when the formula needs hourly wages would pass both checks.

The Rust run passed 53 library tests and two integration tests. The compiler reported four warnings about unused code. To repeat the public tests, run the following from the repository root.

```sh
cargo test --locked --lib --test nzpolicy_review
python3 -B -m unittest discover -s research/nzpolicy -p test_expand.py
```

## Could we change a formula and still pass the freeze check?

Yes, in the first implementation. The input seal covered the protocol and the evidence. The graph also recorded a hash of the case definitions and interpretations. It never compared that hash with a copy saved before replay.

The runner added a required argument to `Network::open_sealed` and `Network::seals_cover`. Before the first replay, record `Prepared::manifest_sha256` in a separate commit alongside the input seal and the code revision. Use that recorded hash for every replay of the same model. Recomputing the expected hash from the files under test would defeat the check.

The new test keeps the evidence fixed and changes one formula. It then restores the formula and changes one interpretation. Both attempts must fail before evaluation. An empty hash must also fail. A graph opened without checking the freeze cannot later claim that it passed.

The check covers the starting inputs. It says nothing about whether the formulas are sound, when the hash was recorded or which assumptions a researcher subsequently withdrew.

The rerun passed 54 library tests and two integration tests. The same four cases passed the parameter check again. No policy answers were calculated.
