#[path = "../experiments/012-logarithms/page.rs"]
mod page;
use factgraph::support::{
    Status::{self, *},
    trace,
};
use page::*;

/// Direct enumeration in hundredths. Every threshold is integral and all
/// regions are half-open. One sample per unit interval plus one on each
/// exterior ray therefore checks the entire line. Count violated readings
/// at each point instead of enumerating sets of entries to omit.
fn reference(mask: u8, cap: usize) -> [bool; 4] {
    // Possible target intervals, independently worked from the four
    // offsets. Only the second and third readings have mark evidence.
    let upper31 = if mask & 32 == 0 { 808599 } else { 808549 };
    let lower42 = if mask & 64 == 0 { 808450 } else { 808500 };
    let readings = [
        808447..808549,
        808497..upper31,
        lower42..808554,
        808550..808650,
        808446..808550,
    ];
    let mut conflict = true;
    let mut wrong = mask & 8 != 0;
    let mut digit = true;
    let mut bare = true;
    let mut fit = false;
    for y in 808445..=808650 {
        let violations = readings
            .iter()
            .enumerate()
            .filter(|(i, r)| mask & (1 << i) != 0 && !r.contains(&y))
            .count();
        if violations == 0 {
            conflict = false;
        }
        if cap > 0 && violations <= cap {
            fit = true;
            wrong &= !(808550..808650).contains(&y);
            digit &= (808450..808550).contains(&y);
            bare &= (808500..808550).contains(&y);
        }
    }
    if cap == 0 {
        return [conflict, false, false, false];
    }
    assert!(fit);
    [conflict, wrong, digit, bare]
}

#[test]
fn graph_and_exhibit_match_a_direct_count_in_all_384_states() {
    let mut g = graph(&read()).unwrap();
    let exhibit = exhibit().unwrap();
    for mask in 0..=ALL {
        for (i, name) in EVIDENCE.iter().enumerate() {
            if mask & (1 << i) == 0 {
                g.retract(name).unwrap();
            } else {
                g.restore(name).unwrap();
            }
        }
        for (k, view) in VIEWS.iter().enumerate() {
            let expected = reference(mask, k);
            let s = g.snapshot(view).unwrap();
            for (j, claim) in CLAIMS.iter().enumerate() {
                let got = s.claim(claim);
                let status = if expected[j] { Supported } else { Open };
                assert_eq!(got.status, status, "mask {mask}, cap {k}, {claim}");
                assert_eq!(g.check(view, claim).unwrap().status, status);
                assert!(got.some_support_stands.is_none());
                let visible = exhibit["supports"][k][j]
                    .as_array()
                    .unwrap()
                    .iter()
                    .any(|m| {
                        let required = u8::try_from(m.as_u64().unwrap()).unwrap();
                        mask & required == required
                    });
                assert_eq!(visible, expected[j], "export mask {mask}, cap {k}, {claim}");
            }
            assert_eq!(
                s.claim(TASK).status,
                if expected[3] { Closed } else { Open }
            );
            assert_eq!(s.claim(SOURCE).status, Open);
        }
    }
}

#[test]
fn a_lost_route_is_different_from_a_reopened_question() {
    let mut g = graph(&read()).unwrap();
    let s = g.snapshot(VIEWS[1]).unwrap();
    assert_eq!(s.claim(CLAIMS[2]).support.len(), 7);
    g.retract(EVIDENCE[5]).unwrap();
    let a = trace("lose the dot at 52931", s, g.snapshot(VIEWS[1]).unwrap());
    assert!(a.reopened.is_empty());
    assert!(!a.broken.is_empty());
    assert_eq!(a.after.claim(CLAIMS[2]).support.len(), 3);
    g.retract(EVIDENCE[0]).unwrap();
    let b = trace("also lose 52922", a.after, g.snapshot(VIEWS[1]).unwrap());
    assert_eq!(b.reopened, [TASK]);
    assert_eq!(b.after.claim(CLAIMS[0]).status, Supported);
    assert_eq!(b.after.claim(CLAIMS[1]).status, Open);
    g.restore(EVIDENCE[0]).unwrap();
    assert_eq!(g.check(VIEWS[1], TASK).unwrap().status, Closed);
}

#[test]
fn separate_the_printed_reading_from_the_correct_value() {
    let mut g = graph(&read()).unwrap();
    g.retract(EVIDENCE[3]).unwrap();
    let s = g.snapshot(VIEWS[1]).unwrap();
    assert_eq!(s.claim(CLAIMS[0]).status, Open);
    assert_eq!(s.claim(CLAIMS[1]).status, Open);
    assert_eq!(s.claim(CLAIMS[2]).status, Supported);
    assert_eq!(s.claim(CLAIMS[3]).status, Open);
}

