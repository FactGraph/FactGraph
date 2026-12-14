use factgraph::support::{Graph, Status, Survives};
use std::collections::BTreeSet;

const YES: &str = "The door is open";
const NO: &str = "The door is shut";

fn bare() -> Graph {
    let mut g = Graph::new();
    g.claim(YES).unwrap();
    g
}

#[test]
fn losing_one_warrant_can_uncover_an_observation_that_snapshot_hides() {
    let mut old = bare();
    old.observe("receipt", 1.).unwrap();
    old.observe("copy", 1.).unwrap();
    old.assume("accept receipt").unwrap();
    old.support(YES, &["receipt", "accept receipt"]).unwrap();
    let mut new = bare();
    new.assume("accept receipt").unwrap();
    new.observe("copy", 1.).unwrap();
    new.observe("receipt", 1.).unwrap();
    new.support(YES, &["receipt", "copy"]).unwrap();
    new.support(YES, &["receipt", "accept receipt"]).unwrap();
    let view = ["accept receipt"];
    let a = old.snapshot(&view).unwrap();
    let b = new.snapshot(&view).unwrap();
    assert_eq!(a.claim(YES).support.len(), 1);
    assert_eq!(b.claim(YES).support.len(), 1);
    let only_files = old
        .withdrawal_diff(&new, &view, YES, &["receipt", "copy"])
        .unwrap();
    assert!(only_files.differences.is_empty());

    let all = ["receipt", "copy", "accept receipt"];
    let report = old.withdrawal_diff(&new, &view, YES, &all).unwrap();
    assert_eq!(report.before, Status::Supported);
    assert_eq!(report.after, Status::Supported);
    assert_eq!(report.differences.len(), 1);
    let d = &report.differences[0];
    assert_eq!(d.without, ["accept receipt"]);
    assert_eq!(d.keep, ["copy", "receipt"]);
    assert_eq!(d.survives, Survives::After);
    assert_eq!((d.before, d.after), (Status::Open, Status::Supported));
    assert_eq!(
        report,
        old.withdrawal_diff(
            &new,
            &view,
            YES,
            &["copy", "copy", "accept receipt", "receipt"]
        )
        .unwrap()
    );
}

#[test]
fn a_new_source_can_be_held_fixed_and_a_retracted_one_stays_out() {
    let old = bare();
    let mut new = bare();
    new.observe("new", 1.).unwrap();
    new.support(YES, &["new"]).unwrap();
    let answer = old.withdrawal_diff(&new, &[], YES, &[]).unwrap();
    assert_eq!(answer.differences.len(), 1);
    let change = &answer.differences[0];
    assert!(change.keep.is_empty() && change.without.is_empty());
    assert_eq!(change.after, Status::Supported);
    new.retract("new").unwrap();
    assert!(
        old.withdrawal_diff(&new, &[], YES, &[])
            .unwrap()
            .differences
            .is_empty()
    );
}

#[test]
fn unrelated_conflicts_and_cycles_are_not_status_changes() {
    let mut old = bare();
    let mut new = bare();
    for g in [&mut old, &mut new] {
        g.observe("report", 1.).unwrap();
        g.claim("relay").unwrap();
        g.support("relay", &[YES]).unwrap();
        g.support(YES, &["relay"]).unwrap();
    }
    new.conflict("dispute", &["report"]).unwrap();
    assert!(
        old.withdrawal_diff(&new, &[], YES, &["report"])
            .unwrap()
            .differences
            .is_empty()
    );
    new.support("relay", &["report"]).unwrap();
    let report = old.withdrawal_diff(&new, &[], YES, &["report"]).unwrap();
    assert_eq!(report.differences.len(), 1);
    assert_eq!(report.differences[0].keep, ["report"]);
    assert!(report.differences[0].without.is_empty());
    assert_eq!(new.check(&[], YES).unwrap().status, Status::Supported);
}

#[test]
fn require_the_same_claim_opposite_and_active_leaf_roles() {
    let mut a = bare();
    a.observe("log", 1.).unwrap();
    a.assume("grant").unwrap();
    a.task("ask").unwrap();
    let mut b = bare();
    b.record("log", 1.).unwrap();
    b.assume("grant").unwrap();
    b.independent("separate").unwrap();
    a.assume("separate").unwrap();
    assert!(a.withdrawal_diff(&b, &[], YES, &["log"]).is_err());
    assert!(
        a.withdrawal_diff(&b, &["separate"], YES, &["separate"])
            .is_err()
    );
    for bad in ["grant", "ask", YES, "unknown"] {
        assert!(a.withdrawal_diff(&a, &[], YES, &[bad]).is_err());
    }
    for bad in ["ask", "log", "unknown"] {
        assert!(a.withdrawal_diff(&a, &[], bad, &[]).is_err());
        assert!(a.withdrawal_diff(&a, &[bad], YES, &[]).is_err());
    }
    a.retract("log").unwrap();
    assert!(a.withdrawal_diff(&a, &[], YES, &["log"]).is_err());
    b.claim(NO).unwrap();
    b.oppose("door", YES, NO).unwrap();
    assert!(a.withdrawal_diff(&b, &[], YES, &[]).is_err());
}

