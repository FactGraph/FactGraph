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

/// Ask about reusing the actual readings in this copy, never a prediction
/// that an unseen record will contain the value we would like to find.
fn ask(g: &Graph, view: usize, goal: usize) -> Result<(), String> {
    let result = g.missing(VIEWS[view], CLAIMS[goal], &EVIDENCE)?;
    output(&format!("\n{}\n", result.target))?;
    if result.support.holds {
        return output("Already supported.\n");
    }
    if result.support.additions.is_empty() {
        return output("No combination of the listed readings suffices under this error limit.\n");
    }
    output("Each line would restore support if the readings were confirmed.\n")?;
    for alternative in result.support.additions {
        output(&format!("  {}\n", alternative.observations.join(" and ")))?;
    }
    Ok(())
}

fn recovery() -> Result<(), String> {
    let mut g = page::graph(&page::read())?;
    output("At most one bad entry in five. Set aside 6362 and the dot under 7101.\n")?;
    g.retract(EVIDENCE[0])?;
    g.retract(EVIDENCE[5])?;
    ask(&g, 1, 3)?;
    output("\nNow the mark under 8003 is unreadable too.\n")?;
    g.retract(EVIDENCE[6])?;
    ask(&g, 1, 2)?;
    ask(&g, 1, 3)?;
    output("\nStart over and hide just the suspect entry, 8086.\n")?;
    for name in EVIDENCE {
        g.restore(name)?;
    }
    g.retract(EVIDENCE[3])?;
    ask(&g, 1, 2)?;
    ask(&g, 1, 3)?;
    output("\nAllow two bad entries instead.\n")?;
    ask(&g, 2, 3)
}

fn main() -> Result<(), String> {
    match std::env::args().nth(1).as_deref() {
        Some("--missing") => return recovery(),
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
