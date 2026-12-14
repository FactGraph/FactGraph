use factgraph::decisions::{Announcement, announce};
use factgraph::support::{Comparison, Graph};
use std::collections::BTreeMap;

const OFFERS: [&str; 3] = ["A", "B", "C"];

// One bit per supported offer. All remaining offers are open.
fn model(menu: &[u8], yes: usize) -> Comparison {
    let mut graph = Graph::new();
    for name in ["fact", "opposite", "A", "B", "C", "unknown"] {
        graph.claim(name).unwrap();
    }
    graph.oppose("incompatible", "fact", "opposite").unwrap();
    let names: Vec<_> = (0..menu.len()).map(|i| format!("state {i}")).collect();
    for (i, (label, &row)) in names.iter().zip(menu).enumerate() {
        graph.assume(label).unwrap();
        graph
            .support(if i < yes { "fact" } else { "opposite" }, &[label])
            .unwrap();
        for (j, name) in OFFERS.iter().enumerate() {
            if (row >> j) & 1 == 1 {
                graph.support(name, &[label]).unwrap();
            }
        }
    }
    let views: Vec<_> = names.iter().map(|s| [s.as_str()]).collect();
    graph
        .compare(&views.iter().map(|a| a.as_slice()).collect::<Vec<_>>())
        .unwrap()
}

fn choose(c: &Comparison, weights: &[u32]) -> Announcement {
    let by_name: BTreeMap<_, _> = weights
        .iter()
        .enumerate()
        .map(|(i, &w)| (format!("state {i}"), w))
        .collect();
    announce(c, &OFFERS, "fact", |v| by_name[&v[0]]).unwrap()
}

// Inspect every event (set of offers) directly. Its probability for
// any rule lies between the mass forced to announce in that event
// and the mass with at least one option in it.
fn verify(a: &Announcement, menu: &[u8], yes: usize, weights: &[u32]) {
    let sum = |ws: &[u32]| ws.iter().map(|&x| u64::from(x)).sum::<u64>();
    let scale = sum(&weights[..yes]) * sum(&weights[yes..]);
    assert_eq!(a.scale, scale);
    assert_eq!(a.rows.len(), menu.len());
    let mut distribution = [[0_u64; 3]; 2];
    for (i, row) in a.rows.iter().enumerate() {
        assert_eq!(row.view, [format!("state {i}")]);
        assert_eq!(row.holds, i < yes);
        assert_eq!(row.weight, weights[i]);
        let other = if row.holds {
            &weights[yes..]
        } else {
            &weights[..yes]
        };
        assert_eq!(
            row.tickets.values().sum::<u64>(),
            sum(other) * u64::from(row.weight)
        );
        assert_eq!(row.tickets.len(), menu[i].count_ones() as usize);
        for (j, &name) in OFFERS.iter().enumerate() {
            assert_eq!(row.tickets.contains_key(name), menu[i] & (1 << j) != 0);
            distribution[usize::from(row.holds)][j] += row.tickets.get(name).copied().unwrap_or(0);
        }
    }
    // A message must settle the fact exactly in the states where
    // nothing the sender could say could keep both answers possible.
    for (j, offer) in OFFERS.iter().enumerate() {
        if menu.iter().any(|&m| m & (1 << j) != 0) {
            let totals = &a.totals[*offer];
            assert_eq!(totals.given_true, distribution[1][j]);
            assert_eq!(totals.given_false, distribution[0][j]);
        } else {
            assert!(!a.totals.contains_key(*offer));
        }
    }
    let mut revealing = BTreeMap::new();
    for (i, row) in a.rows.iter().enumerate() {
        let forced = !menu
            .iter()
            .enumerate()
            .any(|(k, other)| (k < yes) != (i < yes) && other & menu[i] != 0);
        for (j, &name) in OFFERS.iter().enumerate() {
            if row.tickets.get(name).is_some_and(|&n| n > 0) {
                let reveals = distribution[usize::from(!row.holds)][j] == 0;
                assert_eq!(reveals, forced);
                if reveals {
                    revealing.insert(name.to_owned(), row.holds);
                }
            }
        }
    }
    assert_eq!(a.revealing, revealing);
    let mut best = 0;
    let mut witnessed = false;
    for event in 0u8..8 {
        let forced = weights[..yes]
            .iter()
            .zip(menu)
            .filter(|&(_, m)| m & !event == 0)
            .map(|(&w, _)| u64::from(w))
            .sum::<u64>()
            * sum(&weights[yes..]);
        let possible = weights[yes..]
            .iter()
            .zip(&menu[yes..])
            .filter(|&(_, m)| m & event != 0)
            .map(|(&w, _)| u64::from(w))
            .sum::<u64>()
            * sum(&weights[..yes]);
        let bound = forced.saturating_sub(possible);
        best = best.max(bound);
        let labels: Vec<_> = OFFERS
            .into_iter()
            .enumerate()
            .filter_map(|(i, name)| ((event & (1 << i)) != 0).then_some(name))
            .collect();
        if labels == a.event {
            assert_eq!(forced, possible + a.gap);
            witnessed = true;
        }
        let mass = |row: [u64; 3]| {
            row.iter()
                .enumerate()
                .filter(|(i, _)| event & (1 << i) != 0)
                .map(|(_, n)| n)
                .sum::<u64>()
        };
        assert!(mass(distribution[0]).abs_diff(mass(distribution[1])) <= a.gap);
    }
    assert!(witnessed);
    assert_eq!(best, a.gap);
}

