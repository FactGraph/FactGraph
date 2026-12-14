use super::*;

// Enumerate complete policies from net payoffs, without the graph or any
// products of per-reply counts. Units here are half credits.
fn enumerate(minimum: i32, step: usize, fee: i32) -> [usize; 3] {
    // Both payments must lie on the grid. Stepping just North's payment
    // would let South pay a half credit on a whole-credit contract.
    if !usize::try_from(24 + fee).unwrap().is_multiple_of(step) {
        return [0; 3];
    }
    let ok = |profile: usize, x: i32| {
        let north = [10, 16, 22][profile];
        let south = 32 - north;
        (north - x).min(south - (24 + fee - x)) >= minimum
    };
    let menu = || (0..=24 + fee).step_by(step);
    let mut result = [0; 3];
    for a in menu() {
        if !ok(0, a) {
            continue;
        }
        result[0] += usize::from(ok(1, a) && ok(2, a));
        for b in menu() {
            // The middle profile alone must accept either meter outcome.
            result[1] += usize::from(ok(1, a) && ok(1, b) && ok(2, b));
            if ok(1, b) {
                for c in menu() {
                    result[2] += usize::from(ok(2, c));
                }
            }
        }
    }
    result
}

#[test]
fn policies_and_the_price_of_answering_a_different_question() {
    let g = model().unwrap();
    for (term, halves, expected) in [
        (TIE, false, [0, 4, 125]),
        (TIE, true, [0, 9, 729]),
        (GAIN, false, [0, 0, 27]),
        (GAIN, true, [0, 1, 343]),
    ] {
        let cmp = forecasts(&g, term).unwrap();
        let actual =
            questions(&cmp, false).map(|q| count(&choices(&cmp, &q, halves).unwrap()).unwrap());
        assert_eq!(actual, expected);
        assert_eq!(
            actual,
            enumerate(i32::from(term == GAIN), if halves { 1 } else { 2 }, 0)
        );
        let q = questions(&cmp, false);
        let equal = plan(&cmp, &offer(12), &q).unwrap();
        assert_eq!(equal.cost, Some(4));
        assert_eq!(equal.bundles, [["assessment"]]);
        assert_eq!(
            equal.statuses,
            [Status::Refuted, Status::Supported, Status::Refuted]
        );
        for (question, n) in q.iter().zip(expected) {
            use factgraph::decisions::Coverage;
            let d = building(&cmp, question, halves).unwrap();
            assert_eq!(
                d.coverage(),
                if n == 0 {
                    Coverage::Blocked
                } else {
                    Coverage::Covered
                }
            );
            assert_eq!(d.gaps(), d.vetoes());
        }
        let meter_only = plan(&cmp, &offer(12), &q[1..2]).unwrap();
        assert_eq!(meter_only.cost, None);
    }
}

#[test]
fn the_rule_is_unique_if_both_must_gain_on_a_half_credit_grid() {
    let g = model().unwrap();
    let cmp = forecasts(&g, GAIN).unwrap();
    let meter = choices(&cmp, &questions(&cmp, false)[1], true).unwrap();
    assert_eq!(meter["S"].accepted, [9]);
    assert_eq!(meter["N"].accepted, [15]);
    assert!(!meter.contains_key("unexpected"));
}

#[test]
fn avoid_a_loss_and_complete_the_project_are_different_guarantees() {
    let g = model().unwrap();
    for term in [TIE, GAIN] {
        let cmp = forecasts(&g, term).unwrap();
        let blank = choices(&cmp, &questions(&cmp, true)[1], true).unwrap();
        assert_eq!(count(&blank), Some(0));
        assert_eq!(
            blank["blank"].cancellation,
            if term == TIE {
                Status::Supported
            } else {
                Status::Refuted
            }
        );
        assert!(blank["blank"].accepted.is_empty());
        assert!(blank["blank"].uncertain.is_empty());
        assert_eq!(
            blank["S"].accepted,
            choices(&cmp, &questions(&cmp, false)[1], true).unwrap()["S"].accepted
        );
    }
}

