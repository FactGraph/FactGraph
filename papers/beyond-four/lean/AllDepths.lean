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

def steps (n : ℕ) : ℕ := 5*n*n + 8*n
def sizeAt (n : ℕ) : ℕ := 21*n*n + 24*n

variable {B q : ℕ}

theorem interval (hb : 0 < b) (hn : 0 < n)
    (lo : 5*b*n + 2*n + 6*b ≤ B+1) (hi : B+1 < 6*b*n)
    (bound : sufficient 3 B q) : 4*(B+1) < q := by
  let r := B+1-(5*b*n+2*n+6*b)
  have e : 5*b*n+2*n+6*b+r = B+1 := by unfold r; omega
  have lower := layers (r:=r) hb hn (show sufficient 3 (5*b*n+2*n+6*b+r-1) q by
    rw [e,Nat.add_sub_cancel]; exact bound)
  simp only [mul_assoc] at lower e hi lo
  omega

/-- The union of these depth intervals contains every integer from 435 on. -/
theorem all_large (hle : 434 ≤ B) (bound : sufficient 3 B q) : 4*(B+1) < q := by
  by_cases h0 : B+1 < 450
  · exact interval (b:=5) (n:=15) (by decide) (by decide) (by norm_num; omega) h0 bound
  by_cases h1 : B+1 < 462
  · exact interval (b:=7) (n:=11) (by decide) (by decide) (by norm_num; omega) h1 bound
  by_cases h2 : B+1 < 480
  · exact interval (b:=5) (n:=16) (by decide) (by decide) (by norm_num; omega) h2 bound
  by_cases h3 : B+1 < 486
  · exact interval (b:=9) (n:=9) (by decide) (by decide) (by norm_num; omega) h3 bound
  by_cases h4 : B+1 < 504
  · exact interval (b:=7) (n:=12) (by decide) (by decide) (by norm_num; omega) h4 bound
  by_cases h5 : B+1 < 510
  · exact interval (b:=5) (n:=17) (by decide) (by decide) (by norm_num; omega) h5 bound
  by_cases h6 : B+1 < 528
  · exact interval (b:=8) (n:=11) (by decide) (by decide) (by norm_num; omega) h6 bound
  by_cases h7 : B+1 < 546
  · exact interval (b:=7) (n:=13) (by decide) (by decide) (by norm_num; omega) h7 bound
  let j := (B+1-24)/22
  exact interval (b:=4) (n:=j) (by decide) (by unfold j; omega)
    (by unfold j; norm_num; omega) (by unfold j; norm_num; omega) bound

theorem pad (hn : 0 < n) (le : steps n ≤ B+1) (bound : sufficient 3 B q) :
    sizeAt n + 3*(B+1-steps n) ≤ q := by
  have e : 5*n*n+2*n+6*n+(B+1-steps n) = B+1 := by
    unfold steps at le ⊢
    omega
  have l := layers (r:=B+1-steps n) hn hn (show
      sufficient 3 (5*n*n+2*n+6*n+(B+1-steps n)-1) q by
    rw [e,Nat.add_sub_cancel]; exact bound)
  unfold sizeAt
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
    (bound : sufficient 3 B q) : 21*(B+1) ≤ 5*q+108*n+72 := by
  have a := pad hn lo bound
  have g : B+1 - steps n ≤ 10*n+12 := by
    have e : steps (n+1) = steps n + 10*n+13 := by unfold steps; ring
    omega
  have e : 21*steps n = 5*sizeAt n + 48*n := by unfold steps sizeAt; ring
  omega

/-- For every real c less than 21/5, eventually every sufficient q
exceeds c times the depth. This does not require a bounded sequence. -/
theorem lower_limit {c : ℝ} (hc : c < 21/5) :
    ∀ᶠ B : ℕ in atTop, ∀ q, sufficient 3 B q → c * (B+1 : ℝ) < (q : ℝ) := by
  have eps : 0 < 21-5*c := by linarith
  obtain ⟨m,hm⟩ := exists_nat_gt (180/(21-5*c))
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
  have a : 21*((B:ℝ)+1) ≤ 5*q+108*n+72 := by exact_mod_cast error hn lo hi bound
  have b : (n:ℝ)*n ≤ (B:ℝ)+1 := by
    have t : n*n ≤ steps n := by unfold steps; rw [mul_assoc]; omega
    exact_mod_cast t.trans lo
  have pos : (1:ℝ) ≤ n := by exact_mod_cast hn
  have d := mul_lt_mul_of_pos_right more (show 0 < (n:ℝ) by linarith)
  nlinarith only [a,d,pos,mul_le_mul_of_nonneg_right b eps.le]

end Bow