#[test]
fn equivalent_labels_with_many_possible_cuts() {
    let mut a = bare();
    let mut b = bare();
    let names: Vec<_> = (0..80).map(|i| format!("entry {i}")).collect();
    for pair in names.as_chunks::<2>().0 {
        for g in [&mut a, &mut b] {
            for name in pair {
                g.observe(name, 1.).unwrap();
            }
            g.support(YES, &[&pair[0], &pair[1]]).unwrap();
        }
    }
    // A snapshot would need 2^40 cuts. Neither side needs one here.
    let leaves: Vec<_> = names.iter().map(String::as_str).collect();
    assert!(
        a.withdrawal_diff(&b, &[], YES, &leaves)
            .unwrap()
            .differences
            .is_empty()
    );

    // Now the new graph has one extra path through the first member
    // of each pair. Exactly one of the old cuts misses that path.
    let first: Vec<_> = leaves.iter().step_by(2).copied().collect();
    b.support(YES, &first).unwrap();
    let answer = a.withdrawal_diff(&b, &[], YES, &leaves).unwrap();
    assert_eq!(answer.differences.len(), 1);
    let only = &answer.differences[0];
    assert_eq!(only.survives, Survives::After);
    assert_eq!((only.without.len(), only.keep.len()), (40, 40));
    for [x, y] in names.as_chunks::<2>().0 {
        assert!(only.keep.contains(x) && only.without.contains(y));
    }
}

