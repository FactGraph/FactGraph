//! Runs a small text description of a support graph against the engine.
//! Written for the handoff rehearsal. It changes nothing in the engine.
//!
//!     cargo run -q --example rehearsal_graph -- FILE [--without "leaf name"]... [--reading-json]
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
//!     without     | <name>          set aside one earlier observation or assumption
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
//! The starting view already includes every `without` in the file.
//! With `--reading-json`, print only the final reading, including opposites.
//! With `--missing TARGET`, it applies every `--without` first and then runs
//! read-only `Graph::missing` on TARGET with the listed `--allow` leaves
//! (preserving order). Pass `--json` to emit the serialized `Missing` struct.
//!
//! In comparison mode the reader vouches for matching names. Grant only
//! assumptions given by `--grant`. Start with all observations and see
//! whether withdrawing any subset of the `--vary` leaves can produce a
//! different claim status. Other leaves stay fixed in their own file.
use factgraph::document::Document;
use factgraph::support::{Missing, Side, Snapshot, trace};
use std::collections::BTreeMap;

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
    before.check_comparison(&granted)?;
    after.check_comparison(&granted)?;
    let result = before.graph().withdrawal_diff(
        after.graph(),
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
    Document::parse(&text).map_err(|e| format!("{file}:{e}"))
}

fn main() -> Result<(), String> {
    let mut args = std::env::args().skip(1);
    let file = args.next().ok_or(
        "usage: rehearsal_graph FILE [--without NAME]... [--reading-json | --missing TARGET [--allow NAME]... [--json]]\n       rehearsal_graph FILE --compare NEXT TARGET [--grant NAME]... [--vary NAME]... [--json]",
    )?;
    let mut args = args.peekable();
    if args.next_if(|flag| flag == "--compare").is_some() {
        return compare_files(&file, args);
    }
    let mut without = vec![];
    let mut missing_target: Option<String> = None;
    let mut allowed = vec![];
    let mut reading_json = false;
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
            "--reading-json" => reading_json = true,
            "--json" => {
                as_json = true;
            }
            _ => return Err(format!("unknown argument: {flag}")),
        }
    }
    if missing_target.is_none() && !allowed.is_empty() {
        return Err("--allow requires --missing".into());
    }
    if as_json && missing_target.is_none() {
        return Err(
            "--json requires --missing here. For the full reading use --reading-json".into(),
        );
    }
    if reading_json && missing_target.is_some() {
        return Err("choose either --reading-json or --missing".into());
    }
    let mut doc = load(&file)?;
    if !reading_json && missing_target.is_none() && !doc.withdrawals().is_empty() {
        println!("Set aside in the file: {}", doc.withdrawals().join("; "));
    }
    let before = if missing_target.is_none() && !reading_json && !without.is_empty() {
        Some(doc.reading()?.snapshot)
    } else {
        None
    };
    for name in &without {
        if doc.withdrawals().contains(name) {
            eprintln!("Already set aside: {name}");
        }
        doc.withdraw(name)?;
    }
    if let Some(target) = missing_target {
        let allow_refs = allowed.iter().map(String::as_str).collect::<Vec<_>>();
        let m = doc.graph().missing(&doc.view(), &target, &allow_refs)?;
        if as_json {
            let out = serde_json::to_string_pretty(&m).map_err(|e| e.to_string())?;
            println!("{out}");
        } else {
            print_missing(&m);
        }
        return Ok(());
    }
    let reading = doc.reading()?;
    if reading_json {
        println!(
            "{}",
            serde_json::to_string_pretty(&reading).map_err(|e| e.to_string())?
        );
        return Ok(());
    }
    let after = reading.snapshot;
    let Some(before) = before else {
        print(&after);
        return Ok(());
    };
    println!("Before");
    print(&before);
    println!("\nWithout: {}", without.join("; "));
    print(&after);
    let t = trace("without", before, after);
    println!("\nChanged: {}", some(&t.changed));
    println!("Checks reopened: {}", some(&t.reopened));
    let names = doc
        .graph()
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
