use super::*;

fn assess(h: &[History], r: Reports, max_errors: usize) -> Case {
    Reading::new(h, max_errors).unwrap().assess(r).unwrap()
}

#[test]
fn all_partial_reports_agree_with_completions_or_expose_the_clash() {
    let g = graph().unwrap();
    let h = histories(&g).unwrap();
    assert_eq!(
        h.iter().map(|r| r.minutes).collect::<Vec<_>>(),
        [-26, -86, 34, -26]
    );
    let fields = [Some(0), Some(1), None];
    let mut consistent = 0;
    for v in fields {
        for b in fields {
            for eq in fields {
                let reports = [v, b, eq];
                let granted = view(&reports);
                let actual = g.compare(&[&granted]);
                let expected = assess(&h, reports, 0).order;
                let status = match expected {
                    Order::NoFit => {
                        assert!(actual.is_err(), "{reports:?}");
                        let snap = g.snapshot(&granted).unwrap();
                        assert_eq!(snap.nogoods.len(), 1);
                        assert_eq!(snap.repairs.len(), 3);
                        // Withdrawal of any one answer is a minimal repair.
                        let mut orders = vec![];
                        for repair in snap.repairs {
                            assert_eq!(repair.len(), 1);
                            assert!(granted[2..].contains(&repair[0].as_str()));
                            let rest: Vec<_> = granted
                                .iter()
                                .copied()
                                .filter(|&a| a != repair[0])
                                .collect();
                            let fixed = g.compare(&[&rest]).unwrap();
                            orders.push(fixed.snapshots[0].claim(FIRST).status);
                        }
                        let early = orders.iter().filter(|&&s| s == Status::Supported).count();
                        assert_eq!(
                            early,
                            if reports == [Some(0), Some(1), Some(0)] {
                                3
                            } else {
                                2
                            }
                        );
                        assert!(
                            orders
                                .iter()
                                .all(|s| matches!(s, Status::Supported | Status::Refuted))
                        );
                        continue;
                    }
                    Order::VanFirst => Status::Supported,
                    Order::BellFirst => Status::Refuted,
                    Order::Unsettled => Status::Open,
                };
                consistent += 1;
                assert_eq!(
                    actual.unwrap().snapshots[0].claim(FIRST).status,
                    status,
                    "{reports:?}"
                );
                assert_eq!(g.check(&granted, FIRST).unwrap().status, status);
            }
        }
    }
    assert_eq!(consistent, 23);
}

#[test]
fn what_a_single_answer_could_settle() {
    let g = graph().unwrap();
    let allowed = FIELDS.concat();
    let m = g.missing(&[CLOCKS, ZONE], FIRST, &allowed).unwrap();
    let [[v13, v12], [b13, b12], [same, different]] = FIELDS;
    let sets = |s: factgraph::support::Side| {
        let mut sets = s
            .additions
            .into_iter()
            .map(|a| {
                assert!(a.conflicts.is_empty() && a.observations.is_empty());
                let mut leaves = a.assumptions;
                leaves.sort();
                leaves
            })
            .collect::<Vec<_>>();
        sets.sort();
        sets
    };
    assert_eq!(m.status, Status::Open);
    assert_eq!(sets(m.support), [[b12], [same], [v13]]);
    assert_eq!(
        sets(m.opposite.unwrap()),
        [[b13, different], [b13, v12], [different, v12]]
    );
}

#[test]
fn equality_needs_no_zone_but_a_single_offset_does() {
    let mut g = graph().unwrap();
    let [[v13, v12], [b13, b12], [same, _]] = FIELDS;
    assert_eq!(g.check(&[CLOCKS, v13], FIRST).unwrap().status, Status::Open);
    assert_eq!(
        g.check(&[CLOCKS, ZONE, v13], FIRST).unwrap().status,
        Status::Supported
    );
    assert_eq!(
        g.check(&[CLOCKS, same], FIRST).unwrap().status,
        Status::Supported
    );
    assert_eq!(
        g.check(&[CLOCKS, v12, b13], FIRST).unwrap().status,
        Status::Refuted
    );
    for (v, b) in [(v13, b13), (v13, b12), (v12, b12)] {
        assert_eq!(
            g.check(&[CLOCKS, v, b], FIRST).unwrap().status,
            Status::Supported
        );
    }
    assert_eq!(g.check(&[ZONE, same], FIRST).unwrap().status, Status::Open);
    for stamp in [VAN, BELL] {
        g.retract(stamp).unwrap();
        for h in [[0, 0, 0], [0, 1, 1], [1, 0, 1], [1, 1, 0]] {
            assert_eq!(
                g.check(&view(&h.map(Some)), FIRST).unwrap().status,
                Status::Open
            );
        }
        g.restore(stamp).unwrap();
    }
}

