//! Independent checks for the review module. No policy data or party positions.
use factgraph::nzpolicy::Letter::{self, *};
use factgraph::nzpolicy::review::{PolicyBaseline::*, Scale::*, review_clause15};

fn reverse(letter: Letter) -> Letter {
    match letter {
        A => E,
        B => D,
        C => C,
        D => B,
        E => A,
        X => X,
    }
}

#[test]
fn rephrasing_a_proposition_preserves_the_substantive_result() {
    // Reverse both the wording and the observation about current practice.
    // The survey scale reverses too. A missing answer must remain missing.
    let letters = [A, B, C, D, E, X];
    let mut cases = 0;
    for (baseline, opposite) in [
        (PracticeMatchesProposition, PracticeRejectsProposition),
        (PracticeRejectsProposition, PracticeMatchesProposition),
        (Unresolved, Unresolved),
    ] {
        for mask in 0..64 {
            let set: Vec<_> = letters
                .iter()
                .enumerate()
                .filter(|(i, _)| mask & (1 << i) != 0)
                .map(|(_, &a)| a)
                .collect();
            let inverted: Vec<_> = set.iter().copied().map(reverse).collect();
            for gap in [None, Some(0), Some(99), Some(100), Some(101)] {
                for prefer in [false, true] {
                    let a = review_clause15(Agree, baseline, &set, gap, prefer);
                    let b = review_clause15(Agree, opposite, &inverted, gap, prefer);
                    assert_eq!(reverse(a.hashed_closer), b.hashed_closer);
                    assert_eq!(reverse(a.proposed), b.proposed);
                    assert_eq!(
                        reverse(a.report_under_current_seal),
                        b.report_under_current_seal
                    );
                    assert_eq!(a.x_reason, b.x_reason);
                    if baseline == Unresolved || a.hashed_closer != a.proposed {
                        assert_eq!(a.report_under_current_seal, X);
                    }
                    let mut doubled = set.clone();
                    doubled.extend(set.iter().rev());
                    assert_eq!(a, review_clause15(Agree, baseline, &doubled, gap, prefer));
                    cases += 1;
                }
            }
        }
    }
    assert_eq!(cases, 1920);
}

#[test]
fn only_a_change_scale_can_treat_the_middle_as_no_change_by_definition() {
    for pair in [[B, C], [C, D]] {
        for scale in [Amount, Number, Level] {
            let r = review_clause15(scale, ObservedSetting, &pair, Some(99), true);
            assert_eq!(
                (r.hashed_closer, r.proposed, r.report_under_current_seal),
                (C, C, C)
            );
        }
        let baseline = if pair[0] == B {
            PracticeRejectsProposition
        } else {
            PracticeMatchesProposition
        };
        let r = review_clause15(Agree, baseline, &pair, Some(99), true);
        assert_eq!(r.hashed_closer, C);
        assert_ne!(r.proposed, C);
        assert_eq!(r.report_under_current_seal, X);
    }
}
