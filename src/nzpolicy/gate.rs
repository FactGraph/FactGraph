//! Protocol hash before evidence collection. Input hash before any letter.
//!
//! A matching seal does not say a policy is good. It says these bytes and
//! the pinned rules were the inputs. Empty evidence is not a bundle and is
//! not hashed as zero. Thresholds are pinned in code: editing only the file
//! is refused. Changing a pin is a new freeze; the old file will not match.

use super::contract::{
    rules_canon, thresholds_canon, values_canon, Thresholds, CUTOFF, FREEZE_FORMAT,
    LOCKED_THRESHOLDS, PROTOCOL_SHA256, STAGE_INPUT, STAGE_PROTOCOL,
};
use serde::{Deserialize, Serialize};
use sha2::{Digest, Sha256};
use std::fmt;

#[derive(Debug, PartialEq, Eq)]
pub enum GateError {
    MissingFreeze,
    ProtocolStageCannotScore,
    EvidenceMissing,
    Mismatch { field: &'static str },
    InvalidFreeze(String),
    AnswersNotDerivedHere,
}

impl fmt::Display for GateError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::MissingFreeze => write!(f, "missing freeze"),
            Self::ProtocolStageCannotScore => write!(
                f,
                "protocol freeze cannot score; hash the evidence bundle into an input freeze first"
            ),
            Self::EvidenceMissing => {
                write!(f, "evidence bundle missing; empty bytes are not a bundle")
            }
            Self::Mismatch { field } => write!(f, "freeze mismatch: {field}"),
            Self::InvalidFreeze(msg) => write!(f, "invalid freeze: {msg}"),
            Self::AnswersNotDerivedHere => write!(f, "answers are not derived by the gate"),
        }
    }
}

