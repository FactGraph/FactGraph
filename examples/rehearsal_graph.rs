//! Runs a small text description of a support graph against the engine.
//! Written for the handoff rehearsal. It changes nothing in the engine.
//!
//!     cargo run -q --example rehearsal_graph -- FILE [--without "leaf name"]...
//!     cargo run -q --example rehearsal_graph -- FILE [--without "leaf name"]... --missing TARGET [--allow "leaf name"]... [--json]
//!
//!     cargo run -q --example rehearsal_graph -- FILE --compare NEXT TARGET [--grant NAME]... [--vary NAME]... [--json]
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
//! In ordinary mode with no `--without` it prints every claim, task and conflict with its
//! status and its supports. Each `--without` withdraws one observation or
//! declines one assumption. The program then prints the second reading and
//! what changed between the two.
//!
//! With `--missing TARGET`, it applies every `--without` first and then runs
//! read-only `Graph::missing` on TARGET with the listed `--allow` leaves
//! (preserving order). Pass `--json` to emit the serialized `Missing` struct.
//!
//! In comparison mode the reader vouches for matching names. Grant only
//! assumptions given by `--grant`. Start with all observations and see
//! whether withdrawing any subset of the `--vary` leaves can produce a
//! different claim status. Other leaves stay fixed in their own file.
use factgraph::support::{Graph, Kind, Missing, Side, Snapshot, trace};
use std::collections::BTreeMap;

struct Document {
    graph: Graph,
    kinds: BTreeMap<String, Kind>,
    assumptions: Vec<String>,
}

fn compare_files(old: &str, mut args: impl Iterator<Item = String>) -> Result<(), String> {
    let next = args.next().ok_or("--compare needs a second file")?;
    let target = args
        .next()
        .ok_or("--compare needs a claim after the file")?;
    let mut granted = vec![];
    let mut vary = vec![];
    let mut as_json = false;
    while let Some(flag) = args.next() {
        match flag.as_str() {
            "--grant" => granted.push(args.next().ok_or("--grant needs an assumption")?),
            "--vary" => vary.push(args.next().ok_or("--vary needs a leaf")?),
            "--json" => as_json = true,
            _ => return Err(format!("unexpected argument to --compare: {flag}")),
        }
    }

    let before = load(old)?;
    let after = load(&next)?;
    let result = before.graph.withdrawal_diff(
        &after.graph,
        &granted.iter().map(String::as_str).collect::<Vec<_>>(),
        &target,
        &vary.iter().map(String::as_str).collect::<Vec<_>>(),
    )?;
    if as_json {
        println!(
            "{}",
            serde_json::to_string_pretty(&result).map_err(|e| e.to_string())?
        );
        return Ok(());
    }
    println!("Comparing {old} with {next}");
    println!("Claim: {target}");
    println!("Granted: {}", some(&result.view));
    println!("Can withdraw: {}", some(&result.withdrawable));
    for (label, leaves) in [
        ("Before", result.fixed_before),
        ("After", result.fixed_after),
    ] {
        for f in leaves {
            let state = if f.r#in { "in" } else { "out" };
            println!("  {label} holds fixed [{:?} {state}] {}", f.kind, f.name);
        }
    }
    println!("Initially {:?} / {:?}", result.before, result.after);
    if result.differences.is_empty() {
        println!("Both versions give the same status under every listed withdrawal combination.");
    }
    for c in result.differences {
        println!("\nWithdraw: {}", some(&c.without));
        println!("Keep: {}", some(&c.keep));
        println!(
            "Also needed from the fixed premises: {}",
            some(&c.fixed_witness)
        );
        println!("  Support survives only in {:?} for {}", c.survives, c.side);
        println!(
            "  With just those withdrawals: {:?} / {:?}",
            c.before, c.after
        );
    }
    Ok(())
}

fn load(file: &str) -> Result<Document, String> {
    let text = std::fs::read_to_string(file).map_err(|e| format!("{file}: {e}"))?;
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
    Ok(Document {
        graph: g,
        kinds,
        assumptions,
    })
}

