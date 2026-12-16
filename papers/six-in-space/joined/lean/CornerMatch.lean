import CornerCeiling

/-!
The score constructed for the lower bound belongs to the relaxed
numerical class. This identifies both coefficients for those scores.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {K L j b x z r : ℕ}

theorem extra_cap (h : j ≤ L) (r : ℕ) : (L+6)*bonus j r ≤ L*r := by
  induction j generalizing r with
  | zero => rw [bonus,mul_zero]; omega
  | succ j ih =>
    have a := ih (by omega) (r%pairK (j+1))
    have c : (L+6)*pairZ (j+1) ≤ L*pairK (j+1) := by
      rw [pair_gain,pair_depth]
      nlinarith only [Nat.mul_le_mul_right (2^(j+1)) (show 6*(j+1) ≤ 14*L by omega)]
    rw [bonus]
    have eq := Nat.div_add_mod' r (pairK (j+1))
    nlinarith only [a,Nat.mul_le_mul_left (r/pairK (j+1)) c,congrArg (fun v => L*v) eq]

theorem base_cap (j b : ℕ) :
    (j+1+6)*(b*mass (j+1)+credit j)+(j+1)*(8*H (j+1)) ≤ (j+1)*startCost j b := by
  have a := twice_mass (j+1)
  have c := credit_eq j
  rw [pow_succ] at a c
  rw [H,Nat.add_sub_cancel]
  have pos : j+1 ≤ 2^j := Nat.lt_two_pow_self
  have pay : 26*j+38 ≤ 18*(j+1)*2^j + 24*2^j := by nlinarith
  nlinarith only [pay,congrArg (fun v => (j+1)*v) (base_eq j b),
    congrArg (fun v => (j+1+6)*v) c,congrArg (fun v => (j+1+6)*b*v) a]

theorem member_score (cheap : startCost j b ≤ K) :
    Budget K (pointsAt K j b) (j+1)
      (b*mass (j+1)+credit j+bonus j (K-startCost j b)) 0 := by
  refine ⟨by omega,?_,by simp [pointsAt]⟩
  have a := extra_cap (Nat.le_succ j) (K-startCost j b)
  have e := Nat.sub_add_cancel cheap
  nlinarith only [a,base_cap j b,congrArg (fun v => (j+1)*v) e]

/-- One geometric score lies inside the numerical class and meets
both error bounds. Other scores in this class need not be realisable. -/
theorem match_bounds (xe : x = Nat.log 2 K) (ze : z = Nat.log 2 x) (hx : 32 ≤ x) :
    ∃ P L Q, Budget K P L Q 0 ∧ P ≤ needed (K-1) ∧
      x^2*P+(18*x+36*z)*K ≤ x^2*(6*K)+123*K ∧
      x^2*(6*K) ≤ x^2*P+(18*x+36*z+90)*K := by
  obtain ⟨j,b,_,cheap,pay,h⟩ := attain xe ze hx
  have a := member_score cheap
  exact ⟨_,_,_,a,pay,ceiling a xe ze hx,h⟩

end Joined.Corner
