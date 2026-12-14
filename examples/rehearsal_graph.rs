//! Runs a small text description of a support graph against the engine.
//! Written for the handoff rehearsal. It changes nothing in the engine.
//!
//!     cargo run -q --example rehearsal_graph -- FILE [--without "leaf name"]...
//!
//! FILE holds one statement per line. Blank lines and lines that start with
//! `#` are skipped. Names are free text and must match exactly.
//!
//!     observation | <name>          a recorded fact, which can be withdrawn
//!     assumption  | <name>          a premise a reader may decline
//!     claim       | <name>
//!     task        | <name>          a check: closed while supported, else open
//!     support     | <claim or task> | <a> ; <b> ; ...   all of these together
//!     oppose      | <name> | <claim> | <claim>          two that exclude each other
//!     conflict    | <name> | <a> ; <b> ; ...
//!
//! Several `support` lines for one claim are alternatives.
//!
//! With no `--without` it prints every claim, task and conflict with its
//! status and its supports. Each `--without` withdraws one observation or
//! declines one assumption. The program then prints the second reading and
//! what changed between the two.
use factgraph::support::{Graph, Kind, Snapshot, trace};
use std::collections::BTreeMap;

fn main() -> Result<(), String> {
    let mut args = std::env::args().skip(1);
    let file = args
        .next()
        .ok_or("usage: rehearsal_graph FILE [--without NAME]...")?;
    let mut without = vec![];
    while let Some(flag) = args.next() {
        if flag != "--without" {
            return Err(format!("unknown argument: {flag}"));
        }
        without.push(args.next().ok_or("--without needs a name")?);
    }
    let text = std::fs::read_to_string(&file).map_err(|e| format!("{file}: {e}"))?;
    let mut g = Graph::new();
    let mut kinds = BTreeMap::new();
    let mut assumptions = vec![];
    for (n, line) in text.lines().enumerate() {
        let line = line.trim();
        if line.is_empty() || line.starts_with('#') {
            continue;
        }
        let parts = line.split('|').map(str::trim).collect::<Vec<_>>();
        fn list(s: &str) -> Vec<&str> {
            s.split(';').map(str::trim).collect()
        }
        let done = match parts[..] {
            ["observation", name] => {
                kinds.insert(name.to_string(), Kind::Observation);
                g.observe(name, 1.)
            }
            ["assumption", name] => {
                kinds.insert(name.to_string(), Kind::Assumption);
                assumptions.push(name.to_string());
                g.assume(name)
            }
            ["claim", name] => g.claim(name),
            ["task", name] => g.task(name),
            ["support", claim, from] => g.support(claim, &list(from)),
            ["oppose", name, a, b] => g.oppose(name, a, b),
            ["conflict", name, members] => g.conflict(name, &list(members)),
            _ => Err("not a statement".into()),
        };
        done.map_err(|e| format!("{file}:{}: {e}", n + 1))?;
    }
    let all = assumptions.iter().map(String::as_str).collect::<Vec<_>>();
    let before = g.snapshot(&all)?;
    if without.is_empty() {
        print(&before);
        return Ok(());
    }
    let mut view = all.clone();
    for name in &without {
        match kinds.get(name) {
            Some(Kind::Assumption) => view.retain(|a| a != name),
            Some(_) => g.retract(name)?,
            None => return Err(format!("no observation or assumption named: {name}")),
        }
    }
    let after = g.snapshot(&view)?;
    println!("Before");
    print(&before);
    println!("\nWithout: {}", without.join("; "));
    print(&after);
    let t = trace("without", before, after);
    println!("\nChanged: {}", some(&t.changed));
    println!("Checks reopened: {}", some(&t.reopened));
    let names = g
        .catalogue()
        .into_iter()
        .map(|e| (e.id, e.name))
        .collect::<BTreeMap<_, _>>();
    let name = |id: &String| names.get(id).unwrap_or(id).clone();
    let broken = t
        .broken
        .iter()
        .filter_map(|id| t.before.links.iter().find(|l| &l.id == id))
        .map(|l| {
            let from = l.from.iter().map(name).collect::<Vec<_>>();
            format!("{} <- {}", name(&l.to), from.join(" + "))
        })
        .collect::<Vec<_>>();
    println!(
        "Supports lost:{}",
        if broken.is_empty() { " none" } else { "" }
    );
    for line in broken {
        println!("  {line}");
    }
    Ok(())
}

fn some(names: &[String]) -> String {
    if names.is_empty() {
        "none".into()
    } else {
        names.join("; ")
    }
}

fn print(s: &Snapshot) {
    for c in s.claims.iter().chain(&s.conflicts) {
        println!("  [{:?}] {}", c.status, c.name);
        for support in &c.support {
            println!("      on: {}", support.join(" + "));
        }
    }
}
