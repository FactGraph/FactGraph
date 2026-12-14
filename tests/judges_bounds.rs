//! Try to break the claims in experiments/010-judges/CHECKS.md.
#[path = "../experiments/010-judges/case.rs"]
mod case;
use case::{
    verify::{self, Table},
    *,
};
use factgraph::{
    computation::{self, Checked},
    support::Status::*,
};
use serde_json::{Value, json};
use sha2::{Digest, Sha256};

const SOURCE: &[u8] = include_bytes!("../experiments/010-judges/solve.py");
const INPUT: &[u8] = include_bytes!("../experiments/010-judges/forecast.json");
const OUTPUT: &[u8] = include_bytes!("../experiments/010-judges/bounds.json");
const RECEIPT: &[u8] = include_bytes!("../experiments/010-judges/run.json");

fn bytes(
    receipt: &[u8],
    source: &[u8],
    input: &[u8],
    output: &[u8],
) -> Result<Checked<verify::Verified>, String> {
    computation::check(
        receipt,
        ("solve.py", source),
        ("forecast.json", input),
        ("bounds.json", output),
        verify::verify,
    )
}

fn changed(change: impl FnOnce(&mut Value, &mut Value)) -> String {
    let mut input = serde_json::from_slice(INPUT).unwrap();
    let mut output = serde_json::from_slice(OUTPUT).unwrap();
    change(&mut input, &mut output);
    let input = serde_json::to_vec(&input).unwrap();
    let output = serde_json::to_vec(&output).unwrap();
    let mut r: Value = serde_json::from_slice(RECEIPT).unwrap();
    r["input"]["sha256"] = json!(format!("{:x}", Sha256::digest(&input)));
    r["output"]["sha256"] = json!(format!("{:x}", Sha256::digest(&output)));
    bytes(&serde_json::to_vec(&r).unwrap(), SOURCE, &input, &output).unwrap_err()
}

#[test]
fn check_the_whole_receipt_before_importing() {
    for (i, role) in ["source", "input", "output"].iter().enumerate() {
        let mut files = [SOURCE.to_vec(), INPUT.to_vec(), OUTPUT.to_vec()];
        files[i][0] ^= 1;
        let err = bytes(RECEIPT, &files[0], &files[1], &files[2]).unwrap_err();
        assert_eq!(err, format!("{role} SHA-256 mismatch"));
    }
}

#[test]
fn a_new_receipt_cannot_make_a_different_problem_fit() {
    assert!(changed(|i, _| i["weights"] = json!([80, 41, 279])).contains("outside"));
    assert!(changed(|i, _| i["scores"] = json!([-1, 1, 0])).contains("outside"));
    assert!(changed(|i, _| i["scores"][2] = json!(true)).contains("invalid input"));
    assert!(changed(|_, o| o["per"] = json!(100)).contains("outside"));
    assert!(changed(|_, o| o["score_sum_per_judge"] = json!(199)).contains("expected score"));
    assert!(changed(|_, o| o["rows"][3]["requires"] = json!(["scores"])).contains("conditions"));
    assert!(
        changed(|_, o| o["rows"][1]["requires"] = json!(["not-mapped"])).contains("invalid output")
    );
    assert!(changed(|_, o| o["rows"][1]["extra"] = json!(false)).contains("invalid output"));
    assert!(
        changed(|_, o| {
            o["rows"].as_array_mut().unwrap().pop();
        })
        .contains("invalid output")
    );
    assert!(
        changed(|_, o| {
            let row = o["rows"][0].clone();
            o["rows"].as_array_mut().unwrap().push(row);
        })
        .contains("invalid output")
    );
}

