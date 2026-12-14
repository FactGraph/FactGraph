//! What would have to be added for a claim to get support, or for its
//! opposite to? These tests pin the three ways the answer can be nothing,
//! and what happens when an addition walks into a conflict.
use factgraph::support::{Graph, Missing, Status};

const LETTER: &str = "the letter is dated 3 May";
const STAMP: &str = "the postmark reads 9 May";
const OLD: &str = "the writer used the old calendar";
const NEW: &str = "the writer used the new calendar";
const LATE: &str = "the letter was posted late";
const PROMPT: &str = "the letter was posted promptly";

/// One dated letter and two ways to read its date. Each reading is a
/// warrant that some view may grant.
fn letter() -> Graph {
    let mut g = Graph::new();
    g.observe(LETTER, 1.).unwrap();
    g.observe(STAMP, 1.).unwrap();
    g.assume(OLD).unwrap();
    g.assume(NEW).unwrap();
    g.claim(LATE).unwrap();
    g.claim(PROMPT).unwrap();
    g.oppose("one posting", LATE, PROMPT).unwrap();
    g.support(LATE, &[LETTER, STAMP, NEW]).unwrap();
    g.support(PROMPT, &[LETTER, STAMP, OLD]).unwrap();
    g
}

fn sets(m: &Missing) -> Vec<Vec<String>> {
    let mut out = vec![];
    for a in &m.support.additions {
        out.push([a.observations.clone(), a.assumptions.clone()].concat());
    }
    out
}

#[test]
fn competing_warrants_give_one_addition_on_each_side() {
    let g = letter();
    let m = g.missing(&[], LATE, &[OLD, NEW]).unwrap();
    assert_eq!(m.status, Status::Open);
    assert_eq!(m.allowed, [OLD, NEW]);
    assert_eq!(sets(&m), [[NEW]]);
    let add = &m.support.additions[0];
    assert!(add.observations.is_empty());
    assert_eq!(add.routes, [[LETTER, STAMP, NEW]]);
    assert_eq!(add.status, Status::Supported);
    let against = m.opposite.unwrap();
    assert_eq!(against.name, PROMPT);
    assert_eq!(against.additions[0].assumptions, [OLD]);
    // The status is always that of the claim that was asked about.
    assert_eq!(against.additions[0].status, Status::Refuted);
}

#[test]
fn an_addition_beside_a_standing_opposite_reads_contested() {
    let g = letter();
    let m = g.missing(&[OLD], LATE, &[NEW]).unwrap();
    assert_eq!(m.status, Status::Refuted);
    assert_eq!(m.support.additions[0].status, Status::Contested);
    let against = m.opposite.unwrap();
    assert!(against.holds && against.additions.is_empty());
}

#[test]
fn a_claim_that_already_holds_asks_for_nothing() {
    let g = letter();
    let m = g.missing(&[NEW], LATE, &[OLD]).unwrap();
    assert_eq!(m.status, Status::Supported);
    assert!(m.support.holds && m.support.additions.is_empty());
    assert_eq!(m.opposite.unwrap().additions[0].status, Status::Contested);
}

#[test]
fn a_leaf_left_off_the_list_is_never_named() {
    let mut g = letter();
    g.retract(STAMP).unwrap();
    let m = g.missing(&[NEW], LATE, &[]).unwrap();
    // A route exists. Nothing on the empty list can finish it.
    assert_eq!(m.support.declared, 1);
    assert!(m.support.additions.is_empty());
    assert!(!format!("{m:?}").contains(STAMP));
    let m = g.missing(&[NEW], LATE, &[STAMP]).unwrap();
    assert_eq!(m.support.additions[0].observations, [STAMP]);
    assert!(m.support.additions[0].assumptions.is_empty());
    // Both leaves are needed when the warrant is not granted either.
    assert!(
        g.missing(&[], LATE, &[STAMP])
            .unwrap()
            .support
            .additions
            .is_empty()
    );
    assert_eq!(
        sets(&g.missing(&[], LATE, &[STAMP, NEW]).unwrap()),
        [[STAMP, NEW]]
    );
}

#[test]
fn an_allowed_leaf_that_already_stands_changes_nothing() {
    let g = letter();
    let with = g.missing(&[], LATE, &[LETTER, NEW]).unwrap();
    assert_eq!(sets(&with), [[NEW]]);
}

#[test]
fn three_kinds_of_nothing_are_kept_apart() {
    let mut g = letter();
    g.claim("the writer was ill").unwrap();
    g.claim("the clerk was careless").unwrap();
    g.claim("the office was shut").unwrap();
    g.support("the clerk was careless", &["the office was shut"])
        .unwrap();
    g.support("the office was shut", &["the clerk was careless"])
        .unwrap();
    // No route at all, and no opposite was declared.
    let none = g
        .missing(&[], "the writer was ill", &[OLD, NEW, LETTER, STAMP])
        .unwrap();
    assert_eq!(none.support.declared, 0);
    assert!(none.opposite.is_none());
    assert_eq!(none.status, Status::Open);
    // Two rules that cite each other reach no leaf.
    let ring = g
        .missing(&[], "the clerk was careless", &[OLD, NEW])
        .unwrap();
    assert_eq!(ring.support.declared, 0);
    // A route exists and needs a leaf that was not allowed.
    let shut = g.missing(&[], LATE, &[OLD]).unwrap();
    assert_eq!(
        (shut.support.declared, shut.support.additions.len()),
        (1, 0)
    );
    assert!(shut.opposite.is_some());
}

