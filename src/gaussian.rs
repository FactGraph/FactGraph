//! A correlated block cannot be reduced by multiplying its rows.
//! Cache the precision and action on a whole family of residual vectors.
use faer::{Mat, Side, linalg::solvers::DenseSolveCore};

fn inverse(c: &Mat<f64>) -> Mat<f64> {
    c.llt(Side::Lower)
        .expect("non-positive covariance")
        .inverse()
}

pub struct Family {
    precision: Mat<f64>,
    scores: Mat<f64>, // Q R
    square: Vec<f64>, // diag(Rᵀ Q R)
    cross: Vec<f64>,  // Rᵀ Q r_ref
    feature: Vec<f64>,
}

#[derive(Clone)]
pub struct Projection {
    pub diag: Vec<f64>,
    pub scores: Mat<f64>,
    pub square: Vec<f64>,
    pub cross: Vec<f64>,
    effect: Vec<f64>,
    loading: Vec<f64>,
    norm: f64,
}

impl Family {
    /// Last column is the reference for a linear interpolation in observation space.
    pub fn new(cov: &Mat<f64>, residuals: &Mat<f64>, feature: Vec<f64>) -> Self {
        let precision = inverse(cov);
        let scores = &precision * residuals;
        let last = scores.ncols() - 1;
        let inner = |a, b| {
            (0..scores.nrows())
                .map(|i| residuals[(i, a)] * scores[(i, b)])
                .sum::<f64>()
        };
        let square = (0..=last).map(|j| inner(j, j)).collect();
        let cross = (0..=last).map(|j| inner(j, last)).collect();
        Self {
            precision,
            scores,
            square,
            cross,
            feature,
        }
    }
    /// Marginalize deleted coordinates U via `Q - Q[:,U] Q[U,U]⁻¹ Q[U,:]`.
    /// Keeping rows and taking a submatrix of Q would condition on them instead.
    pub fn omit(&self, drop: &[usize]) -> Projection {
        let (n, k, m) = (self.scores.nrows(), self.scores.ncols(), drop.len());
        let mut diag = (0..n).map(|i| self.precision[(i, i)]).collect::<Vec<_>>();
        let mut square = self.square.clone();
        let mut cross = self.cross.clone();
        let mut scores = self.scores.clone();
        if m > 0 {
            let block = Mat::from_fn(m, m, |i, j| self.precision[(drop[i], drop[j])]);
            let qu = Mat::from_fn(n, m, |i, j| self.precision[(i, drop[j])]);
            let su = Mat::from_fn(m, k, |i, j| self.scores[(drop[i], j)]);
            let inv = inverse(&block);
            let t = &inv * &su;
            let h = &qu * &inv;
            scores -= &qu * &t;
            for i in 0..n {
                diag[i] -= (0..m).map(|u| qu[(i, u)] * h[(i, u)]).sum::<f64>();
            }
            for j in 0..k {
                square[j] -= (0..m).map(|u| su[(u, j)] * t[(u, j)]).sum::<f64>();
                cross[j] -= (0..m).map(|u| su[(u, j)] * t[(u, k - 1)]).sum::<f64>();
            }
            for &i in drop {
                diag[i] = 0.;
            }
        }
        // The last-but-one column is a shared nuisance template, also in R.
        let effect = (0..n).map(|i| scores[(i, k - 2)]).collect();
        let loading = (0..k)
            .map(|j| (0..n).map(|i| self.feature[i] * scores[(i, j)]).sum())
            .collect();
        let norm = square[k - 2];
        Projection {
            diag,
            scores,
            square,
            cross,
            effect,
            loading,
            norm,
        }
    }
}

impl Projection {
    /// Translate all model residuals, including the coasting reference, by d.
    /// The extra column just before the nuisance and reference columns holds
    /// Qd. Q already marginalizes omitted rows, so their shifts have no effect.
    /// For any two residuals r, s the increment to rᵀQs is dᵀQr + dᵀQs + dᵀQd.
    pub(crate) fn shifted(&self, d: &[f64]) -> Self {
        let last = self.scores.ncols() - 1;
        let offset = last - 2;
        assert_eq!(d.len(), self.diag.len());
        let dot = |j| {
            d.iter()
                .enumerate()
                .filter(|(i, x)| **x != 0. && self.diag[*i] > 0.)
                .map(|(i, x)| x * self.scores[(i, j)])
                .sum::<f64>()
        };
        let norm = dot(offset);
        let reference = dot(last);
        let template = dot(last - 1);
        let mut result = self.clone();
        for j in (0..offset).chain([last]) {
            let linear = dot(j);
            result.square[j] += 2. * linear + norm;
            result.cross[j] += linear + reference + norm;
            result.loading[j] += template;
            for i in 0..d.len() {
                result.scores[(i, j)] += self.scores[(i, offset)];
            }
        }
        result.cross[offset] += norm;
        result.cross[last - 1] += template;
        result
    }