// There is no reason to accept a numerically correct answer accompanied
// by evidence that does not establish it.
#[test]
fn an_attainable_endpoint_need_not_be_sharp() {
    // Thirty-two is attainable (the independent forecast), but the
    // maximum under just the two covariance tests is thirty-four.
    let valid_but_weaker = changed(|_, o| {
        o["rows"][3]["negative"]["upper"] = o["rows"][4]["negative"]["upper"].clone()
    });
    assert!(valid_but_weaker.contains("wrong endpoint"));
    let invalid = changed(|_, o| o["rows"][0]["both"]["upper"]["table"][0][0] = json!(65535));
    assert!(invalid.contains("bad endpoint witness"));
    let wrong_event = changed(|_, o| {
        o["rows"][3]["negative"]["upper"]["table"] =
            o["rows"][3]["negative"]["lower"]["table"].clone()
    });
    assert!(wrong_event.contains("bad endpoint witness"));
    // Marginals and negative count match, yet independence fails.
    let wrong_scope = changed(|_, o| {
        o["rows"][4]["negative"]["upper"]["table"] =
            json!([[16, 0, 64], [16, 4, 20], [48, 36, 196]])
    });
    assert!(wrong_scope.contains("bad endpoint witness"));
}

#[test]
fn each_numeric_result_carries_its_own_conditions() {
    let run = verify::recorded().unwrap();
    assert_eq!(run.value().tables_checked, [1447341, 5306, 23821, 190, 1]);
    let g = graph(&run).unwrap();
    let report = report(&run).unwrap();
    assert_eq!(report.catalogue.iter().filter(|e| e.record).count(), 1);
    assert_eq!(report.run.id, run.id());
    let mut checked = 0;
    for node in &report.catalogue {
        let Some(scope) = &node.scope else { continue };
        checked += 1;
        assert_eq!(scope.record, run.id());
        assert_eq!(g.conditions(&node.name).unwrap(), scope.conditions);
        let granted: Vec<_> = scope.conditions.iter().map(String::as_str).collect();
        assert!(granted.contains(&MARGINS));
        assert_eq!(granted.contains(&GRID), node.name != MEAN);
        assert_eq!(
            granted.contains(&SCALE),
            node.name == MEAN
                || node.name == JOINT_SET
                || node.name.contains("negative mean")
                || node.name.starts_with("scores /")
                || node.name.starts_with("both /")
        );
        assert_eq!(g.check(&granted, &node.name).unwrap().status, Supported);
        for k in 0..granted.len() {
            let mut missing = granted.clone();
            missing.remove(k);
            assert_eq!(g.check(&missing, &node.name).unwrap().status, Open);
        }
    }
    assert_eq!(checked, 12);
    assert_eq!(report.readings.len(), 5);
    for (k, r) in report.readings.iter().enumerate() {
        assert_eq!(r.four, if k >= 2 { Supported } else { Open });
        assert_eq!(r.eight, if k == 4 { Supported } else { Open });
        assert_eq!(r.mean, Supported);
        assert_eq!(r.merits, Open);
        let snap = g.snapshot(VIEWS[k]).unwrap();
        assert!(snap.claim(FOUR).some_support_stands.is_none());
        assert_eq!(snap.claim(FOUR).status, r.four);
    }
}

#[test]
fn declining_a_rule_and_withdrawing_a_calculation_are_different_edits() {
    let run = verify::recorded().unwrap();
    let mut g = graph(&run).unwrap();
    for assumption in [INDICATORS, INDEPENDENT] {
        let view = [MARGINS, GRID, assumption];
        assert_eq!(g.check(&view, FOUR).unwrap().status, Supported);
        for claim in [MEAN, EIGHT, ABOVE] {
            assert_eq!(g.check(&view, claim).unwrap().status, Open);
        }
    }
    // The numerical checker over the grid is separate from the proof
    // over real tables. It cannot silently certify the latter class.
    let continuous = [MARGINS, SCALE, INDEPENDENT];
    assert_eq!(g.check(&continuous, MEAN).unwrap().status, Supported);
    assert_eq!(g.check(&continuous, FOUR).unwrap().status, Open);
    let view = VIEWS[4];
    let before = g.snapshot(view).unwrap();
    g.retract(run.id()).unwrap();
    for name in [MEAN, FOUR, EIGHT] {
        assert_eq!(before.claim(name).status, Supported);
        assert_eq!(g.check(view, name).unwrap().status, Open);
    }
    assert_eq!(g.check(view, RULE).unwrap().status, Supported);
    g.restore(run.id()).unwrap();
    let after = g.snapshot(view).unwrap();
    for name in [MEAN, FOUR, EIGHT, MERITS] {
        assert_eq!(before.claim(name).support, after.claim(name).support);
        assert_eq!(before.claim(name).status, after.claim(name).status);
    }
}

