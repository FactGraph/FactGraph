import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset

/-!
A finite fit can change its best grid point when some inputs change.
At each point we have two affine functions of the selected changes.
One is the score relative to a fixed reference point. The other is
the statistic we compare with the threshold.

These results assume bounds on the coefficients. Computing those
bounds from the covariance and observations is a separate numerical step.
-/

namespace Influence
open Finset

variable {I J : Type*}

/-- Each selected change contributes at most the price plus its excess.
Count the excess even on changes we didn't select. -/
theorem priced (edits chosen : Finset I) (w : I → ℝ)
    (k : ℕ) (price : ℝ) (h : chosen ⊆ edits) (size : chosen.card ≤ k)
    (hp : 0 ≤ price) :
    ∑ i ∈ chosen, w i ≤
      k * price + ∑ i ∈ edits, max 0 (w i - price) := by
  calc
    _ ≤ ∑ i ∈ chosen, (price + max 0 (w i - price)) := by
      exact sum_le_sum fun i _ => by linarith [le_max_right 0 (w i - price)]
    _ = chosen.card * price + ∑ i ∈ chosen, max 0 (w i - price) := by
      rw [sum_add_distrib, sum_const, nsmul_eq_mul]
    _ ≤ _ := add_le_add
      (mul_le_mul_of_nonneg_right (Nat.cast_le.mpr size) hp)
      (sum_le_sum_of_subset_of_nonneg h fun _ _ _ => le_max_left _ _)

/-- Move every input independently within a specified interval. -/
theorem rounding (rows : Finset I) (w delta : I → ℝ) (eps : ℝ)
    (small : ∀ i ∈ rows, |delta i| ≤ eps) :
    |∑ i ∈ rows, w i * delta i| ≤ (∑ i ∈ rows, |w i|) * eps := by
  rw [sum_mul]
  apply le_trans (abs_sum_le_sum_abs _ _)
  apply sum_le_sum
  intro i hi
  rw [abs_mul]
  exact mul_le_mul_of_nonneg_left (small i hi) (abs_nonneg _)

/-- In a fixed quadratic fit all interactions between the changes go in
the common term. Only contrasts between grid scores affect the winner. -/
theorem contrast (chosen : Finset I) (base ref common : ℝ) (a b : I → ℝ) :
    (base + ∑ i ∈ chosen, a i + common) - (ref + ∑ i ∈ chosen, b i + common)
      = base - ref + ∑ i ∈ chosen, (a i - b i) := by
  rw [sum_sub_distrib]
  linarith

/-- A certificate may exclude a grid point even when its statistic would
cross the threshold. Every possible winner must tie or beat the reference.
Upper bounds on the starting values can include input uncertainty. -/
theorem too_few (edits chosen : Finset I) (k : ℕ) (price threshold : ℝ)
    (score stat : J → ℝ) (gain : J → I → ℝ) (effect : I → ℝ)
    (h : chosen ⊆ edits) (size : chosen.card ≤ k) (hp : 0 ≤ price)
    (checked : ∀ j,
      score j + ∑ i ∈ edits, max 0 (gain j i) < 0 ∨
      stat j + (k * price + ∑ i ∈ edits, max 0 (effect i - price)) < threshold)
    (winner : J) (beats : 0 ≤ score winner + ∑ i ∈ chosen, gain winner i) :
    stat winner + ∑ i ∈ chosen, effect i < threshold := by
  rcases checked winner with lost | low
  · have bound := priced edits chosen (gain winner) k 0 h size le_rfl
    simp only [mul_zero, zero_add, sub_zero] at bound
    linarith
  · exact lt_of_le_of_lt
      (add_le_add le_rfl (priced edits chosen effect k price h size hp)) low

end Influence

#print axioms Influence.priced
#print axioms Influence.rounding
#print axioms Influence.contrast
#print axioms Influence.too_few