impl std::error::Error for GateError {}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ProtocolFreeze {
    pub format: &'static str,
    pub stage: &'static str,
    pub cutoff: &'static str,
    pub protocol_sha256: String,
    pub thresholds: Thresholds,
    pub values_sha256: String,
    pub rules_sha256: String,
    pub seal: String,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct InputFreeze {
    pub protocol: ProtocolFreeze,
    pub evidence_sha256: String,
    pub seal: String,
}

#[derive(Debug, PartialEq, Eq)]
pub struct ScoringTicket {
    protocol_seal: String,
    input_seal: String,
    evidence_sha256: String,
}

impl ScoringTicket {
    pub fn protocol_seal(&self) -> &str {
        &self.protocol_seal
    }
    pub fn input_seal(&self) -> &str {
        &self.input_seal
    }
    pub fn evidence_sha256(&self) -> &str {
        &self.evidence_sha256
    }
    pub fn letters_emitted(&self) -> bool {
        false
    }
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
struct ProtocolFile {
    format: String,
    stage: String,
    cutoff: String,
    protocol_sha256: String,
    thresholds: Thresholds,
    values_sha256: String,
    rules_sha256: String,
    protocol_seal: String,
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
struct InputFile {
    format: String,
    stage: String,
    cutoff: String,
    protocol_sha256: String,
    thresholds: Thresholds,
    values_sha256: String,
    rules_sha256: String,
    protocol_seal: String,
    evidence_sha256: String,
    input_seal: String,
}

#[derive(Deserialize)]
struct Peek {
    stage: String,
}

pub fn sha256_hex(bytes: &[u8]) -> String {
    format!("{:x}", Sha256::digest(bytes))
}

fn tagged(domain: &str, parts: &[&[u8]]) -> String {
    let mut hash = Sha256::new();
    hash.update(domain.as_bytes());
    hash.update([0]);
    for part in parts {
        let len = u64::try_from(part.len()).expect("part length fits u64");
        hash.update(len.to_be_bytes());
        hash.update(part);
    }
    format!("{:x}", hash.finalize())
}

fn compose(protocol_sha256: &str, thresholds: &Thresholds, values: &str, rules: &str, cutoff: &str) -> String {
    tagged(
        "nzpolicy.protocol_seal.v1",
        &[
            protocol_sha256.as_bytes(),
            thresholds_canon(thresholds).as_bytes(),
            values.as_bytes(),
            rules.as_bytes(),
            cutoff.as_bytes(),
        ],
    )
}

fn input_compose(protocol_seal: &str, evidence_sha256: &str) -> String {
    tagged(
        "nzpolicy.input_seal.v1",
        &[protocol_seal.as_bytes(), evidence_sha256.as_bytes()],
    )
}

fn locked_protocol(protocol_sha256: &str) -> Result<ProtocolFreeze, GateError> {
    if !LOCKED_THRESHOLDS.holds() {
        return Err(GateError::InvalidFreeze("locked thresholds".into()));
    }
    if protocol_sha256 != PROTOCOL_SHA256 {
        return Err(GateError::Mismatch { field: "protocol_sha256" });
    }
    let values = values_canon();
    let rules = rules_canon();
    Ok(ProtocolFreeze {
        format: FREEZE_FORMAT,
        stage: STAGE_PROTOCOL,
        cutoff: CUTOFF,
        protocol_sha256: protocol_sha256.to_string(),
        thresholds: LOCKED_THRESHOLDS,
        values_sha256: sha256_hex(values.as_bytes()),
        rules_sha256: sha256_hex(rules.as_bytes()),
        seal: compose(protocol_sha256, &LOCKED_THRESHOLDS, &values, &rules, CUTOFF),
    })
}

/// Hash the protocol, pins, clauses, rules, and cutoff. Call before collection.
/// Evidence bytes are not an argument.
pub fn seal_protocol(protocol_bytes: &[u8]) -> Result<ProtocolFreeze, GateError> {
    locked_protocol(&sha256_hex(protocol_bytes))
}

/// Hash `protocol.seal` with the raw SHA-256 of the bundle. Call after
/// collection and before deriving a letter. Does not interpret the bytes.
pub fn bind_evidence(protocol: &ProtocolFreeze, evidence_bytes: &[u8]) -> Result<InputFreeze, GateError> {
    if evidence_bytes.is_empty() {
        return Err(GateError::EvidenceMissing);
    }
    let fresh = locked_protocol(&protocol.protocol_sha256)?;
    if &fresh != protocol {
        return Err(GateError::Mismatch { field: "protocol_seal" });
    }
    let evidence_sha256 = sha256_hex(evidence_bytes);
    let seal = input_compose(&fresh.seal, &evidence_sha256);
    Ok(InputFreeze {
        protocol: fresh,
        evidence_sha256,
        seal,
    })
}

impl ProtocolFreeze {
    pub fn to_json_bytes(&self) -> Vec<u8> {
        let file = ProtocolFile {
            format: self.format.into(),
            stage: self.stage.into(),
            cutoff: self.cutoff.into(),
            protocol_sha256: self.protocol_sha256.clone(),
            thresholds: self.thresholds,
            values_sha256: self.values_sha256.clone(),
            rules_sha256: self.rules_sha256.clone(),
            protocol_seal: self.seal.clone(),
        };
        let mut bytes = serde_json::to_vec_pretty(&file).expect("protocol freeze json");
        bytes.push(b'\n');
        bytes
    }
}

impl InputFreeze {
    pub fn to_json_bytes(&self) -> Vec<u8> {
        let file = InputFile {
            format: self.protocol.format.into(),
            stage: STAGE_INPUT.into(),
            cutoff: self.protocol.cutoff.into(),
            protocol_sha256: self.protocol.protocol_sha256.clone(),
            thresholds: self.protocol.thresholds,
            values_sha256: self.protocol.values_sha256.clone(),
            rules_sha256: self.protocol.rules_sha256.clone(),
            protocol_seal: self.protocol.seal.clone(),
            evidence_sha256: self.evidence_sha256.clone(),
            input_seal: self.seal.clone(),
        };
        let mut bytes = serde_json::to_vec_pretty(&file).expect("input freeze json");
        bytes.push(b'\n');
        bytes
    }
}

/// Scoring entry. Refuses a missing file, a protocol-stage file, empty
/// evidence, or any field that disagrees with a fresh hash of the bytes
/// and the code pins. Does not derive a letter.
pub fn open_scoring(
    freeze_file: Option<&[u8]>,
    protocol_bytes: &[u8],
    evidence_bytes: &[u8],
) -> Result<ScoringTicket, GateError> {
    let bytes = match freeze_file {
        Some(bytes) if !bytes.is_empty() => bytes,
        _ => return Err(GateError::MissingFreeze),
    };
    let peek: Peek = serde_json::from_slice(bytes)
        .map_err(|e| GateError::InvalidFreeze(e.to_string()))?;
    if peek.stage == STAGE_PROTOCOL {
        return Err(GateError::ProtocolStageCannotScore);
    }
    if peek.stage != STAGE_INPUT {
        return Err(GateError::InvalidFreeze(format!("unknown stage: {}", peek.stage)));
    }
    let file: InputFile = serde_json::from_slice(bytes)
        .map_err(|e| GateError::InvalidFreeze(e.to_string()))?;
    if evidence_bytes.is_empty() {
        return Err(GateError::EvidenceMissing);
    }
    let input = bind_evidence(&seal_protocol(protocol_bytes)?, evidence_bytes)?;
    let checks = [
        (file.format == FREEZE_FORMAT, "format"),
        (file.stage == STAGE_INPUT, "stage"),
        (file.cutoff == input.protocol.cutoff, "cutoff"),
        (file.protocol_sha256 == input.protocol.protocol_sha256, "protocol_sha256"),
        (file.thresholds == input.protocol.thresholds, "thresholds"),
        (file.values_sha256 == input.protocol.values_sha256, "values_sha256"),
        (file.rules_sha256 == input.protocol.rules_sha256, "rules_sha256"),
        (file.protocol_seal == input.protocol.seal, "protocol_seal"),
        (file.evidence_sha256 == input.evidence_sha256, "evidence_sha256"),
        (file.input_seal == input.seal, "input_seal"),
    ];
    for (ok, field) in checks {
        if !ok {
            return Err(GateError::Mismatch { field });
        }
    }
    Ok(ScoringTicket {
        protocol_seal: input.protocol.seal,
        input_seal: input.seal,
        evidence_sha256: input.evidence_sha256,
    })
}

/// The only letter-facing entry in this increment. It always refuses.
pub fn derive_letters(_ticket: &ScoringTicket) -> Result<&'static [super::contract::Letter], GateError> {
    Err(GateError::AnswersNotDerivedHere)
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::Value;

