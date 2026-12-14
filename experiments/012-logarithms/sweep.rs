//! Sang's test of a printed table. See sang.md for the event and endpoints.
//!
//! Obtain decimal digits of a logarithm using integer operations only.
//! This implementation shares no logarithm routine with the series check.
use sha2::{Digest, Sha256};
use std::io::Write;

pub const FIRST: u32 = 10_000;
pub const LAST: u32 = 200_000;
const SCALE: u128 = 1_000_000_000_000_000_000;

// Represents an endpoint (m / SCALE) * 10^e with 1 <= m / SCALE < 10.
// Its exponent is the integer part of the endpoint's logarithm.
#[derive(Clone, Copy)]
struct Endpoint {
    m: u128,
    e: u32,
}

impl Endpoint {
    fn new(n: u32) -> Self {
        let e = n.ilog10();
        let m = u128::from(n) * (SCALE / 10_u128.pow(e));
        Self { m, e }
    }

    /// Raise a positive bound to the tenth power and round outward
    /// after every multiplication. Each raw product is at most
    /// 100 * SCALE^2 = 10^38 < 2^128. No division uses floating point.
    fn tenth(self, up: bool) -> Self {
        let mut e = 10 * self.e;
        let mut m = SCALE;
        for _ in 0..10 {
            let p = m * self.m;
            let divisor = if p >= 10 * SCALE * SCALE {
                e += 1;
                10 * SCALE
            } else {
                SCALE
            };
            m = if up { p.div_ceil(divisor) } else { p / divisor };
            // Rounding upward can move the mantissa into the next decade.
            if m == 10 * SCALE {
                m = SCALE;
                e += 1;
            }
            debug_assert!((SCALE..10 * SCALE).contains(&m));
        }
        Self { m, e }
    }
}

/// Bound n^(10^8). Its decimal exponent supplies eight fractional places
/// of log10(n). The eighth decides rounding at the seventh place.
pub fn seven(n: u32) -> Result<u32, String> {
    if !(FIRST..=LAST).contains(&n) {
        return Err(format!("outside the sweep: {n}"));
    }
    let mut lo = Endpoint::new(n);
    let mut hi = lo;
    for _ in 0..8 {
        lo = lo.tenth(false);
        hi = hi.tenth(true);
    }
    let round = |x: Endpoint| (x.e + 5) / 10;
    if round(lo) != round(hi) {
        return Err(format!("cannot certify rounding at {n}"));
    }
    Ok(round(lo))
}

/// The two outside values have an integer midpoint. Does the middle
/// value differ from it? Full scaled values retain all carries.
pub fn flags(a: u32, b: u32, c: u32) -> bool {
    let sum = u64::from(a) + u64::from(c);
    sum.is_multiple_of(2) && sum != 2 * u64::from(b)
}

pub fn hits(table: &[u32], first: u32) -> Vec<u32> {
    table
        .windows(3)
        .enumerate()
        .filter_map(|(i, t)| flags(t[0], t[1], t[2]).then_some(first + i as u32 + 1))
        .collect()
}

pub fn digest(table: &[u32]) -> String {
    let mut bytes = Vec::with_capacity(9 * table.len());
    for value in table {
        writeln!(bytes, "{value}").unwrap();
    }
    format!("{:x}", Sha256::digest(bytes))
}

#[derive(Default, Debug, PartialEq, Eq)]
pub struct Detection {
    pub edits: u32,
    pub at_edit: u32,
    pub nearby_only: u32,
    pub none: u32,
}

/// Diagnostic model: try one added or subtracted unit at each interior
/// row. Count newly raised flags. Neighbours can be affected too.
pub fn detection(table: &[u32]) -> Detection {
    let mut tally = Detection::default();
    for i in 1..table.len().saturating_sub(1) {
        for shift in [-1, 1] {
            let changed = table[i]
                .checked_add_signed(shift)
                .expect("an interior logarithm");
            let new_flag = |j: usize| {
                let get = |k| if k == i { changed } else { table[k] };
                !flags(table[j - 1], table[j], table[j + 1])
                    && flags(get(j - 1), get(j), get(j + 1))
            };
            tally.edits += 1;
            if new_flag(i) {
                tally.at_edit += 1;
            } else if (i > 1 && new_flag(i - 1)) || (i + 2 < table.len() && new_flag(i + 1)) {
                tally.nearby_only += 1;
            } else {
                tally.none += 1;
            }
        }
    }
    tally
}
