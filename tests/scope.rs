//! A computed result holds under conditions. These tests fix the failures
//! first: a link that uses a result and leaves out one of its conditions.
//! Then they check that `record` and `result` close each way around.
use factgraph::support::{Graph, Kind, Status};

// A recount of a survey table. The script fixed every distance in the table
// and added exactly nine rows. Its output says nothing outside that.
const RUN: &str = "recount.py on table.csv printed: moving rows 1 and 2 reverses the gap";
const FIXED: &str = "the distances in the table are right";
const NINE: &str = "exactly nine rows are missing from the table";
const TWO: &str = "rows 1 and 2 are mislabelled and no others";
const REVERSES: &str = "under the script's settings, moving rows 1 and 2 reverses the gap";
const REVERSED: &str = "the gap in the full survey is reversed";
const HOLDS: &str = "the gap in the full survey holds";
const DIARY: &str = "a field diary records the reversed gap";

fn status(g: &Graph, view: &[&str], name: &str) -> Status {
    g.check(view, name).unwrap().status
}

/// The frozen failure. With a plain observation, nothing stops a link that
/// forgets the fixed distances, and the conclusion stands in a view that
/// never granted them.
#[test]
fn a_plain_observation_lets_a_condition_go_missing() {
    let mut g = Graph::new();
    g.observe(RUN, 1.).unwrap();
    for a in [FIXED, NINE, TWO] {
        g.assume(a).unwrap();
    }
    g.claim(REVERSED).unwrap();
    g.support(REVERSED, &[RUN, TWO]).unwrap();
    assert_eq!(status(&g, &[TWO], REVERSED), Status::Supported);
}

fn recount() -> Graph {
    let mut g = Graph::new();
    g.record(RUN, 1.).unwrap();
    for a in [FIXED, NINE, TWO] {
        g.assume(a).unwrap();
    }
    g.result(REVERSES, RUN, &[FIXED, NINE]).unwrap();
    g.claim(REVERSED).unwrap();
    g.support(REVERSED, &[REVERSES, TWO]).unwrap();
    g
}

/// The same link written against a result. The author still forgot the
/// fixed distances, and the engine carries them anyway.
#[test]
fn a_result_carries_its_conditions_to_every_use() {
    let g = recount();
    assert_eq!(status(&g, &[TWO], REVERSED), Status::Open);
    assert_eq!(status(&g, &[TWO, NINE], REVERSED), Status::Open);
    assert_eq!(status(&g, &[TWO, FIXED, NINE], REVERSED), Status::Supported);
    let s = g.snapshot(&[TWO, FIXED, NINE]).unwrap();
    let support = &s.claim(REVERSED).support;
    assert_eq!(support.len(), 1);
    for leaf in [RUN, FIXED, NINE, TWO] {
        assert!(support[0].iter().any(|l| l == leaf), "missing {leaf}");
    }
}

#[test]
fn a_record_cannot_be_cited_directly() {
    let mut g = recount();
    let before = g.catalogue().len();
    let err = g.support(REVERSED, &[RUN, TWO]).unwrap_err();
    assert!(err.contains("a record is cited through a result"), "{err}");
    let err = g
        .conflict("raw record in a conflict", &[RUN, TWO])
        .unwrap_err();
    assert!(err.contains("a record is cited through a result"), "{err}");
    g.task("recount reviewed").unwrap();
    let err = g.support("recount reviewed", &[RUN]).unwrap_err();
    assert!(err.contains("a record is cited through a result"), "{err}");
    // The refused conflict left nothing behind, and the refused links
    // changed no reading.
    assert_eq!(g.catalogue().len(), before + 1);
    assert!(g.catalogue().iter().all(|n| n.kind != Kind::Conflict));
    assert_eq!(status(&g, &[TWO], REVERSED), Status::Open);
    assert_eq!(status(&g, &[], "recount reviewed"), Status::Open);
}

