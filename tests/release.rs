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

#[test]
fn compare_releases_and_restore_the_original() {
    use factgraph::graph::Edition;
    let mut engine = Engine::new();
    let mut s = Scenario::default();
    let first = engine.evaluate(s.clone()).unwrap();
    assert_eq!(first["edition"], "original");
    assert!(first["revision"].is_null());
    if engine.catalog["hoyt"].is_null() {
        assert!(engine.replay(Edition::Hoyt, s).is_err());
        return;
    }
    let changed: Vec<usize> =
        serde_json::from_value(engine.catalog["hoyt"]["changed"].clone()).unwrap();
    assert_eq!(changed.len(), 113);
    let other = engine.replay(Edition::Hoyt, s.clone()).unwrap();
    assert_eq!(other["edition"], "hoyt");
    assert_eq!(other["revision"], engine.catalog["hoyt"]["source"]);
    assert_eq!(other["calls"]["magnitudes"], 1);
    assert!(other["calls"]["covariance"].is_null());
    assert!(other["calls"]["membership"].is_null());
    assert_eq!(other["candle"], other["mimic"]);
    assert_eq!(other["out"]["log_bf"], 0.);
    assert!((other["candle"]["mean"].as_f64().unwrap() - 0.341359).abs() < 1e-6);
    let back = engine.evaluate(s.clone()).unwrap();
    assert_eq!(first["out"], back["out"]);
    assert_eq!(first["gain"], back["gain"]);
    s.mask = 127;
    let original = engine.evaluate(s.clone()).unwrap();
    let revised = engine.replay(Edition::Hoyt, s.clone()).unwrap();
    assert!((revised["out"]["log_bf"].as_f64().unwrap() - 37.031803).abs() < 1e-5);
    let flagged = |report: &serde_json::Value| {
        report["out"]["residual"]
            .as_array()
            .unwrap()
            .iter()
            .enumerate()
            .filter(|(_, x)| x.as_f64().unwrap().abs() > 3.)
            .map(|(i, _)| engine.catalog["rows"][i]["line"].as_u64().unwrap())
            .collect::<std::collections::BTreeSet<_>>()
    };
    let (old, new) = (flagged(&original), flagged(&revised));
    assert_eq!(old.len(), 11);
    assert_eq!(&old - &new, [124].into());
    assert_eq!(&new - &old, [584].into());
    s.omit = changed;
    let filtered = engine.evaluate(s.clone()).unwrap();
    let same = engine.replay(Edition::Hoyt, s.clone()).unwrap();
    assert_eq!(same["out"], filtered["out"]);
    assert!(same["calls"].as_object().unwrap().is_empty());
    assert_eq!(same["edition"], "hoyt");
    s.omit.pop();
    let different = engine.replay(Edition::Hoyt, s.clone()).unwrap();
    let one = engine.evaluate(s).unwrap();
    assert_ne!(
        different["out"]["joint"]["mean"],
        one["out"]["joint"]["mean"]
    );
    assert_eq!(
        engine.evaluate(Scenario::default()).unwrap()["out"],
        first["out"]
    );
}
