//! The public practice case frozen in
//! experiments/006-handoffs/practice/cms-centres-v1.md. The counts were known
//! before this was written, so it exercises handoff and repair only.
use factgraph::support::{Graph, Snapshot, Status, trace};

const A: &str = "A markers measured";
const B: &str = "B markers measured";
const C: &str = "C markers measured";
const W: &str = "W: H(A) transfers to each other event in this file";
const OTHERS: &str = "inspect the other events individually";
const AGAIN: &str = "inspect A again";
const FITS: &str = "render A from the fitted paths";

/// Markers near a module centre, markers in all, fit endpoints near a centre,
/// endpoints in all. Kept outside the graph: a withheld measurement must not
/// show its value in a name or a link.
const COUNTS: [(&str, [u32; 4]); 3] = [
    (A, [1169, 2103, 0, 326]),
    (B, [0, 5996, 0, 998]),
    (C, [0, 5984, 0, 1046]),
];
/// H(event): strictly more than half the markers are near a centre.
fn h(measurement: &str) -> bool {
    let [near, all, ..] = COUNTS.iter().find(|c| c.0 == measurement).unwrap().1;
    2 * near > all
}
fn control(measurement: &str) -> String {
    format!("{} fit endpoints measured", &measurement[..1])
}

/// Take an event's measurement and its control back out of the view.
fn withhold(g: &mut Graph, measurement: &str) {
    g.retract(measurement).unwrap();
    g.retract(&control(measurement)).unwrap();
}

/// Hand over a measurement. Only now does the graph learn which way it points.
fn supply(g: &mut Graph, measurement: &str) {
    let event = &measurement[..1];
    let verdict = if h(measurement) {
        format!("H({event})")
    } else {
        format!("not H({event})")
    };
    g.restore(measurement).unwrap();
    g.restore(&control(measurement)).unwrap();
    g.support(&verdict, &[measurement]).unwrap();
}

/// B and C are in the graph from the start and withheld until supplied.
/// A withheld observation gives no support, the same as a retracted one.
/// Why something is missing is history, and stays outside the solver.
fn case() -> Graph {
    let mut g = Graph::new();
    let build = |g: &mut Graph| -> Result<(), String> {
        for (measurement, _) in COUNTS {
            g.observe(measurement, 1.)?;
            g.observe(&control(measurement), 1.)?;
        }
        g.assume(W)?;
        for claim in [
            "H(A)", "H(B)", "H(C)", "not H(B)", "not H(C)", "G", "not G", FITS,
        ] {
            g.claim(claim)?;
        }
        g.support("H(B)", &["H(A)", W])?;
        g.support("H(C)", &["H(A)", W])?;
        g.support("G", &["H(A)", "H(B)", "H(C)"])?;
        g.support("not G", &["not H(B)"])?;
        g.support("not G", &["not H(C)"])?;
        g.oppose("B was predicted and measured", "H(B)", "not H(B)")?;
        g.oppose("C was predicted and measured", "H(C)", "not H(C)")?;
        g.oppose("G meets a counterexample", "G", "not G")?;
        // The markers and the control together motivate a rendering choice.
        // They do not show that the fit is accurate.
        g.support(FITS, &[A, &control(A)])?;
        g.task(OTHERS)?;
        g.support(OTHERS, &["H(A)", W])?;
        g.support(OTHERS, &[B, C])?;
        g.task(AGAIN)?;
        g.support(AGAIN, &[A])?;
        g.retract(A)
    };
    build(&mut g).expect("the practice case is well formed");
    for measurement in [A, B, C] {
        withhold(&mut g, measurement);
    }
    supply(&mut g, A);
    g
}
fn status(s: &Snapshot, name: &str) -> Status {
    s.claim(name).status
}