#[test]
fn which_answers_can_go_missing_together_matters() {
    let h = histories(&graph().unwrap()).unwrap();
    let full = price(&h, &[NONE]).unwrap();
    let [v, b, s] = QUESTIONS;
    assert_eq!(full.cost, Some(2));
    assert_eq!(full.bundles, [[v, b], [v, s], [b, s]]);
    let one = price(&h, &ONE).unwrap();
    assert_eq!(one.cost, Some(3));
    assert_eq!(one.bundles, [[v, b, s]]);
    assert_eq!(price(&h, &[NONE, [true; 3]]).unwrap().cost, None);
    assert_eq!(
        price(&h, &[NONE, [true, false, true], [false, true, true]])
            .unwrap()
            .cost,
        None
    );
}

#[test]
fn one_clash_settles_the_order_at_two_errors_but_no_consistent_triple_does() {
    use Order::*;
    let h = histories(&graph().unwrap()).unwrap();
    let incompatible = [0, 1, 0].map(Some);
    let compatible = [0, 1, 1].map(Some);
    assert_eq!(assess(&h, incompatible, 0).order, NoFit);
    assert_eq!(assess(&h, incompatible, 1).order, VanFirst);
    assert_eq!(assess(&h, incompatible, 2).order, VanFirst);
    assert_eq!(assess(&h, incompatible, 3).order, Unsettled);
    assert_eq!(assess(&h, incompatible, 1).possible, [0, 1, 3]);
    assert_eq!(assess(&h, compatible, 0).order, VanFirst);
    assert_eq!(assess(&h, compatible, 1).possible, [1]);
    assert_eq!(h[1].minutes, -86);
    assert_eq!(assess(&h, compatible, 2).order, Unsettled);
    assert_eq!(assess(&h, [1, 0, 0].map(Some), 1).order, Unsettled);
    assert_eq!(assess(&h, [None; 3], 0).order, Unsettled);
    for row in &h {
        let truthful = row.answers.map(Some);
        assert_eq!(assess(&h, truthful, 1).possible.len(), 1);
        assert_eq!(assess(&h, truthful, 2).possible.len(), 4);
        // Complementing all three bits of a legal history gives an illegal one.
        // That history alone would require all three fields to be wrong.
        let clash = row.answers.map(|x| Some(1 - x));
        let one = assess(&h, clash, 1);
        let two = assess(&h, clash, 2);
        assert_eq!(one.possible, two.possible);
        assert_eq!(two.possible.len(), 3);
        assert_eq!(
            two.order,
            if clash == incompatible {
                VanFirst
            } else {
                Unsettled
            }
        );
    }
}

#[test]
fn a_clash_can_settle_the_order_without_settling_a_single_field() {
    let h = histories(&graph().unwrap()).unwrap();
    let d = Reading::new(&h, 2).unwrap().decisions;
    let xyz = |label| d.after(&[label]).unwrap().unwrap();
    let a = xyz("010");
    assert_eq!(a.states, [0, 1, 3]);
    assert_eq!(a.supported, [FIRST]);
    let b = xyz("100");
    assert_eq!(b.states, [0, 2, 3]);
    assert!(b.supported.is_empty());
    assert_eq!(b.vetoed.len(), 8);
    // Every pair has a field in common. Only the triple without
    // the bell-first history has any assertion common to all three.
    let groups = d.vetoes().iter().map(|g| &g.states).collect::<Vec<_>>();
    assert_eq!(groups, [&[0, 1, 2], &[0, 2, 3], &[1, 2, 3]]);
    assert_eq!(d.vetoes(), d.gaps());
    assert!(d.gaps().iter().all(|g| g.separated_by.is_empty()));
    assert_eq!(d.coverage(), factgraph::decisions::Coverage::Blocked);

    // If each report were free to be wrong independently, the 010
    // combination would also be possible when the bell came first.
    let g = graph().unwrap();
    let views: Vec<_> = h.iter().map(|r| view(&r.answers.map(Some))).collect();
    let c = g
        .compare(&views.iter().map(Vec::as_slice).collect::<Vec<_>>())
        .unwrap();
    let separate = QUESTIONS.map(|name| {
        Question::stated(
            &c,
            name,
            None,
            vec![vec!["0".into(), "1".into(), "?".into()]; 4],
        )
    });
    let product = check(&c, &[FIRST, LAST], &separate).unwrap();
    let either = product.after(&["0", "1", "0"]).unwrap().unwrap();
    assert_eq!(either.states, [0, 1, 2, 3]);
    assert!(either.supported.is_empty());
}
