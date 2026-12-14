//! Three reports, one witness, one gate log and two clocks.
//! `cargo run --example witness` prints the traces as JSON.
use factgraph::support::{INDEPENDENT, LOCAL, RELIABLE, UTC, depot, trace};
use serde_json::json;

fn main() -> Result<(), String> {
    let mut g = depot();
    let nodes = g.catalogue();
    let local = g.snapshot(&[LOCAL, INDEPENDENT])?;
    let utc = g.snapshot(&[UTC, INDEPENDENT])?;
    g.retract(RELIABLE)?;
    let action = "stop relying on the guard's account";
    let out = json!({
        "nodes": nodes,
        "views": trace("read the gate clock as UTC, not local time", local.clone(), utc.clone()),
        "retraction": {
            "local": trace(action, local, g.snapshot(&[LOCAL, INDEPENDENT])?),
            "utc": trace(action, utc, g.snapshot(&[UTC, INDEPENDENT])?),
        },
    });
    println!("{}", serde_json::to_string_pretty(&out).unwrap());
    Ok(())
}
