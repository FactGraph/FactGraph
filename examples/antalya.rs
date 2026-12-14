//! Which statements about an ocean proposal can we carry forward?
//!
//! A leaf stands for our reading of one source, listed in
//! experiments/018-antalya. Withdrawing a source drops all its uses.
//! The graph doesn't parse documents or decide what a speaker meant.
use factgraph::support::{Graph, Missing, Snapshot};
use serde::{Deserialize, Serialize};
use std::collections::BTreeMap;

#[derive(Deserialize)]
struct Draft {
    ocean: BTreeMap<u16, u16>,
    paragraphs: BTreeMap<u16, Paragraph>,
}

#[derive(Deserialize)]
struct Paragraph {
    topic: String,
}

impl Draft {
    fn pair(&self) -> Option<(&str, &str)> {
        Some((
            self.paragraphs.get(&74)?.topic.as_str(),
            self.paragraphs.get(&75)?.topic.as_str(),
        ))
    }
}

fn drafts() -> Result<BTreeMap<String, Draft>, String> {
    serde_json::from_str(include_str!("../experiments/018-antalya/drafts.json"))
        .map_err(|e| e.to_string())
}

const SOURCES: [(&str, &str); 13] = [
    ("glasgow", "Glasgow, 1/CP.26 paragraph 61"),
    ("sharm", "Sharm el-Sheikh, 1/CP.27 paragraph 49"),
    (
        "cop",
        "Convention proposal L.14, paragraph 9 and footnote 2",
    ),
    ("dawn", "Paris Agreement draft marked 2:00, 22 November"),
    ("cma", "Paris Agreement proposal L.25, 22 November"),
    ("un", "UN Climate Change, 23 November"),
    ("consultation", "Earth Negotiations Bulletin 907, page 2"),
    ("enb", "Earth Negotiations Bulletin 912, pages 4 and 5"),
    ("fiji", "Fijivillage, 23 November"),
    ("ditoka", "The Fiji Times interview with Sakiasi Ditoka"),
    ("seafood", "SeafoodSource, 2 December"),
    ("michael", "Sivendra Michael, 3 December"),
    ("chair", "SBSTA Chair's message circulated 10 December"),
];

const MATCH: &str = "Read the reference in L.14 as pointing to L.25";
const EVENT: &str = "Rely on the Bulletin for the interventions and result";
const NEWS: &str = "Rely on the UN announcement for the result";
const WITNESS: &str = "Rely on Michael for the request Fiji made";
const LITERAL: &str = "Read submission in SeafoodSource as the separate proposal";
const SHORT: &str = "Read submission as shorthand for the underlying provisions";
const INDEX: &str = "Accept the paragraph readings and counts in drafts.json";
const BASE: [&str; 5] = [MATCH, EVENT, NEWS, WITNESS, INDEX];

// Hypothetical premises. None stands in the published record below.
const TRUST: &str = "Trust the later article about reactions to the separate proposal";
const EVERY: &str = "The account covers every delegation and refers to that exact text";
const CREDIBLE: &str = "Trust the delegation's account of what it would have done";
const SPOKEN: &str = "Every delegation that would block adoption would have spoken up";
const CHANCE: &str = "Every delegation had a chance to object to the exact separate text";
const COMPLETE: &str = "A complete record of responses to the separate text shows no objection";
const OBJECTED: &str = "A record shows a delegation objected to the separate proposal";
const BLOCK: &str = "A delegation says it would have blocked that exact separate text";
const EXTRA: [&str; 8] = [
    TRUST, EVERY, SPOKEN, CHANCE, COMPLETE, OBJECTED, BLOCK, CREDIBLE,
];

