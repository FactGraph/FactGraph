import JoinedScore

/-!
Any attempt at level L below the window loses to the largest single construction at L+1.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {L b M K a r δ : ℕ}

theorem rise_fit (pl : 0 < L) (room : threshold L ≤ K) : Fits K (L+1) := by
  apply le_trans _ room
  unfold threshold cost
  rw [H_step pl]
  nlinarith only [Nat.zero_le (H L),Nat.zero_le (H L*L),Nat.zero_le (H L*L^2),
    Nat.zero_le (H L*L^3)]

private theorem rise_arithmetic {h d e : ℕ} (size : h*(L+8)^3 ≤ K)
    (low : 18*K+6*h*L*(L+5) ≤ (L+6)*d)
    (high : (L+7)*e < 18*K+2*h*(11*(L+1)+12)*(L+7)) : e < d := by
  by_contra! ge
  nlinarith only [Nat.mul_lt_mul_of_pos_right high (by omega : 0 < L+6),
    Nat.mul_le_mul_right (L+7) low,Nat.mul_le_mul_left ((L+6)*(L+7)) ge,size,
    Nat.zero_le h,Nat.zero_le (h*L),Nat.zero_le (h*L^2),Nat.zero_le (h*L^3)]

theorem rise (pl : 0 < L) (room : threshold L ≤ K) (ha : 0 < a)
    (sz : K = a*cost L b+r) : deficit K (L+1) < a*loss L b + 5*r := by
  have u := upper_loss (rise_fit pl room)
  rw [H_step pl,show L+1+6 = L+7 by omega] at u
  exact rise_arithmetic room (lower_loss ha sz) u

end Joined

/-!
For a level well above the window, moving down two levels more than repays the last incomplete group.
-/
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {L b M K a r δ : ℕ}

private theorem fall_arithmetic {j h d e : ℕ} (large : 4 ≤ j)
    (size : 4*K < h*(j+6)^3)
    (low : 18*K+6*(2*(2*h))*(j+2)*(j+2+5) ≤ (j+2+6)*d)
    (high : (j+6)*e < 18*K+h*(11*j+12)*(j+6)) : e < d := by
  by_contra! ge
  have gap : 84 ≤ 4*j^2+8*j := by nlinarith
  nlinarith only [Nat.mul_lt_mul_of_pos_right high (by omega : 0 < j+8),
    Nat.mul_le_mul_right (j+6) low,Nat.mul_le_mul_left ((j+6)*(j+8)) ge,size,
    Nat.mul_le_mul_left (h*(j+6)) gap]

theorem fall_room {j : ℕ} (above : M+3 ≤ j) (endBand : K < threshold (M+1)) :
    4*K < H j*(j+6)^3 := by
  have ht : H (M+3) = 4*H (M+1) := by
    rw [H_step (by omega : 0 < M+2),H_step (by omega : 0 < M+1)]
    ring
  have hm := H_mono above
  rw [ht] at hm
  apply lt_of_lt_of_le (Nat.mul_lt_mul_of_pos_left endBand (by decide : 0 < 4))
  unfold threshold
  rw [← mul_assoc]
  exact Nat.mul_le_mul hm (Nat.pow_le_pow_left (by omega) _)

theorem fall {j : ℕ} (large : 4 ≤ j) (above : M+3 ≤ j) (endBand : K < threshold (M+1))
    (p : 2 ≤ b) (ha : 0 < a) (sz : K = a*cost (j+2) b+r) :
    deficit K j < a*loss (j+2) b+5*r := by
  have low := lower_loss ha sz
  rw [H_step (by omega : 0 < j+1),H_step (by omega : 0 < j)] at low
  exact fall_arithmetic large (fall_room above endBand) low
    (upper_loss (smaller_level (by omega : j ≤ j+2) p ha sz))

end Joined

/-!
A band of requested depths. All four of the proposed levels are feasible.
-/
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {L b M K a r δ : ℕ}

