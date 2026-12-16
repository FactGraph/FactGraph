import CornerGreedy
import JoinedOrder

/-!
Use integer logs. Choosing the largest affordable group count gives
an explicit one-sided correction with coefficient 36.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {x z j b K : ℕ}

theorem cost_floor (j b : ℕ) : (j+7)*(2^j*b) ≤ startCost j b := by
  have h : 0 < 2^j := by positivity
  nlinarith only [base_eq j b, h, Nat.zero_le (2^j*j)]

theorem last_group (small : startCost j 2 ≤ K) :
    ∃ b, 2 ≤ b ∧ startCost j b ≤ K ∧ K < startCost j (b+1) := by
  let P := fun i => startCost j i ≤ K
  have bound (a) (h : P a) : a ≤ K := by
    apply le_trans _ ((cost_floor j a).trans h)
    exact (Nat.le_mul_of_pos_left _ (by positivity : 0 < 2^j)).trans
      (Nat.le_mul_of_pos_left _ (by omega))
  let t := Nat.findGreatest P K
  have u := bound 2 small
  refine ⟨t,Nat.le_findGreatest u (show P 2 from small),Nat.findGreatest_spec u (show P 2 from small),?_⟩
  by_contra! h
  have a : t+1 ≤ t := Nat.le_findGreatest (bound _ h) (show P (t+1) from h)
  omega

theorem room (hx : 32 ≤ x) (jz : j+2*z+6 = x)
    (upper : x < 2^(z+1)) (lo : 2^x ≤ K) :
    16*(2^j*x^2) ≤ K ∧ startCost j 2 ≤ K := by
  have p : 16*(2^j*x^2) ≤ K := calc
    _ ≤ 16*(2^j*(2^(z+1))^2) := by gcongr
    _ = 2^x := by
      rw [← pow_mul,← pow_add,show 16 = 2^4 by rfl,← pow_add]
      congr 1
      omega
    _ ≤ K := lo
  refine ⟨p,?_⟩
  have c : ((j+7)*2+2*j+36) ≤ 16*x^2 := by nlinarith [Nat.zero_le z]
  nlinarith only [base_eq j 2,p,Nat.mul_le_mul_left (2^j) c]

theorem attain (xe : x = Nat.log 2 K) (ze : z = Nat.log 2 x) (hx : 32 ≤ x) :
    ∃ j b, 2 ≤ b ∧ startCost j b ≤ K ∧ pointsAt K j b ≤ needed (K-1) ∧
      x^2*(6*K) ≤ x^2*pointsAt K j b+(18*x+36*z+90)*K := by
  obtain ⟨_,six,sq,_,hi⟩ := bit_facts hx ze
  have kp : K ≠ 0 := by rintro rfl; simp at xe; omega
  have lo : 2^x ≤ K := by rw [xe]; exact Nat.pow_log_le_self 2 kp
  let j := x-2*z-6
  have jz : j+2*z+6=x := by unfold j; omega
  obtain ⟨p,low⟩ := room hx jz hi lo
  obtain ⟨b,hb,cheap,high⟩ := last_group low
  obtain ⟨pay,val⟩ := loss_bound hb cheap high
  refine ⟨j,b,hb,cheap,pay,?_⟩
  have denom : x^2 ≤ (x+2*z+4)*(j+7) := by
    nlinarith only [Nat.mul_le_mul_left 4 sq,six,congrArg (fun v => (x+2*z+4)*v) jz]
  have rate := Nat.mul_le_mul_left (x+2*z+4) ((cost_floor j b).trans cheap)
  have t : x^2*(2^j*b) ≤ (x+2*z+4)*K :=
    (Nat.mul_le_mul_right _ denom).trans (by rw [mul_assoc]; exact rate)
  nlinarith only [Nat.mul_le_mul_left (x^2) val,p,t,Nat.zero_le (x^2),
    Nat.zero_le (2^j*x^2)]

theorem new_order (xe : x = Nat.log 2 K) (ze : z = Nat.log 2 x) (hx : 32 ≤ x) :
    x^2*(6*K) ≤ x^2*needed (K-1)+(18*x+36*z+90)*K := by
  obtain ⟨_,_,_,_,pay,h⟩ := attain xe ze hx
  exact h.trans (Nat.add_le_add_right (Nat.mul_le_mul_left _ pay) _)

end Joined.Corner