const ANNUAL: &str = "Glasgow invited the chair to hold an annual dialogue";
const BEFORE: &str = "Both the annual invitation and selection rule predate the Pact";
const NAMED: &str = "The chair announced the selection for 2027 and 2028";
const PLAN: &str = "L.25 proposes an ocean plan and a synthesis report";
const REUSED: &str = "In both Paris texts 74 and 75 describe the plan and report";
const SWAP: &str = "Using 74 and 75 in the 2:00 text loses the plan and report";
const TIE: &str = "Counting ocean mentions per matching paragraph gives the same sequence";
const NOTES: &str = "The Convention draft points to the plan and report in L.25";
const ADOPT: &str = "The Parties adopted the cover package";
const FELL: &str = "The cover package failed";
const REQUEST: &str = "Fiji sought a separate ocean decision";
const SHARED: &str = "Fiji and the LLDC group each backed the idea of a separate ocean decision";
const BLANKET: &str = "No opponent of the Pact spoke up for an ocean dialogue";
const EXCEPTION: &str = "The Marshall Islands called for an ocean dialogue and opposed the Pact";
const EARLY: &str = "On 14 November there was opposition to ocean language, the Bulletin reports";
const TEN: &str = "The Fiji Times says Ditoka described ten ocean paragraphs as agreed";
const DENIED: &str = "SeafoodSource describes the request as denied";
const RULING: &str = "The chair formally ruled against Fiji's separate request";
const ORIGINAL: &str = "Fijivillage says Tabuya described the provisions as uncontested";
const MOVED: &str = "The later account shifts the absence of objections to the separate submission";
const SAME: &str = "Both accounts refer to the underlying provisions";
const QUIET: &str = "No delegation voiced an objection to Fiji's separate proposal";
const HEARD: &str = "A delegation voiced an objection to Fiji's separate proposal";
const WILLING: &str = "Every delegation would have let that separate text pass";
const VETO: &str = "Some delegation would have blocked that separate text";
const IDENTIFY: &str =
    "Fiji's proposal reproduced all ten L.25 paragraphs containing ocean in full";

fn dossier() -> Result<Graph, String> {
    let drafts = drafts()?;
    build(&drafts["dawn"], &drafts["cma"])
}

fn build(dawn: &Draft, cma: &Draft) -> Result<Graph, String> {
    let mut g = Graph::new();
    for (key, _) in SOURCES {
        g.observe(key, 1.)?;
    }
    for premise in [CHANCE, COMPLETE, OBJECTED, BLOCK] {
        g.observe(premise, 1.)?;
        g.retract(premise)?;
    }
    for a in BASE
        .into_iter()
        .chain([LITERAL, SHORT, TRUST, EVERY, SPOKEN, CREDIBLE])
    {
        g.assume(a)?;
    }
    g.conflict("Choose one reading of submission", &[LITERAL, SHORT])?;
    for name in [
        ANNUAL, BEFORE, NAMED, PLAN, NOTES, ADOPT, FELL, REQUEST, SHARED, BLANKET, EXCEPTION, TEN,
        ORIGINAL, MOVED, SAME, QUIET, HEARD, WILLING, VETO, IDENTIFY, REUSED, SWAP, TIE, EARLY,
        DENIED, RULING,
    ] {
        g.claim(name)?;
    }
    for (a, b) in [
        (ADOPT, FELL),
        (REUSED, SWAP),
        (BLANKET, EXCEPTION),
        (MOVED, SAME),
        (QUIET, HEARD),
        (WILLING, VETO),
    ] {
        g.oppose(&format!("Conflicting answers about {a}"), a, b)?;
    }

    g.support(ANNUAL, &["glasgow"])?;
    g.support(BEFORE, &[ANNUAL, "sharm"])?;
    g.support(NAMED, &["chair"])?;
    // Both Paris texts are observations. Equality of counts is a
    // different test from equality of the paragraph references.
    if !dawn.ocean.is_empty() && dawn.ocean.values().eq(cma.ocean.values()) {
        g.support(TIE, &["dawn", "cma", INDEX])?;
    }
    if cma.pair() == Some(("plan", "report")) {
        g.support(PLAN, &["cma", INDEX])?;
        // "cop" represents our reading of paragraph 9 and its footnote.
        // The PDF replay in versions.py checks the cue at this location.
        g.support(NOTES, &[PLAN, "cop", MATCH])?;
        match dawn.pair() {
            Some(("plan", "report")) => g.support(REUSED, &[PLAN, "dawn"])?,
            Some(("trade", "trade")) => g.support(SWAP, &[PLAN, "dawn"])?,
            _ => {} // An unread or unrecognised subject gives neither answer.
        }
    }
    g.support(FELL, &["un", NEWS])?;
    g.support(FELL, &["enb", EVENT])?;
    g.support(REQUEST, &["enb", EVENT])?;
    g.support(REQUEST, &["michael", WITNESS])?;
    // The Bulletin reports both interventions, but it is one source.
    g.support(SHARED, &[REQUEST, "enb", EVENT])?;
    g.support(EXCEPTION, &["enb", EVENT])?;
    g.support(EARLY, &["consultation"])?;
    g.support(DENIED, &["seafood"])?;
    g.support(TEN, &["ditoka"])?;
    g.support(ORIGINAL, &["fiji"])?;
    g.support(MOVED, &[ORIGINAL, "seafood", LITERAL])?;
    g.support(SAME, &[ORIGINAL, "seafood", SHORT])?;

    // A reader might trust the later account. The citation supplies no
    // second witness to how the separate request was received.
    g.support(QUIET, &["seafood", LITERAL, TRUST, EVERY])?;
    g.support(QUIET, &[COMPLETE])?;
    g.support(HEARD, &[OBJECTED])?;
    g.support(WILLING, &[QUIET, CHANCE, SPOKEN])?;
    g.support(VETO, &[BLOCK, CREDIBLE])?;
    // Neither RULING nor IDENTIFY has a route. The reported outcome
    // cannot supply a ruling, and a word count cannot supply the text.
    Ok(g)
}

