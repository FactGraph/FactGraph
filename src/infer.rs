use crate::{
    gaussian::Projection,
    sky::{self, Band, N, Terms, matter},
};
use serde::Serialize;
use std::f64::consts::{LN_2, LN_10};

pub fn normalize(log: &[f64]) -> (f64, Vec<f64>) {
    let max = log.iter().copied().fold(f64::NEG_INFINITY, f64::max);
    let mut weights = log.iter().map(|x| (x - max).exp()).collect::<Vec<_>>();
    let sum = weights.iter().sum::<f64>();
    weights.iter_mut().for_each(|x| *x /= sum);
    (max + (sum / log.len() as f64).ln(), weights)
}

pub struct Fits {
    pub light: Vec<f64>,
    pub mimic: Vec<f64>,
    pub coast: f64,
}

pub fn fit(p: &Projection, fraction: f64, width: f64) -> Fits {
    let scores = |a| {
        (0..N)
            .map(|j| -0.5 * p.cost(j, a, width))
            .collect::<Vec<_>>()
    };
    Fits {
        light: scores(1.),
        mimic: scores(fraction),
        coast: -0.5 * p.cost(0, 0., width),
    }
}

/// Integrate the joint ruler scale once per subset. Within a pair the two
/// observations share their release covariance. Across pairs the scale is shared.
pub fn subset_table(bands: &[Band], split: bool) -> Vec<Vec<f64>> {
    let mut table = vec![vec![0.; N + 1]; 1 << bands.len()];
    for j in 0..=N {
        let mut sums = vec![Terms::default(); table.len()];
        for mask in 1..table.len() {
            let prior = mask & (mask - 1);
            sums[mask] = sums[prior] + bands[mask.trailing_zeros() as usize].kernels[j];
            table[mask][j] = if split {
                table[prior][j] + bands[mask.trailing_zeros() as usize].kernels[j].ln()
            } else {
                sums[mask].ln()
            };
        }
    }
    table
}

#[derive(Serialize)]
pub struct Posterior {
    pub mean: f64,
    pub sd: f64,
    pub interval: [f64; 2],
    pub mass: Vec<f64>,
    pub accelerating: f64,
    pub map: usize,
}

fn posterior(mass: Vec<f64>) -> Posterior {
    let mean = mass
        .iter()
        .enumerate()
        .map(|(i, w)| w * matter(i))
        .sum::<f64>();
    let sd = mass
        .iter()
        .enumerate()
        .map(|(i, w)| w * (matter(i) - mean).powi(2))
        .sum::<f64>()
        .sqrt();
    let accelerating = mass
        .iter()
        .enumerate()
        .filter(|(j, _)| matter(*j) < 2. / 3.)
        .map(|(_, w)| w)
        .sum::<f64>()
        .clamp(0., 1.);
    let quantile = |p: f64| {
        let mut c = 0.;
        for (j, &v) in mass.iter().enumerate() {
            if c + v >= p && v > 0. {
                return (j as f64 + (p - c) / v) / N as f64;
            }
            c += v;
        }
        1.
    };
    let map = (0..N).max_by(|&i, &j| mass[i].total_cmp(&mass[j])).unwrap();
    Posterior {
        mean,
        sd,
        interval: [quantile(0.025), quantile(0.975)],
        accelerating,
        map,
        mass,
    }
}

pub struct Comparison {
    pub odds: Vec<f64>,
    pub weights: Vec<Vec<f64>>,
    pub candle: Posterior,
    pub mimic: Posterior,
    pub plain: f64,
}
pub fn compare(s: &Fits, table: &[Vec<f64>]) -> Comparison {
    let mut weights = Vec::new();
    let (mimic_evidence, mimic) = normalize(&s.mimic);
    let mut odds = vec![];
    for row in table {
        let log = s
            .light
            .iter()
            .zip(row)
            .map(|(a, b)| a + b)
            .collect::<Vec<_>>();
        let (z, w) = normalize(&log);
        odds.push(((z - mimic_evidence) - row[N]) / LN_10);
        weights.push(w);
    }
    let plain = (normalize(&s.light).0 - s.coast) / LN_10;
    Comparison {
        odds,
        candle: posterior(weights[0].clone()),
        mimic: posterior(mimic),
        plain,
        weights,
    }
}