structure Band (K M : ℕ) : Prop where
  large : 7 ≤ M
  room : threshold M ≤ K
  next : K < threshold (M+1)

theorem fourth_fit (pl : 0 < M) (room : threshold M ≤ K) : Fits K (M+4) := by
  apply le_trans _ room
  unfold threshold cost
  rw [H_step (by omega : 0 < M+3),H_step (by omega : 0 < M+2),
    H_step (by omega : 0 < M+1),H_step pl]
  nlinarith only [Nat.zero_le (H M),Nat.le_mul_of_pos_right (H M) pl,Nat.zero_le (H M*M^2),
    Nat.zero_le (H M*M^3)]

theorem Band.fits (w : Band K M) (u : L ≤ M+4) : Fits K L := by
  exact (cost_mono u le_rfl).trans (fourth_fit (by have := w.large; omega) w.room)

def best (K M : ℕ) :=
  min (min (deficit K (M+1)) (deficit K (M+2))) (min (deficit K (M+3)) (deficit K (M+4)))

theorem chosen (K M : ℕ) : ∃ L, M < L ∧ L ≤ M+4 ∧ best K M = deficit K L := by
  unfold best
  have t := le_total (min (deficit K (M+1)) (deficit K (M+2)))
    (min (deficit K (M+3)) (deficit K (M+4)))
  rcases t with left|right
  · rcases le_total (deficit K (M+1)) (deficit K (M+2)) with h|h
    · exact ⟨M+1,by omega,by omega,by omega⟩
    exact ⟨M+2,by omega,by omega,by omega⟩
  rcases le_total (deficit K (M+3)) (deficit K (M+4)) with h|h
  · exact ⟨M+3,by omega,by omega,by omega⟩
  exact ⟨M+4,by omega,by omega,by omega⟩

theorem compare_in (lo : M < L) (hi : L ≤ M+4) : best K M ≤ deficit K L := by
  have t : L = M+1 ∨ L = M+2 ∨ L = M+3 ∨ L = M+4 := by omega
  unfold best
  rcases t with rfl|rfl|rfl|rfl <;> omega

end Joined

/-!
The four scores suffice, even when the competing score can repeat one example arbitrarily many times and then pad.
-/
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {L b M K a r δ : ℕ}

def attempt (K δ : ℕ) : Prop :=
  ∃ L b a r : ℕ, 0 < L ∧ 2 ≤ b ∧ 0 < a ∧ K = a*cost L b+r ∧ δ = a*loss L b+5*r

theorem try_level (pl : 0 < L) (f : Fits K L) : attempt K (deficit K L) := by
  obtain ⟨p,sz,-⟩ := okay f
  exact ⟨L,groups K L,1,rest K L,pl,p,by decide,by simpa using sz,by simp [deficit]⟩

theorem optimal (w : Band K M) (u : attempt K δ) : best K M ≤ δ := by
  induction δ using Nat.strong_induction_on with
  | h d prev =>
    obtain ⟨i,v,c,t,pi,pv,pc,sz,rfl⟩ := u
    have big := w.large
    by_cases below : i ≤ M
    · have room := (threshold_mono below).trans w.room
      have improve := rise pi room pc sz
      exact (prev _ improve (try_level (by omega) (rise_fit pi room))).trans improve.le
    by_cases inside : i ≤ M+4
    · exact (compare_in (by omega) inside).trans (consolidate (by omega) pv pc sz)
    obtain ⟨j,rfl⟩ := Nat.exists_eq_add_of_le' (show 2 ≤ i by omega)
    have improve := fall (by omega) (by omega) w.next pv pc sz
    have f := smaller_level (by omega : j ≤ j+2) pv pc sz
    exact (prev _ improve (try_level (by omega) f)).trans improve.le

theorem sum_six (l : 0 < L) (sz : K = a*cost L b+r) :
    a*score b L+r + (a*loss L b+5*r) = 6*K := by
  nlinarith only [sz,congrArg (fun y => a*y) (balance l b)]

