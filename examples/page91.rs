//! Re-run the page 91 investigation without evaluating an absolute logarithm.
#[path = "../experiments/012-logarithms/page.rs"]
mod page;

use factgraph::support::{Graph, Status};
use page::{CLAIMS, EVIDENCE, SOURCE, TASK, VIEWS};
use std::io::{self, Write};

fn report(g: &Graph, view: usize, label: &str) -> Result<(), String> {
    let s = g.snapshot(VIEWS[view])?;
    output(&format!("\n{label}\n"))?;
    for name in CLAIMS {
        let r = s.claim(name);
        let count = r.support.len();
        let noun = if count == 1 { "route" } else { "routes" };
        output(&format!("{:?}  {name} ({count} {noun})\n", r.status))?;
    }
    output(&format!("{:?}  {TASK}\n", s.claim(TASK).status))?;
    assert_eq!(s.claim(SOURCE).status, Status::Open);
    Ok(())
}

fn output(payload: &str) -> Result<(), String> {
    // A reader may stop a large JSON export early, e.g. through head.
    match io::stdout().lock().write_all(payload.as_bytes()) {
        Ok(()) => Ok(()),
        Err(e) if e.kind() == io::ErrorKind::BrokenPipe => Ok(()),
        Err(e) => Err(e.to_string()),
    }
}

fn main() -> Result<(), String> {
    match std::env::args().nth(1).as_deref() {
        Some("--css") => {
            return output(&page::stylesheet()?);
        }
        Some("--json") => {
            return output(&format!("{}\n", page::exhibit()?));
        }
        Some("--reasons") => {
            let all = page::graph(&page::read())?.compare(&VIEWS)?;
            return output(&format!(
                "{}\n",
                serde_json::to_string_pretty(&all).map_err(|e| e.to_string())?
            ));
        }
        Some(s) => return Err(format!("unexpected option {s}")),
        None => {}
    }
    let mut g = page::graph(&page::read())?;
    output(
        "Page 91. Only the selected readings and the bounds on their differences enter this check.\n",
    )?;
    report(&g, 0, "No limit on errors")?;
    report(
        &g,
        1,
        "At most one bad entry, counting a digit and its mark together",
    )?;
    g.retract(EVIDENCE[5])?;
    report(&g, 1, "The dot at 52931 becomes unreadable")?;
    g.retract(EVIDENCE[0])?;
    report(&g, 1, "We also lose 52922")?;
    g.restore(EVIDENCE[0])?;
    g.retract(EVIDENCE[6])?;
    report(
        &g,
        1,
        "Both marks are missing, but all five numbers are legible",
    )?;
    g.restore(EVIDENCE[5])?;
    g.restore(EVIDENCE[6])?;
    report(&g, 2, "All readings, allowing two bad entries")?;
    output(&format!("\nOpen in every view: {SOURCE}\n"))
}