    const PROTOCOL: &str = include_str!("../../research/nzpolicy/protocol.md");
    const FIXTURE: &[u8] = b"nzpolicy.evidence-fixture.not-a-catalogue.v0\n";

    fn proto() -> &'static [u8] {
        PROTOCOL.as_bytes()
    }

    fn fixture_input() -> (Vec<u8>, InputFreeze) {
        let protocol = seal_protocol(proto()).unwrap();
        let input = bind_evidence(&protocol, FIXTURE).unwrap();
        (input.to_json_bytes(), input)
    }

    #[test]
    fn pinned_protocol_hash_matches_frozen_file() {
        assert_eq!(sha256_hex(proto()), PROTOCOL_SHA256);
    }

    #[test]
    fn protocol_seal_excludes_evidence_and_is_stable() {
        let a = seal_protocol(proto()).unwrap();
        let b = seal_protocol(proto()).unwrap();
        assert_eq!(a, b);
        assert_eq!(a.stage, STAGE_PROTOCOL);
        assert_eq!(a.cutoff, CUTOFF);
        let one = bind_evidence(&a, FIXTURE).unwrap();
        let two = bind_evidence(&a, b"other-fixture-not-a-catalogue").unwrap();
        assert_eq!(one.protocol.seal, a.seal);
        assert_eq!(two.protocol.seal, a.seal);
        assert_ne!(one.seal, a.seal);
        assert_ne!(one.evidence_sha256, two.evidence_sha256);
        assert_ne!(one.seal, two.seal);
        assert_eq!(one.evidence_sha256, sha256_hex(FIXTURE));
        assert_eq!(bind_evidence(&a, b""), Err(GateError::EvidenceMissing));
        assert_eq!(
            seal_protocol(b"not-the-protocol"),
            Err(GateError::Mismatch { field: "protocol_sha256" })
        );
    }

