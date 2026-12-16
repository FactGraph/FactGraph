import CornerFinish
import JoinedScore

/-!
With j levels still to install we allow a shortfall of phase H j.
One pair shrinks that allowance. Further pairs at the same level fit
without shrinking it again.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {j k Z D u t : ℕ}

def phase (u j : ℕ) := u + (j+1)*2^j

theorem weight_eq (j : ℕ) : Nested.weight (j+1) = (j+3)*2^j := by
  have m := twice_mass (j+1)
  rw [pow_succ] at m
  unfold Nested.weight
  rw [pow_succ]
  nlinarith

theorem pair_depth (j : ℕ) : pairK j = (j+14)*2^j := by
  unfold pairK Nested.weight
  rw [mul_add,twice_mass]
  ring

theorem pair_gain (j : ℕ) : pairZ j = j*2^j := twice_mass _

theorem gap (u j : ℕ) : phase u (j+1) = phase u j + Nested.weight (j+1) := by
  rw [weight_eq,phase,phase,pow_succ]
  ring

theorem enough (h : 2^(j+1) ≤ u) : Nested.weight (j+1) ≤ phase u j := by
  rw [weight_eq,phase]
  rw [pow_succ] at h
  nlinarith

theorem Possible.more (p : Possible k Z D) (room : Nested.weight (j+1) ≤ D) (t : ℕ) :
    Possible (k+t*pairK (j+1)) (Z+t*pairZ (j+1)) D := by
  induction t with
  | zero => simpa
  | succ t ih =>
    rw [Nat.succ_mul,Nat.succ_mul,← add_assoc,← add_assoc]
    exact next ih (Nat.le_add_right _ _) room

theorem group_step (p : Possible k Z (phase u (j+1))) (scale : 2^(j+1) ≤ u) (t : ℕ) :
    Possible (k+pairK (j+1)+t*pairK (j+1)) (Z+pairZ (j+1)+t*pairZ (j+1)) (phase u j) :=
  (next p (gap _ _).le (enough scale)).more (enough scale) t

def bump (j : ℕ) := 24*(2^j-1)
def credit (j : ℕ) := j*2^(j+1)+2-2^(j+1)

theorem bump_next (j : ℕ) : bump (j+1) = bump j + 12*2^(j+1) := by
  have v : 0 < 2^j := by positivity
  unfold bump
  rw [pow_succ]
  omega

theorem credit_eq (j : ℕ) : credit j + 2^(j+1) = j*2^(j+1)+2 := by
  cases j with
  | zero => decide
  | succ j =>
    unfold credit
    exact Nat.sub_add_cancel (by rw [Nat.succ_mul]; omega)

theorem credit_next (j : ℕ) : credit (j+1) = credit j + pairZ (j+1) := by
  rw [pair_gain]
  have h := credit_eq (j+1)
  rw [pow_succ _ (j+1)] at h
  nlinarith [credit_eq j]

/-- Extra pairs bought with the remainder, beyond the first pair at each level. -/
def bonus : ℕ → ℕ → ℕ
  | 0, _ => 0
  | j+1, r => (r / pairK (j+1)) * pairZ (j+1) + bonus j (r % pairK (j+1))

theorem bonus_empty (j : ℕ) : bonus j 0 = 0 := by
  induction j with
  | zero => rfl
  | succ j ih => simp [bonus,ih]

theorem bonus_step (j r : ℕ) :
    bonus (j+1) r = r / ((j+15)*2^(j+1)) * ((j+1)*2^(j+1)) +
      bonus j (r % ((j+15)*2^(j+1))) := by
  rw [bonus,pair_depth,pair_gain,show j+1+14=j+15 by omega]

end Joined.Corner