/// Expected gain in model information for a *single* scale-free null
/// contrast, before seeing BAO. Equal initial model odds conditioned on
/// candles for the Lambda parameter. No observed BAO means enter here.
pub fn gain(prediction: &[(f64, f64)], mass: &[f64]) -> Option<f64> {
    if prediction.is_empty() {
        return None;
    }
    // Compute 1 - H(M | X). Outside [-10,10] the standard normal component
    // is negligible, even if the other density is concentrated far away.
    let mut loss = 0.;
    let n = 240;
    for j in 0..n {
        let x = -10. + 20. * (j as f64 + 0.5) / n as f64;
        let a = (-0.5 * x * x).exp();
        let b = prediction
            .iter()
            .zip(mass)
            .map(|(&(m, s), &p)| p / s * (-0.5 * ((x - m) / s).powi(2)).exp())
            .sum::<f64>();
        if b > 0. {
            loss += a * (b / a).ln_1p() + b * (a / b).ln_1p()
        }
    }
    Some((1. - loss * 10. / (n as f64 * LN_2 * std::f64::consts::TAU.sqrt())).clamp(0., 1.))
}

/// Exact Shapley allocation over the active redshift blocks, on log10 odds.
pub fn shapley(mask: usize, values: &[f64], bit: usize) -> f64 {
    if mask & bit == 0 {
        return 0.;
    }
    let n = mask.count_ones();
    let mut sum = 0.;
    let mut s = mask ^ bit;
    loop {
        let k = s.count_ones();
        let choices = (1..=k).fold(1, |v, i| v * (n - i) / i);
        sum += (values[s | bit] - values[s]) / (n * choices) as f64;
        if s == 0 {
            break;
        }
        s = (s - 1) & (mask ^ bit);
    }
    sum
}

/// Ruler estimates from each bin in isolation. Integrate conditional
/// normal moments over the matter posterior including that one bin.
pub fn scales(comp: &Comparison, bands: &[Band]) -> Vec<[[f64; 2]; 2]> {
    bands
        .iter()
        .enumerate()
        .map(|(i, b)| {
            let mut first = 0.;
            let mut second = 0.;
            for (j, &p) in comp.weights[1 << i].iter().enumerate() {
                let [mean, sd] = b.kernels[j].scale();
                first += p * mean;
                second += p * (mean * mean + sd * sd);
            }
            [
                [first, (second - first * first).max(0.).sqrt()],
                b.kernels[N].scale(),
            ]
        })
        .collect()
}

#[derive(Serialize)]
pub struct Outcome {
    pub joint: Posterior,
    pub log_bf: f64,
    pub sn_bf: f64,
    pub plain_bf: f64,
    pub partial: Vec<f64>,
    pub singles: Vec<f64>,
    pub switches: Vec<f64>,
    pub residual: Vec<Option<f64>>,
    pub curve: Vec<[f64; 3]>,
}
pub fn result(comp: &Comparison, p: &Projection, mask: usize, width: f64) -> Outcome {
    let joint = posterior(comp.weights[mask].clone());
    let partial = (0..7).map(|i| shapley(mask, &comp.odds, 1 << i)).collect();
    let switches = (0..7)
        .map(|i| comp.odds[mask | (1 << i)] - comp.odds[mask & !(1 << i)])
        .collect();
    let residual = p.residuals(joint.map, width);
    let curve = (0..=160)
        .map(|i| {
            let z = i as f64 * 2.33 / 160.;
            [z, sky::delta(z, joint.mean), sky::delta(z, comp.mimic.mean)]
        })
        .collect();
    let singles = (0..7).map(|i| comp.odds[1 << i] - comp.odds[0]).collect();
    Outcome {
        joint,
        singles,
        log_bf: comp.odds[mask],
        sn_bf: comp.odds[0],
        plain_bf: comp.plain,
        partial,
        switches,
        residual,
        curve,
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn coalitions_balance() {
        let f = (0..128).map(|m| (m as f64 + 1.).ln()).collect::<Vec<_>>();
        for mask in 0..128 {
            let sum = (0..7).map(|i| shapley(mask, &f, 1 << i)).sum::<f64>();
            assert!((sum - f[mask] + f[0]).abs() < 1e-12);
        }
    }
    #[test]
    fn known_information() {
        assert!(gain(&[(0., 1.)], &[1.]).unwrap() < 1e-10);
        assert!(gain(&[(20., 1.)], &[1.]).unwrap() > 0.9999);
    }
}
