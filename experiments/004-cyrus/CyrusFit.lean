import Mathlib.Data.Real.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.Complex.Trigonometric
import Mathlib.Algebra.Ring.GeomSum
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
A real-arithmetic check of Cyrus's direct fit to the simulated w(z).
See cyrus-core/src/cosmology.rs and cyrus-ga/src/fitness.rs at a9fae701.

Run "lake exe cache get" and "lake build" in this directory.
We assume a complete, finite integration on the specified mathematical grid.
The proof covers all nonnegative kinetic and potential samples, independent
of how they were obtained. It makes no claim about floating-point errors,
the accuracy of the integrator, or the likelihood of any survey data.
-/
namespace CyrusFit
open Finset

/-- Include the solver's fallback for negligible total scalar density. -/
noncomputable def sample (K V : ℝ) : ℝ :=
  if 1 / 10^10 < |K + V| then (K - V) / (K + V) else -1

theorem sample_floor {K V : ℝ} (hK : 0 ≤ K) (hV : 0 ≤ V) :
    -1 ≤ sample K V := by
  unfold sample
  split
  · rename_i h
    rw [abs_of_nonneg (add_nonneg hK hV)] at h
    have hp : 0 < K + V := lt_trans (by norm_num) h
    exact (le_div_iff₀ hp).2 (by linarith)
  · exact le_rfl

/- Count steps backwards from today. Starting at z = 100 and taking 100
equal steps in log(a) means the scale factor at index k is r^k, where
r is positive and r^100 = 1/101. The fit uses x = 1 - a. -/
noncomputable def grid (r : ℝ) (k : ℕ) : ℝ := 1 - r^k

theorem step_bounds {r : ℝ} (hr : 0 < r) (h : r^100 = 1 / 101) :
    0.9548975 < r ∧ r < 0.9548976 := by
  constructor
  · by_contra! bad
    have H := pow_le_pow_left₀ hr.le bad 100
    rw [h] at H
    norm_num at H
  · by_contra! bad
    have H := pow_le_pow_left₀ (by norm_num : (0 : ℝ) ≤ 0.9548976) bad 100
    rw [h] at H
    norm_num at H

/-- Exactly 31 samples satisfy the redshift cut z ≤ 3, or a ≥ 1/4. -/
theorem kept {r : ℝ} (hr : 0 < r) (h : r^100 = 1 / 101) (k : ℕ) :
    1 / 4 ≤ r^k ↔ k < 31 := by
  obtain ⟨lo, hi⟩ := step_bounds hr h
  have h1 : r ≤ 1 := by linarith
  constructor
  · intro hk
    by_contra! bad
    have H := hk.trans ((pow_le_pow_of_le_one hr.le h1 bad).trans
      (pow_le_pow_left₀ hr.le hi.le 31))
    norm_num at H
  · intro hk
    have H := pow_le_pow_of_le_one hr.le h1 (show k ≤ 30 from Nat.le_of_lt_succ hk)
    exact le_trans (by norm_num : (1:ℝ) / 4 ≤ 0.9548975^30)
      ((pow_le_pow_left₀ (by norm_num) lo.le 30).trans H)

noncomputable def avg (f : ℕ → ℝ) : ℝ := (∑ i ∈ range 31, f i) / 31

private theorem avg_eq (r : ℝ) (hne : 1 - r ≠ 0) :
    avg (grid r) = (31 - (1 - r^31) / (1 - r)) / 31 := by
  have H := (eq_div_iff hne).2 (geom_sum_mul_neg r 31)
  unfold avg grid
  rw [sum_sub_distrib, H]
  norm_num

private theorem avg_anti {r s : ℝ} (hr : 0 ≤ r) (hrs : r ≤ s) :
    avg (grid s) ≤ avg (grid r) := by
  apply div_le_div_of_nonneg_right _ (by norm_num)
  apply sum_le_sum
  intro i _
  exact sub_le_sub_left (pow_le_pow_left₀ hr hrs i) 1

theorem avg_bounds {r : ℝ} (hr : 0 < r) (h : r^100 = 1 / 101) :
    0.45582 < avg (grid r) ∧ avg (grid r) < 0.45583 := by
  obtain ⟨lo, hi⟩ := step_bounds hr h
  constructor
  · refine lt_of_lt_of_le ?_ (avg_anti hr.le hi.le)
    rw [avg_eq _ (by norm_num)]
    norm_num
  · refine lt_of_le_of_lt (avg_anti (by norm_num) lo.le) ?_
    rw [avg_eq _ (by norm_num)]
    norm_num

