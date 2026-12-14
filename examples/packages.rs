//! Can all four delegations let a text pass? See experiments/020-packages.
//! A refusal and a commitment to accept everything else are separate readings.
use factgraph::support::{Graph, Status};
use serde::Serialize;
use serde_json::{Value, json};

const NO: [&str; 8] = [
    "Peer", "Late", "Mandate", "Early", "Scrutiny", "Ban", "Note", "Summary",
];
const YES: [&str; 4] = [
    "Arden’s promise",
    "Breva’s promise",
    "Corva’s promise",
    "Dalen’s promise",
];
const REQUIRED: &str = "The chair requires a nonempty text";
const PASS: &str = "Some admissible draft can pass without a vote";
const BLOCK: &str = "Every draft is inadmissible or meets a refusal";

#[derive(Serialize)]
struct Draft {
    audit: &'static str,
    summary: bool,
    joint: bool,
    peer: bool,
    deadline: Option<u8>,
}

impl Draft {
    fn empty(&self) -> bool {
        self.audit == "omitted"
            && !self.summary
            && !self.joint
            && !self.peer
            && self.deadline.is_none()
    }

    fn refusals(&self, notes: bool) -> Vec<&'static str> {
        let triggered = [
            self.peer && !self.joint,
            self.deadline == Some(60),
            self.audit == "mandated",
            self.deadline == Some(30),
            self.audit != "mandated" && !(self.summary && self.peer),
            self.audit == "prohibited",
            self.joint && !notes,
            self.summary && !self.peer,
        ];
        NO.into_iter()
            .zip(triggered)
            .filter_map(|(name, hit)| hit.then_some(name))
            .collect()
    }
}

fn drafts() -> Vec<Draft> {
    let mut menu = Vec::new();
    for audit in ["omitted", "mandated", "prohibited"] {
        // Joint review always has a quarterly summary to refer to.
        for (summary, joint) in [(false, false), (true, false), (true, true)] {
            for peer in [false, true] {
                for deadline in [None, Some(30), Some(60)] {
                    menu.push(Draft {
                        audit,
                        summary,
                        joint,
                        peer,
                        deadline,
                    });
                }
            }
        }
    }
    menu
}

fn graph(menu: &[Draft], notes: bool, blank: bool) -> Result<Graph, String> {
    let mut g = Graph::new();
    for name in NO.into_iter().chain(YES) {
        g.assume(name)?;
    }
    g.observe(REQUIRED, 1.)?;
    if blank {
        g.retract(REQUIRED)?;
    }
    g.claim(PASS)?;
    g.claim(BLOCK)?;
    g.oppose("Possible and impossible", PASS, BLOCK)?;
    let mut exclusions = vec![];
    for (i, text) in menu.iter().enumerate() {
        let excluded = format!("Draft {} is out", i + 1);
        let admitted = format!("Draft {} can pass", i + 1);
        g.claim(&excluded)?;
        g.claim(&admitted)?;
        g.oppose(&format!("Draft {} disputed", i + 1), &admitted, &excluded)?;
        g.support(PASS, &[&admitted])?;
        if text.empty() {
            g.support(&excluded, &[REQUIRED])?;
        }
        let refusals = text.refusals(notes);
        if refusals.is_empty() {
            // No all-omitted text in this problem meets Corva's condition.
            // Evaluate the four "if" commitments against the actual terms,
            // never against the subset of refusals the reader still has.
            assert!(!text.empty());
            g.support(&admitted, &YES)?;
        }
        for reason in refusals {
            g.support(&excluded, &[reason])?;
        }
        exclusions.push(excluded);
    }
    g.support(
        BLOCK,
        &exclusions.iter().map(String::as_str).collect::<Vec<_>>(),
    )?;
    Ok(g)
}

#[derive(Serialize)]
struct Answer {
    blank: bool,
    full: Status,
    refusals_only: Status,
    without_scrutiny: Status,
    without_corva_record: Status,
    pass_premises: Vec<Vec<String>>,
    block_premises: Vec<Vec<String>>,
}