#[test]
fn a_result_takes_no_second_justification() {
    let mut g = recount();
    g.observe(DIARY, 1.).unwrap();
    let err = g.support(REVERSES, &[DIARY]).unwrap_err();
    assert!(
        err.contains("a result takes no other justification"),
        "{err}"
    );
    let err = g.support(REVERSES, &[TWO]).unwrap_err();
    assert!(
        err.contains("a result takes no other justification"),
        "{err}"
    );
    assert_eq!(status(&g, &[TWO], REVERSES), Status::Open);
    assert_eq!(
        g.snapshot(&[FIXED, NINE])
            .unwrap()
            .claim(REVERSES)
            .support
            .len(),
        1
    );
}

#[test]
fn a_malformed_result_is_refused_and_leaves_no_orphan() {
    let mut g = Graph::new();
    g.record(RUN, 1.).unwrap();
    g.observe(DIARY, 1.).unwrap();
    g.assume(FIXED).unwrap();
    g.independent("the observations err independently").unwrap();
    g.claim(HOLDS).unwrap();
    let before = g.catalogue();
    let cases: [(&str, &[&str], &str); 7] = [
        (RUN, &[], "a result needs a condition"),
        (DIARY, &[FIXED], "a result needs a record"),
        (FIXED, &[FIXED], "a result needs a record"),
        (RUN, &[DIARY], "a condition must be an assumption"),
        (RUN, &[HOLDS], "a condition must be an assumption"),
        (
            RUN,
            &["the observations err independently"],
            "a condition must be an assumption",
        ),
        (RUN, &[FIXED, FIXED], "a condition is listed twice"),
    ];
    for (record, conditions, want) in cases {
        let err = g.result(REVERSES, record, conditions).unwrap_err();
        assert!(err.contains(want), "{err}");
        assert_eq!(g.catalogue(), before);
    }
    assert!(g.result(REVERSES, "no such record", &[FIXED]).is_err());
    assert!(g.result(REVERSES, RUN, &["no such assumption"]).is_err());
    assert!(g.result(HOLDS, RUN, &[FIXED]).is_err());
    assert_eq!(g.catalogue(), before);
    // The name is still free, so nothing half-made holds it.
    g.result(REVERSES, RUN, &[FIXED]).unwrap();
    assert!(g.record(RUN, 1.).is_err());
    assert!(g.record("bad credence", 1.5).is_err());
    assert_eq!(g.catalogue().len(), before.len() + 1);
}

/// One run can back several results. Here the script printed two bounds,
/// each under its own premise about the labels.
#[test]
fn one_record_backs_results_under_different_conditions() {
    let exact = "every label in the table is right";
    let one = "at most one label in the table is wrong";
    let big = "the gap is at least 5";
    let small = "the gap is at least 2";
    let mut g = Graph::new();
    g.record("bounds.py printed minimum gaps of 5 and 2", 1.)
        .unwrap();
    for a in [FIXED, exact, one] {
        g.assume(a).unwrap();
    }
    g.result(
        big,
        "bounds.py printed minimum gaps of 5 and 2",
        &[FIXED, exact],
    )
    .unwrap();
    g.result(
        small,
        "bounds.py printed minimum gaps of 5 and 2",
        &[FIXED, one],
    )
    .unwrap();
    assert_eq!(status(&g, &[FIXED, exact], big), Status::Supported);
    assert_eq!(status(&g, &[FIXED, exact], small), Status::Open);
    assert_eq!(status(&g, &[FIXED, one], big), Status::Open);
    assert_eq!(status(&g, &[FIXED, one], small), Status::Supported);
    assert_eq!(status(&g, &[exact, one], small), Status::Open);
    assert_eq!(g.conditions(big).unwrap(), [FIXED, exact]);
    assert_eq!(g.conditions(small).unwrap(), [FIXED, one]);
    assert!(g.conditions(FIXED).is_err());
}

/// A second route that owes nothing to the script is still a route. The
/// claim stands on the diary without the script's conditions, and the label
/// shows both.
#[test]
fn another_route_stands_without_the_conditions() {
    let mut g = recount();
    g.observe(DIARY, 1.).unwrap();
    g.support(REVERSED, &[DIARY]).unwrap();
    assert_eq!(status(&g, &[], REVERSED), Status::Supported);
    let s = g.snapshot(&[TWO, FIXED, NINE]).unwrap();
    assert_eq!(s.claim(REVERSED).support.len(), 2);
    g.retract(DIARY).unwrap();
    assert_eq!(status(&g, &[], REVERSED), Status::Open);
    assert_eq!(status(&g, &[TWO, FIXED, NINE], REVERSED), Status::Supported);
}

