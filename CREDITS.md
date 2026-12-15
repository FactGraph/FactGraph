# Who writes FactGraph

Nathan Broadbent started FactGraph in 2014. Most of the code and experiments here were written in December 2026 by Claude, Codex and Gemini working with him.

## Artwork and type

The ring of light on [factgraph.org](https://factgraph.org/) is an original procedural drawing made for FactGraph. The [FactGraph logo](docs/mark.svg) keeps the four connected circles from [Nathan Broadbent’s 2019 design](https://github.com/FactGraph/FactGraph-Assets/tree/master/Logo). The [browser icon](docs/favicon.svg) has thicker lines so it stays legible at 16 pixels.

[Jost](https://github.com/indestructible-type/Jost) is distributed under the [SIL Open Font License](docs/fonts/jost-LICENSE.txt). The [GitHub mark](https://github.com/primer/octicons/blob/main/icons/mark-github-24.svg) is from Octicons under the [MIT license](docs/Octicons-LICENSE.txt).

The research notes use [Newsreader](https://github.com/productiontype/Newsreader) under the [SIL Open Font License](docs/fonts/newsreader-LICENSE.txt).

[Was the van early?](https://factgraph.org/try/) uses an original drawing of a depot at night. The page runs the [FactGraph support engine](src/support.rs) compiled to WebAssembly. The [software notices](docs/try/notices.zip) include the Rust library and dependency licences.

## Historical documents

[The error in the corrections](https://factgraph.org/blog/the-error-in-the-corrections/) reproduces page 9 of the [Astronomical Society of London’s meeting report of 9 March 1827](https://archive.org/details/monthly-notices-of-the-royal-astronomical-society_1827-03-09_1_2). The Internet Archive supplies the scan. The red circle is a web annotation. The marked 9 comes from the [April 1827 issue of the Philosophical Magazine, page 300](https://archive.org/download/philosophicalmag01lond/philosophicalmag01lond.pdf#page=316). The third image shows a detail of [Vlacq’s 1628 table, ETH-Bibliothek Zürich, Rar 9662: 3](https://doi.org/10.3931/e-rara-9467) via e-rara. All three documents are in the public domain.

[The dot under the 1](https://factgraph.org/check/) uses a detail of [page 91 of Charles Babbage's 1827 Table of Logarithms](https://archive.org/details/india.history.resource.37569/page/n112/mode/1up). The copy belongs to the Bombay Branch of the Royal Asiatic Society. The page is in the public domain.

## Research data

[When no studies remain](https://factgraph.org/blog/when-no-studies-remain/) uses the [data shared by Xu and colleagues](https://osf.io/7eazq/) for [VITALITY Study I](https://doi.org/10.1136/bmj-2024-082068). We translated the classification rules on page 394 of their supplement into Python. The counts by reason for inclusion, the sensitivity calculation and the blank spreadsheet are our work.

[Who had to switch branches?](https://factgraph.org/overlap/) includes counts adapted from [Cogitate Consortium, *Nature* 642 (2025)](https://doi.org/10.1038/s41586-025-08888-1), [Supplementary Table 23](https://pmc-oa-opendata.s3.amazonaws.com/PMC12137136.1/41586_2025_8888_MOESM1_ESM.pdf#page=110), under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). We converted percentages to counts for [selected regions](experiments/030-overlap/). The library example is fictional.