#[test]
fn step_1_a_and_w() {
    let g = case();
    let s = g.snapshot(&[W]).unwrap();
    // The input view holds W and event A, with nothing from B or C.
    let supplied = s.leaves.iter().filter(|l| l.r#in).map(|l| l.name.clone());
    assert_eq!(
        supplied.collect::<Vec<_>>(),
        [A.to_string(), control(A), W.to_string()]
    );
    assert_eq!(s.claim("H(A)").support, [[A]]);
    for claim in ["H(B)", "H(C)", "G"] {
        assert_eq!(status(&s, claim), Status::Supported);
        assert_eq!(s.claim(claim).support, [[A, W]]);
        // Nobody has measured B or C. The only observation behind them is A.
        assert_eq!(s.claim(claim).origins, [A]);
    }
    assert!(s.conflicts.is_empty() && s.nogoods.is_empty() && s.repairs.is_empty());
    assert_eq!(status(&s, OTHERS), Status::Closed);
    assert_eq!(status(&s, AGAIN), Status::Closed);
}

#[test]
fn step_2_one_counterexample() {
    for (seen, unseen, h_seen, h_unseen) in [(B, C, "H(B)", "H(C)"), (C, B, "H(C)", "H(B)")] {
        let mut g = case();
        supply(&mut g, seen);
        let s = g.snapshot(&[W]).unwrap();
        assert_eq!(status(&s, "H(A)"), Status::Supported);
        assert_eq!(status(&s, h_seen), Status::Contested);
        assert_eq!(status(&s, "G"), Status::Contested);
        assert_eq!(s.nogoods, [[A, seen, W]]);
        // The other prediction is still there, and still conditional on W.
        assert_eq!(status(&s, h_unseen), Status::Supported);
        assert_eq!(s.claim(h_unseen).support, [[A, W]]);
        // Three ways to repair, and no choice among them.
        assert_eq!(s.repairs.len(), 3);
        assert!(s.repairs.iter().all(|r| r.len() == 1));
        let _ = unseen;
    }
}

#[test]
fn step_3_two_conflicts_and_their_repairs() {
    let mut g = case();
    supply(&mut g, B);
    supply(&mut g, C);
    let s = g.snapshot(&[W]).unwrap();
    // Three conflict nodes come down to two distinct explanations.
    assert_eq!(s.conflicts.len(), 3);
    assert_eq!(s.nogoods, [[A, B, W], [A, C, W]]);
    assert_eq!(s.repairs, [vec![A], vec![W], vec![B, C]]);
}

#[test]
fn step_4_withdraw_w() {
    let mut g = case();
    supply(&mut g, B);
    supply(&mut g, C);
    let full = g.snapshot(&[W]).unwrap();
    let s = g.snapshot(&[]).unwrap();
    assert!(s.conflicts.is_empty() && s.nogoods.is_empty());
    assert!(s.leaves.iter().filter(|l| l.name != W).all(|l| l.r#in));
    // The endpoint controls are kept, and none of them is near a centre.
    for (measurement, [.., near, all]) in COUNTS {
        assert!(s.leaves.iter().any(|l| l.name == control(measurement)));
        assert!(near == 0 && all > 0);
    }
    assert!(h(A) && !h(B) && !h(C));
    assert_eq!(status(&s, "H(A)"), Status::Supported);
    assert_eq!(status(&s, FITS), Status::Supported);
    assert_eq!(status(&s, "not H(B)"), Status::Supported);
    assert_eq!(status(&s, "not H(C)"), Status::Supported);
    assert_eq!(status(&s, "H(B)"), Status::Refuted);
    assert_eq!(status(&s, "H(C)"), Status::Refuted);
    // G has lost its justification, and the counterexamples still refute it.
    assert!(s.claim("G").support.is_empty());
    assert_eq!(status(&s, "G"), Status::Refuted);
    assert_eq!(s.claim("not G").support, [[B], [C]]);

    // Step 5, branching from here: the task lost one reason and is still
    // closed, because B and C have answered it. Nothing is sent back for work.
    let t = trace("withdraw W", full, s);
    assert!(t.reopened.is_empty());
    assert_eq!(status(&t.after, OTHERS), Status::Closed);
    assert_eq!(t.after.claim(OTHERS).support, [[B, C]]);
    let reason = |id: &str| t.before.links.iter().any(|l| l.id == id && l.to == "t1");
    assert!(t.broken.iter().any(|id| reason(id)));
    assert_eq!(status(&t.after, AGAIN), Status::Closed);
}

#[test]
fn step_5_withdraw_w_before_measuring() {
    let g = case();
    let t = trace(
        "withdraw W",
        g.snapshot(&[W]).unwrap(),
        g.snapshot(&[]).unwrap(),
    );
    assert_eq!(t.reopened, [OTHERS]);
    assert_eq!(status(&t.after, AGAIN), Status::Closed);
    // Without W or a measurement, H(B) is open. It is not refuted.
    assert_eq!(status(&t.after, "H(B)"), Status::Open);
    assert_eq!(status(&t.after, "G"), Status::Open);
    assert_eq!(status(&t.after, "H(A)"), Status::Supported);
}

#[test]
fn step_6_replay() {
    let mut g = case();
    let first = g.snapshot(&[W]).unwrap();
    supply(&mut g, B);
    supply(&mut g, C);
    let once = g.snapshot(&[]).unwrap();
    let twice = g.snapshot(&[]).unwrap();
    // A second withdrawal runs nothing and changes nothing.
    assert!(twice.calls.is_empty());
    let t = trace("withdraw W again", once, twice);
    assert!(t.changed.is_empty() && t.reopened.is_empty() && t.broken.is_empty());
    // Granting W again brings both conflicts back.
    assert_eq!(g.snapshot(&[W]).unwrap().nogoods.len(), 2);
    // The first view can still be replayed.
    withhold(&mut g, B);
    withhold(&mut g, C);
    let replayed = g.snapshot(&[W]).unwrap();
    assert_eq!(replayed.claims, first.claims);
    assert_eq!(replayed.leaves, first.leaves);
    // A replayed view is not a blind one. The links added when B and C were
    // supplied are still listed, inactive, and they show which way each
    // measurement pointed. A blind handoff needs a fresh graph.
    assert_ne!(replayed.links, first.links);
    assert!(replayed.links.iter().any(|l| l.to == "c4" && !l.active));
    let fresh = case().snapshot(&[W]).unwrap();
    assert_eq!(fresh.links, first.links);
}

#[test]
fn opposites_are_declared_once() {
    let mut g = case();
    assert!(g.oppose("again", "H(B)", "not H(B)").is_err());
    assert!(g.oppose("self", FITS, FITS).is_err());
    assert!(g.oppose("leaf", FITS, A).is_err());
    assert!(g.oppose("task", FITS, AGAIN).is_err());
    assert_eq!(g.catalogue().len(), 20);
    // No name gives a count away before the measurement is supplied.
    assert!(
        g.catalogue()
            .iter()
            .all(|n| !n.name.contains("5996") && !n.name.contains(" 0 "))
    );
}
