//! Replay each proposed change against the support graph.
use factgraph::support::Graph;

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
fn conflict(rules: usize, world: usize) -> bool {
    let [x, y, z, w, a, b] = std::array::from_fn(|i| present(world, i));
    let on = |i| present(rules, i);
    let report_seed = x && (a || y);
    let copy_seed = (on(2) && b) || (on(3) && y && w);
    let report = report_seed || (on(0) && copy_seed);
    let copy = copy_seed || (on(1) && report_seed);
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
