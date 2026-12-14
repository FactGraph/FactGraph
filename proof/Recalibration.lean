import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.Linarith

/-!
Recalibration of argon dates. Use a single time unit throughout.
The sample and its original standard may come from a different
calibration in each row. All rows must share the target calibration.
-/

namespace Recalibration
open Real

structure Scale where
  rate : ℝ
  standard : ℝ
  rate_pos : 0 < rate
  standard_pos : 0 < standard

noncomputable def Scale.factor (s : Scale) := exp (s.rate * s.standard) - 1

theorem Scale.factor_pos (s : Scale) : 0 < s.factor :=
  sub_pos.mpr (one_lt_exp_iff.mpr (mul_pos s.rate_pos s.standard_pos))

/-- Ratio reconstructed from an age and its original standard. -/
noncomputable def ratio (s : Scale) (age : ℝ) := (exp (s.rate * age) - 1) / s.factor

theorem ratio_nonneg (s : Scale) {age : ℝ} (h : 0 ≤ age) :
    0 ≤ ratio s age :=
  div_nonneg (sub_nonneg.mpr (one_le_exp (mul_nonneg s.rate_pos.le h))) s.factor_pos.le

/-- Convert a ratio back to an age using the chosen target. -/
noncomputable def date (s : Scale) (r : ℝ) := log (1 + r * s.factor) / s.rate

private theorem positive (s : Scale) {r : ℝ} (h : 0 ≤ r) : 0 < 1 + r * s.factor :=
  add_pos_of_pos_of_nonneg zero_lt_one (mul_nonneg h s.factor_pos.le)

theorem date_lt (s : Scale) {x y : ℝ} (hx : 0 ≤ x) (hy : 0 ≤ y) :
    date s x < date s y ↔ x < y := by
  unfold date
  rw [div_lt_div_iff_of_pos_right s.rate_pos, log_lt_log_iff (positive s hx) (positive s hy),
    add_lt_add_iff_left, mul_lt_mul_iff_left₀ s.factor_pos]

/-- The two rows may have different starting scales. Switch both to
any common destination. A second common destination gives the same order. -/
theorem same_order (a b dest other : Scale) {x y : ℝ} (hx : 0 ≤ x) (hy : 0 ≤ y) :
    date dest (ratio a x) < date dest (ratio b y) ↔
    date other (ratio a x) < date other (ratio b y) :=
  (date_lt dest (ratio_nonneg a hx) (ratio_nonneg b hy)).trans
    (date_lt other (ratio_nonneg a hx) (ratio_nonneg b hy)).symm

/-- Using the original scale returns the starting age. -/
theorem round_trip (s : Scale) (x : ℝ) : date s (ratio s x) = x := by
  unfold date ratio
  rw [div_mul_cancel₀ _ s.factor_pos.ne', add_comm (1 : ℝ), sub_add_cancel, Real.log_exp,
    mul_div_cancel_left₀ _ s.rate_pos.ne']

/-- No reversal can occur within a single starting scale. -/
theorem same_origin (a dest : Scale) {x y : ℝ} (hx : 0 ≤ x) (hy : 0 ≤ y) :
    date dest (ratio a x) < date dest (ratio a y) ↔ x < y := by
  simpa only [round_trip] using same_order a a dest a hx hy

/-- Reusing an intermediate age is safe if its exact value and scale travel together. -/
theorem recover (s : Scale) {r : ℝ} (hr : 0 ≤ r) : ratio s (date s r) = r := by
  unfold date ratio
  rw [mul_div_cancel₀ _ s.rate_pos.ne', exp_log (positive s hr), add_sub_cancel_left,
    mul_div_cancel_right₀ _ s.factor_pos.ne']

theorem through (a b c : Scale) {x : ℝ} (hx : 0 ≤ x) :
    date c (ratio b (date b (ratio a x))) = date c (ratio a x) := by
  rw [recover b (ratio_nonneg a hx)]

/-- Two bounds on exponentials give bounds on a row's ratio. -/
theorem enclose (s : Scale) {age l u m n : ℝ} (ha : 0 ≤ age)
    (hm : 0 < m)
    (num : l ≤ exp (s.rate * age) - 1 ∧ exp (s.rate * age) - 1 ≤ u)
    (den : m ≤ s.factor ∧ s.factor ≤ n) :
    l / n ≤ ratio s age ∧ ratio s age ≤ u / m := by
  have nonneg := sub_nonneg.mpr (one_le_exp (mul_nonneg s.rate_pos.le ha))
  exact ⟨div_le_div₀ nonneg num.1 s.factor_pos den.2,
    div_le_div₀ (nonneg.trans num.2) num.2 hm den.1⟩

/-- Error enclosure used by the rational calculation. -/
theorem exponential {x : ℝ} (hx : 0 ≤ x) (h : x ≤ 1) {n : ℕ} (hn : 0 < n) :
    let p := (∑ m ∈ Finset.range n, x ^ m / m.factorial) - 1
    let e := x ^ n * (n.succ / ((n.factorial : ℝ) * n))
    p - e ≤ exp x - 1 ∧ exp x - 1 ≤ p + e := by
  have bound := Real.exp_bound (show |x| ≤ 1 by rwa [abs_of_nonneg hx]) hn
  rw [abs_of_nonneg hx, abs_le] at bound
  dsimp
  constructor <;> linarith

end Recalibration

#print axioms Recalibration.same_order
#print axioms Recalibration.round_trip
#print axioms Recalibration.same_origin
#print axioms Recalibration.through
#print axioms Recalibration.enclose
#print axioms Recalibration.exponential
