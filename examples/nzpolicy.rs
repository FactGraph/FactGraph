//! Protocol seal only. Evidence is not hashed. Letters are not derived.
//!
//! Input sealing is `factgraph::nzpolicy::bind_evidence`, then `open_scoring`.
//! That second hash is not computed here.

use factgraph::nzpolicy::{open_scoring, seal_protocol};

fn main() {
    let protocol = include_str!("../research/nzpolicy/protocol.md").as_bytes();
    let sealed = seal_protocol(protocol).expect("frozen protocol hash");
    println!("stage=protocol");
    println!("evidence_bound=false");
    println!("input_seal=not_computed");
    println!("policy_nodes=0");
    println!("letters_emitted=false");
    println!("protocol_sha256={}", sealed.protocol_sha256);
    println!("protocol_seal={}", sealed.seal);
    let err = open_scoring(None, protocol, b"").expect_err("missing freeze must refuse");
    println!("score_without_input_freeze={err}");
}