    /// Integrated Gaussian prior for the additional template. Its log determinant
    /// cancels from ratios on a common set of rows at a fixed width.
    fn update(&self, width: f64) -> f64 {
        width * width / (1. + self.norm * width * width)
    }
    pub fn cost(&self, j: usize, fraction: f64, width: f64) -> f64 {
        let b = self.square.len() - 1;
        let (a, c) = (fraction, 1. - fraction);
        a * a * self.square[j] + c * c * self.square[b] + 2. * a * c * self.cross[j]
            - self.update(width) * (a * self.loading[j] + c * self.loading[b]).powi(2)
    }
    /// Standardize the conditional residual at one fixed parameter value.
    pub fn residuals(&self, j: usize, width: f64) -> Vec<Option<f64>> {
        let t = self.update(width);
        (0..self.diag.len())
            .map(|i| {
                let p = self.diag[i] - t * self.effect[i].powi(2);
                (p > 0.).then(|| {
                    (self.scores[(i, j)] - t * self.effect[i] * self.loading[j]) / p.sqrt()
                })
            })
            .collect()
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn translation_matches_a_new_solve_after_marginalization() {
        // Two prediction columns, d, nuisance template, coasting reference.
        let c = Mat::from_fn(8, 8, |i, j| if i == j { 1. + i as f64 } else { 0.2 });
        let r = Mat::from_fn(8, 5, |i, j| ((3 * i + 7 * j + 2) as f64).cos());
        let column = |j| (0..8).map(|i| r[(i, j)]).collect::<Vec<_>>();
        let changed = Mat::from_fn(8, 5, |i, j| match j {
            0 | 1 | 4 => r[(i, j)] + r[(i, 2)],
            _ => r[(i, j)],
        });
        let before = Family::new(&c, &r, column(3));
        let after = Family::new(&c, &changed, column(3));
        for drop in [vec![], vec![0, 2, 4], vec![1, 2, 3, 4, 5, 6, 7]] {
            let p = before.omit(&drop).shifted(&column(2));
            let q = after.omit(&drop);
            for j in [0, 1] {
                for width in [0., 0.3, 1.] {
                    for f in [0., 0.57, 1., 1.5] {
                        assert!((p.cost(j, f, width) - q.cost(j, f, width)).abs() < 1e-10);
                    }
                    for (lhs, rhs) in p.residuals(j, width).into_iter().zip(q.residuals(j, width)) {
                        match (lhs, rhs) {
                            (Some(x), Some(y)) => assert!((x - y).abs() < 1e-10),
                            (None, None) => (),
                            _ => panic!("omissions changed"),
                        }
                    }
                }
            }
        }
    }

    #[test]
    fn schur_and_template_match_refactor() {
        let c = Mat::from_fn(8, 8, |i, j| {
            0.35 + if i == j { 1. + i as f64 / 10. } else { 0. }
        });
        let f = |i: usize| i as f64 / 9.;
        let r = Mat::from_fn(8, 4, |i, j| {
            if j == 2 {
                f(i)
            } else {
                (i as f64 - 4. + j as f64).cos()
            }
        });
        let family = Family::new(&c, &r, (0..8).map(f).collect());
        let keep = [0, 2, 3, 4, 6];
        let p = family.omit(&[1, 5, 7]);
        for w in [0., 0.5, 2.] {
            let cc = Mat::from_fn(5, 5, |i, j| {
                c[(keep[i], keep[j])] + w * w * f(keep[i]) * f(keep[j])
            });
            let q = inverse(&cc);
            for a in [0., 0.46, 1.] {
                let v = Mat::from_fn(5, 1, |i, _| {
                    a * r[(keep[i], 0)] + (1. - a) * r[(keep[i], 3)]
                });
                let direct = (v.transpose() * &q * &v)[(0, 0)];
                assert!((p.cost(0, a, w) - direct).abs() < 1e-10);
                if a == 1. {
                    for (j, &i) in keep.iter().enumerate() {
                        assert!(
                            (p.residuals(0, w)[i].unwrap() - (&q * &v)[(j, 0)] / q[(j, j)].sqrt())
                                .abs()
                                < 1e-10
                        );
                    }
                }
            }
        }
    }
}
