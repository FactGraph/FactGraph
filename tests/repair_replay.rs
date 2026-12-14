//! Replay each proposed change against the support graph.
use factgraph::support::{Graph, Status};

#[test]
fn dropping_a_warrant_can_uncover_a_second_justification() {
    let mut g = Graph::new();
    for name in ["x", "y", "z"] {
        g.observe(name, 0.8).unwrap();
    }
    g.assume("A").unwrap();
    g.claim("reported").unwrap();
    g.support("reported", &["x", "A"]).unwrap();
    g.support("reported", &["x", "y"]).unwrap();
    g.conflict("clash", &["reported", "z"]).unwrap();

    // With A fixed, x suffices. Giving up A leaves x AND y available.
    let s = g.snapshot(&["A"]).unwrap();
    let w = g.snapshot(&[]).unwrap();
    assert_eq!(w.nogoods, [["x", "y", "z"]]);
    assert_eq!(s.repairs, [vec!["x"], vec!["z"], vec!["y", "A"]]);
}

const LEAVES: [&str; 6] = ["x", "y", "z", "w", "A", "B"];
const WORLDS: usize = 1 << LEAVES.len();

fn present(mask: usize, bit: usize) -> bool {
    mask & (1 << bit) != 0
}

/// Six optional rules. Some create cycles or a second cause of conflict.
fn network(rules: usize) -> Graph {
    let mut g = Graph::new();
    for name in &LEAVES[..4] {
        g.observe(name, 0.75).unwrap();
    }
    for name in &LEAVES[4..] {
        g.assume(name).unwrap();
    }
    g.claim("report").unwrap();
    g.claim("copy").unwrap();
    g.support("report", &["x", "A"]).unwrap();
    g.support("report", &["x", "y"]).unwrap();
    g.conflict("dispute", &["report", "z"]).unwrap();
    if present(rules, 0) {
        g.support("report", &["copy"]).unwrap();
    }
    if present(rules, 1) {
        g.support("copy", &["report"]).unwrap();
    }
    if present(rules, 2) {
        g.support("copy", &["B"]).unwrap();
    }
    if present(rules, 3) {
        g.support("copy", &["y", "w"]).unwrap();
    }
    if present(rules, 4) {
        g.conflict("dispute about copy", &["copy", "w"]).unwrap();
    }
    if present(rules, 5) {
        g.conflict("dispute about assumptions", &["A", "B"])
            .unwrap();
    }
    g
}

/// Evaluate the rules directly. A citation cycle needs a source outside the loop.
fn sources(rules: usize, world: usize) -> [bool; 2] {
    let [x, y, _, w, a, b] = std::array::from_fn(|i| present(world, i));
    let on = |i| present(rules, i);
    let report_seed = x && (a || y);
    let copy_seed = (on(2) && b) || (on(3) && y && w);
    let report = report_seed || (on(0) && copy_seed);
    let copy = copy_seed || (on(1) && report_seed);
    [report, copy]
}

fn conflict(rules: usize, world: usize) -> bool {
    let [report, copy] = sources(rules, world);
    let [_, _, z, w, a, b] = std::array::from_fn(|i| present(world, i));
    let on = |i| present(rules, i);
    (report && z) || (on(4) && copy && w) || (on(5) && a && b)
}

fn mask(names: &[String]) -> usize {
    let mut bits = 0;
    for name in names {
        let i = LEAVES.iter().position(|leaf| leaf == name).unwrap();
        assert!(!present(bits, i), "repeated leaf {name}");
        bits |= 1 << i;
    }
    bits
}

#[test]
fn replay_all_withdrawals_including_changes_to_assumptions() {
    for rules in 0..64 {
        let mut g = network(rules);
        let mut clashes = [false; WORLDS];
        let mut repairs = vec![vec![]; WORLDS];
        // Visit every possible state of one live incremental graph.
        for step in 0..WORLDS {
            let world = step ^ (step >> 1);
            for (i, name) in LEAVES[..4].iter().enumerate() {
                if present(world, i) {
                    g.restore(name).unwrap();
                } else {
                    g.retract(name).unwrap();
                }
            }
            let view: Vec<_> = LEAVES
                .iter()
                .enumerate()
                .skip(4)
                .filter_map(|(i, &name)| present(world, i).then_some(name))
                .collect();
            let s = g.snapshot(&view).unwrap();
            clashes[world] = !s.conflicts.is_empty();
            assert_eq!(
                clashes[world],
                conflict(rules, world),
                "rules {rules}, world {world}"
            );
            repairs[world] = s.repairs.iter().map(|r| mask(r)).collect();
            repairs[world].sort_unstable();
        }
        // Try every subset of the active leaves. Use the conflicts seen on
        // replay, without reading any support labels or calling the cut code.
        for world in 0..WORLDS {
            let clears = |d: usize| d & world == d && !clashes[world ^ d];
            let expected: Vec<_> = (1..WORLDS)
                .filter(|&d| clears(d) && !(0..d).any(|s| s & d == s && clears(s)))
                .collect();
            assert_eq!(repairs[world], expected, "rules {rules}, world {world}");
        }
    }
}

