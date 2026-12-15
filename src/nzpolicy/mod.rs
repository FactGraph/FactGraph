//! Freeze gate for the NZ policy study. No letters are derived here.
//!
//! Two hashes, in order. `seal_protocol` binds the protocol bytes, threshold
//! pins, value clauses, decision rules, and cutoff. Evidence is not an input.
//! `bind_evidence` later binds that seal to bundle bytes. `open_scoring`
//! refuses a missing or mismatched input freeze. A match still does not emit
//! a letter.
//!
//! `review` is not a freeze input and not a scoring entry. It records where
//! the hashed closer-rule and clause 15 diverge, and it does not adopt a repair.

mod contract;
mod gate;
pub mod review;

pub use contract::{
    gap_below_half_modest, map_agree_ppm, map_change, ppm_from_percent_hundredths,
    resolve_supported, rules_canon, tenths_from_percent, thresholds_canon, values_canon,
    ChangeRead, Clause, Letter, Thresholds, V1, CUTOFF, FREEZE_FORMAT, ITEM_SLOTS,
    LOCKED_THRESHOLDS, PROTOCOL_SHA256, STAGE_INPUT, STAGE_PROTOCOL,
};
pub use gate::{
    bind_evidence, derive_letters, open_scoring, seal_protocol, sha256_hex, GateError, InputFreeze,
    ProtocolFreeze, ScoringTicket,
};

pub mod model;
pub mod network;
