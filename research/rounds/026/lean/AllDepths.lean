import BeyondFour

/-!
The lower limit in epsilon form. Use the last square construction
that fits. The shortfall grows at most linearly with the side count,
while the depth grows quadratically.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Bow
open Hemisphere Exchanges Tolerance Two Depth ReturnMap
variable {n b : ℕ}

def steps (n : ℕ) : ℕ := 5*n*n + 10*n
def sizeAt (n : ℕ) : ℕ := 21*n*n + 30*n

variable {B q : ℕ}

theorem pad (hn : 0 < n) (le : steps n ≤ B+1) (bound : sufficient 3 B q) :
    sizeAt n + (B+1-steps n) ≤ q := by
  have a : 0 < steps n := by unfold steps; positivity
  have e : B+1 = 1*(steps n-1+1) + (B+1-steps n) := by omega
  have sm := divide (by decide : 0 < 3) (by decide : 0 < 1) e bound
  have l : sizeAt n ≤ q - (B+1-steps n) := by
    rw [steps,show 5*n*n+10*n = 5*n*n+4*n+6*n by ring] at sm
    rw [Nat.div_one] at sm
    have h := family hn hn sm
    rw [sizeAt,steps,show 5*n*n+10*n = 5*n*n+4*n+6*n by ring,
      show 21*n*n+30*n = 21*n*n+12*n+18*n by ring]
    exact h
  have hpos : 0 < sizeAt n := by unfold sizeAt; positivity
  omega

theorem last (h : steps 1 ≤ B+1) :
    ∃ n, 0 < n ∧ steps n ≤ B+1 ∧ B+1 < steps (n+1) := by
  have ex : ∃ i, B+1 < steps (i+1) := by
    refine ⟨B,?_⟩
    unfold steps
    omega
  let a := Nat.find ex
  have lo := Nat.find_spec ex
  change B+1 < steps (a+1) at lo
  have pos : 0 < a := by
    by_contra! neg
    rw [Nat.eq_zero_of_le_zero neg] at lo
    exact lo.not_ge h
  refine ⟨a,pos,?_,lo⟩
  have z := Nat.find_min ex (show a-1 < Nat.find ex from Nat.sub_lt pos (by decide))
  simp only [Nat.sub_add_cancel pos,not_lt] at z
  exact z

theorem error (hn : 0 < n) (lo : steps n ≤ B+1) (hi : B+1 < steps (n+1))
    (bound : sufficient 3 B q) : 21*(B+1) ≤ 5*q+220*n+224 := by
  have a := pad hn lo bound
  have g : B+1 - steps n ≤ 10*n+14 := by
    have e : steps (n+1) = steps n + 10*n+15 := by unfold steps; ring
    omega
  have e : 21*steps n = 5*sizeAt n + 60*n := by unfold steps sizeAt; ring
  omega

/-- For every real c less than 21/5, eventually every sufficient q
exceeds c times the depth. This does not require a bounded sequence. -/
theorem lower_limit {c : ℝ} (hc : c < 21/5) :
    ∀ᶠ B : ℕ in atTop, ∀ q, sufficient 3 B q → c * (B+1 : ℝ) < (q : ℝ) := by
  have eps : 0 < 21-5*c := by linarith
  obtain ⟨m,hm⟩ := exists_nat_gt (444/(21-5*c))
  refine eventually_atTop.mpr ⟨steps (m+1),fun B le q bound => ?_⟩
  have mono : Monotone steps := by
    intro a b h
    unfold steps
    gcongr
  obtain ⟨n,hn,lo,hi⟩ := last (B:=B)
    (le_trans (mono (show 1 ≤ m+1 by omega)) (by omega))
  have lt : m < n := by
    by_contra! ne
    exact hi.not_ge ((mono (Nat.add_le_add_right ne 1)).trans (by omega))
  have more := (div_lt_iff₀ eps).mp (hm.trans (Nat.cast_lt.mpr lt))
  have a : 21*((B:ℝ)+1) ≤ 5*q+220*n+224 := by exact_mod_cast error hn lo hi bound
  have b : (n:ℝ)*n ≤ (B:ℝ)+1 := by
    have t : n*n ≤ steps n := by unfold steps; rw [mul_assoc]; omega
    exact_mod_cast t.trans lo
  have pos : (1:ℝ) ≤ n := by exact_mod_cast hn
  have d := mul_lt_mul_of_pos_right more (show 0 < (n:ℝ) by linarith)
  nlinarith only [a,d,pos,mul_le_mul_of_nonneg_right b eps.le]

end Bow