#[test]
fn one_veto_suffices_but_acceptance_needs_both_valuations() {
    let g = model().unwrap();
    let (n, s, _, _) = PROFILES[0];
    let view = [COST, GAIN, n];
    assert_eq!(g.check(&view, &offer(12)).unwrap().status, Status::Refuted);
    let what = g.missing(&view, &offer(9), &[s, PROFILES[2].1]).unwrap();
    assert_eq!(what.status, Status::Open);
    assert_eq!(what.support.additions.len(), 1);
    assert_eq!(what.support.additions[0].assumptions, [s]);
    let opposite = what.opposite.unwrap();
    assert!(opposite.additions.is_empty());
    assert_eq!(opposite.contradictory, 1);
    assert!(g.compare(&[&[COST, GAIN, n, PROFILES[2].1]]).is_err());
}

#[test]
fn absent_terms_block_certification_without_proving_impossibility() {
    let g = model().unwrap();
    let views = PROFILES.map(|(n, s, _, _)| [COST, n, s]);
    let cmp = g.compare(&views.each_ref().map(|v| v.as_slice())).unwrap();
    let cell = choices(&cmp, &questions(&cmp, false)[1], true).unwrap();
    assert_eq!(count(&cell), None);
    assert_eq!(cell["S"].uncertain.len(), 25);
    assert!(cell["S"].accepted.is_empty());
    assert_eq!(cell["S"].cancellation, Status::Open);
    let d = building(&cmp, &questions(&cmp, false)[1], true).unwrap();
    assert_eq!(d.coverage(), factgraph::decisions::Coverage::Unresolved);
    assert!(d.vetoes().is_empty());
}

#[test]
fn two_replies_can_suffice_when_no_fixed_policy_answers_the_fact_question() {
    let g = model().unwrap();
    let cmp = forecasts(&g, TIE).unwrap();
    let q = questions(&cmp, false);
    // No one split works unconditionally. For every half-credit split
    // accepted in some profile, its status can change within a meter cell.
    for x in 0..=BILL {
        let row = &offer(x);
        let p = plan(&cmp, row, &q[1..2]).unwrap();
        if p.statuses.contains(&Status::Supported) {
            assert_eq!(p.cost, None);
        }
    }
    assert_eq!(count(&choices(&cmp, &q[1], false).unwrap()), Some(4));
}

#[test]
fn a_half_credit_fee_cannot_be_split_between_two_whole_payments() {
    for minimum in [0, 1] {
        assert_eq!(enumerate(minimum, 2, 1), [0; 3]);
    }
    assert_eq!(enumerate(0, 1, 1)[1], 4);
    assert_eq!(enumerate(0, 2, 2)[1], 1);
    assert_eq!(enumerate(1, 2, 2)[1], 0);
}

#[test]
fn a_fee_uses_the_same_surplus_as_the_guarantee() {
    for fee in 0..=6 {
        for gain in 0..=3 {
            let meter = enumerate(gain, 1, fee)[1];
            assert_eq!(meter > 0, fee + 2 * gain <= 2);
        }
    }
}

#[test]
fn export_carries_the_reply_pattern_and_units() {
    let data = export(&model().unwrap()).unwrap();
    assert_eq!(data["unit"], "half credits");
    assert_eq!(data["bill"], 24);
    assert_eq!(
        data["benefits"],
        serde_json::json!([[10, 22], [16, 16], [22, 10]])
    );
    let row = &data["cases"][3];
    assert_eq!(row["meter"]["complete_rules"], 1);
    assert_eq!(
        row["meter"]["choices"]["S"]["accepted"],
        serde_json::json!([9])
    );
    assert_eq!(
        row["meter"]["choices"]["N"]["accepted"],
        serde_json::json!([15])
    );
    assert_eq!(row["meter_with_blank"]["complete_rules"], 0);
    assert_eq!(row["equal_split"]["cost"], 4);
}
