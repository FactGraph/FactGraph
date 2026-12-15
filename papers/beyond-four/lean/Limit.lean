import AllDepths
import ThreeDimensions

/-!
Every fixed-dimensional ratio tends to its supremum, allowing infinity.
In dimension three the earlier upper bound supplies finiteness at every depth.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Bow
open Hemisphere Exchanges Tolerance Two Depth ReturnMap
variable {n b : ℕ}

/-- We index the ratio by the number b of deletions. -/
def ratio (f : ℕ → ℕ) (b : ℕ) := (f b : ℝ) / (b+1 : ℝ)

variable {d : ℕ} {f : ℕ → ℕ}

/-- A ratio above c once implies a ratio above c eventually. -/
theorem above (hd : 0 < d) (best : ∀ b, IsLeast {q | sufficient d b q} (f b))
    {a : ℝ} (one : a < ratio f b) : ∀ᶠ B : ℕ in atTop, a < ratio f B := by
  have diff : 0 < (f b : ℝ) - a * (b+1) := sub_pos.mpr
    ((lt_div_iff₀ (by positivity : 0 < (b+1 : ℝ))).mp one)
  obtain ⟨m,gt⟩ := exists_nat_gt (((b+1 : ℝ) * f b) / ((f b : ℝ) - a * (b+1)))
  refine eventually_atTop.mpr ⟨max m b,fun B le => ?_⟩
  let t := (B+1)/(b+1)
  let r := (B+1)%(b+1)
  have ht : 0 < t := (Nat.le_div_iff_mul_le (by omega : 0 < b+1)).mpr (by omega)
  have e : B+1 = t*(b+1)+r := (Nat.div_add_mod' _ _).symm
  have l := propagate hd ht e (best b) (best B).1
  have small : r < b+1 := Nat.mod_lt _ (by omega)
  have bound : (B+1)*f b ≤ (b+1)*f B + (b+1)*f b := by
    rw [e,add_mul,mul_right_comm t,mul_comm (t*f b)]
    exact Nat.add_le_add (Nat.mul_le_mul_left _ (by omega)) (Nat.mul_le_mul_right _ small.le)
  have cast : ((B:ℝ)+1)*f b ≤ (b+1)*f B + (b+1)*f b := by exact_mod_cast bound
  have high := (div_lt_iff₀ diff).mp (gt.trans (show (m:ℝ) < (B:ℝ)+1 by
    exact_mod_cast (show m < B+1 by omega)))
  apply (lt_div_iff₀ (by positivity : 0 < (B+1 : ℝ))).mpr
  apply (mul_lt_mul_iff_right₀ (by positivity : 0 < (b+1 : ℝ))).mp
  nlinarith only [cast,high]

theorem limit (hd : 0 < d) (best : ∀ b, IsLeast {q | sufficient d b q} (f b)) :
    (BddAbove (Set.range (ratio f)) ∧
      Tendsto (ratio f) atTop (𝓝 (sSup (Set.range (ratio f))))) ∨
    Tendsto (ratio f) atTop atTop := by
  by_cases h : BddAbove (Set.range (ratio f))
  · refine Or.inl ⟨h,tendsto_order.mpr ⟨fun a ha => ?_,fun a ha => ?_⟩⟩
    · obtain ⟨_,⟨b,rfl⟩,gt⟩ := (lt_csSup_iff h (Set.range_nonempty _)).mp ha
      exact above hd best gt
    exact Eventually.of_forall fun b =>
      lt_of_le_of_lt (le_csSup h (Set.mem_range_self b)) ha
  right
  refine tendsto_atTop.mpr fun a => ?_
  obtain ⟨_,⟨b,rfl⟩,gt⟩ := not_bddAbove_iff.mp h a
  exact (above hd best gt).mono fun _ z => z.le

theorem finite (b : ℕ) : ∃ q, sufficient 3 b q := ⟨_, ThreeD.upper b⟩

def needed (b : ℕ) := Nat.find (finite b)

theorem least_needed (b : ℕ) : IsLeast {q | sufficient 3 b q} (needed b) :=
  ⟨Nat.find_spec (finite b),fun _ h => Nat.find_min' (finite b) h⟩

theorem three_limit :
    (BddAbove (Set.range (ratio needed)) ∧
      Tendsto (ratio needed) atTop (𝓝 (sSup (Set.range (ratio needed))))) ∨
    Tendsto (ratio needed) atTop atTop :=
  limit (by decide) least_needed

/-- The normalized minimum tends to a real number at least 21/5,
or tends to positive infinity. -/
theorem beyond_four :
    (21/5 ≤ sSup (Set.range (ratio needed)) ∧
      Tendsto (ratio needed) atTop (𝓝 (sSup (Set.range (ratio needed))))) ∨
    Tendsto (ratio needed) atTop atTop := by
  rcases three_limit with ⟨h,t⟩ | t
  · refine Or.inl ⟨?_,t⟩
    by_contra! lt
    obtain ⟨b,hb⟩ := (lower_limit lt).exists
    have bad : sSup (Set.range (ratio needed)) < ratio needed b :=
      (lt_div_iff₀ (by positivity : 0 < (b+1 : ℝ))).mpr (hb _ (least_needed b).1)
    exact bad.not_ge (le_csSup h (Set.mem_range_self _))
  exact Or.inr t

end Bow