#[test]
fn an_addition_that_contradicts_the_view_is_counted_and_left_out() {
    let mut g = letter();
    g.conflict("one calendar", &[OLD, NEW]).unwrap();
    let m = g.missing(&[OLD], LATE, &[NEW]).unwrap();
    assert!(m.support.additions.is_empty());
    assert_eq!(m.support.contradictory, 1);
    assert_eq!(m.support.declared, 1);
    // The same view with nothing granted has no clash to walk into.
    let m = g.missing(&[], LATE, &[NEW]).unwrap();
    assert_eq!((m.support.additions.len(), m.support.contradictory), (1, 0));
}

#[test]
fn a_view_that_contradicts_itself_is_refused() {
    let mut g = letter();
    g.conflict("one calendar", &[OLD, NEW]).unwrap();
    let err = g.missing(&[OLD, NEW], LATE, &[]).unwrap_err();
    assert!(err.contains("contradicts itself"), "{err}");
}

#[test]
fn an_addition_that_trips_an_observed_conflict_is_listed_with_it() {
    let mut g = letter();
    g.observe("the ledger shows no post on 9 May", 1.).unwrap();
    g.conflict("the ninth", &[STAMP, "the ledger shows no post on 9 May"])
        .unwrap();
    g.retract(STAMP).unwrap();
    let m = g.missing(&[NEW], LATE, &[STAMP]).unwrap();
    let add = &m.support.additions[0];
    assert_eq!(add.observations, [STAMP]);
    assert_eq!(add.status, Status::Supported);
    assert_eq!(
        add.conflicts,
        [[STAMP, "the ledger shows no post on 9 May"]]
    );
    assert_eq!(m.support.contradictory, 0);
}

#[test]
fn a_conflict_elsewhere_does_not_hide_one_on_the_route() {
    // {x} clashes on its own. A second conflict is {x, y, z}. The claim
    // rests on y. Reducing the two to {x} would lose the dispute on y.
    let mut g = Graph::new();
    for name in ["x", "y", "z", "m"] {
        g.observe(name, 1.).unwrap();
    }
    g.claim("downstream").unwrap();
    g.support("downstream", &["y", "m"]).unwrap();
    g.conflict("x alone", &["x"]).unwrap();
    g.conflict("the contested step", &["x", "y", "z"]).unwrap();
    g.retract("m").unwrap();
    let m = g.missing(&[], "downstream", &["m"]).unwrap();
    assert_eq!(m.support.additions[0].conflicts, [["x", "y", "z"]]);
    // That dispute stood before the addition and is shown all the same.
    // A claim whose route touches neither conflict shows none.
    g.claim("apart").unwrap();
    g.support("apart", &["m"]).unwrap();
    assert!(
        g.missing(&[], "apart", &["m"]).unwrap().support.additions[0]
            .conflicts
            .is_empty()
    );
}

#[test]
fn additions_are_minimal_and_shared_needs_are_listed_once() {
    let mut g = Graph::new();
    for name in ["a", "b", "c", "d", "s1", "s2"] {
        g.observe(name, 1.).unwrap();
    }
    g.claim("goal").unwrap();
    g.support("goal", &["a", "b", "c"]).unwrap();
    g.support("goal", &["a", "d"]).unwrap();
    g.support("goal", &["s1", "a", "b"]).unwrap();
    g.support("goal", &["s2", "a", "b"]).unwrap();
    for name in ["a", "b", "c", "d"] {
        g.retract(name).unwrap();
    }
    let m = g.missing(&[], "goal", &["a", "b", "c", "d"]).unwrap();
    assert_eq!(sets(&m), [["a", "b"], ["a", "d"]]);
    assert_eq!(
        m.support.additions[0].routes,
        [["a", "b", "s1"], ["a", "b", "s2"]]
    );
    assert_eq!(m.support.declared, 4);
}

#[test]
fn this_is_minimal_support_and_no_search_for_a_clean_route() {
    // One leaf gives support and is disputed. Adding a second leaf would
    // open another line, and the answer does not go looking for it.
    let mut g = Graph::new();
    for name in ["m", "n", "s"] {
        g.observe(name, 1.).unwrap();
    }
    g.claim("step").unwrap();
    g.claim("goal").unwrap();
    g.support("step", &["m"]).unwrap();
    g.support("goal", &["step"]).unwrap();
    g.support("goal", &["m", "n"]).unwrap();
    g.conflict("disputed", &["m", "s"]).unwrap();
    g.retract("m").unwrap();
    g.retract("n").unwrap();
    let m = g.missing(&[], "goal", &["m", "n"]).unwrap();
    assert_eq!(sets(&m), [["m"]]);
    assert_eq!(m.support.additions[0].conflicts, [["m", "s"]]);
}

