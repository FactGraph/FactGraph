//! Independent check for experiments/025-calibration. Each input line
//! replaces the three measured columns for the entire fixed sample.
//! Rebuild the projection from scratch. Keep the published covariance.
use factgraph::{data, infer, sky};
use std::io::{self, BufRead};

fn main() {
    let mut d = data::load();
    let table = infer::subset_table(&sky::bands(&d), false);
    for line in io::stdin().lock().lines() {
        let rows: Vec<(usize, f64, f64, f64)> = serde_json::from_str(&line.unwrap()).unwrap();
        assert_eq!(rows.len(), d.rows.len());
        for (r, (number, mag, z, hel)) in d.rows.iter_mut().zip(rows) {
            assert_eq!(r.line, number);
            assert!(z > 0.01 && hel > -1.);
            r.mag = mag;
            r.z = z;
            r.hel = hel;
        }
        let p = sky::candles(&d).omit(&[]);
        let fit = infer::compare(&infer::fit(&p, 1., 0.), &table);
        let out = infer::result(&fit, &p, 127, 0.);
        println!(
            "{}",
            serde_json::to_string(&(out.joint.map, out.residual)).unwrap()
        );
    }
}
