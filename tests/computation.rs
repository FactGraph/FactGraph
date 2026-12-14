//! Test the integrity check separately from the numerical predicates.
use factgraph::computation::{Checked, check};
use factgraph::support::{Graph, Status};
use serde_json::json;
use sha2::{Digest, Sha256};

fn receipt(source: &[u8], input: &[u8], output: &[u8]) -> serde_json::Value {
    let file = |name: &str, bytes: &[u8]| json!({"name":name, "sha256":format!("{:x}", Sha256::digest(bytes))});
    json!({
        "format": "factgraph.run.v1",
        "source": file("model.py", source),
        "input": file("x.json", input),
        "output": file("y.json", output),
        "runtime": "example 1"
    })
}

fn check_double(receipt: &[u8], output: &[u8]) -> Result<Checked<u32>, String> {
    check(
        receipt,
        ("model.py", b"double"),
        ("x.json", b"6"),
        ("y.json", output),
        |x: u32, y: u32| {
            if x.checked_mul(2) == Some(y) {
                Ok(y)
            } else {
                Err("not double".into())
            }
        },
    )
}

#[test]
fn wrong_file_or_role_fails_before_evaluating_a_predicate() {
    let r = receipt(b"double", b"6", b"12").to_string();
    for (source, input, output, role) in [
        ("Double", "6", "12", "source"),
        ("double", "7", "12", "input"),
        ("double", "6", "13", "output"),
        ("double", "6", "12\n", "output"),
        ("double", "12", "6", "input"),
    ] {
        let res = check(
            r.as_bytes(),
            ("model.py", source.as_bytes()),
            ("x.json", input.as_bytes()),
            ("y.json", output.as_bytes()),
            |_: u32, _: u32| -> Result<(), String> { panic!("must not run") },
        );
        assert_eq!(res.unwrap_err(), format!("{role} SHA-256 mismatch"));
    }
}

#[test]
fn even_fresh_digests_can_describe_a_mistake() {
    let r = receipt(b"double", b"6", b"13").to_string();
    assert_eq!(check_double(r.as_bytes(), b"13").unwrap_err(), "not double");
    let r = receipt(b"double", b"6", b"12.01").to_string();
    assert!(check_double(r.as_bytes(), b"12.01").is_err());
}

#[test]
fn reject_unexpected_and_ambiguous_metadata() {
    let r = receipt(b"double", b"6", b"12");
    for (field, value) in [
        ("format", "factgraph.run.v2"),
        ("runtime", "  "),
        ("extra", "unexpected"),
    ] {
        let mut bad = r.clone();
        bad[field] = value.into();
        assert!(check_double(bad.to_string().as_bytes(), b"12").is_err());
    }
    let duplicate = format!(r#"{{"runtime":"other",{}"#, &r.to_string()[1..]);
    assert!(check_double(duplicate.as_bytes(), b"12").is_err());
    let mut bad = r;
    bad["input"]["name"] = "other.json".into();
    assert!(check_double(bad.to_string().as_bytes(), b"12").is_err());
}

#[test]
fn two_checks_of_the_same_artifacts_share_one_record() {
    let mut receipt = receipt(b"double", b"6", b"12");
    let a = check_double(receipt.to_string().as_bytes(), b"12").unwrap();
    receipt["runtime"] = "example 2".into();
    let b = check_double(receipt.to_string().as_bytes(), b"12").unwrap();
    assert_eq!(a.id(), b.id());
    assert_ne!(a.receipt().runtime, b.receipt().runtime);
    assert_eq!(*b.value(), 12);
    let mut g = Graph::new();
    a.record(&mut g, 1.).unwrap();
    assert!(b.record(&mut g, 1.).is_err());
    g.assume("units agree").unwrap();
    g.result("double", a.id(), &["units agree"]).unwrap();
    assert_eq!(g.check(&[], "double").unwrap().status, Status::Open);
    let view = ["units agree"];
    assert_eq!(g.check(&view, "double").unwrap().status, Status::Supported);
    g.retract(b.id()).unwrap();
    assert_eq!(g.check(&view, "double").unwrap().status, Status::Open);
}

#[test]
fn a_vacuous_validator_accepts_a_false_answer() {
    let r = receipt(b"double", b"6", b"13").to_string();
    let unchecked = check(
        r.as_bytes(),
        ("model.py", b"double"),
        ("x.json", b"6"),
        ("y.json", b"13"),
        |_: u32, answer: u32| Ok(answer),
    )
    .unwrap();
    assert_eq!(*unchecked.value(), 13);
    assert!(check_double(r.as_bytes(), b"13").is_err());
}

#[test]
fn two_different_records_can_share_a_failure() {
    let mut g = Graph::new();
    let mut sources = vec![];
    let mut ids = vec![];
    for (name, answer) in [("first", "12"), ("second", "13")] {
        let bytes = answer.as_bytes();
        let r = receipt(b"double", b"6", bytes);
        let run = check(
            r.to_string().as_bytes(),
            ("model.py", b"double"),
            ("x.json", b"6"),
            ("y.json", bytes),
            |_: u32, answer: u32| Ok(answer),
        )
        .unwrap();
        run.record(&mut g, 1.).unwrap();
        ids.push(run.id().to_string());
        let trusted = format!("Trust the program {}", run.receipt().source.sha256);
        if !sources.contains(&trusted) {
            g.assume(&trusted).unwrap();
        }
        g.result(name, run.id(), &[&trusted]).unwrap();
        sources.push(trusted);
    }
    assert_ne!(ids[0], ids[1]);
    assert_eq!(sources[0], sources[1]);
    for name in ["first", "second"] {
        assert_eq!(
            g.check(&[&sources[0]], name).unwrap().status,
            Status::Supported
        );
        assert_eq!(g.check(&[], name).unwrap().status, Status::Open);
    }
}