#[test]
fn a_route_through_a_contested_claim_is_marked_without_a_shared_leaf() {
    // Q follows from x or from y. Its opposite follows from x. T needs Q
    // and y. With x standing, Q is contested. Adding y supports T, and the
    // one conflict is {x}, which shares no leaf with the route {y}.
    let mut g = Graph::new();
    g.observe("x", 1.).unwrap();
    g.observe("y", 1.).unwrap();
    for c in ["Q", "not Q", "T"] {
        g.claim(c).unwrap();
    }
    g.support("Q", &["x"]).unwrap();
    g.support("Q", &["y"]).unwrap();
    g.support("not Q", &["x"]).unwrap();
    g.oppose("Q or not", "Q", "not Q").unwrap();
    g.support("T", &["Q", "y"]).unwrap();
    g.retract("y").unwrap();
    let m = g.missing(&[], "T", &["y"]).unwrap();
    let add = &m.support.additions[0];
    assert_eq!(add.observations, ["y"]);
    assert_eq!(add.routes, [["y"]]);
    assert_eq!(add.status, Status::Supported);
    assert!(add.conflicts.is_empty());
    assert_eq!(add.disputed, ["Q"]);
    assert!(!add.avoids_contested_steps);
    // A second rule that avoids Q makes a clean route, and Q is still named.
    g.support("T", &["y"]).unwrap();
    let add = &g.missing(&[], "T", &["y"]).unwrap().support.additions[0];
    assert_eq!(add.disputed, ["Q"]);
    assert!(add.avoids_contested_steps);
}

#[test]
fn an_undisputed_addition_is_clean() {
    let g = letter();
    let m = g.missing(&[], LATE, &[OLD, NEW]).unwrap();
    let add = &m.support.additions[0];
    assert!(add.disputed.is_empty() && add.avoids_contested_steps);
    // Beside a standing opposite the target itself is contested. That is
    // in `status`. No other claim on the way is in dispute.
    let add = &g.missing(&[OLD], LATE, &[NEW]).unwrap().support.additions[0];
    assert_eq!(add.status, Status::Contested);
    assert!(add.disputed.is_empty() && add.avoids_contested_steps);
}

#[test]
fn a_target_reached_through_its_own_opposite_names_that_opposite() {
    // An odd rule: T follows from its opposite and y. Adding y supports T
    // beside the opposite, so T reads contested and has no other way in.
    let mut g = Graph::new();
    g.observe("x", 1.).unwrap();
    g.observe("y", 1.).unwrap();
    g.claim("T").unwrap();
    g.claim("not T").unwrap();
    g.oppose("T or not", "T", "not T").unwrap();
    g.support("not T", &["x"]).unwrap();
    g.support("T", &["not T", "y"]).unwrap();
    g.retract("y").unwrap();
    let add = &g.missing(&[], "T", &["y"]).unwrap().support.additions[0];
    assert_eq!(add.routes, [["x", "y"]]);
    assert_eq!(add.status, Status::Contested);
    assert_eq!(add.disputed, ["not T"]);
    assert!(!add.avoids_contested_steps);
    // A second rule without that antecedent. T is still contested, and
    // it no longer depends on a contested step.
    g.support("T", &["y"]).unwrap();
    let add = &g.missing(&[], "T", &["y"]).unwrap().support.additions[0];
    assert_eq!(add.routes, [["y"]]);
    assert_eq!(add.status, Status::Contested);
    assert_eq!(add.disputed, ["not T"]);
    assert!(add.avoids_contested_steps);
}

#[test]
fn bad_requests_are_refused() {
    let g = letter();
    for (view, target, allowed) in [
        (vec![], "nobody wrote this", vec![]),
        (vec![], LETTER, vec![]),
        (vec![], OLD, vec![]),
        (vec![], "one posting", vec![]),
        (vec![LETTER], LATE, vec![]),
        (vec![], LATE, vec![PROMPT]),
        (vec![], LATE, vec!["unknown leaf"]),
    ] {
        assert!(
            g.missing(&view, target, &allowed).is_err(),
            "{target} {allowed:?}"
        );
    }
}

#[test]
fn asking_leaves_the_graph_as_it_was() {
    let mut g = letter();
    g.retract(STAMP).unwrap();
    let read = |g: &Graph| {
        let mut v = serde_json::to_value(g.snapshot(&[NEW]).unwrap()).unwrap();
        v.as_object_mut().unwrap().remove("calls");
        v
    };
    let before = read(&g);
    let first = g.missing(&[NEW], LATE, &[STAMP, OLD]).unwrap();
    assert_eq!(read(&g), before);
    assert_eq!(g.missing(&[NEW], LATE, &[STAMP, OLD]).unwrap(), first);
    assert_eq!(g.check(&[NEW], LATE).unwrap().status, Status::Open);
}