#[test]
fn changes_to_the_set_of_forecasts_invalidate_the_question_plan() {
    let run = verify::recorded().unwrap();
    let build = || graph(&run).unwrap();
    let mut reversed = VIEWS[3].to_vec();
    reversed.reverse();
    assert!(inquiry(&run, build(), &reversed).is_ok());
    for i in 0..VIEWS[3].len() {
        let mut missing = VIEWS[3].to_vec();
        missing.remove(i);
        assert!(inquiry(&run, build(), &missing).is_err());
    }
    let mut more = VIEWS[3].to_vec();
    more.push(INDEPENDENT);
    assert!(inquiry(&run, build(), &more).is_err());
    let mut g = build();
    g.retract(run.id()).unwrap();
    assert!(inquiry(&run, g, VIEWS[3]).is_err());

    // Remove the indicator condition. The independent table and this
    // table both predict four double draws, yet this one has 48 losses.
    let t: Table = [[0, 24, 56], [24, 4, 12], [56, 12, 212]];
    for (j, total) in [80, 40, 280].into_iter().enumerate() {
        assert_eq!(t[j].iter().sum::<u16>(), total);
        assert_eq!(t.iter().map(|r| r[j]).sum::<u16>(), total);
    }
    assert_eq!(t[0][0] + t[2][2], 100 + t[0][2] + t[2][0]);
    assert_eq!(t[1][1], 4);
    assert_eq!(t[0][0] + t[0][1] + t[1][0], 48);
}

// Independent checks of the two exact-forecast classes. In particular,
// comparing just one table from each can suggest a false separator.
#[test]
fn all_joint_forecasts_count_in_the_reply_sets() {
    let run = verify::recorded().unwrap();
    let inquiry = report(&run).unwrap().inquiry;
    assert_eq!(inquiry.conditions, VIEWS[3]);
    assert_eq!(inquiry.record, run.id());
    assert_eq!(inquiry.class_sizes, [153, 37]);
    assert_eq!(inquiry.plan.cost, Some(2));
    assert_eq!(inquiry.plan.bundles, vec![vec![DRAW_CHECK]]);
    assert_eq!(inquiry.without_joint_counts.cost, None);
    assert_eq!(inquiry.with_uncertain_replies.indistinguishable, [(0, 1)]);
    let ad = &inquiry.candidates[2];
    let dd = &inquiry.candidates[3];
    assert!(ad.replies().iter().all(|r| r.contains(&"0".to_string())));
    let parse = |v: &Vec<String>| {
        v.iter()
            .map(|s| s.parse::<u16>().unwrap())
            .collect::<Vec<_>>()
    };
    assert_eq!(
        parse(&dd.replies()[0]),
        (4..=36).step_by(2).collect::<Vec<_>>()
    );
    assert_eq!(parse(&dd.replies()[1]), [0, 2]);
    let [lo, hi] = inquiry.examples;
    assert_ne!(lo[0][1], hi[0][1]);
    let counter: Table = [[16, 0, 64], [18, 0, 22], [46, 40, 194]];
    assert_eq!(lo[0][1], counter[0][1]);
    for t in [lo, hi, counter] {
        for (j, total) in [80, 40, 280].into_iter().enumerate() {
            assert_eq!(t[j].iter().sum::<u16>(), total);
            assert_eq!(t.iter().map(|r| r[j]).sum::<u16>(), total);
        }
        let neg = t[0][0] + t[0][1] + t[1][0];
        assert_eq!(t[0][0], 16);
        assert_eq!(2 * neg + t[1][1], 68);
        assert_eq!(t[2][2], 160 + t[1][1] + neg);
        assert_eq!(neg, if t == lo { 16 } else { 34 });
    }
}