#[test]
fn fixed_premises_explain_why_an_empty_keep_can_work() {
    let mut old = bare();
    let mut new = bare();
    for g in [&mut old, &mut new] {
        for leaf in ["a", "x", "y", "z"] {
            g.observe(leaf, 1.).unwrap();
        }
        for route in [&["a"][..], &["y", "z"], &["x"]] {
            g.support(YES, route).unwrap();
        }
    }
    new.retract("x").unwrap();
    new.retract("y").unwrap();
    let report = old.withdrawal_diff(&new, &[], YES, &["a"]).unwrap();
    assert_eq!(report.fixed_after.len(), 3);
    assert!(report.fixed_before.iter().all(|f| f.r#in));
    assert_eq!(
        report
            .fixed_after
            .iter()
            .filter(|f| !f.r#in)
            .map(|f| f.name.as_str())
            .collect::<Vec<_>>(),
        ["x", "y"]
    );
    assert_eq!(report.differences.len(), 1);
    let d = &report.differences[0];
    assert_eq!(d.without, ["a"]);
    assert!(d.keep.is_empty());
    assert_eq!(d.survives, Survives::Before);
    assert_eq!(d.fixed_witness, ["x"]);
}

#[test]
fn introducing_a_condition_is_visible_even_when_it_cannot_be_granted() {
    let mut old = bare();
    old.observe("receipt", 1.).unwrap();
    old.support(YES, &["receipt"]).unwrap();
    let mut new = bare();
    new.observe("receipt", 1.).unwrap();
    new.assume("accept receipt").unwrap();
    new.support(YES, &["receipt", "accept receipt"]).unwrap();
    let report = old.withdrawal_diff(&new, &[], YES, &["receipt"]).unwrap();
    assert!(report.fixed_before.is_empty());
    assert_eq!(report.fixed_after.len(), 1);
    let blocked = &report.fixed_after[0];
    assert_eq!(blocked.kind, factgraph::support::Kind::Assumption);
    assert_eq!(blocked.name, "accept receipt");
    assert!(!blocked.r#in);
    assert_eq!(report.differences[0].keep, ["receipt"]);
    assert!(
        old.withdrawal_diff(&new, &["accept receipt"], YES, &[])
            .is_err()
    );
}

#[test]
fn one_withdrawal_can_have_several_ways_to_preserve_the_other_proof() {
    let mut old = bare();
    let mut new = bare();
    let files = ["a", "b", "c", "d"];
    for name in files {
        old.observe(name, 1.).unwrap();
        new.observe(name, 1.).unwrap();
    }
    old.support(YES, &["a"]).unwrap();
    old.support(YES, &["b", "c"]).unwrap();
    new.support(YES, &["b"]).unwrap();
    new.support(YES, &["d"]).unwrap();
    let report = old.withdrawal_diff(&new, &[], YES, &files).unwrap();
    let changes: Vec<_> = report
        .differences
        .iter()
        .filter(|c| c.survives == Survives::After)
        .map(|c| (c.without.concat(), c.keep.concat()))
        .collect();
    assert_eq!(
        changes,
        [
            ("ac".into(), "b".into()),
            ("ab".into(), "d".into()),
            ("ac".into(), "d".into())
        ]
    );
}

#[test]
fn computer_results_retain_their_record_and_conditions() {
    let mut old = bare();
    let mut new = bare();
    for g in [&mut old, &mut new] {
        g.record("run", 1.).unwrap();
        g.assume("within scope").unwrap();
    }
    new.result("score", "run", &["within scope"]).unwrap();
    new.support(YES, &["score"]).unwrap();
    let report = old
        .withdrawal_diff(&new, &["within scope"], YES, &["run"])
        .unwrap();
    assert_eq!(report.differences[0].keep, ["run"]);
    assert_eq!(report.differences[0].fixed_witness, ["within scope"]);
    let report = old
        .withdrawal_diff(&new, &["within scope"], YES, &["run", "within scope"])
        .unwrap();
    assert_eq!(report.differences[0].keep, ["run", "within scope"]);
    assert!(report.differences[0].fixed_witness.is_empty());
}

// The six monotone Boolean functions of two switches. Encode the two
// sides independently so all four statuses can appear.
const SWITCHES: [&str; 2] = ["a", "b"];
fn model(pos: u8, neg: u8) -> Graph {
    let mut g = bare();
    g.claim(NO).unwrap();
    g.oppose("clash", YES, NO).unwrap();
    for name in ["a", "b", "fixed"] {
        g.observe(name, 1.).unwrap();
    }
    for (side, f) in [(YES, pos), (NO, neg)] {
        match f {
            0 => (),
            1 => g.support(side, &["fixed"]).unwrap(),
            2 => g.support(side, &["a"]).unwrap(),
            3 => g.support(side, &["b"]).unwrap(),
            4 => g.support(side, &["a", "b"]).unwrap(),
            5 => {
                g.support(side, &["a"]).unwrap();
                g.support(side, &["b"]).unwrap();
            }
            _ => unreachable!(),
        }
    }
    g
}

fn truth_table(g: &mut Graph) -> [Status; 4] {
    std::array::from_fn(|out| {
        for (i, name) in SWITCHES.iter().enumerate() {
            if out & (1 << i) != 0 {
                g.retract(name).unwrap();
            }
        }
        let status = g.check(&[], YES).unwrap().status;
        for name in SWITCHES {
            g.restore(name).unwrap();
        }
        status
    })
}

fn mask(names: &[String]) -> usize {
    names
        .iter()
        .map(|name| 1 << SWITCHES.iter().position(|&s| s == name).unwrap())
        .sum()
}

#[test]
fn every_minimal_instruction_pair_matches_the_forward_tables() {
    let graphs: Vec<_> = (0..36)
        .map(|id| {
            let mut g = model(id / 6, id % 6);
            let table = truth_table(&mut g);
            (g, table)
        })
        .collect();
    for (old, left) in &graphs {
        for (new, right) in &graphs {
            let report = old.withdrawal_diff(new, &[], YES, &SWITCHES).unwrap();
            assert_eq!((report.before, report.after), (left[0], right[0]));
            let mut seen = BTreeSet::new();
            for d in report.differences {
                let (out, keep) = (mask(&d.without), mask(&d.keep));
                assert_eq!(out & keep, 0);
                assert_eq!((d.before, d.after), (left[out], right[out]));
                assert_ne!(d.before, d.after);
                assert!(seen.insert((d.side, d.survives == Survives::After, out, keep)));
            }

            let mut expected = BTreeSet::new();
            for side in [YES, NO] {
                let on = |status| {
                    status == Status::Contested
                        || status
                            == if side == YES {
                                Status::Supported
                            } else {
                                Status::Refuted
                            }
                };
                for after in [true, false] {
                    // Try every instruction and every way to follow it.
                    let guarantees = |out: usize, keep: usize| {
                        out & keep == 0
                            && (0..4).all(|s| {
                                s & out != out
                                    || s & keep != 0
                                    || (on(left[s]) != after && on(right[s]) == after)
                            })
                    };
                    for out in 0..4 {
                        for keep in 0..4 {
                            if guarantees(out, keep)
                                && (0..2).all(|i| {
                                    let bit = 1 << i;
                                    (out & bit == 0 || !guarantees(out ^ bit, keep))
                                        && (keep & bit == 0 || !guarantees(out, keep ^ bit))
                                })
                            {
                                expected.insert((side.to_string(), after, out, keep));
                            }
                        }
                    }
                }
            }
            assert_eq!(seen, expected);
        }
    }
}