theorem four_levels (w : Band K M) :
    (∃ L b r : ℕ, M < L ∧ L ≤ M+4 ∧ 2 ≤ b ∧ b = groups K L ∧
      K = cost L b+r ∧ 6*K-best K M = score b L+r) ∧
    6*K-best K M ≤ needed (K-1) ∧
    ∀ l g c t : ℕ, 0 < l → 2 ≤ g → 0 < c → K = c*cost l g+t →
      c*score g l+t ≤ 6*K-best K M := by
  obtain ⟨i,lo,hi,sel⟩ := chosen K M
  obtain ⟨p,sz,-⟩ := okay (w.fits hi)
  have pi : 0 < i := by omega
  have cs : K = 1*cost i (groups K i)+rest K i := by simpa using sz
  have sum := sum_six pi cs
  simp only [one_mul] at sum
  unfold deficit at sel
  have result : 6*K-best K M = score (groups K i) i+rest K i := by omega
  refine ⟨⟨i,groups K i,rest K i,lo,hi,p,rfl,sz,result⟩,?_,?_⟩
  · rw [result]
    simpa using repeated pi p (by decide : 0 < 1) cs
  intro l g c t pl pg pc s
  have po := optimal (δ := c*loss l g+5*t) w ⟨l,g,c,t,pl,pg,pc,s,rfl⟩
  have ps := sum_six pl s
  omega

end Joined

/-!
Find the band and bound the residual by two short exact integer inequalities.
-/
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {L b M K a r δ : ℕ}

theorem find_band (hk : 216000 ≤ K) : ∃ M, Band K M := by
  let P := fun i => threshold i ≤ K
  have small : P 7 := by simpa [P,threshold,H] using hk
  have bound : 7 ≤ K := by omega
  let t := Nat.findGreatest P K
  refine ⟨t,Nat.le_findGreatest bound small,Nat.findGreatest_spec bound small,?_⟩
  by_contra! h
  have e : t+1 ≤ K := by
    apply le_trans _ h
    unfold threshold
    exact (show t+1 ≤ (t+1+8)^3 by nlinarith [Nat.zero_le (t^3)]).trans
      (Nat.le_mul_of_pos_left _ (H_pos _))
  have nope : t+1 ≤ t := Nat.le_findGreatest e (show P (t+1) from h)
  omega

theorem unique_band {j : ℕ} (u : Band K M) (v : Band K j) : M = j := by
  rcases lt_trichotomy M j with h|h|h
  · exact False.elim ((threshold_mono (show M+1 ≤ j from h)).not_gt (v.room.trans_lt u.next))
  · exact h
  exact False.elim ((threshold_mono (show j+1 ≤ M from h)).not_gt (u.room.trans_lt v.next))

theorem shortfall (w : Band K M) :
    18*K < (M+10)*best K M ∧ (M+5)*best K M < 18*K := by
  constructor
  · obtain ⟨i,lo,hi,sel⟩ := chosen K M
    have s := (okay (w.fits hi)).2.1
    have p : K = 1*cost i (groups K i)+rest K i := by simpa using s
    have g := lower_loss (by decide : 0 < 1) p
    rw [one_mul] at g
    rw [sel,deficit]
    have q : 0 < i := by omega
    have a := H_pos i
    exact (Nat.lt_add_of_pos_right (by positivity)).trans_le (g.trans
      (Nat.mul_le_mul_right _ (by omega)))
  have f := w.fits (by omega : M ≤ M+4)
  have top := (Nat.mul_le_mul_left (M+6) (optimal w
    (try_level (by have := w.large; omega) f))).trans_lt (upper_loss f)
  have room := w.room
  unfold threshold at room
  nlinarith only [Nat.mul_lt_mul_of_pos_left top (by omega : 0 < M+5),room,
    Nat.zero_le (H M),Nat.zero_le (H M*M),Nat.zero_le (H M*M^2),Nat.zero_le (H M*M^3)]

end Joined
