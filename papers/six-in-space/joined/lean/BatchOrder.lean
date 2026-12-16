import BatchThreshold

/-!
The second-order estimate survives the improvement. Give even four
cuts for each unused unit when bounding the score from above.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Batch
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {K M : ℕ}

def short (K M : ℕ) := 6*K-top K M

theorem shortfall (w : Band K M) :
    18*K < (M+9)*short K M ∧ (M+5)*short K M < 18*K := by
  constructor
  · obtain ⟨i,lo,hi,u⟩ := pick K M
    obtain ⟨_,sz,_⟩ := okay (w.fits hi)
    have big : 3 ≤ i := w.large.trans lo.le
    have eq : K = 1*cost i (groups K i)+rest K i := by simpa using sz
    have z := ideal_le (by omega) eq
    have a := ideal_low big (by decide) eq
    have low : ideal i (groups K i) 1 (rest K i) ≤ short K M := by
      unfold short
      rw [u,attemptAt]
      omega
    have y : 0 < 6*H i*i*(i+5) := by
      have := H_pos i
      positivity
    exact lt_of_lt_of_le (lt_of_lt_of_le (Nat.lt_add_of_pos_right y) a)
      (Nat.mul_le_mul (by omega) low)
  have c := (Joined.shortfall w).2
  have d := keeps w
  unfold Joined.short at c
  exact lt_of_le_of_lt (Nat.mul_le_mul_left _ (show short K M ≤ 3*best K M by
    unfold short; omega)) c

theorem second_order {x z : ℕ} (w : Band K M) (xe : x = Nat.log 2 K)
    (ze : z = Nat.log 2 x) (hx : 32 ≤ x) :
    (18*x+54*z)*K < x^2*short K M+252*K ∧
    x^2*short K M < (18*x+54*z+108)*K := by
  constructor
  · have a := (locate w xe ze hx).2
    have b := (bit_facts hx ze).1
    obtain ⟨j,hj⟩ := Nat.exists_eq_add_of_le (show 14 ≤ 3*z by omega)
    have lo : 18*K+j*short K M < x*short K M := by
      nlinarith only [(shortfall w).1,
        Nat.mul_le_mul_right (short K M) (show M+9+j ≤ x by omega)]
    have v := Nat.mul_lt_mul_of_pos_left lo (show 0 < x+j by omega)
    nlinarith only [v,Nat.zero_le (j^2*short K M),congrArg (fun u => u*K) hj]
  have d := keeps w
  have c := (Joined.second_order w xe ze hx).2
  unfold Joined.short at c
  exact lt_of_le_of_lt (Nat.mul_le_mul_left _ (show short K M ≤ 3*best K M by
    unfold short; omega)) c

end Joined.Batch