#[derive(Serialize)]
struct Reading {
    record: Snapshot,
    hypothetical: Missing,
}

fn read(g: &Graph, interpretation: &str) -> Result<Reading, String> {
    let view = [BASE.as_slice(), &[interpretation]].concat();
    Ok(Reading {
        record: g.snapshot(&view)?,
        hypothetical: g.missing(&view, WILLING, &EXTRA)?,
    })
}

fn main() -> Result<(), String> {
    let mut g = dossier()?;
    let mut args = std::env::args().skip(1);
    let mut json = false;
    while let Some(arg) = args.next() {
        match arg.as_str() {
            "--json" => json = true,
            "--without" => {
                let key = args.next().ok_or("--without needs a source name")?;
                if !SOURCES.iter().any(|(id, _)| key == *id) {
                    return Err(format!("unknown source: {key}"));
                }
                g.retract(&key)?;
            }
            _ => return Err(format!("unknown option: {arg}")),
        }
    }

    let literal = read(&g, LITERAL)?;
    let short = read(&g, SHORT)?;
    if json {
        println!(
            "{}",
            serde_json::to_string_pretty(&serde_json::json!({
                "sources": SOURCES, "literal": literal, "shorthand": short,
            }))
            .map_err(|e| e.to_string())?
        );
        return Ok(());
    }
    println!("Two readings of the word submission in the later article.\n");
    println!("{:12} {:12} Claim", "Literal", "Shorthand");
    for claim in [
        ANNUAL, BEFORE, NAMED, PLAN, NOTES, TIE, REUSED, ADOPT, REQUEST, SHARED, BLANKET, TEN,
        ORIGINAL, MOVED, QUIET, WILLING, IDENTIFY, EARLY, DENIED, RULING,
    ] {
        println!(
            "{:12} {:12} {claim}",
            format!("{:?}", literal.record.claim(claim).status),
            format!("{:?}", short.record.claim(claim).status)
        );
    }
    println!("\nWhat would support this claim under the literal reading?\n{WILLING}");
    println!("These additions are hypothetical. None is granted.");
    for (i, a) in literal.hypothetical.support.additions.iter().enumerate() {
        println!("Route {}", i + 1);
        for item in a.observations.iter().chain(&a.assumptions) {
            println!("  {item}");
        }
    }
    println!("\nTo refute it in this model, we would need both of these.");
    let contrary = literal
        .hypothetical
        .opposite
        .as_ref()
        .and_then(|side| side.additions.first())
        .ok_or("expected a way to refute the claim")?;
    for item in contrary.observations.iter().chain(&contrary.assumptions) {
        println!("  {item}");
    }
    println!(
        "Use --json for both readings and their premises. Use --without NAME to omit a source."
    );
    for (key, name) in SOURCES {
        println!("  {key:9} {name}");
    }
    Ok(())
}

#[cfg(test)]
#[path = "../experiments/018-antalya/checks.rs"]
mod checks;
