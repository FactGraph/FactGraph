import SixTight
import Limit

/-!
The number of deletions in Bow.ratio is one less than the depth.
Repetition applies to each fixed example before we increase h.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow

theorem identity (h : ℕ) :
    2 * depthK h h = (h^2 + 16*h + 4)*2^h := by
  unfold depthK weight
  nlinarith only [twice_mass h,congrArg (fun x => h*x) (twice_mass h)]

theorem shortfall (h : ℕ) :
    6*h*depthK h h + (378*h + 96)*2^h =
      h * (3*depthK h h + 3*h*mass h) + 48*depthK h h := by
  nlinarith only [identity h,congrArg (fun x => h*x) (identity h),
    congrArg (fun x => h^2*x) (twice_mass h)]

theorem approach {a : ℝ} (small : a < 6) :
    ∃ d : ℕ, a < ratio needed d := by
  obtain ⟨h,g⟩ := exists_nat_gt (48 / (6-a))
  have pos : 0 < (h:ℝ) := lt_trans (by have := sub_pos.mpr small; positivity) g
  have ph : 0 < h := by exact_mod_cast pos
  have gap := (div_lt_iff₀ (sub_pos.mpr small)).mp g
  let k := depthK h h
  let q := needed (k-1)
  have ki : 0 < k := depth_pos _ _
  have pk : 0 < (k:ℝ) := by exact_mod_cast ki
  have bound : 3*k + 3*h*mass h ≤ q := six_finite ph ph (least_needed _).1
  have x : 6*h*k ≤ h*q+48*k := calc
    _ ≤ 6*h*k + (378*h+96)*2^h := Nat.le_add_right _ _
    _ ≤ _ := (shortfall h).trans_le (Nat.add_le_add_right (Nat.mul_le_mul_left h bound) _)
  have cast : 6*(h:ℝ)*k ≤ (h:ℝ)*q+48*k := by exact_mod_cast x
  refine ⟨k-1,?_⟩
  rw [ratio,← Nat.cast_add_one,Nat.sub_add_cancel ki]
  apply (lt_div_iff₀ pk).mpr
  apply (mul_lt_mul_iff_of_pos_left pos).mp
  change _ < (h:ℝ) * q
  nlinarith only [cast,mul_lt_mul_of_pos_right gap pk]

theorem eventually_six {a : ℝ} (ha : a < 6) :
    ∀ᶠ d : ℕ in atTop, a < ratio needed d := by
  obtain ⟨_,i⟩ := approach ha
  exact above (by decide) least_needed i

/-- The normalized Carathéodory numbers in dimension three tend
to a real number at least six or to positive infinity. -/
theorem six_limit :
    (6 ≤ sSup (Set.range (ratio needed)) ∧
      Tendsto (ratio needed) atTop (𝓝 (sSup (Set.range (ratio needed))))) ∨
    Tendsto (ratio needed) atTop atTop := by
  rcases three_limit with ⟨h,t⟩ | t
  · refine Or.inl ⟨?_,t⟩
    by_contra! lt
    obtain ⟨d,w⟩ := approach lt
    exact w.not_ge (le_csSup h (Set.mem_range_self d))
  exact Or.inr t

end Nested
