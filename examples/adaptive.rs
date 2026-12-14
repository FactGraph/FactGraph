//! Two ways to pass on a choice using the same seven lines of an import log.
//! See experiments/028-adaptive for the arithmetic behind each group.

use factgraph::decisions::{Decisions, Strategy, check};
use factgraph::questions::about;
use factgraph::support::Graph;
use serde::Deserialize;
use serde_json::{Value, json};

#[derive(Deserialize)]
struct Groups {
    lines: Vec<usize>,
    common: Vec<(String, String)>,
    shortcut: Vec<(String, String)>,
    exception: Vec<(String, String)>,
}

const FLAGS: [&str; 2] = ["1997bq", "2009dc"];

fn report(groups: &Groups, extra: &[(String, String)]) -> Decisions {
    let mut graph = Graph::new();
    let names: Vec<_> = groups.lines.iter().map(|line| line.to_string()).collect();
    for name in &names {
        let old = format!("original {name}");
        graph.claim(name).unwrap();
        graph.claim(&old).unwrap();
        graph
            .oppose(&format!("both entries for {name}"), name, &old)
            .unwrap();
    }
    for flag in FLAGS {
        graph.claim(flag).unwrap();
    }
    // A group gives just one guaranteed flag. Other flags stay open.
    // A '?' leaves both replies possible, independently of all others.
    let mut views = vec![];
    for (pattern, flag) in groups.common.iter().chain(extra) {
        assert!(FLAGS.contains(&flag.as_str()));
        graph.assume(pattern).unwrap();
        graph.support(flag, &[pattern]).unwrap();
        views.push([pattern.as_str()]);
        assert_eq!(pattern.len(), names.len());
        for (name, bit) in names.iter().zip(pattern.bytes()) {
            match bit {
                b'1' => graph.support(name, &[pattern]).unwrap(),
                b'0' => graph
                    .support(&format!("original {name}"), &[pattern])
                    .unwrap(),
                b'?' => (),
                _ => panic!("bad reply in {pattern}"),
            }
        }
    }
    let c = graph
        .compare(&views.iter().map(|s| s.as_slice()).collect::<Vec<_>>())
        .unwrap();
    let qs = names
        .iter()
        .map(|q| about(&c, q, Some(1)).unwrap())
        .collect::<Vec<_>>();
    check(&c, &FLAGS, &qs).unwrap()
}

// Export the whole tree in this small example. The planner itself needs
// only one next question per set of possible states.
fn tree<'a>(s: &Strategy<'a>, path: &mut Vec<(&'a str, &'static str)>) -> Value {
    let step = s.next(path).unwrap().unwrap();
    if let Some(name) = step.question {
        let [old, new] = ["no", "yes"].map(|answer| {
            path.push((name, answer));
            let branch = tree(s, path);
            path.pop();
            branch
        });
        json!({"line":name, "cost":step.remaining_cost, "no":old, "yes":new})
    } else {
        assert_eq!(step.choices.supported.len(), 1);
        json!({"flag":step.choices.supported[0]})
    }
}

fn run(groups: &Groups, rows: &[(String, String)]) -> Value {
    let d = report(groups, rows);
    let strategy = d.strategy().unwrap();
    json!({
        "report":d,
        "adaptive":strategy.worst_cost(),
        "fixed":strategy.fixed(),
        "tree": tree(&strategy, &mut vec![]),
    })
}

fn main() {
    let groups: Groups =
        serde_json::from_str(include_str!("../experiments/028-adaptive/groups.json")).unwrap();
    let with_exception = run(&groups, &groups.exception);
    let shortcut = run(&groups, &groups.shortcut);
    if std::env::args().nth(1).as_deref() == Some("--json") {
        println!(
            "{}",
            json!({"exception":with_exception,"shortcut":shortcut})
        );
        return;
    }
    for (name, run) in [
        ("Allow the exception", with_exception),
        ("Keep the shortcut", shortcut),
    ] {
        println!(
            "{name}. Fixed form {}. One at a time, at most {}.",
            run["fixed"]["cost"], run["adaptive"]
        );
        println!(
            "  First ask whether line {} was updated.",
            run["tree"]["line"].as_str().unwrap()
        );
    }
}
