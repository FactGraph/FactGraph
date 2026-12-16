import CornerDepth

/-!
Between consecutive choices of b, use at most two additional pairs
at each level. The total loss from rounding is O(2^j).
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b j r K : ℕ}

theorem few (h : r < pairK (j+2)) : r / pairK (j+1) ≤ 2 := by
  have p : 0 < pairK (j+1) := by rw [pair_depth]; positivity
  have a : pairK (j+2) ≤ 3*pairK (j+1) := by
    rw [pair_depth,pair_depth,pow_succ 2 (j+1)]
    nlinarith only [Nat.mul_le_mul_right (2^(j+1)) (show 2*(j+2+14) ≤ 3*(j+1+14) by omega)]
  exact Nat.le_of_lt_succ ((Nat.div_lt_iff_lt_mul p).mpr (h.trans_le a))

theorem change_loss (h : r < pairK (j+1)) :
    r+27 ≤ bonus j r + 56*2^j := by
  induction j generalizing r with
  | zero =>
    rw [pair_depth] at h
    rw [bonus]
    norm_num at h ⊢
    omega
  | succ j ih =>
    let t := r/pairK (j+1)
    let s := r%pairK (j+1)
    have eq : t*pairK (j+1)+s=r := Nat.div_add_mod' _ _
    have rest := ih (show s < pairK (j+1) from
      Nat.mod_lt _ (by rw [pair_depth]; positivity))
    have cost : pairK (j+1) = pairZ (j+1)+14*2^(j+1) := by
      rw [pair_depth,pair_gain]
      ring
    rw [bonus,pow_succ]
    rw [cost,mul_add,pow_succ] at eq
    have cap := Nat.mul_le_mul_right (14*(2^j*2)) (show t ≤ 2 from few h)
    change r+27 ≤ t*pairZ (j+1)+bonus j s + 56*(2^j*2)
    omega

theorem step_up (b j : ℕ) :
    startCost j (b+1) = startCost j b + 2^j*(j+7) := by
  unfold startCost cost H
  rw [Nat.add_sub_cancel]
  ring

theorem base_eq (j b : ℕ) :
    startCost j b + 24 = 2^j*((j+7)*b+2*j+36) := by
  have p : 0 < 2^j := by positivity
  have a : bump j + 24 = 24*2^j := by unfold bump; omega
  rw [startCost,add_assoc,a,cost,H,Nat.add_sub_cancel]
  ring

theorem balance (j b : ℕ) :
    3*startCost j b + 78 = 3*(b*mass (j+1)+credit j)+18*(2^j*b)+114*2^j := by
  have a := twice_mass (j+1)
  have c := credit_eq j
  rw [pow_succ] at a c
  nlinarith only [base_eq j b,c,congrArg (fun v => b*v) a]

def pointsAt (K j b : ℕ) :=
  3*K+3*(b*mass (j+1)+credit j+bonus j (K-startCost j b))

theorem loss_bound (hb : 2 ≤ b) (lo : startCost j b ≤ K)
    (hi : K < startCost j (b+1)) :
    pointsAt K j b ≤ needed (K-1) ∧
    6*K + 159 ≤ pointsAt K j b + 18*(2^j*b) + 282*2^j := by
  obtain ⟨r,sz⟩ := Nat.exists_eq_add_of_le lo
  have pos : 0 < startCost j b := by unfold startCost cost H; positivity
  have h : r < pairK (j+1) := by
    rw [step_up] at hi
    have m : 2^j*(j+7) ≤ pairK (j+1) := by
      rw [pair_depth,pow_succ]
      nlinarith
    omega
  rw [pointsAt,show K-startCost j b=r by omega]
  refine ⟨priced hb (by omega : 0 < K) sz,?_⟩
  have a := change_loss h
  have c := balance j b
  omega

end Joined.Corner