/-- Exact counterpart of the two expressions in fit_cpl. In particular,
the intercept always uses the same rows and weights as the slope. -/
noncomputable def fit (x y : ℕ → ℝ) : ℝ × ℝ :=
  let sx := ∑ i ∈ range 31, x i
  let sy := ∑ i ∈ range 31, y i
  let sxx := ∑ i ∈ range 31, x i * x i
  let sxy := ∑ i ∈ range 31, x i * y i
  let wa := (31 * sxy - sx * sy) / (31 * sxx - sx * sx)
  ((sy - wa * sx) / 31, wa)

/-- Replacing the slope by any other estimate would leave this identity
intact if we still compute the intercept the same way. -/
theorem mean_preserved (x y : ℕ → ℝ) :
    (fit x y).1 + avg x * (fit x y).2 = avg y := by
  unfold fit avg
  dsimp only
  ring

theorem mean_floor (K V : ℕ → ℝ)
    (hK : ∀ i ∈ range 31, 0 ≤ K i) (hV : ∀ i ∈ range 31, 0 ≤ V i) :
    -1 ≤ avg (fun i => sample (K i) (V i)) := by
  have h : (∑ _i ∈ range 31, (-1 : ℝ)) ≤
      ∑ i ∈ range 31, sample (K i) (V i) :=
    sum_le_sum (fun i hi => sample_floor (hK i hi) (hV i hi))
  norm_num at h
  unfold avg
  linarith

/-- A necessary condition for *every* pair fitted to these histories. -/
theorem fit_floor (r : ℝ) (K V : ℕ → ℝ)
    (hK : ∀ i ∈ range 31, 0 ≤ K i) (hV : ∀ i ∈ range 31, 0 ≤ V i) :
    let p := fit (grid r) (fun i => sample (K i) (V i))
    (-1 ≤ p.1 + avg (grid r) * p.2) := by
  dsimp only
  rw [mean_preserved]
  exact mean_floor K V hK hV

theorem target_mean {r : ℝ} (hr : 0 < r) (h : r^100 = 1 / 101) :
    -0.45 + avg (grid r) * (-1.8) < -1.27 := by
  linarith [(avg_bounds hr h).1]

/-- The exact center configured in Cyrus is unreachable for this estimator.
This does not exclude other points inside the configured error bars. -/
theorem target_excluded {r : ℝ} (hr : 0 < r) (h : r^100 = 1 / 101)
    (K V : ℕ → ℝ) (hK : ∀ i ∈ range 31, 0 ≤ K i) (hV : ∀ i ∈ range 31, 0 ≤ V i) :
    fit (grid r) (fun i => sample (K i) (V i)) ≠ (-0.45, -1.8) := by
  intro heq
  have hf := fit_floor r K V hK hV
  dsimp only at hf
  rw [heq] at hf
  dsimp only at hf
  linarith [target_mean hr h]

/-- One step towards earlier times in the ideal log(a) grid. -/
noncomputable def step : ℝ := Real.exp (-(Real.log 101) / 100)

theorem step_power : step^100 = 1 / 101 := by
  unfold step
  rw [← Real.exp_nat_mul]
  have h : (↑(100 : ℕ) : ℝ) * (-Real.log 101 / 100) = -Real.log 101 := by
    push_cast
    ring
  rw [h, Real.exp_neg, Real.exp_log (by norm_num), one_div]

theorem selected_rows (k : ℕ) : 1 / 4 ≤ step^k ↔ k ∈ range 31 := by
  rw [mem_range]
  exact kept (Real.exp_pos _) step_power k

/-- The bound holds for every expansion rate, field history and derivative
on this grid. It even holds if those histories do not solve the ODEs.
Here velocity is dφ/d(log a) and H is the Hubble parameter. -/
theorem axion_target_excluded (H phi velocity : ℕ → ℝ) (height f : ℝ)
    (h : 0 ≤ height) :
    fit (grid step) (fun i => sample
      (1 / 2 * H i ^ 2 * velocity i ^ 2)
      (height * (1 - Real.cos (phi i / f)))) ≠ (-0.45, -1.8) := by
  apply target_excluded (Real.exp_pos _) step_power
    (fun i => 1 / 2 * H i ^ 2 * velocity i ^ 2)
    (fun i => height * (1 - Real.cos (phi i / f)))
  · intro i _
    exact mul_nonneg (mul_nonneg (by norm_num) (sq_nonneg _)) (sq_nonneg _)
  · intro i _
    exact mul_nonneg h (sub_nonneg.mpr (Real.cos_le_one _))

end CyrusFit