fn answer(g: &Graph, blank: bool, all: &[&str]) -> Result<Answer, String> {
    let report = g.missing(&[], PASS, all)?;
    // Each route includes any fixed chair ruling alongside the
    // assumptions. An addition alone would omit fixed observations.
    let paths =
        |s: factgraph::support::Side| s.additions.into_iter().flat_map(|a| a.routes).collect();
    let rest: Vec<_> = all.iter().copied().filter(|&r| r != "Scrutiny").collect();
    let no_corva: Vec<_> = rest.iter().copied().filter(|&r| r != YES[2]).collect();
    Ok(Answer {
        blank,
        full: g.check(all, PASS)?.status,
        refusals_only: g.check(&NO, PASS)?.status,
        without_scrutiny: g.check(&rest, PASS)?.status,
        without_corva_record: g.check(&no_corva, PASS)?.status,
        pass_premises: paths(report.support),
        block_premises: paths(report.opposite.unwrap()),
    })
}

fn run(menu: &[Draft], notes: bool, print: bool) -> Result<Value, String> {
    let all: Vec<_> = NO.into_iter().chain(YES).collect();
    let permissive = graph(menu, notes, true)?;
    let strict = graph(menu, notes, false)?;
    let cases = [
        answer(&permissive, true, &all)?,
        answer(&strict, false, &all)?,
    ];
    let diff = permissive.withdrawal_diff(&strict, &all, PASS, &all)?;
    if print {
        println!(
            "Reservations {}",
            if notes { "allowed" } else { "unavailable" }
        );
        for t in menu.iter().filter(|t| t.refusals(notes).is_empty()) {
            println!("  Surviving draft    {}", json!(t));
        }
        for case in &cases {
            let size = menu.len() - usize::from(!case.blank);
            println!(
                "  {size} drafts    {:?}    With refusals alone    {:?}",
                case.full, case.refusals_only
            );
            for path in case.pass_premises.iter().chain(&case.block_premises) {
                println!("    {}", path.join(" + "));
            }
            println!(
                "    Without Corva’s record    {:?}",
                case.without_corva_record
            );
        }
        for case in &diff.differences {
            println!(
                "  Withdraw {} and keep {}",
                case.without.join(", "),
                case.keep.join(", ")
            );
            println!(
                "  Blank allowed    {:?}    Blank excluded    {:?}",
                case.before, case.after
            );
        }
    }
    let refusals = menu.iter().map(|d| d.refusals(notes)).collect::<Vec<_>>();
    Ok(json!({"notes":notes,"refusals":refusals,"cases":cases,"change":diff}))
}

fn main() -> Result<(), String> {
    let as_json = std::env::args().any(|arg| arg == "--json");
    let menu = drafts();
    let cases = [run(&menu, true, !as_json)?, run(&menu, false, !as_json)?];
    if as_json {
        println!("{}", json!({"menu":menu,"cases":cases}));
    }
    Ok(())
}

#[test]
fn every_subset_of_the_eight_refusals_and_four_promises() {
    // Check the two graph versions directly. The four conditions and
    // the seven plus the ruling are the predictions in Packages.lean.
    use Status::{Open, Refuted, Supported};
    let menu = drafts();
    let all: Vec<_> = NO.into_iter().chain(YES).collect();
    for notes in [true, false] {
        let permissive = graph(&menu, notes, true).unwrap();
        let strict = graph(&menu, notes, false).unwrap();
        let mut changed = 0;
        for mask in 0..1 << all.len() {
            let view: Vec<_> = all
                .iter()
                .enumerate()
                .filter_map(|(i, &name)| (mask & (1 << i) != 0).then_some(name))
                .collect();
            let holds = |names: &[&str]| names.iter().all(|s| view.contains(s));
            let four = holds(&["Peer", "Mandate", "Scrutiny", "Note"]);
            let seven = holds(&["Peer", "Late", "Mandate", "Early", "Ban", "Note", "Summary"]);
            let before = permissive.check(&view, PASS).unwrap().status;
            let after = strict.check(&view, PASS).unwrap().status;
            let verdict = |blocked| match (notes, holds(&YES), blocked) {
                (true, true, _) => Supported,
                (false, _, true) => Refuted,
                _ => Open,
            };
            assert_eq!(before, verdict(four), "{view:?}");
            assert_eq!(after, verdict(four || seven), "{view:?}");
            if before != after {
                changed += 1;
                assert!(seven && !view.contains(&"Scrutiny"));
            }
        }
        assert_eq!(changed, if notes { 0 } else { 16 });
    }
}
