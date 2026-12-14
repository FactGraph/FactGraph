//! Size of the output is independent of the cost of verifying one decision.
use factgraph::support::Graph;
use std::time::Instant;

#[test]
fn count_explanations_on_disjoint_pairs() {
    // A modest cap keeps the eager reference solver fast even on a cold build.
    for n in 1..=10 {
        let mut g = Graph::new();
        g.independent("independent").unwrap();
        g.claim("pass").unwrap();
        for k in 0..n {
            let a = format!("a{k}");
            let b = format!("b{k}");
            g.observe(&a, 0.5).unwrap();
            g.observe(&b, 0.5).unwrap();
            g.support("pass", &[&a, &b]).unwrap();
        }
        let then = Instant::now();
        let view = g.snapshot(&["independent"]).unwrap();
        let elapsed = then.elapsed();
        let p = view.claim("pass");
        assert_eq!(p.support.len(), n);
        assert_eq!(p.cuts.len(), 1 << n);
        assert_eq!(p.disjoint_supports, n);
        assert_eq!(
            p.some_support_stands.unwrap(),
            1.0 - 0.75_f64.powi(n as i32)
        );
        assert!(p.cuts.iter().all(|c| c.len() == n));
        let bytes = serde_json::to_vec(&p.cuts).unwrap().len();
        eprintln!(
            "{n} pairs, {} cuts, {bytes} bytes, {elapsed:?} to snapshot",
            p.cuts.len()
        );
    }
}

/// With n independent pairs we can force either 2^n cuts or 2^n supports.
/// Verify the reported witness directly from the pair structure.
#[test]
fn one_witness_without_enumerating_the_alternatives() {
    use factgraph::support::Status::{Open, Supported};
    for all in [false, true] {
        for n in [40, 512] {
            let mut g = Graph::new();
            g.independent("independent").unwrap();
            // Add the target last for the layered case.
            if !all {
                g.claim("pass").unwrap();
            }
            let mut names = vec![];
            for i in 0..n {
                let (a, b) = (format!("a{i}"), format!("b{i}"));
                g.observe(&a, 0.5).unwrap();
                g.observe(&b, 0.5).unwrap();
                if all {
                    let pair = format!("pair{i}");
                    g.claim(&pair).unwrap();
                    g.support(&pair, &[&a]).unwrap();
                    g.support(&pair, &[&b]).unwrap();
                    names.push(pair);
                } else {
                    g.support("pass", &[&a, &b]).unwrap();
                }
            }
            if all {
                g.claim("pass").unwrap();
                g.support(
                    "pass",
                    &names.iter().map(String::as_str).collect::<Vec<_>>(),
                )
                .unwrap();
            }
            // Full snapshot intentionally avoided even at 40.
            let before = Instant::now();
            let result = g.check(&[], "pass").unwrap();
            let elapsed = before.elapsed();
            let witness = result.witness.unwrap();
            assert_eq!(result.status, Supported);
            eprintln!(
                "{} {n} pairs: {} witness leaves in {elapsed:?}",
                if all { "all" } else { "any" },
                witness.len()
            );
            assert_eq!(witness.len(), if all { n } else { 2 });
            let hits = (0..n)
                .map(|i| {
                    let a = format!("a{i}");
                    let b = format!("b{i}");
                    usize::from(witness.contains(&a)) + usize::from(witness.contains(&b))
                })
                .collect::<Vec<_>>();
            if all {
                assert!(hits.iter().all(|&c| c == 1));
            } else {
                assert_eq!(hits.iter().filter(|&&c| c == 2).count(), 1);
            }
            // Keep only this witness. Drop one of its members, then reinstate it.
            for i in 0..n {
                for name in [format!("a{i}"), format!("b{i}")] {
                    if !witness.contains(&name) {
                        g.retract(&name).unwrap();
                    }
                }
            }
            assert_eq!(g.check(&[], "pass").unwrap().status, Supported);
            g.retract(&witness[0]).unwrap();
            let absent = g.check(&[], "pass").unwrap();
            assert_eq!((absent.status, absent.witness), (Open, None));
            g.restore(&witness[0]).unwrap();
            assert_eq!(g.check(&[], "pass").unwrap().status, Supported);
        }
    }
}
