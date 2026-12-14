use faer::Mat;
use serde::Serialize;
use sha2::{Digest, Sha256};
use std::{fs, path::Path};

#[derive(Serialize)]
pub struct Candle {
    pub line: usize,
    pub cid: String,
    pub survey: String,
    pub z: f64,
    pub hel: f64,
    pub mag: f64,
    pub ra: f64,
    pub dec: f64,
    pub sigma: f64,
    pub links: Vec<(usize, f64)>,
}

#[derive(Serialize)]
pub struct Ruler {
    pub line: usize,
    pub z: f64,
    pub kind: String,
    pub value: f64,
    pub sigma: f64,
}

pub struct Data {
    pub rows: Vec<Candle>,
    pub cov: Mat<f64>,
    pub rulers: Vec<Ruler>,
    pub errors: Mat<f64>,
}
pub const HASHES: &str = include_str!("../data/SHA256SUMS");
fn read(path: &str) -> String {
    read_locked(path, HASHES)
}
fn read_locked(path: &str, pins: &str) -> String {
    let bytes = fs::read(Path::new("data").join(path))
        .expect("Run ./data/fetch.sh from the project directory");
    let sha = format!("{:x}  {path}", Sha256::digest(&bytes));
    assert!(
        pins.lines().any(|l| l == sha),
        "File differs from the locked release: {path}"
    );
    String::from_utf8(bytes).unwrap()
}
fn survey(s: &str) -> &'static str {
    match s {
        "1" => "SDSS",
        "4" => "SNLS",
        "5" => "CSP",
        "10" => "DES",
        "15" => "PS1MD",
        "18" => "CNIa0.02",
        "50" => "LOWZ/JRK07",
        "51" => "LOSS1",
        "56" => "SOUSA",
        "57" => "LOSS2",
        "61" => "CFA1",
        "62" => "CFA2",
        "63" => "CFA3S",
        "64" => "CFA3K",
        "65" => "CFA4p2",
        "66" => "CFA4p3",
        "100" => "HST",
        "101" => "SNAP",
        "106" => "CANDELS",
        "150" => "FOUND",
        _ => panic!("unknown survey {s}"),
    }
}
fn number(s: &str) -> f64 {
    let x = s.parse::<f64>().unwrap();
    assert!(x.is_finite());
    x
}

/// The two catalogue files have the same row order. Keep the IDs, covariance
/// indices and omission keys from the original. Only take replacement m_b_corr
/// values from the second file. See experiments/025-calibration for the field audit.
pub(crate) const HOYT_FILE: &str = "pantheon/Pantheon+SH0ES_HoytFixLowZbiasCorr.dat";
const HOYT_HASHES: &str = include_str!("../data/Hoyt.sha256");

pub(crate) fn hoyt(rows: &[Candle]) -> Option<Vec<f64>> {
    let path = Path::new("data").join(HOYT_FILE);
    if !path.try_exists().expect("cannot check Hoyt catalogue") {
        return None;
    }
    let raw = read_locked(HOYT_FILE, HOYT_HASHES);
    let lines: Vec<_> = raw.lines().collect();
    assert_eq!(lines.len(), 1702);
    assert_eq!(lines[0].split_whitespace().nth(8), Some("m_b_corr"));
    let magnitudes: Vec<_> = rows
        .iter()
        .map(|row| {
            let fields = lines[row.line - 1].split_whitespace().collect::<Vec<_>>();
            assert!(
                fields[0] == row.cid
                    || (row.line == 125 && fields[0] == "2008fv" && row.cid == "2008fv_comb")
            );
            assert_eq!(survey(fields[1]), row.survey);
            assert_eq!(number(fields[2]), row.z);
            assert_eq!(number(fields[6]), row.hel);
            number(fields[8])
        })
        .collect();
    Some(magnitudes)
}

pub(crate) fn hoyt_digest() -> &'static str {
    HOYT_HASHES
        .lines()
        .find(|s| s.ends_with(HOYT_FILE))
        .unwrap()
}

pub fn load() -> Data {
    let raw = read("pantheon/Pantheon+SH0ES.dat");
    let mut lines = raw.lines();
    assert!(
        lines
            .next()
            .unwrap()
            .starts_with("CID IDSURVEY zHD zHDERR zCMB zCMBERR zHEL zHELERR m_b_corr ")
    );
    let mut rows = Vec::new();
    for (i, line) in lines.enumerate() {
        let col: Vec<_> = line.split_whitespace().collect();
        let z = number(col[2]);
        if z <= 0.01 {
            continue;
        }
        rows.push(Candle {
            line: i + 2,
            cid: col[0].into(),
            survey: survey(col[1]).into(),
            z,
            hel: number(col[6]),
            mag: number(col[8]),
            ra: number(col[26]),
            dec: number(col[27]),
            sigma: 0.,
            links: vec![],
        });
    }
    assert_eq!(rows.len(), 1590);
    let raw = read("pantheon/Pantheon+SH0ES_STAT+SYS.cov");
    let mut fields = raw.split_whitespace();
    assert_eq!(fields.next(), Some("1701"));
    let vals = fields.map(number).collect::<Vec<_>>();
    assert_eq!(vals.len(), 1701 * 1701);
    let n = rows.len();
    // Printed triangles differ by at most 3e-8 mag². Use their average.
    let cov = Mat::from_fn(n, n, |i, j| {
        let (a, b) = (rows[i].line - 2, rows[j].line - 2);
        let (x, y) = (vals[a * 1701 + b], vals[b * 1701 + a]);
        assert!((x - y).abs() < 3.1e-8);
        (x + y) * 0.5
    });
    for (i, row) in rows.iter_mut().enumerate() {
        row.sigma = cov[(i, i)].sqrt();
        let mut pairs = (0..n)
            .filter(|&j| j != i)
            .map(|j| (j, cov[(i, j)] / (cov[(j, j)].sqrt() * row.sigma)))
            .collect::<Vec<_>>();
        pairs.select_nth_unstable_by(5, |a, b| b.1.abs().total_cmp(&a.1.abs()));
        pairs.truncate(5);
        pairs.sort_by(|a, b| b.1.abs().total_cmp(&a.1.abs()));
        row.links = pairs;
    }
    let d = read("desi/cov.txt")
        .split_whitespace()
        .map(number)
        .collect::<Vec<_>>();
    assert_eq!(d.len(), 13 * 13);
    let errors = Mat::from_fn(13, 13, |i, j| d[13 * i + j]);
    let rulers = read("desi/mean.txt")
        .lines()
        .skip(1)
        .enumerate()
        .map(|(i, s)| {
            let col = s.split_whitespace().collect::<Vec<_>>();
            Ruler {
                line: i + 2,
                z: number(col[0]),
                kind: col[2][..2].to_owned(),
                value: number(col[1]),
                sigma: errors[(i, i)].sqrt(),
            }
        })
        .collect::<Vec<_>>();
    assert_eq!(rulers.len(), 13);
    for i in 0..13 {
        for j in 0..13 {
            assert_eq!(errors[(i, j)], errors[(j, i)]);
            if rulers[i].z != rulers[j].z {
                assert_eq!(errors[(i, j)], 0.);
            }
        }
    }
    Data {
        rows,
        cov,
        rulers,
        errors,
    }
}
