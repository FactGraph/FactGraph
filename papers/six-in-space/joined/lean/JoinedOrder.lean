import JoinedWindow

/-!
Integer logs locate the three candidate levels to within an additive
constant. No real approximation of a logarithm is needed.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {L b M K a r δ : ℕ}

private theorem powers {z : ℕ} (hz : 5 ≤ z) :
    6*z ≤ 2^z ∧ z^2 ≤ 2^z := by
  induction z, hz using Nat.le_induction with
  | base => decide
  | succ z hz ih =>
    rw [pow_succ]
    constructor
    · omega
    nlinarith [ih.2]

theorem bit_facts {x z : ℕ} (hx : 32 ≤ x) (ze : z = Nat.log 2 x) :
    5 ≤ z ∧ 6*z ≤ x ∧ z^2 ≤ x ∧ 2^z ≤ x ∧ x < 2^(z+1) := by
  subst z
  have l := Nat.pow_log_le_self 2 (by omega : x ≠ 0)
  have u := Nat.lt_pow_succ_log_self (by decide : 1 < 2) x
  have z : 5 ≤ Nat.log 2 x := by
    by_contra! h
    exact (Nat.pow_le_pow_right (by decide : 0 < 2)
      (show Nat.log 2 x+1 ≤ 5 by omega)).not_gt (lt_of_le_of_lt hx u)
  exact ⟨z,(powers z).1.trans l,(powers z).2.trans l,l,u⟩

theorem locate {x z : ℕ} (w : Band K M) (xe : x = Nat.log 2 K)
    (ze : z = Nat.log 2 x) (hx : 32 ≤ x) :
    x ≤ M+3*z+2 ∧ M+3*z ≤ x+5 := by
  obtain ⟨p,h,-,lo,hi⟩ := bit_facts hx ze
  have large := w.large
  have pos : 0 < K := by
    have low := w.room
    have g : 0 < threshold M := by unfold threshold H; positivity
    omega
  have le : 2^x ≤ K := by rw [xe]; exact Nat.pow_log_le_self 2 pos.ne'
  have lt : K < 2^(x+1) := by rw [xe]; exact Nat.lt_pow_succ_log_self (by decide) _
  have lb : x ≤ M+3*z+2 := by
    by_contra! bad
    have a : M+1+5 ≤ 2^(z+1) := by omega
    have b : M+3*(z+1) ≤ x := by omega
    have cap : 2^M*(M+1+5)^3 ≤ K := calc
      _ ≤ 2^M*(2^(z+1))^3 := Nat.mul_le_mul_left _ (Nat.pow_le_pow_left a _)
      _ = 2^(M+3*(z+1)) := by rw [← pow_mul,mul_comm (z+1),pow_add]
      _ ≤ 2^x := Nat.pow_le_pow_right (by decide) b
      _ ≤ K := le
    apply w.next.not_ge
    unfold threshold H
    rw [Nat.add_sub_cancel,mul_assoc]
    omega
  refine ⟨lb,?_⟩
  by_contra! bad
  have a : 2^(z-1) ≤ M+5 := by
    have e : 2^z = 2^(z-1)*2 := by rw [← pow_succ,Nat.sub_add_cancel (by omega : 1 ≤ z)]
    omega
  have b : x+2 ≤ M-1+3*(z-1) := by omega
  have cap : 2^(x+2) ≤ H M*(M+5)^3 := calc
    _ ≤ 2^(M-1+3*(z-1)) := Nat.pow_le_pow_right (by decide) b
    _ = 2^(M-1)*(2^(z-1))^3 := by rw [← pow_mul,mul_comm (z-1),pow_add]
    _ ≤ H M*(M+5)^3 := Nat.mul_le_mul_left _ (Nat.pow_le_pow_left a _)
  rw [pow_succ 2 (x+1)] at cap
  have room := w.room
  rw [threshold,mul_assoc] at room
  omega

end Joined

/-!
Second-order estimate with explicit integer error bars. Put x = ⌊log₂ K⌋
and z = ⌊log₂ x⌋.
-/
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {L b M K a r δ : ℕ}

private theorem smaller_square {z : ℕ} (p : 5 ≤ z) :
    2*z^2+2 ≤ 2^z+4*z := by
  induction z, p using Nat.le_induction with
  | base => decide
  | succ z h ih =>
    rw [pow_succ 2 z]
    nlinarith

theorem denominators {x z : ℕ} (w : Band K M) (xe : x = Nat.log 2 K)
    (ze : z = Nat.log 2 x) (hx : 32 ≤ x) :
    18*K+3*z*short K M < (x+14)*short K M ∧
    (x+3)*short K M < 18*K+3*z*short K M := by
  obtain ⟨ll,uu⟩ := locate w xe ze hx
  obtain ⟨a₁,a₂⟩ := shortfall w
  constructor
  · nlinarith only [a₁,Nat.mul_le_mul_right (short K M) uu]
  nlinarith only [a₂,Nat.mul_le_mul_right (short K M) ll]

private theorem explicit_error {x z d : ℕ} (p : 5 ≤ z) (s : 6*z ≤ x)
    (sq : 2*z^2+2 ≤ x+4*z) (lo : 18*K+3*z*d < (x+14)*d)
    (hi : (x+3)*d < 18*K+3*z*d) :
    (18*x+54*z)*K < x^2*d+252*K ∧ x^2*d < (18*x+54*z+108)*K := by
  constructor
  · obtain ⟨j,hj⟩ := Nat.exists_eq_add_of_le (show 14 ≤ x+3*z by omega)
    have e := Nat.mul_lt_mul_of_pos_left lo (show 0 < j by omega)
    have g : (14 : ℤ)^2*d + 9*(z : ℤ)^2*d ≥ 84*(z : ℤ)*d := by
      nlinarith only [mul_nonneg (sq_nonneg (3*(z : ℤ)-14)) (Int.natCast_nonneg d)]
    have g' : 84*z*d ≤ 14^2*d + 9*z^2*d := by exact_mod_cast g
    have u : j+14 = x+3*z := by omega
    nlinarith only [e,g',congrArg (fun v => v*(18*K+3*z*d)) u,
      congrArg (fun v => v*((x+14)*d)) u]
  have y : x*d < 36*K := by
    nlinarith only [hi,Nat.mul_le_mul_right d s,Nat.zero_le d]
  obtain ⟨j,hj⟩ := Nat.exists_eq_add_of_le (show 3 ≤ x+3*z by omega)
  have e := Nat.mul_lt_mul_of_pos_left hi (show 0 < j by omega)
  nlinarith only [e,y,Nat.mul_le_mul_right d sq,congrArg (fun v => v*((x+3)*d)) hj,
    congrArg (fun v => v*(18*K+3*z*d)) hj]

theorem second_order {x z : ℕ} (w : Band K M) (xe : x = Nat.log 2 K)
    (ze : z = Nat.log 2 x) (hx : 32 ≤ x) :
    (18*x+54*z)*K < x^2*short K M+252*K ∧
    x^2*short K M < (18*x+54*z+108)*K := by
  obtain ⟨p,s,-,l,-⟩ := bit_facts hx ze
  obtain ⟨lo,hi⟩ := denominators w xe ze hx
  exact explicit_error p s ((smaller_square p).trans (Nat.add_le_add_right l _)) lo hi

end Joined