fn main() -> Result<(), String> {
    let mut args = std::env::args().skip(1);
    let file = args.next().ok_or(
        "usage: rehearsal_graph FILE [--without NAME]... [--missing TARGET [--allow NAME]... [--json]]\n       rehearsal_graph FILE --compare NEXT TARGET [--grant NAME]... [--vary NAME]... [--json]",
    )?;
    let mut args = args.peekable();
    if args.next_if(|flag| flag == "--compare").is_some() {
        return compare_files(&file, args);
    }
    let mut without = vec![];
    let mut missing_target: Option<String> = None;
    let mut allowed = vec![];
    let mut as_json = false;
    while let Some(flag) = args.next() {
        match flag.as_str() {
            "--without" => {
                without.push(args.next().ok_or("--without needs a name")?);
            }
            "--missing" => {
                if missing_target.is_some() {
                    return Err("--missing can be given only once".into());
                }
                missing_target = Some(args.next().ok_or("--missing needs a target claim")?);
            }
            "--allow" => {
                allowed.push(args.next().ok_or("--allow needs a leaf name")?);
            }
            "--json" => {
                as_json = true;
            }
            _ => return Err(format!("unknown argument: {flag}")),
        }
    }
    if missing_target.is_none() {
        if !allowed.is_empty() {
            return Err("--allow requires --missing".into());
        }
        if as_json {
            return Err("--json requires --missing".into());
        }
    }
    let Document {
        graph: mut g,
        kinds,
        assumptions,
    } = load(&file)?;
    let all = assumptions.iter().map(String::as_str).collect::<Vec<_>>();
    // Traces and missing premises use the same view. Only a trace needs a snapshot
    // before withdrawing the leaves.
    let apply_withdrawals = |g: &mut Graph| -> Result<_, String> {
        let mut view = all.clone();
        for name in &without {
            match kinds.get(name) {
                Some(Kind::Assumption) => view.retain(|a| a != name),
                Some(_) => g.retract(name)?,
                None => return Err(format!("no observation or assumption named: {name}")),
            }
        }
        Ok(view)
    };
    if let Some(target) = missing_target {
        let view = apply_withdrawals(&mut g)?;
        let allow_refs = allowed.iter().map(String::as_str).collect::<Vec<_>>();
        let m = g.missing(&view, &target, &allow_refs)?;
        if as_json {
            let out = serde_json::to_string_pretty(&m).map_err(|e| e.to_string())?;
            println!("{out}");
        } else {
            print_missing(&m);
        }
        return Ok(());
    }
    let before = g.snapshot(&all)?;
    if without.is_empty() {
        print(&before);
        return Ok(());
    }
    let view = apply_withdrawals(&mut g)?;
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

fn print_missing(m: &Missing) {
    println!("Target: [{:?}] {}", m.status, m.target);
    println!("View: {}", some(&m.view));
    println!("Allowed: {}", some(&m.allowed));
    println!(
        "Note: each addition names premises that would give support if they stood; it predicts no untaken reading."
    );
    print_side("Support", &m.support);
    match &m.opposite {
        Some(opp) => print_side("Opposite", opp),
        None => println!("\nOpposite: none declared"),
    }
}

fn print_side(label: &str, side: &Side) {
    println!(
        "\n{label}: {} (holds={}, declared={}, contradictory={})",
        side.name, side.holds, side.declared, side.contradictory
    );
    if side.additions.is_empty() {
        println!("  additions: none");
        return;
    }
    for (i, add) in side.additions.iter().enumerate() {
        println!(
            "  {}. [->{:?}] obs: {} | asm: {} | avoids_contested_steps={}",
            i + 1,
            add.status,
            some(&add.observations),
            some(&add.assumptions),
            add.avoids_contested_steps
        );
        for route in &add.routes {
            println!("      route: {}", route.join(" + "));
        }
        for conflict in &add.conflicts {
            println!("      conflict: {}", conflict.join(" + "));
        }
        if !add.disputed.is_empty() {
            println!("      disputed: {}", add.disputed.join("; "));
        }
    }
}
