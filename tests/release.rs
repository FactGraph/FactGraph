//! Integration checks against the pinned releases. Run ./data/fetch.sh first.
use factgraph::graph::{Engine, Scenario};

#[test]
fn real_data_edits_and_dependencies() {
    let mut engine = Engine::new();
    let mut s = Scenario::default();
    let base = engine.evaluate(s.clone()).unwrap();
    assert_eq!(engine.catalog["nodes"], 1619);
    assert_eq!(base["calls"]["membership"], 1619);
    assert_eq!(base["out"]["log_bf"], 0.);
    assert_eq!(base["candle"], base["mimic"]);
    assert!((base["candle"]["mean"].as_f64().unwrap() - 0.332258).abs() < 1e-5);
    assert!((base["candle"]["sd"].as_f64().unwrap() - 0.018212).abs() < 1e-5);
    assert!(base["gain"][6].as_f64().unwrap() > 0.97);
    let odds = &base["coalitions"];
    assert_eq!(odds.as_array().unwrap().len(), 128);
    let mut best = (0, 0.);
    for i in 1..7 {
        for j in 0..i {
            let (a, b) = (1usize << i, 1usize << j);
            let gap = (odds[a | b].as_f64().unwrap()
                - odds[a].as_f64().unwrap()
                - odds[b].as_f64().unwrap())
            .abs();
            if gap > best.1 {
                best = (a | b, gap)
            }
        }
    }
    assert_eq!(best.0, 72);
    assert!((best.1 - 26.76019).abs() < 1e-4);
    s.mask = 127;
    let all = engine.evaluate(s.clone()).unwrap();
    assert_eq!(all["calls"]["membership"], 8);
    assert!(all["calls"]["covariance"].is_null());
    assert!(all["calls"]["subsets"].is_null());
    assert!((all["out"]["log_bf"].as_f64().unwrap() - 37.40494).abs() < 1e-5);
    s.split = true;
    let independent = engine.evaluate(s.clone()).unwrap();
    assert!((independent["out"]["log_bf"].as_f64().unwrap() - 6.97875).abs() < 1e-5);
    assert_eq!(independent["scales"], all["scales"]);
    assert_eq!(independent["gain"], all["gain"]);
    s.omit = vec![14, 14];
    let one = engine.evaluate(s.clone()).unwrap();
    assert_eq!(one["calls"]["membership"], 3);
    assert!(one["out"]["residual"][14].is_null());
    assert_ne!(one["out"]["joint"]["mean"], all["out"]["joint"]["mean"]);
    assert!(
        engine.evaluate(s.clone()).unwrap()["calls"]
            .as_object()
            .unwrap()
            .is_empty()
    );
    s.omit = vec![1590];
    assert!(engine.evaluate(s).is_err());
    let reset = engine.evaluate(Scenario::default()).unwrap();
    assert_eq!(reset["out"], base["out"]);
    let edited = Scenario {
        width: 50,
        omit: vec![1, 4, 9, 106, 209],
        ..Scenario::default()
    };
    let tied = engine.evaluate(edited).unwrap();
    assert_eq!(tied["out"]["log_bf"], 0.);
    assert_eq!(tied["candle"], tied["mimic"]);
}
