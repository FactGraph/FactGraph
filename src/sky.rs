//! Homogeneous, isotropic, flat distance relations. The countermodel is
//! kinematic, with a deliberately constructed magnitude law.
use crate::{data::Data, gaussian::Family};
use faer::Mat;
use serde::Serialize;
pub const N: usize = 501;
pub const ZERO: f64 = 23.8;
pub fn matter(j: usize) -> f64 {
    (j as f64 + 0.5) / N as f64
}
fn inv_h(z: f64, m: f64) -> f64 {
    (1. + m * ((1. + z).powi(3) - 1.)).sqrt().recip()
}
fn distance(z: f64, m: f64) -> f64 {
    // 16-point Gauss-Legendre on [0,z]
    const RULE: [(f64, f64); 8] = [
        (0.09501250983763744, 0.1894506104550685),
        (0.2816035507792589, 0.1826034150449236),
        (0.4580167776572274, 0.16915651939500254),
        (0.6178762444026438, 0.14959598881657673),
        (0.755404408355003, 0.12462897125553387),
        (0.8656312023878318, 0.09515851168249279),
        (0.9445750230732326, 0.06225352393864789),
        (0.9894009349916499, 0.027152459411754095),
    ];
    let t = z / 2.;
    t * RULE
        .iter()
        .map(|&(x, w)| w * (inv_h(t * (1. - x), m) + inv_h(t * (1. + x), m)))
        .sum::<f64>()
}
pub fn delta(z: f64, m: f64) -> f64 {
    if z == 0. {
        0.
    } else {
        5. * (distance(z, m) / z.ln_1p()).log10()
    }
}
pub fn candles(d: &Data) -> Family {
    with_offsets(d, None)
}

/// The optional column is a change to the observations shared by every model.
pub(crate) fn with_offsets(d: &Data, offsets: Option<&[f64]>) -> Family {
    let n = d.rows.len();
    let template: Vec<_> = d.rows.iter().map(|s| s.z / (1. + s.z)).collect();
    let base: Vec<_> = d
        .rows
        .iter()
        .map(|s| s.mag - ZERO - 5. * ((1. + s.hel) * s.z.ln_1p()).log10())
        .collect();
    let template_index = N + usize::from(offsets.is_some());
    let r = Mat::from_fn(n, template_index + 2, |i, j| match j {
        j if j < N => base[i] - delta(d.rows[i].z, matter(j)),
        j if j == template_index => template[i],
        j if j == template_index + 1 => base[i],
        _ => offsets.unwrap()[i],
    });
    // One common intercept, N(23.8,5²) in dimensionless distance units.
    let c = Mat::from_fn(n, n, |i, j| d.cov[(i, j)] + 25.);
    Family::new(&c, &r, template)
}

#[derive(Clone, Copy, Default)]
pub struct Terms {
    yy: f64,
    xy: f64,
    xx: f64,
}
impl std::ops::Add for Terms {
    type Output = Terms;
    fn add(self, b: Self) -> Self {
        Self {
            yy: self.yy + b.yy,
            xy: self.xy + b.xy,
            xx: self.xx + b.xx,
        }
    }
}
pub const SCALE: f64 = 30.;
pub const SIGMA: f64 = 5.;
impl Terms {
    pub fn scale(self) -> [f64; 2] {
        let var = (self.xx + SIGMA.powi(-2)).recip();
        [(self.xy + SCALE / SIGMA.powi(2)) * var, var.sqrt()]
    }
    /// Log of the integrated BAO likelihood up to common constants. The
    /// determinant factor depends on geometry and cannot be dropped.
    pub fn ln(self) -> f64 {
        let precision = self.xx + SIGMA.powi(-2);
        let b = self.xy + SCALE / SIGMA.powi(2);
        -0.5 * (self.yy + (SCALE / SIGMA).powi(2) - b * b / precision
            + (precision * SIGMA * SIGMA).ln())
    }
}

#[derive(Serialize)]
pub struct Band {
    pub z: f64,
    pub rows: Vec<usize>,
    pub rho: Option<f64>,
    pub contrast: Option<f64>, // observed null contrast, in standard errors
    #[serde(skip)]
    pub kernels: Vec<Terms>,
    #[serde(skip)]
    pub prediction: Vec<(f64, f64)>,
}
pub fn bands(data: &Data) -> Vec<Band> {
    let mut groups: Vec<Vec<usize>> = vec![];
    for (i, r) in data.rulers.iter().enumerate() {
        if i == 0 || r.z != data.rulers[i - 1].z {
            groups.push(vec![])
        }
        groups.last_mut().unwrap().push(i);
    }
    groups
        .into_iter()
        .map(|mut rows| {
            rows.sort_by_key(|&i| data.rulers[i].kind == "DH");
            let i = rows[0];
            let z = data.rulers[i].z;
            let (v, y) = (data.errors[(i, i)], data.rulers[i].value);
            let ratio = (1. + z) * z.ln_1p();
            let pair = rows.get(1).map(|&j| {
                assert_eq!(data.rulers[i].kind, "DM");
                assert_eq!(data.rulers[j].kind, "DH");
                (
                    data.errors[(j, j)],
                    data.errors[(i, j)],
                    data.rulers[j].value,
                )
            });
            let rho = pair.map(|(w, c, _)| c / (w * v).sqrt());
            let err = pair.map(|(w, c, _)| (v + ratio * ratio * w - 2. * ratio * c).sqrt());
            let contrast = pair.map(|(_, _, b)| (y - ratio * b) / err.unwrap());
            let mut prediction = vec![];
            let kernels = (0..=N)
                .map(|j| {
                    let (dm, dh) = if j == N {
                        (z.ln_1p(), 1. / (1. + z))
                    } else {
                        (distance(z, matter(j)), inv_h(z, matter(j)))
                    };
                    if let Some((w, c, b)) = pair {
                        let det = v * w - c * c;
                        assert!(det > 0.);
                        let dot = |x1: f64, x2: f64, y1: f64, y2: f64| {
                            (w * x1 * y1 + v * x2 * y2 - c * (x1 * y2 + x2 * y1)) / det
                        };
                        let f = (dm - ratio * dh) / err.unwrap();
                        prediction.push((SCALE * f, (1. + (SIGMA * f).powi(2)).sqrt()));
                        Terms {
                            xx: dot(dm, dh, dm, dh),
                            xy: dot(dm, dh, y, b),
                            yy: dot(y, b, y, b),
                        }
                    } else {
                        assert_eq!(data.rulers[i].kind, "DV");
                        let x = (z * dm * dm * dh).cbrt();
                        Terms {
                            xx: x * x / v,
                            xy: x * y / v,
                            yy: y * y / v,
                        }
                    }
                })
                .collect();
            Band {
                z,
                rows,
                rho,
                contrast,
                kernels,
                prediction,
            }
        })
        .collect()
}
#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn analytic_limits() {
        for z in [0.01, 0.6, 1.6, 2.33] {
            assert!((distance(z, 0.) - z).abs() < 1e-12);
            assert!((distance(z, 1.) - 2. * (1. - (1. + z).sqrt().recip())).abs() < 1e-12);
        }
    }
}
