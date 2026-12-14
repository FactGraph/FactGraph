//! Three reports, one witness. No data download needed.
use factgraph::support::{
    AFTER, BEFORE, Graph, INDEPENDENT, Kind, LOCAL, LOG, RELIABLE, SAID, Snapshot, Status, UTC,
    depot, entry_after_alarm, trace,
};

const CLASH: &str = "before and after the alarm";
const REPORTS: [&str; 3] = ["Courier report", "Herald report", "Wire report"];

fn close(x: f64, y: f64) {
    assert!((x - y).abs() < 1e-12, "{x} differs from {y}");
}
fn held(s: &Snapshot, name: &str) -> bool {
    s.claims
        .iter()
        .chain(&s.conflicts)
        .any(|c| c.name == name && c.holds)
}

/// Retract every combination of observations in turn and add up the weight of
/// the worlds in which the claim still holds. This avoids `exact`, but it
/// still asks the engine what holds in each world. Codex's evaluator in
/// tests/repair_replay.rs is the independent one.
fn by_worlds(g: &mut Graph, view: &[&str], claim: &str) -> f64 {
    let leaves = g.snapshot(view).unwrap().leaves;
    let observed = leaves
        .iter()
        .filter(|l| l.kind == Kind::Observation && l.r#in)
        .collect::<Vec<_>>();
    let mut total = 0.;
    for world in 0..1u32 << observed.len() {
        let mut weight = 1.;
        for (j, leaf) in observed.iter().enumerate() {
            let right = world >> j & 1 == 1;
            let p = leaf.credence.unwrap();
            weight *= if right { p } else { 1. - p };
            if right {
                g.restore(&leaf.name).unwrap();
            } else {
                g.retract(&leaf.name).unwrap();
            }
        }
        if held(&g.snapshot(view).unwrap(), claim) {
            total += weight;
        }
    }
    for leaf in observed {
        g.restore(&leaf.name).unwrap();
    }
    total
}

#[test]
fn three_reports_are_one_witness() {
    let mut g = depot();
    let s = g.snapshot(&[LOCAL, INDEPENDENT]).unwrap();
    // The quotation is well attested. Three reports carry it separately.
    let said = s.claim(SAID);
    assert_eq!(said.support.len(), 3);
    assert_eq!(said.disjoint_supports, 3);
    assert_eq!(said.cuts, [REPORTS]);
    close(said.some_support_stands.unwrap(), 0.999);
    close(said.naive_some_support_stands.unwrap(), 0.999);

    // Relying on it is one leaf, however many reports repeat it.
    let before = s.claim(BEFORE);
    assert_eq!(before.support.len(), 4);
    assert_eq!(before.disjoint_supports, 2);
    assert_eq!(before.origins.len(), 5);
    assert_eq!(before.cuts[0], [RELIABLE, LOG]);
    close(before.some_support_stands.unwrap(), 0.87982);
    close(
        before.naive_some_support_stands.unwrap(),
        1. - 0.46f64.powi(3) * 0.3,
    );
    assert!(before.naive_some_support_stands.unwrap() > before.some_support_stands.unwrap() + 0.09);

    for view in [
        &[LOCAL, INDEPENDENT][..],
        &[UTC, INDEPENDENT],
        &[INDEPENDENT],
        &[LOCAL, UTC, INDEPENDENT],
    ] {
        for claim in [SAID, BEFORE, AFTER] {
            let stated = g
                .snapshot(view)
                .unwrap()
                .claims
                .iter()
                .find(|c| c.name == claim)
                .map_or(0., |c| c.some_support_stands.unwrap());
            close(stated, by_worlds(&mut g, view, claim));
        }
    }
    let utc = g.snapshot(&[UTC, INDEPENDENT]).unwrap();
    close(
        utc.claim(CLASH).some_support_stands.unwrap(),
        by_worlds(&mut g, &[UTC, INDEPENDENT], CLASH),
    );
}

#[test]
fn retracting_the_witness_keeps_the_independent_line() {
    let mut g = depot();
    let before = g.snapshot(&[LOCAL, INDEPENDENT]).unwrap();
    assert_eq!(before.calls["label"], 12);
    g.retract(RELIABLE).unwrap();
    let after = g.snapshot(&[LOCAL, INDEPENDENT]).unwrap();
    // No label is rebuilt. Only the two nodes whose label mentions the
    // guard's reliability are checked again.
    assert!(!after.calls.contains_key("label"));
    assert_eq!(after.calls["standing"], 2);
    let t = trace("stop relying on the guard", before.clone(), after);
    assert_eq!(t.changed, [BEFORE]);
    assert_eq!(t.unchanged, [SAID, AFTER]);
    // The reports still establish what the guard said.
    close(t.after.claim(SAID).some_support_stands.unwrap(), 0.999);
    let survivor = t.after.claim(BEFORE);
    assert!(survivor.holds);
    assert_eq!(survivor.support, [[LOG, LOCAL]]);
    assert_eq!(survivor.origins, [LOG]);
    assert_eq!(survivor.disjoint_supports, 1);
    close(survivor.some_support_stands.unwrap(), 0.7);
    // IDs and link IDs are the same on both sides. Only `active` moves.
    let ids = |s: &Snapshot| s.links.iter().map(|l| l.id.clone()).collect::<Vec<_>>();
    assert_eq!(ids(&t.before), ids(&t.after));
    let dead = t
        .after
        .links
        .iter()
        .filter(|l| !l.active)
        .map(|l| l.id.as_str())
        .collect::<Vec<_>>();
    assert_eq!(dead, ["c2.1", "c3.1", "x1.1", "x2.1"]);
    // The catalogue names every link target, inactive conflicts included.
    let catalogue = g.catalogue();
    assert_eq!(catalogue.len(), 13);
    for link in &t.after.links {
        for id in link.from.iter().chain([&link.to]) {
            assert!(catalogue.iter().any(|n| &n.id == id));
        }
    }
    assert_eq!(t.before.claim(BEFORE).id, t.after.claim(BEFORE).id);

    g.restore(RELIABLE).unwrap();
    let again = g.snapshot(&[LOCAL, INDEPENDENT]).unwrap();
    assert_eq!(again.claims, before.claims);
    // Losing one report of three loses nothing downstream.
    g.retract("Herald report").unwrap();
    let fewer = g.snapshot(&[LOCAL, INDEPENDENT]).unwrap();
    assert_eq!(fewer.claim(BEFORE).disjoint_supports, 2);
    assert_eq!(fewer.claim(SAID).support.len(), 2);
}

#[test]
fn two_clocks_share_one_log_entry() {
    assert_eq!(entry_after_alarm(60), -26);
    assert_eq!(entry_after_alarm(0), 34);

    let mut g = depot();
    let local = g.snapshot(&[LOCAL, INDEPENDENT]).unwrap();
    let utc = g.snapshot(&[UTC, INDEPENDENT]).unwrap();
    // A second view reads the same labels and runs nothing.
    assert!(utc.calls.is_empty());
    assert!(local.conflicts.is_empty());
    assert!(local.claim(BEFORE).holds && !local.claim(AFTER).holds);

    // Under UTC the same entry backs the opposite claim, once.
    let after = utc.claim(AFTER);
    assert_eq!(after.origins, [LOG]);
    assert_eq!(after.disjoint_supports, 1);
    close(after.some_support_stands.unwrap(), 0.7);
    for s in [&local, &utc] {
        let uses = s
            .claims
            .iter()
            .flat_map(|c| &c.origins)
            .filter(|o| *o == LOG)
            .count();
        assert_eq!(uses, 1);
    }
    assert_eq!(utc.claim(BEFORE).disjoint_supports, 1);
    let clash = utc.claim(CLASH);
    assert_eq!(clash.support.len(), 3);
    assert!(
        clash
            .support
            .iter()
            .all(|s| s.len() == 4 && s.contains(&LOG.into()))
    );
    close(clash.some_support_stands.unwrap(), 0.5994 * 0.7);

    let both = g.snapshot(&[LOCAL, UTC, INDEPENDENT]).unwrap();
    assert!(held(&both, "one clock, two time zones"));
    // With both clocks granted the log clashes with itself, and the entries
    // that also need the guard are dropped as redundant.
    assert_eq!(both.claim(CLASH).support, [[LOG, LOCAL, UTC]]);
    assert_eq!(both.claim(CLASH).origins, [LOG]);
    let neither = g.snapshot(&[INDEPENDENT]).unwrap();
    assert_eq!(neither.claim(BEFORE).disjoint_supports, 1);
    assert!(!neither.claim(AFTER).holds);

    g.retract(RELIABLE).unwrap();
    let t = trace("retract", utc, g.snapshot(&[UTC, INDEPENDENT]).unwrap());
    // "After" goes from contested to supported once the guard is set aside.
    assert_eq!(t.changed, [BEFORE, AFTER, CLASH]);
    assert_eq!(t.before.claim(AFTER).status, Status::Contested);
    assert_eq!(t.before.claim(BEFORE).status, Status::Contested);
    assert_eq!(t.after.claim(AFTER).status, Status::Supported);
    assert_eq!(t.after.claim(BEFORE).status, Status::Refuted);
    assert_eq!(local.claim(AFTER).status, Status::Refuted);
    assert!(t.after.conflicts.is_empty());
    assert!(t.after.claim(AFTER).holds && !t.after.claim(BEFORE).holds);
}

/// Without the independence assumption the engine gives no probability. The
/// supports, conflicts and repairs are the same either way.
#[test]
fn probabilities_need_the_independence_assumption() {
    let g = depot();
    let with = g.snapshot(&[UTC, INDEPENDENT]).unwrap();
    let without = g.snapshot(&[UTC]).unwrap();
    for (a, b) in with
        .claims
        .iter()
        .chain(&with.conflicts)
        .zip(without.claims.iter().chain(&without.conflicts))
    {
        assert!(a.some_support_stands.is_some() && a.naive_some_support_stands.is_some());
        assert!(b.some_support_stands.is_none() && b.naive_some_support_stands.is_none());
        assert_eq!(
            (&a.support, &a.cuts, a.status),
            (&b.support, &b.cuts, b.status)
        );
        assert_eq!(
            (&a.origins, a.disjoint_supports),
            (&b.origins, b.disjoint_supports)
        );
    }
    assert_eq!(with.nogoods, without.nogoods);
    assert_eq!(with.repairs, without.repairs);
    assert!(
        with.nogoods
            .iter()
            .flatten()
            .all(|leaf| leaf != INDEPENDENT)
    );
}

#[test]
fn circular_citations_support_nothing() {
    let mut g = Graph::new();
    g.independent(INDEPENDENT).unwrap();
    g.observe("blog post", 0.9).unwrap();
    g.observe("forum post", 0.9).unwrap();
    g.observe("memo", 0.5).unwrap();
    for c in ["blog says so", "forum says so", "rumour"] {
        g.claim(c).unwrap();
    }
    g.support("blog says so", &["blog post", "forum says so"])
        .unwrap();
    g.support("forum says so", &["forum post", "blog says so"])
        .unwrap();
    g.support("rumour", &["blog says so"]).unwrap();
    g.support("rumour", &["forum says so"]).unwrap();
    let loop_only = g.snapshot(&[INDEPENDENT]).unwrap();
    assert!(loop_only.claims.iter().all(|c| !c.holds));

    // Ground the forum in a memo. Support now travels round to the blog.
    g.support("forum says so", &["forum post", "memo"]).unwrap();
    let grounded = g.snapshot(&[INDEPENDENT]).unwrap();
    assert_eq!(
        grounded.claim("forum says so").support,
        [["forum post", "memo"]]
    );
    assert_eq!(
        grounded.claim("blog says so").support,
        [["blog post", "forum post", "memo"]]
    );
    let rumour = grounded.claim("rumour");
    assert_eq!(rumour.support, [["forum post", "memo"]]);
    assert_eq!(rumour.disjoint_supports, 1);
    close(rumour.some_support_stands.unwrap(), 0.45);
    close(by_worlds(&mut g, &[INDEPENDENT], "rumour"), 0.45);

    g.retract("memo").unwrap();
    let gone = g.snapshot(&[INDEPENDENT]).unwrap();
    assert!(gone.claims.iter().all(|c| !c.holds));
    assert!(gone.links.iter().all(|l| !l.active));
    g.restore("memo").unwrap();
    assert_eq!(g.snapshot(&[INDEPENDENT]).unwrap().claims, grounded.claims);
}

#[test]
fn rewiring_rebuilds_only_what_is_downstream() {
    let mut g = depot();
    let before = g.snapshot(&[LOCAL, INDEPENDENT]).unwrap();
    g.observe("Gazette report", 0.9).unwrap();
    g.support(SAID, &["Gazette report"]).unwrap();
    let after = g.snapshot(&[LOCAL, INDEPENDENT]).unwrap();
    // The new leaf, the quotation, the claim it feeds and the clash.
    assert_eq!(after.calls["label"], 4);
    assert_eq!(after.claim(SAID).support.len(), 4);
    assert_eq!(after.claim(BEFORE).disjoint_supports, 2);
    assert!(after.links.iter().any(|l| l.id == "c1.4" && l.active));
    assert_eq!(after.claim(AFTER), before.claim(AFTER));
    let known = |s: &Snapshot| s.claims.iter().map(|c| c.id.clone()).collect::<Vec<_>>();
    assert_eq!(known(&before), known(&after));
}

#[test]
fn an_assumption_alone_leaves_nothing_to_doubt() {
    let mut g = Graph::new();
    g.independent(INDEPENDENT).unwrap();
    g.assume("Euclid's fifth postulate").unwrap();
    g.claim("angles of a triangle sum to two right angles")
        .unwrap();
    g.support(
        "angles of a triangle sum to two right angles",
        &["Euclid's fifth postulate"],
    )
    .unwrap();
    let granted = g
        .snapshot(&["Euclid's fifth postulate", INDEPENDENT])
        .unwrap();
    let c = &granted.claims[0];
    assert!(c.holds && c.origins.is_empty() && c.cuts.is_empty());
    assert_eq!(c.disjoint_supports, 1);
    assert_eq!(c.some_support_stands.unwrap(), 1.);
    assert_eq!(c.naive_some_support_stands.unwrap(), 1.);
    let withheld = g.snapshot(&[INDEPENDENT]).unwrap();
    assert!(!withheld.claims[0].holds);
    assert_eq!(withheld.claims[0].some_support_stands.unwrap(), 0.);
}

/// Any two of three. Every pair of supports shares a leaf, yet no single
/// retraction loses the claim.
#[test]
fn disjoint_supports_and_cuts_measure_different_things() {
    let mut g = Graph::new();
    g.independent(INDEPENDENT).unwrap();
    for leaf in ["a", "b", "c"] {
        g.observe(leaf, 0.7).unwrap();
    }
    g.claim("quorum").unwrap();
    for pair in [["a", "b"], ["b", "c"], ["a", "c"]] {
        g.support("quorum", &pair).unwrap();
    }
    let s = g.snapshot(&[INDEPENDENT]).unwrap();
    let q = s.claim("quorum");
    assert_eq!(q.disjoint_supports, 1);
    assert_eq!(q.cuts, [["a", "b"], ["a", "c"], ["b", "c"]]);
    close(q.some_support_stands.unwrap(), 0.784);
    close(by_worlds(&mut g, &[INDEPENDENT], "quorum"), 0.784);
}

#[test]
fn malformed_edits_are_refused() {
    let mut g = depot();
    // Independence is declared once and supports nothing.
    assert!(g.independent("again").is_err());
    assert!(g.support(BEFORE, &[INDEPENDENT]).is_err());
    let nodes = g.snapshot(&[INDEPENDENT]).unwrap().links.len();
    assert!(g.conflict("orphan", &["nobody"]).is_err());
    assert!(g.conflict("orphan", &[]).is_err());
    assert!(g.conflict("orphan", &[BEFORE, AFTER]).is_ok());
    assert_eq!(g.snapshot(&[INDEPENDENT]).unwrap().links.len(), nodes + 1);
    assert!(g.observe(RELIABLE, 0.5).is_err());
    assert!(g.observe("new", 1.5).is_err());
    assert!(g.observe("nan", f64::NAN).is_err());
    assert!(g.retract(LOCAL).is_err());
    assert!(g.retract(BEFORE).is_err());
    assert!(g.retract("nobody").is_err());
    assert!(g.support(LOG, &[RELIABLE]).is_err());
    assert!(g.support(BEFORE, &[]).is_err());
    assert!(g.support(BEFORE, &["nobody"]).is_err());
    assert!(g.snapshot(&[LOG]).is_err());
    assert!(g.snapshot(&["nobody"]).is_err());
}

/// Random graphs, cycles allowed. For every combination of retractions the
/// labels must agree with plain forward chaining from the standing leaves.
#[test]
fn labels_match_forward_chaining() {
    let mut seed = 0x2014_0613_u64;
    let mut next = |n: usize| {
        seed = seed
            .wrapping_mul(6364136223846793005)
            .wrapping_add(1442695040888963407);
        (seed >> 33) as usize % n
    };
    for _ in 0..60 {
        let leaves = 2 + next(4);
        let claims = 1 + next(5);
        let name = |i: usize| format!("n{i}");
        let mut g = Graph::new();
        g.independent(INDEPENDENT).unwrap();
        for i in 0..leaves {
            g.observe(&name(i), (1 + next(9)) as f64 / 10.).unwrap();
        }
        let mut rules = vec![];
        for c in leaves..leaves + claims {
            g.claim(&name(c)).unwrap();
        }
        for c in leaves..leaves + claims {
            for _ in 0..next(3) {
                let mut body = (0..1 + next(3))
                    .map(|_| next(leaves + claims))
                    .collect::<Vec<_>>();
                body.sort_unstable();
                body.dedup();
                let names = body.iter().map(|&i| name(i)).collect::<Vec<_>>();
                g.support(
                    &name(c),
                    &names.iter().map(String::as_str).collect::<Vec<_>>(),
                )
                .unwrap();
                rules.push((c, body));
            }
        }
        let mut expected = vec![0.; claims];
        for world in 0..1usize << leaves {
            let mut on = (0..leaves + claims)
                .map(|i| i < leaves && world >> i & 1 == 1)
                .collect::<Vec<_>>();
            while let Some(&(c, _)) = rules
                .iter()
                .find(|(c, body)| !on[*c] && body.iter().all(|&i| on[i]))
            {
                on[c] = true;
            }
            for (i, &right) in on.iter().enumerate().take(leaves) {
                if right {
                    g.restore(&name(i)).unwrap();
                } else {
                    g.retract(&name(i)).unwrap();
                }
            }
            let s = g.snapshot(&[INDEPENDENT]).unwrap();
            let weight = s
                .leaves
                .iter()
                .filter_map(|l| l.credence.map(|p| if l.r#in { p } else { 1. - p }))
                .product::<f64>();
            for (k, claim) in s.claims.iter().enumerate() {
                assert_eq!(claim.holds, on[leaves + k], "{rules:?} in world {world}");
                if claim.holds {
                    expected[k] += weight;
                }
            }
        }
        for i in 0..leaves {
            g.restore(&name(i)).unwrap();
        }
        for (claim, p) in g
            .snapshot(&[INDEPENDENT])
            .unwrap()
            .claims
            .iter()
            .zip(expected)
        {
            close(claim.some_support_stands.unwrap(), p);
            // The quick check agrees with the full snapshot, and its witness
            // is one of the listed supports.
            let quick = g.check(&[INDEPENDENT], &claim.name).unwrap();
            assert_eq!(quick.status, claim.status);
            match quick.witness {
                Some(w) => assert!(claim.support.contains(&w), "{w:?} in {:?}", claim.support),
                None => assert!(!claim.holds),
            }
            assert!(claim.cuts.iter().all(|cut| !cut.is_empty()));
        }
    }
}
