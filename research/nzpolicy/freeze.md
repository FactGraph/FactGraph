# Inputs frozen before the first replay

16 December 2026. We froze the inputs for 26 Grok models. No policy answer had been calculated when this was written.

[freeze.json](freeze.json) binds the protocol seal to the SHA-256 of the observation bundle. [manifest.txt](manifest.txt) holds the hash of the case definitions and interpretations. The replay must be given both and refuses if either differs. The code revision is `b01b29d`.

| Input | Count | SHA-256 |
| --- | ---: | --- |
| Cases | 26 | `468799a815f334d3e8836c6db43c956af913317386d64cdec9226128e0780801` |
| Interpretations | 79 | `f501bbf50b2a206b87d06ee83e399c1384f9dba2b0316f1323a7ed960b21262b` |
| Observations | 242 | `5b38ad7b55f274f9cc8f030966e9bd323dd08049ce18a814814d3845433de29f` |

## Four questions have no model

Nathan capped the study on 16 December because Grok was taking far more time and money than planned. Four of the 30 questions were left without a model.

* One reply was cut off before the model was complete. We kept the partial reply and did not ask again.
* One request reached the 20-minute limit with no reply. We don't know whether it was charged.
* Two requests were never sent.

Those four will be reported as not modelled. A missing model is different from a model that returns `X`.

## What the freeze covers

Grok had cost US$44.29 over 68 settled calls at the freeze. Seventeen of the 26 replies needed a punctuation correction to parse, and one of those needed two. Each correction removed or swapped a closing bracket at the position the parser reported. The archived replies are unchanged.

A load-only Rust run bound every named parameter in all 26 models before the freeze. It scored nothing. The freeze fixes the starting inputs. It says nothing about whether Grok's formulas or judgement values are sound, and most parameters in the later models are judgements.