#[test]
fn every_nonempty_menu_in_four_states() {
    for mut code in 0..7u32.pow(4) {
        let menu: [u8; 4] = std::array::from_fn(|_| {
            let row = (code % 7 + 1) as u8;
            code /= 7;
            row
        });
        for (yes, weights) in [
            (1, [1; 4]),
            (2, [1; 4]),
            (2, [7, 2, 5, 13]),
            (3, [2, 1, 1, 3]),
        ] {
            let a = choose(&model(&menu, yes), &weights);
            verify(&a, &menu, yes, &weights);
        }
    }
}

#[test]
fn the_rule_can_need_a_lottery() {
    // The first state can announce A or B. The others have no choice.
    let c = model(&[3, 1, 2], 1);
    let a = choose(&c, &[3, 1, 2]);
    verify(&a, &[3, 1, 2], 1, &[3, 1, 2]);
    assert_eq!(a.gap, 0);
    assert_eq!(a.rows[0].tickets["B"], 2 * a.rows[0].tickets["A"]);
    assert_eq!(
        a,
        announce(&c, &["C", "B", "A"], "fact", |v| match v[0].as_str() {
            "state 0" => 3,
            "state 1" => 1,
            _ => 2,
        })
        .unwrap()
    );
}

#[test]
fn partial_overlap_and_no_overlap() {
    let model_one = model(&[1, 2, 2], 2);
    let a = choose(&model_one, &[3, 1, 2]);
    assert_eq!(a.event, ["A"]);
    assert_eq!(a.gap * 4, a.scale * 3);
    let b = choose(&model(&[1, 1, 6], 2), &[3, 1, 2]);
    assert_eq!(b.gap, b.scale);
    assert_eq!(b.event, ["A"]);
}

#[test]
fn leftovers_can_disclose_a_fact_needlessly() {
    // Putting the two unpaired tickets on A also earns a gap of 2/8,
    // but anyone hearing A would then know the fact.
    let a = choose(&model(&[3, 4, 2, 4], 2), &[3, 1, 1, 1]);
    assert_eq!((a.gap, a.scale), (2, 8));
    assert_eq!(a.rows[0].tickets["A"], 0);
    assert!(a.revealing.is_empty());
}

#[test]
fn a_full_neighbour_can_share_its_matches() {
    // Every single-offer state can pair only with the flexible row
    // on the other side. That row needs to use both names.
    for (menu, yes, weights, flexible) in [
        ([1, 2, 3, 4], 2, [1, 1, 1, 9], 2),
        ([3, 4, 1, 2], 2, [1, 9, 1, 1], 0),
    ] {
        let a = choose(&model(&menu, yes), &weights);
        assert!(a.rows[flexible].tickets.values().all(|&n| n > 0));
    }
}

#[test]
fn switching_weight_units_does_not_change_the_lottery() {
    // The shared row has to split its matches between two neighbours.
    let c = model(&[1, 2, 3, 4], 2);
    let small = choose(&c, &[3, 1, 1, 1]);
    let large = choose(&c, &[3000, 1000, 700, 700]);
    let factor = 700_000;
    assert_eq!(small.revealing, BTreeMap::from([("C".into(), false)]));
    assert_eq!(small.revealing, large.revealing);
    assert_eq!(small.event, large.event);
    assert_eq!(small.gap * factor, large.gap);
    assert_eq!(small.scale * factor, large.scale);
    for (a, b) in small.rows.iter().zip(&large.rows) {
        for (name, count) in &a.tickets {
            assert_eq!(count * factor, b.tickets[name]);
        }
    }
}

#[test]
fn large_weights_are_exact_or_rejected() {
    let high = u32::MAX;
    let c = model(&[1, 2], 1);
    let a = choose(&c, &[high, high]);
    verify(&a, &[1, 2], 1, &[high, high]);
    assert_eq!(a.gap, u64::from(high).pow(2));
    assert!(
        announce(&model(&[1, 2, 3], 1), &OFFERS, "fact", |_| high)
            .unwrap_err()
            .contains("exceeds")
    );
}

#[test]
fn no_implicit_states_weights_or_offers() {
    let c = model(&[1, 2], 1);
    for (c, offers, fact) in [
        (&c, &OFFERS[..], "unknown"),
        (&c, &OFFERS, "state 0"),
        (&c, &OFFERS, "absent"),
        (&c, &[], "fact"),
        (&c, &["A", "A"], "fact"),
        (&c, &["A"], "fact"),
        (&model(&[1, 0], 1), &OFFERS, "fact"),
        (&model(&[1, 1], 2), &OFFERS, "fact"),
    ] {
        assert!(announce(c, offers, fact, |_| 1).is_err());
    }
    assert!(announce(&c, &OFFERS, "fact", |_| 0).is_err());
    let mut edited = c.clone();
    edited
        .claims
        .iter_mut()
        .find(|r| r.name == "fact")
        .unwrap()
        .verdicts
        .swap(0, 1);
    assert!(announce(&edited, &OFFERS, "fact", |_| 1).is_err());
    let mut corrupt = c;
    corrupt.snapshots[0].nogoods.push(vec!["unrelated".into()]);
    assert!(announce(&corrupt, &OFFERS, "fact", |_| 1).is_err());
}
