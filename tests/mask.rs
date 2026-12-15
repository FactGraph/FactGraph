use factgraph::support::Graph;

#[test]
fn mask_matches_witnesses_with_cycles_and_withdrawals() {
    let mut g = Graph::new();
    g.observe("o", 1.).unwrap();
    g.assume("a").unwrap();
    g.claim("back").unwrap();
    g.claim("front").unwrap();
    g.support("back", &["front"]).unwrap();
    g.support("front", &["back"]).unwrap();
    g.support("front", &["o", "a"]).unwrap();
    assert!(g.supported_mask(&["o"]).is_err());
    assert!(g.supported_mask(&["bad"]).is_err());
    for step in 0..3 {
        if step == 1 {
            g.retract("o").unwrap();
        }
        if step == 2 {
            g.restore("o").unwrap();
        }
        for v in [&[][..], &["a"][..]] {
            let bits = g.supported_mask(v).unwrap();
            assert_eq!(bits[2], step != 1 && !v.is_empty());
            for (i, name) in ["o", "a", "back", "front"].iter().enumerate() {
                assert_eq!(bits[i], g.check(v, name).unwrap().witness.is_some());
            }
        }
    }
}