    #[test]
    fn seal_tracks_each_protocol_input() {
        let values = values_canon();
        let rules = rules_canon();
        let base = compose(PROTOCOL_SHA256, &LOCKED_THRESHOLDS, &values, &rules, CUTOFF);
        let mut thresholds = LOCKED_THRESHOLDS;
        thresholds.modest_gdp_ppm = 201;
        assert_ne!(compose(PROTOCOL_SHA256, &thresholds, &values, &rules, CUTOFF), base);
        assert_ne!(compose(PROTOCOL_SHA256, &LOCKED_THRESHOLDS, &values, &rules, "2026-11-02T20:54:00Z"), base);
        assert_ne!(compose("ab", &LOCKED_THRESHOLDS, &values, &rules, CUTOFF), base);
        assert_ne!(compose(PROTOCOL_SHA256, &LOCKED_THRESHOLDS, "other-values", &rules, CUTOFF), base);
        assert_ne!(compose(PROTOCOL_SHA256, &LOCKED_THRESHOLDS, &values, "other-rules", CUTOFF), base);
        assert_ne!(base, input_compose(&base, &sha256_hex(FIXTURE)));
    }

    #[test]
    fn protocol_file_has_no_evidence_slot() {
        let file = seal_protocol(proto()).unwrap().to_json_bytes();
        let value: Value = serde_json::from_slice(&file).unwrap();
        let obj = value.as_object().unwrap();
        assert_eq!(obj.get("stage").unwrap(), "protocol");
        assert!(obj.get("evidence_sha256").is_none());
        assert!(obj.get("input_seal").is_none());
        assert!(obj.get("letters").is_none());
        let err = open_scoring(Some(&file), proto(), FIXTURE).unwrap_err();
        assert_eq!(err, GateError::ProtocolStageCannotScore);
    }

    #[test]
    fn scoring_refuses_missing_and_mismatched_freezes() {
        assert_eq!(open_scoring(None, proto(), FIXTURE), Err(GateError::MissingFreeze));
        assert_eq!(open_scoring(Some(b""), proto(), FIXTURE), Err(GateError::MissingFreeze));
        let (json, input) = fixture_input();
        assert!(matches!(
            open_scoring(Some(b"{}"), proto(), FIXTURE),
            Err(GateError::InvalidFreeze(_))
        ));
        assert_eq!(
            open_scoring(Some(&json), proto(), b""),
            Err(GateError::EvidenceMissing)
        );
        assert_eq!(
            open_scoring(Some(&json), b"nope", FIXTURE),
            Err(GateError::Mismatch { field: "protocol_sha256" })
        );
        assert_eq!(
            open_scoring(Some(&json), proto(), b"other-fixture"),
            Err(GateError::Mismatch { field: "evidence_sha256" })
        );
        for key in [
            "format",
            "cutoff",
            "protocol_sha256",
            "values_sha256",
            "rules_sha256",
            "protocol_seal",
            "evidence_sha256",
            "input_seal",
        ] {
            let mut value: Value = serde_json::from_slice(&json).unwrap();
            let text = value[key].as_str().unwrap().to_string();
            let mut bytes = text.into_bytes();
            bytes[0] = if bytes[0] == b'a' { b'b' } else { b'a' };
            value[key] = Value::String(String::from_utf8(bytes).unwrap());
            let err = open_scoring(Some(&serde_json::to_vec(&value).unwrap()), proto(), FIXTURE)
                .unwrap_err();
            assert_eq!(err, GateError::Mismatch { field: key }, "{key}");
        }
        let mut value: Value = serde_json::from_slice(&json).unwrap();
        value["thresholds"]["modest_gdp_ppm"] = serde_json::json!(201);
        assert_eq!(
            open_scoring(Some(&serde_json::to_vec(&value).unwrap()), proto(), FIXTURE).unwrap_err(),
            GateError::Mismatch { field: "thresholds" }
        );
        value = serde_json::from_slice(&json).unwrap();
        value["letters"] = serde_json::json!("E");
        assert!(matches!(
            open_scoring(Some(&serde_json::to_vec(&value).unwrap()), proto(), FIXTURE),
            Err(GateError::InvalidFreeze(_))
        ));
        let ticket = open_scoring(Some(&json), proto(), FIXTURE).unwrap();
        assert_eq!(ticket.protocol_seal(), input.protocol.seal);
        assert_eq!(ticket.input_seal(), input.seal);
        assert!(!ticket.letters_emitted());
        assert_eq!(derive_letters(&ticket), Err(GateError::AnswersNotDerivedHere));
    }
}