#[test]
fn retracting_the_record_withdraws_every_use() {
    let mut g = recount();
    let view = [TWO, FIXED, NINE];
    assert_eq!(status(&g, &view, REVERSED), Status::Supported);
    g.retract(RUN).unwrap();
    assert_eq!(status(&g, &view, REVERSES), Status::Open);
    assert_eq!(status(&g, &view, REVERSED), Status::Open);
    g.restore(RUN).unwrap();
    assert_eq!(status(&g, &view, REVERSED), Status::Supported);
}

/// Claims that cite each other downstream of a result gain nothing from the
/// loop. They stand only when the result does.
#[test]
fn a_cycle_downstream_adds_no_support() {
    let mut g = recount();
    let (a, b) = ("report A repeats the reversal", "report B repeats report A");
    g.claim(a).unwrap();
    g.claim(b).unwrap();
    g.support(a, &[b]).unwrap();
    g.support(b, &[a]).unwrap();
    assert_eq!(status(&g, &[TWO, FIXED, NINE], a), Status::Open);
    g.support(a, &[REVERSED]).unwrap();
    assert_eq!(status(&g, &[TWO, FIXED, NINE], b), Status::Supported);
    assert_eq!(status(&g, &[TWO, FIXED], b), Status::Open);
    let s = g.snapshot(&[TWO, FIXED, NINE]).unwrap();
    assert_eq!(s.claim(b).support, s.claim(REVERSED).support);
}

/// An opposed pair. The opposition reads the result's side only when the
/// result's conditions are granted.
#[test]
fn opposition_respects_the_conditions() {
    let mut g = recount();
    let checked = "a second survey found the gap in place";
    g.observe(checked, 1.).unwrap();
    g.claim(HOLDS).unwrap();
    g.support(HOLDS, &[checked]).unwrap();
    g.oppose("the gap holds, or is reversed", HOLDS, REVERSED)
        .unwrap();
    assert_eq!(status(&g, &[TWO], HOLDS), Status::Supported);
    assert_eq!(status(&g, &[TWO], REVERSED), Status::Refuted);
    let view = [TWO, FIXED, NINE];
    assert_eq!(status(&g, &view, HOLDS), Status::Contested);
    assert_eq!(status(&g, &view, REVERSED), Status::Contested);
    // A result can itself be opposed.
    let other = "a rerun of the script printed no reversal";
    g.observe(other, 1.).unwrap();
    g.claim("the script shows no reversal").unwrap();
    g.support("the script shows no reversal", &[other]).unwrap();
    g.oppose(
        "two runs disagree",
        REVERSES,
        "the script shows no reversal",
    )
    .unwrap();
    assert_eq!(status(&g, &[FIXED, NINE], REVERSES), Status::Contested);
    assert_eq!(status(&g, &[FIXED], REVERSES), Status::Refuted);
}

/// A conflict built on a result is active only under the result's
/// conditions. The engine refuses a view outright only when its assumptions
/// contradict each other with no observation involved. A conflict that
/// rests on a record is reported as active, with the record among the
/// repairs, because retracting the record is one way out.
#[test]
fn a_conflict_through_a_result_needs_its_conditions() {
    let mut g = recount();
    let survives = "the gap survives any correction of the labels";
    let name = "survival against the recount";
    g.assume(survives).unwrap();
    g.conflict(name, &[survives, REVERSES, TWO]).unwrap();
    for view in [&[survives, TWO][..], &[survives, TWO, FIXED]] {
        assert!(g.snapshot(view).unwrap().conflicts.is_empty());
    }
    let s = g.snapshot(&[survives, TWO, FIXED, NINE]).unwrap();
    assert_eq!(s.claim(name).status, Status::Active);
    for leaf in [RUN, FIXED, NINE, TWO, survives] {
        assert!(s.repairs.iter().any(|r| r == &[leaf]), "missing {leaf}");
    }
    assert!(g.compare(&[&[survives, TWO, FIXED, NINE]]).is_ok());
    g.retract(RUN).unwrap();
    let s = g.snapshot(&[survives, TWO, FIXED, NINE]).unwrap();
    assert!(s.conflicts.is_empty());
}

