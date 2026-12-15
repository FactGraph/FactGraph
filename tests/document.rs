use factgraph::document::Document;
use factgraph::support::Status::{Contested, Open, Refuted, Supported};

const CASE: &str = include_str!("../docs/try/depot.graph");
const IDENTITY: &str = "The guard identified the right van";
const CLOCK: &str = "The log uses UTC";

#[test]
fn the_record_keeps_the_readers_choices() {
    let mut doc = Document::parse(CASE).unwrap();
    let before = doc.reading().unwrap().snapshot;
    assert_eq!(before.claims[0].status, Contested);
    assert_eq!(before.claims[0].support.len(), 3);
    assert_eq!(before.conflicts.len(), 1);

    doc.withdraw(IDENTITY).unwrap();
    let after = doc.reading().unwrap().snapshot;
    assert_eq!(after.claims[0].status, Refuted);
    assert_eq!(after.claims[1].status, Supported);
    assert_eq!(after.claims[2].status, Supported);
    assert!(after.conflicts.is_empty());
    let saved = Document::parse(&format!("{CASE}\nwithout | {IDENTITY}")).unwrap();
    assert_eq!(saved.reading().unwrap().snapshot.claims, after.claims);

    doc.withdraw(CLOCK).unwrap();
    assert_eq!(doc.reading().unwrap().snapshot.claims[0].status, Open);
}

#[test]
fn the_log_might_share_the_source() {
    let edited = CASE.replace(
        " | Gate log at 21:04 ;",
        &format!(" | Gate log at 21:04 ; {IDENTITY} ;"),
    );
    let mut doc = Document::parse(&edited).unwrap();
    doc.withdraw(IDENTITY).unwrap();
    let s = doc.reading().unwrap().snapshot;
    assert_eq!(s.claims[1].status, Open);
    assert_eq!(s.claims[2].status, Supported);
    assert!(
        s.leaves
            .iter()
            .any(|l| l.name.starts_with("Gate log") && l.r#in)
    );
}

#[test]
fn withdrawals_can_set_aside_an_observation_or_an_assumption() {
    for name in ["Courier report", IDENTITY] {
        let mut doc = Document::parse(&format!("{CASE}\nwithout | {name}")).unwrap();
        assert!(doc.withdrawals().iter().any(|n| n == name));
        doc.withdraw(name).unwrap();
        assert!(
            !doc.reading()
                .unwrap()
                .snapshot
                .leaves
                .iter()
                .any(|l| l.name == name && l.r#in)
        );
    }
}

#[test]
fn errors_point_to_the_offending_line() {
    for line in [
        "without | a",
        "without | unknown",
        "support | a | unknown",
        "claim | a",
        "observation | a",
        "claim |",
        "rule | a",
    ] {
        assert!(
            Document::parse(&format!("\n# comment\nclaim | a\n{line}\n"))
                .err()
                .unwrap()
                .starts_with("4: ")
        );
    }
}

#[test]
fn a_comparison_respects_the_saved_view() {
    let mut doc = Document::parse(CASE).unwrap();
    assert!(doc.check_comparison(&[CLOCK.into()]).is_ok());
    assert!(
        doc.check_comparison(&["The log uses local time".into()])
            .is_err()
    );
    doc.withdraw("Courier report").unwrap();
    assert!(doc.check_comparison(&[]).is_err());
}

#[test]
fn display_contradictory_clocks_but_do_not_seek_more_premises_in_that_view() {
    let doc = Document::parse(&CASE.replace("without | The log uses local time", "")).unwrap();
    assert_eq!(doc.reading().unwrap().snapshot.conflicts.len(), 2);
    let error = doc
        .graph()
        .missing(&doc.view(), "The van arrived before the bell", &[])
        .unwrap_err();
    assert!(error.contains("view contradicts itself"));
}
