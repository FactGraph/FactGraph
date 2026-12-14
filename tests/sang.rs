#[path = "../experiments/012-logarithms/sweep.rs"]
mod sweep;
use std::sync::OnceLock;
use sweep::{Detection, FIRST, LAST, detection, digest, flags, hits, seven};

fn values() -> &'static [u32] {
    static TABLE: OnceLock<Vec<u32>> = OnceLock::new();
    TABLE.get_or_init(|| (FIRST..=LAST).map(|n| seven(n).unwrap()).collect())
}

#[test]
fn agrees_with_the_series_at_all_190001_entries() {
    // series.py computes this independently, using no integer powering.
    assert_eq!(
        digest(values()),
        "85e718212c2a277665dbe696dc5f44296da89574fdff443253131e703718ebbd"
    );
    assert!(seven(FIRST - 1).is_err());
    assert!(seven(LAST + 1).is_err());
    assert_eq!(seven(10_000).unwrap(), 40_000_000);
    assert_eq!(seven(100_000).unwrap(), 50_000_000);
    assert_eq!(seven(200_000).unwrap(), 53_010_300);
}

#[test]
fn one_exception_on_a_correct_table_including_the_carry() {
    assert_eq!(hits(values(), FIRST), [12736]);
    assert_eq!(&values()[2735..=2737], [41_049_989, 41_050_331, 41_050_671]);
    assert!(!flags(1, 2, 3));
    assert!(!flags(1, 20, 2));
    assert!(flags(1, 3, 3));
    assert!(!flags(u32::MAX, u32::MAX, u32::MAX));
}

#[test]
fn one_error_can_flag_a_correct_neighbour_alone() {
    for (n, expected) in [
        (52943, vec![12736, 52943, 52944]),
        (24626, vec![12736, 24625]),
    ] {
        let mut table = values().to_vec();
        table[(n - FIRST) as usize] += 1;
        assert_eq!(hits(&table, FIRST), expected);
    }
}

#[test]
fn all_signs_and_interior_locations_count_once() {
    assert_eq!(
        detection(values()),
        Detection {
            edits: 379998,
            at_edit: 191168,
            nearby_only: 94404,
            none: 94426,
        }
    );
    assert_eq!(detection(&[]), Detection::default());
}

#[test]
fn fast_count_matches_whole_rescans_even_on_an_existing_alarm() {
    for table in [
        &values()[2731..2742],
        &values()[0..5],
        &values()[14621..14631],
        &values()[42939..42946],
    ] {
        let before = hits(table, 0);
        let mut reference = Detection::default();
        for i in 1..table.len() - 1 {
            for step in [-1, 1] {
                let mut edited = table.to_vec();
                edited[i] = edited[i].checked_add_signed(step).unwrap();
                let mut new = hits(&edited, 0);
                new.retain(|n| !before.contains(n));
                reference.edits += 1;
                if new.contains(&(i as u32)) {
                    reference.at_edit += 1;
                } else if new.is_empty() {
                    reference.none += 1;
                } else {
                    reference.nearby_only += 1;
                }
            }
        }
        assert_eq!(detection(table), reference);
    }
}
