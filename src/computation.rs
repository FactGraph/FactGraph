//! Bind a checked numerical result to one program, input and output.
//!
//! Files are supplied by the caller. No name from a receipt is opened or
//! executed. A digest mismatch prevents the domain check from running.
//! A match alone establishes neither who ran the code nor that it works.
//! Replay the program separately, then check what its output means here.
//!
//! See experiments/010-judges and examples/judges_bounds.rs.
use crate::support::Graph;
use serde::{Deserialize, Serialize, de::DeserializeOwned};
use sha2::{Digest, Sha256};

const FORMAT: &str = "factgraph.run.v1";

#[derive(Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Artifact {
    pub name: String,
    pub sha256: String,
}

#[derive(Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Receipt {
    pub format: String,
    pub source: Artifact,
    pub input: Artifact,
    pub output: Artifact,
    /// The producer's report. A replay can use a different interpreter.
    pub runtime: String,
}

/// An in-memory file and its expected logical name.
pub type File<'a> = (&'a str, &'a [u8]);

/// The caller's validator returned success. A validator that accepts
/// everything checks only file identity. Inspect the validator separately.
#[derive(Debug)]
pub struct Checked<T> {
    record: String,
    receipt: Receipt,
    value: T,
}

impl<T> Checked<T> {
    /// One record per triple of byte strings, regardless of file names,
    /// runtime labels or how many conclusions use it.
    pub fn id(&self) -> &str {
        &self.record
    }

    pub fn receipt(&self) -> &Receipt {
        &self.receipt
    }

    pub fn value(&self) -> &T {
        &self.value
    }

    /// Add the common origin once. Give each application a scope with
    /// Graph::result. The ordinary graph duplicate-name check still applies.
    pub fn record(&self, g: &mut Graph, credence: f64) -> Result<(), String> {
        g.record(self.id(), credence)
    }
}

fn json<T: DeserializeOwned>(role: &str, bytes: &[u8]) -> Result<T, String> {
    serde_json::from_slice(bytes).map_err(|e| format!("invalid {role}: {e}"))
}

/// Verify the exact bytes, decode both JSON files, then check the output
/// against the input. Supply types that reject unexpected fields. The
/// check can return just the data it is prepared to stand behind.
///
/// Different outputs from the same program get distinct IDs. They could
/// share a bug. When a result depends on the program's correctness, give
/// every such result a common assumption keyed by the source digest.
/// That makes a withdrawal apply across runs. This format describes a
/// single source file. It does not identify a build or its dependencies.
pub fn check<I: DeserializeOwned, O: DeserializeOwned, T>(
    receipt: &[u8],
    source: File<'_>,
    input: File<'_>,
    output: File<'_>,
    validate: impl FnOnce(I, O) -> Result<T, String>,
) -> Result<Checked<T>, String> {
    let r: Receipt = json("receipt", receipt)?;
    if r.format != FORMAT || r.runtime.trim().is_empty() {
        return Err("unknown receipt format or missing runtime".into());
    }
    let mut hash = Sha256::new();
    hash.update(FORMAT.as_bytes());
    // Fixed role order and three fixed-length hashes make the encoding
    // unambiguous. The name and runtime fields are descriptive metadata.
    for (role, (name, bytes), file) in [
        ("source", source, &r.source),
        ("input", input, &r.input),
        ("output", output, &r.output),
    ] {
        if name.trim().is_empty() || name != file.name {
            return Err(format!("{role} name mismatch"));
        }
        let digest = Sha256::digest(bytes);
        if format!("{digest:x}") != file.sha256 {
            return Err(format!("{role} SHA-256 mismatch"));
        }
        hash.update(digest);
    }
    let value = validate(json("input", input.1)?, json("output", output.1)?)?;
    Ok(Checked {
        record: format!("{}:{:x}", FORMAT, hash.finalize()),
        receipt: r,
        value,
    })
}
