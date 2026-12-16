import BatchGain

/-!
A level in the old three-level window still wins when batches
are allowed. Outside the window even a fictitious four cuts per
extra unit lose to one of the old single-layer choices.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Batch
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {K L b r a M : ℕ}

/-- Loss if we allow four cuts per spare unit. -/
def ideal (L b a r : ℕ) := 3*a*loss L b+2*r

theorem ideal_le (l : 0 < L) (sz : K = a*cost L b+r) :
    value L b a r + ideal L b a r ≤ 6*K := by
  have g := gain_le (enough L) r
  unfold value ideal
  have u := sum_six l sz
  nlinarith only [g,u]

theorem ideal_low (big : 3 ≤ L) (ha : 0 < a)
    (sz : K = a*cost L b+r) :
    18*K+6*H L*L*(L+5) ≤ (L+6)*ideal L b a r := by
  unfold ideal
  nlinarith only [loss_identity sz,Nat.mul_le_mul_right (H L*L*(L+5)) (show 1 ≤ a from ha),
    Nat.mul_le_mul_right r big]

theorem next_up (big : 3 ≤ L) (room : threshold L ≤ 4*K) (ha : 0 < a)
    (sz : K = a*cost L b+r) :
    3*deficit K (L+1) < ideal L b a r := by
  have up := upper_loss (by omega : 0 < L+1) (rise_fit (by omega) room)
  rw [H_step (by omega : 0 < L),show L+1+6 = L+7 by omega] at up
  have lo := ideal_low big ha sz
  unfold threshold at room
  by_contra! bad
  nlinarith only [Nat.mul_lt_mul_of_pos_right up (by omega : 0 < L+6),
    Nat.mul_le_mul_right (L+7) lo,Nat.mul_le_mul_left ((L+6)*(L+7)) bad,room,
    Nat.zero_le (H L),Nat.zero_le (H L*L),Nat.zero_le (H L*L^2),Nat.zero_le (H L*L^3)]

theorem down_two {j : ℕ} (above : M+2 ≤ j) (endBand : 4*K < threshold (M+1))
    (p : 2 ≤ b) (ha : 0 < a) (sz : K = a*cost (j+2) b+r) :
    3*deficit K j < ideal (j+2) b a r := by
  have lo := ideal_low (by omega : 3 ≤ j+2) ha sz
  rw [H_step (by omega : 0 < j+1),H_step (by omega : 0 < j)] at lo
  have up := upper_loss (by omega) (smaller_level (by omega : j ≤ j+2) p ha sz)
  have size := fall_room above endBand
  by_contra! bad
  nlinarith only [Nat.mul_lt_mul_of_pos_right up (by omega : 0 < j+8),
    Nat.mul_le_mul_right (j+6) lo,Nat.mul_le_mul_left ((j+6)*(j+8)) bad,size,
    Nat.zero_le (H j),Nat.zero_le (H j*j),Nat.zero_le (H j*j^2),Nat.zero_le (H j*j^3)]

theorem tiny (l : 0 < L) (small : L ≤ 2) (sz : K = a*cost L b+r) :
    value L b a r ≤ 4*K := by
  have g := gain_le (enough L) r
  rw [equation l sz]
  unfold cost at sz
  interval_cases L <;> norm_num [H] at sz ⊢ <;>
    nlinarith only [g,sz,Nat.zero_le a,Nat.zero_le r,Nat.zero_le (a*b)]

theorem four (w : Band K M) : 3*best K M < 2*K := by
  have small := (threshold_mono w.large).trans w.room
  norm_num [threshold,H] at small
  have fit : Fits K 4 := w.fits (by have := w.large; omega)
  have v := optimal w (try_level (by decide : 0 < 4) fit)
  have hh := upper_loss (by decide : 0 < 4) fit
  norm_num [H] at hh
  omega

theorem outside_window (w : Band K M) (l : 0 < L) (p : 2 ≤ b) (ha : 0 < a)
    (sz : K = a*cost L b+r) (out : L ≤ M ∨ M+3 < L) :
    value L b a r + 3*best K M < 6*K := by
  rcases le_or_gt L 2 with little|big
  · have g := tiny l little sz
    have t := four w
    omega
  have le := ideal_le l sz
  rcases out with bot|top
  · have room := (threshold_mono bot).trans w.room
    have v := optimal w (try_level (by omega) (rise_fit l room))
    have g := next_up big room ha sz
    omega
  obtain ⟨j,rfl⟩ := Nat.exists_eq_add_of_le' (show 2 ≤ L by omega)
  have v := optimal w (try_level (by omega) (smaller_level (by omega : j ≤ j+2) p ha sz))
  have g := down_two (by omega) w.next p ha sz
  omega

end Joined.Batch
