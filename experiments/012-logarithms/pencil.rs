//! A follow-up to Sang's test. Integer operations on the printed numbers.
//! For these arguments and spacings, a correctly rounded triple has second
//! difference in -2..=1. The converse does not follow. See pencil.md.

const ALLOWED: std::ops::RangeInclusive<i64> = -2..=1;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Failure {
    pub rows: [u32; 3],
    pub difference: i64,
}

#[derive(Debug, PartialEq, Eq)]
pub struct Diagnosis {
    pub failures: Vec<Failure>,
    /// Positions common to every failure, before checking replacements.
    pub suspects: Vec<u32>,
    /// All single replacements that leave no failed check, as (row, value).
    pub repairs: Vec<(u32, u32)>,
}

/// A consecutive run, with full values in units of the seventh decimal.
pub struct Page {
    pub first: u32,
    pub values: Vec<u32>,
}

impl Page {
    fn validate(&self, h: usize) {
        assert!((1..=4).contains(&h));
        assert!((10_000..=200_000).contains(&self.first));
        assert!((3..=(200_001 - self.first) as usize).contains(&self.values.len()));
    }

    fn check(&self, start: usize, step: usize) -> Option<Failure> {
        let indices = [start, start + step, start + 2 * step];
        let [a, b, c] = indices.map(|k| i64::from(self.values[k]));
        let difference = a + c - 2 * b;
        (!ALLOWED.contains(&difference)).then(|| Failure {
            rows: indices.map(|i| self.first + i as u32),
            difference,
        })
    }

    fn all(&self, h: usize) -> Vec<Failure> {
        (1..=h)
            .flat_map(|step| {
                (0..self.values.len().saturating_sub(2 * step))
                    .filter_map(move |start| self.check(start, step))
            })
            .collect()
    }

    /// The only checks that can change when entry i changes.
    fn touching(&self, i: usize, h: usize) -> impl Iterator<Item = Failure> + '_ {
        (1..=h).flat_map(move |step| {
            (0..3).filter_map(move |position| {
                let start = i.checked_sub(position * step)?;
                if start + 2 * step >= self.values.len() {
                    return None;
                }
                self.check(start, step)
            })
        })
    }

    /// Test every spacing from 1 to h. No proposed culprit or error size
    /// is supplied. The page is restored after testing each replacement.
    pub fn diagnose(&mut self, h: usize) -> Diagnosis {
        self.validate(h);
        let failures = self.all(h);
        self.solve(h, failures)
    }

    fn solve(&mut self, h: usize, failures: Vec<Failure>) -> Diagnosis {
        let mut suspects = vec![];
        let mut repairs = vec![];
        if let Some(first) = failures.first() {
            for row in first.rows {
                if !failures.iter().all(|f| f.rows.contains(&row)) {
                    continue;
                }
                suspects.push(row);
                let i = (row - self.first) as usize;
                let original = self.values[i];
                // The first check alone limits the new value to at most four
                // integers. No assumption that the slip was one unit.
                let coefficient = if row == first.rows[1] { -2 } else { 1 };
                for new_difference in ALLOWED {
                    let change = new_difference - first.difference;
                    if change % coefficient != 0 {
                        continue;
                    }
                    let Ok(new_value) = u32::try_from(i64::from(original) + change / coefficient)
                    else {
                        continue;
                    };
                    self.values[i] = new_value;
                    if self.touching(i, h).next().is_none() {
                        repairs.push((row, new_value));
                    }
                    self.values[i] = original;
                }
            }
        }
        repairs.sort_unstable();
        Diagnosis {
            failures,
            suspects,
            repairs,
        }
    }

    /// Inject one error into a clean table. Only the enumeration of failures
    /// uses the known edit location. The solver receives the entire failure list.
    pub fn trial(&mut self, h: usize) -> Tally {
        self.validate(h);
        assert!(self.all(h).is_empty());
        let mut tally = Tally::default();
        for i in 1..self.values.len() - 1 {
            let row = self.first + i as u32;
            let was = self.values[i];
            for shift in [-1, 1] {
                self.values[i] = was.checked_add_signed(shift).unwrap();
                let failures = self.touching(i, h).collect::<Vec<_>>();
                if failures.is_empty() {
                    tally.silent += 1;
                } else {
                    let result = self.solve(h, failures);
                    // The old entry always has to be one of the choices.
                    assert!(result.repairs.contains(&(row, was)));
                    tally.unique_intersection += usize::from(result.suspects.len() == 1);
                    if result.repairs.len() == 1 {
                        tally.one_repair += 1;
                    } else {
                        tally.several_repairs += 1;
                    }
                }
            }
            self.values[i] = was;
        }
        tally
    }
}

#[derive(Default, Debug, PartialEq, Eq)]
pub struct Tally {
    pub silent: usize,
    pub one_repair: usize,
    pub several_repairs: usize,
    /// An overlapping count. A unique position need not imply a unique value.
    pub unique_intersection: usize,
}

pub fn bombay() -> [Page; 2] {
    let lines = include_str!("bombay.csv")
        .lines()
        .skip(1)
        .collect::<Vec<_>>();
    assert_eq!(lines.len(), 6);
    [(35, 24610), (91, 52930)].map(|(page, first)| {
        let mut values = Vec::new();
        for line in &lines {
            let cells = line.split(',').collect::<Vec<_>>();
            assert_eq!(cells.len(), 13);
            if cells[0].parse::<u32>().unwrap() != page {
                continue;
            }
            assert_eq!(
                cells[1].parse::<u32>().unwrap(),
                first + values.len() as u32
            );
            let prefix = cells[2].parse::<u32>().unwrap();
            for entry in &cells[3..] {
                assert_eq!(entry.len(), 4);
                values.push(prefix * 10_000 + entry.parse::<u32>().unwrap());
            }
        }
        assert_eq!(values.len(), 30);
        Page { first, values }
    })
}