/// `check`, `compare` and `snapshot` read the same graph three ways. They
/// must agree on every claim in every view, with and without the record.
#[test]
fn check_compare_and_snapshot_agree() {
    let mut g = recount();
    g.observe(DIARY, 1.).unwrap();
    g.claim(HOLDS).unwrap();
    g.support(HOLDS, &[DIARY]).unwrap();
    g.oppose("the gap holds, or is reversed", HOLDS, REVERSED)
        .unwrap();
    let views: [&[&str]; 5] = [
        &[],
        &[TWO],
        &[FIXED, NINE],
        &[TWO, FIXED],
        &[TWO, FIXED, NINE],
    ];
    for retracted in [false, true] {
        if retracted {
            g.retract(RUN).unwrap();
        }
        let compared = g.compare(&views).unwrap();
        for (k, view) in views.iter().enumerate() {
            let snapshot = g.snapshot(view).unwrap();
            for row in &compared.claims {
                let checked = g.check(view, &row.name).unwrap().status;
                assert_eq!(row.verdicts[k].status, checked, "{}", row.name);
                assert_eq!(snapshot.claim(&row.name).status, checked, "{}", row.name);
            }
        }
    }
}

/// A reader can tell a record from any other observation and see what a
/// result rests on. Plain nodes serialise as they did before.
#[test]
fn the_catalogue_shows_records_and_scope() {
    let mut g = recount();
    g.observe(DIARY, 1.).unwrap();
    let catalogue = g.catalogue();
    let entry = |name: &str| catalogue.iter().find(|n| n.name == name).unwrap();
    assert!(entry(RUN).record);
    assert_eq!(entry(RUN).kind, Kind::Observation);
    assert!(!entry(DIARY).record);
    let scope = entry(REVERSES).scope.as_ref().unwrap();
    assert_eq!(scope.record, RUN);
    assert_eq!(scope.conditions, [FIXED, NINE]);
    assert_eq!(entry(REVERSES).kind, Kind::Claim);
    assert!(entry(REVERSED).scope.is_none());
    let json = |name: &str| serde_json::to_value(entry(name)).unwrap();
    assert_eq!(json(RUN)["record"], true);
    assert_eq!(json(REVERSES)["scope"]["conditions"][1], NINE);
    for plain in [DIARY, FIXED, REVERSED] {
        let keys = json(plain).as_object().unwrap().len();
        assert_eq!(keys, 3, "{plain}");
    }
}

/// A second setting. A load test was run on one machine with caching off.
/// The capacity plan uses it, and so inherits both conditions.
#[test]
fn a_benchmark_applies_only_where_it_was_run() {
    let run = "loadtest printed 1,200 requests a second";
    let same = "production runs on the machine the test used";
    let cold = "the cache is off in production, as in the test";
    let demand = "peak demand is 1,000 requests a second";
    let measured = "the service handles 1,200 requests a second";
    let enough = "one server covers peak demand";
    let mut g = Graph::new();
    g.record(run, 0.95).unwrap();
    for a in [same, cold, demand] {
        g.assume(a).unwrap();
    }
    g.result(measured, run, &[same, cold]).unwrap();
    g.claim(enough).unwrap();
    g.support(enough, &[measured, demand]).unwrap();
    assert_eq!(status(&g, &[demand], enough), Status::Open);
    assert_eq!(status(&g, &[demand, same], enough), Status::Open);
    assert_eq!(status(&g, &[demand, same, cold], enough), Status::Supported);
    // The record is one observation with one credence, however it is used.
    let s = g.snapshot(&[demand, same, cold]).unwrap();
    assert_eq!(s.claim(enough).origins, [run]);
    assert_eq!(s.claim(enough).cuts, [[run]]);
}