#[test]
fn losing_the_convention_can_lose_only_the_mark() {
    let mut g = graph(&read()).unwrap();
    let statuses = |view: &[&str]| -> [Status; 4] {
        let s = g.snapshot(view).unwrap();
        CLAIMS.map(|c| s.claim(c).status)
    };
    assert_eq!(
        statuses(&[ROUND, ONE]),
        [Supported, Supported, Supported, Open]
    );
    assert_eq!(statuses(&[DOTS, ONE]), [Open; 4]);
    assert_eq!(
        statuses(&[ROUND, DOTS, TWO]),
        [Supported, Supported, Supported, Open]
    );
    assert_eq!(statuses(&[ROUND, TWO]), [Supported, Open, Open, Open]);
    g.retract(RECORD).unwrap();
    let s = g.snapshot(VIEWS[1]).unwrap();
    assert!(CLAIMS.iter().all(|c| s.claim(c).status == Open));
    assert!(
        s.leaves
            .iter()
            .filter(|l| EVIDENCE.contains(&l.name.as_str()))
            .all(|l| l.r#in)
    );
}

#[test]
fn refuse_changed_data_with_the_old_scope_and_bounds() {
    let mut page = read();
    page.entries[2].dot = None;
    assert!(graph(&page).is_err());
    let mut page = read();
    page.entries[3].ending = 8085;
    assert!(graph(&page).is_err());
    let mut page = read();
    page.entries[0].offset[1] += 1;
    assert!(graph(&page).is_err());
    let mut page = read();
    page.entries.swap(1, 2);
    assert!(graph(&page).is_err());
    let mut page = read();
    page.scan.clear();
    assert!(graph(&page).is_err());
}

#[test]
fn displayed_conditions_come_from_the_graph() {
    assert_eq!(
        stylesheet().unwrap(),
        include_str!("../experiments/012-logarithms/rules.css")
    );
}

#[test]
fn the_strict_gap_excludes_8086_even_if_the_intervals_touch() {
    // At 52944 the greatest upper bound from the digits alone is
    // 8167.50. The true gap is strictly above 82, hence the target is
    // strictly below 8085.50. That is the exact lower end for 8086.
    let mut g = graph(&read()).unwrap();
    for i in [0, 1, 2, 5, 6] {
        g.retract(EVIDENCE[i]).unwrap();
    }
    for view in VIEWS {
        let s = g.snapshot(view).unwrap();
        assert_eq!(s.claim(CLAIMS[0]).status, Supported);
        assert_eq!(s.claim(CLAIMS[0]).support.len(), 1);
        assert!(CLAIMS[1..].iter().all(|c| s.claim(c).status == Open));
    }
    g.retract(EVIDENCE[4]).unwrap();
    assert_eq!(g.check(VIEWS[1], CLAIMS[0]).unwrap().status, Open);
}

fn names(mask: u8) -> Vec<&'static str> {
    EVIDENCE
        .iter()
        .enumerate()
        .filter_map(|(i, name)| (mask & (1 << i) != 0).then_some(*name))
        .collect()
}

fn set_readings(g: &mut factgraph::support::Graph, mask: u8) {
    for name in names(mask) {
        g.restore(name).unwrap();
    }
    for name in names(ALL ^ mask) {
        g.retract(name).unwrap();
    }
}

/// Each reading can stand, be available to recover, or be withheld.
/// Try every subset of what is available against the number line.
/// This tests the suggestions without consulting the graph's supports.
#[test]
fn missing_matches_all_6561_policies_and_selections() {
    let mut g = graph(&read()).unwrap();
    let mut cases = 0;
    for (cap, view) in VIEWS.iter().enumerate() {
        let answer = (0..=ALL).map(|s| reference(s, cap)).collect::<Vec<_>>();
        for seen in 0..=ALL {
            set_readings(&mut g, seen);
            for offer in (0..=ALL).filter(|m| m & seen == 0) {
                cases += 1;
                let allowed = names(offer);
                for (j, claim) in CLAIMS.iter().enumerate() {
                    let r = g.missing(view, claim, &allowed).unwrap();
                    let yes = |add: u8| answer[usize::from(seen | add)][j];
                    assert_eq!(r.support.holds, yes(0));
                    assert!(r.opposite.is_none());
                    assert_eq!(r.support.contradictory, 0);
                    let mut expected = (1..=offer)
                        .filter(|m| m & !offer == 0 && yes(*m))
                        .filter(|m| (0..7).all(|bit| m & (1 << bit) == 0 || !yes(m ^ (1 << bit))))
                        .map(names)
                        .collect::<Vec<_>>();
                    let mut got = r
                        .support
                        .additions
                        .iter()
                        .map(|a| {
                            assert!(a.assumptions.is_empty() && a.conflicts.is_empty());
                            assert_eq!(a.status, Supported);
                            let mut n = a
                                .observations
                                .iter()
                                .map(String::as_str)
                                .collect::<Vec<_>>();
                            n.sort_unstable();
                            n
                        })
                        .collect::<Vec<_>>();
                    for n in &mut expected {
                        n.sort_unstable();
                    }
                    expected.sort();
                    got.sort();
                    assert_eq!(
                        got, expected,
                        "view {cap}, seen {seen}, offer {offer}, claim {j}"
                    );
                }
            }
        }
    }
    assert_eq!(cases, 6561);
}

#[test]
fn missing_an_error_limit_differs_from_missing_a_reading() {
    let g = graph(&read()).unwrap();
    let extra = |j: usize| {
        let r = g.missing(VIEWS[0], CLAIMS[j], &[ONE, TWO]).unwrap();
        r.support
            .additions
            .into_iter()
            .map(|a| {
                assert!(a.observations.is_empty());
                a.assumptions
            })
            .collect::<Vec<_>>()
    };
    assert_eq!(extra(2), [vec![ONE], vec![TWO]]);
    assert_eq!(extra(3), [vec![ONE]]);
    let none = g.missing(VIEWS[0], SOURCE, &[ONE, TWO]).unwrap();
    assert_eq!(none.support.declared, 0);
    assert!(none.support.additions.is_empty());
}