#[test]
fn the_probability_assumption_cannot_leave_a_dangling_conflict() {
    let mut g = Graph::new();
    g.independent("premise").unwrap();
    g.observe("x", 0.8).unwrap();
    let before = g.catalogue().len();
    assert!(g.conflict("test", &["x", "premise"]).is_err());
    assert_eq!(g.catalogue().len(), before);
}

// Try each partition of the six leaves into standing, offered and withheld.
// Work from complete truth tables so the reference side never reads a label.
const OBS: usize = 0b001111;

fn names(bits: usize) -> Vec<&'static str> {
    LEAVES
        .iter()
        .enumerate()
        .filter_map(|(i, &n)| present(bits, i).then_some(n))
        .collect()
}

fn minimal_worlds(available: usize, holds: impl Fn(usize) -> bool) -> Vec<usize> {
    (0..WORLDS)
        .filter(|&d| d & available == d && holds(d) && !(0..d).any(|s| s & d == s && holds(s)))
        .collect()
}

fn verdict([yes, no]: [bool; 2]) -> Status {
    match (yes, no) {
        (false, false) => Status::Open,
        (true, false) => Status::Supported,
        (false, true) => Status::Refuted,
        (true, true) => Status::Contested,
    }
}

#[test]
fn replay_offers_for_both_sides_of_a_disputed_claim() {
    let mut partitions = 0;
    for rules in 0..64 {
        let mut g = network(rules);
        g.oppose("source conflict", "report", "copy").unwrap();
        g.claim("yes").unwrap();
        g.claim("no").unwrap();
        g.oppose("verdict", "yes", "no").unwrap();
        g.support("yes", &["report", "z"]).unwrap();
        g.support("no", &["copy", "w"]).unwrap();
        if present(rules, 4) {
            g.support("yes", &["x", "w"]).unwrap();
        }
        if present(rules, 2) {
            g.support("no", &["x", "B"]).unwrap();
        }
        let clashes = |world: usize| {
            let grants = world & !OBS;
            conflict(rules, grants) || sources(rules, grants) == [true, true]
        };
        let direct = |s| {
            [
                present(rules, 4) && present(s, 0) && present(s, 3),
                present(rules, 2) && present(s, 0) && present(s, 5),
            ]
        };
        let answer = |s| {
            let [report, copy] = sources(rules, s);
            let [yes, no] = direct(s);
            [yes || report && present(s, 2), no || copy && present(s, 3)]
        };
        let routes = [0, 1].map(|i| minimal_worlds(WORLDS - 1, |s| answer(s)[i]));

        for world in 0..WORLDS {
            for (i, name) in LEAVES[..4].iter().enumerate() {
                if present(world, i) {
                    g.restore(name).unwrap();
                } else {
                    g.retract(name).unwrap();
                }
            }
            for offer in (0..WORLDS).filter(|o| o & world == 0) {
                partitions += 1;
                let query = g.missing(&names(world & !OBS), "yes", &names(offer));
                if clashes(world) {
                    assert!(query.is_err());
                    continue;
                }
                let q = query.unwrap();
                assert_eq!(q.status, verdict(answer(world)));
                for (i, side) in [q.support, q.opposite.unwrap()].into_iter().enumerate() {
                    assert_eq!(side.holds, answer(world)[i]);
                    assert_eq!(side.declared, routes[i].len());
                    let mut want = minimal_worlds(offer, |d| answer(world | d)[i]);
                    want.retain(|&d| d != 0);
                    let n = want.len();
                    want.retain(|&d| !clashes(world | d));
                    assert_eq!(side.contradictory, n - want.len());
                    let mut got = Vec::new();
                    for a in side.additions {
                        let obs = mask(&a.observations);
                        let assumptions = mask(&a.assumptions);
                        assert_eq!(obs & !OBS | assumptions & OBS, 0);
                        let d = obs | assumptions;
                        got.push(d);
                        let next = world | d;
                        assert_eq!(a.status, verdict(answer(next)));
                        let mut actual: Vec<_> = a.routes.iter().map(|r| mask(r)).collect();
                        actual.sort_unstable();
                        let expected: Vec<_> = routes[i]
                            .iter()
                            .copied()
                            .filter(|r| r & next == *r)
                            .collect();
                        assert_eq!(actual, expected);
                        // When the two sources disagree, only a direct rule bypasses them.
                        let contested = sources(rules, next) == [true, true];
                        assert_eq!(a.avoids_contested_steps, !contested || direct(next)[i]);
                        assert_eq!(!a.disputed.is_empty(), contested && present(next, i + 2));
                    }
                    got.sort_unstable();
                    assert_eq!(
                        got, want,
                        "rules {rules}, world {world}, offer {offer}, side {i}"
                    );
                }
            }
        }
    }
    assert_eq!(partitions, 64 * 3usize.pow(6));
}
