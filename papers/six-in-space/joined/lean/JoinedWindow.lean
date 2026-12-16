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

theorem rise_fit (pl : 0 < L) (room : threshold L ≤ 4*K) : Fits K (L+1) := by
  unfold Fits
  unfold cost
  unfold threshold at room
  rw [H_step pl]
  nlinarith only [room,Nat.zero_le (H L),Nat.zero_le (H L*L),Nat.zero_le (H L*L^2),
    Nat.zero_le (H L*L^3)]

private theorem rise_arithmetic {h d e : ℕ} (size : 3*h*(L+5)^3 ≤ 4*K)
    (low : 6*K+2*h*L*(L+5) ≤ (L+6)*d)
    (high : (L+7)*e < 6*K+2*h*(L+1)*(3*(L+1)+16)) : e < d := by
  by_contra! ge
  nlinarith only [Nat.mul_lt_mul_of_pos_right high (by omega : 0 < L+6),
    Nat.mul_le_mul_right (L+7) low,Nat.mul_le_mul_left ((L+6)*(L+7)) ge,size,
    Nat.zero_le h,Nat.zero_le (h*L),Nat.zero_le (h*L^2),Nat.zero_le (h*L^3)]

theorem rise (pl : 0 < L) (room : threshold L ≤ 4*K) (ha : 0 < a)
    (sz : K = a*cost L b+r) : deficit K (L+1) < a*loss L b + r := by
  have u := upper_loss (by omega : 0 < L+1) (rise_fit pl room)
  rw [H_step pl,show L+1+6 = L+7 by omega] at u
  exact rise_arithmetic room (lower_loss ha sz) u


private theorem fall_arithmetic {j h d e : ℕ} (size : 8*K < 3*h*(j+4)^3)
    (low : 6*K+2*(2*(2*h))*(j+2)*(j+2+5) ≤ (j+2+6)*d)
    (high : (j+6)*e < 6*K+h*j*(3*j+16)) : e < d := by
  by_contra! ge
  nlinarith only [Nat.mul_lt_mul_of_pos_right high (by omega : 0 < j+8),
    Nat.mul_le_mul_right (j+6) low,Nat.mul_le_mul_left ((j+6)*(j+8)) ge,size,
    Nat.zero_le h,Nat.zero_le (h*j),Nat.zero_le (h*j^2),Nat.zero_le (h*j^3)]

theorem fall_room {j : ℕ} (above : M+2 ≤ j) (endBand : 4*K < threshold (M+1)) :
    8*K < 3*H j*(j+4)^3 := by
  have hm := H_mono above
  rw [H_step (by omega : 0 < M+1)] at hm
  rw [show 8*K = 2*(4*K) by ring]
  apply lt_of_lt_of_le (Nat.mul_lt_mul_of_pos_left endBand (by decide : 0 < 2))
  unfold threshold
  rw [← mul_assoc,show 2*(3*H (M+1)) = 3*(2*H (M+1)) by ring]
  exact Nat.mul_le_mul (Nat.mul_le_mul_left _ hm) (Nat.pow_le_pow_left (by omega) _)

theorem fall {j : ℕ} (above : M+2 ≤ j) (endBand : 4*K < threshold (M+1))
    (p : 2 ≤ b) (ha : 0 < a) (sz : K = a*cost (j+2) b+r) :
    deficit K j < a*loss (j+2) b+r := by
  have low := lower_loss ha sz
  rw [H_step (by omega : 0 < j+1),H_step (by omega : 0 < j)] at low
  exact fall_arithmetic (fall_room above endBand) low
    (upper_loss (by omega) (smaller_level (by omega : j ≤ j+2) p ha sz))

end Joined

/-!
Three levels suffice for every depth from 1536. Each candidate fits.
-/
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {L b M K a r δ : ℕ}

structure Band (K M : ℕ) : Prop where
  large : 3 ≤ M
  room : threshold M ≤ 4*K
  next : 4*K < threshold (M+1)

theorem third_fit (w : Band K M) : Fits K (M+3) := by
  have big := w.large
  have t := w.room
  unfold threshold at t
  unfold Fits cost
  rw [H_step (by omega : 0 < M+2),H_step (by omega : 0 < M+1),H_step (by omega : 0 < M)]
  nlinarith only [t,Nat.zero_le (H M),Nat.mul_le_mul_right (H M) big,
    Nat.mul_le_mul_right (H M*M) big,Nat.mul_le_mul_right (H M*M^2) big]

theorem Band.fits (w : Band K M) (u : L ≤ M+3) : Fits K L :=
  (cost_mono u le_rfl).trans (third_fit w)

def best (K M : ℕ) := min (deficit K (M+1)) (min (deficit K (M+2)) (deficit K (M+3)))

theorem chosen (K M : ℕ) : ∃ L, M < L ∧ L ≤ M+3 ∧ best K M = deficit K L := by
  unfold best
  rcases le_total (deficit K (M+1)) (min (deficit K (M+2)) (deficit K (M+3))) with h|h
  · exact ⟨M+1,by omega,by omega,by omega⟩
  rcases le_total (deficit K (M+2)) (deficit K (M+3)) with h'|h'
  · exact ⟨M+2,by omega,by omega,by omega⟩
  exact ⟨M+3,by omega,by omega,by omega⟩

theorem compare_in (lo : M < L) (hi : L ≤ M+3) : best K M ≤ deficit K L := by
  have t : L = M+1 ∨ L = M+2 ∨ L = M+3 := by omega
  unfold best
  rcases t with rfl|rfl|rfl <;> omega

def attempt (K δ : ℕ) : Prop :=
  ∃ L b a r : ℕ, 0 < L ∧ 2 ≤ b ∧ 0 < a ∧ K = a*cost L b+r ∧ δ = a*loss L b+r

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
    by_cases inside : i ≤ M+3
    · exact (compare_in (by omega) inside).trans (consolidate pv pc sz)
    obtain ⟨j,rfl⟩ := Nat.exists_eq_add_of_le' (show 2 ≤ i by omega)
    have improve := fall (by omega) w.next pv pc sz
    have f := smaller_level (by omega : j ≤ j+2) pv pc sz
    exact (prev _ improve (try_level (by omega) f)).trans improve.le

theorem sum_six (l : 0 < L) (sz : K = a*cost L b+r) :
    a*score b L+3*r + 3*(a*loss L b+r) = 6*K := by
  nlinarith only [sz,congrArg (fun y => a*y) (balance l b)]

theorem three_levels (w : Band K M) :
    (∃ L b r : ℕ, M < L ∧ L ≤ M+3 ∧ 2 ≤ b ∧ b = groups K L ∧
      K = cost L b+r ∧ 6*K-3*best K M = score b L+3*r) ∧
    6*K-3*best K M ≤ needed (K-1) ∧
    ∀ l g c t : ℕ, 0 < l → 2 ≤ g → 0 < c → K = c*cost l g+t →
      c*score g l+3*t ≤ 6*K-3*best K M := by
  obtain ⟨i,lo,hi,sel⟩ := chosen K M
  obtain ⟨p,sz,-⟩ := okay (w.fits hi)
  have pi : 0 < i := by omega
  have cs : K = 1*cost i (groups K i)+rest K i := by simpa using sz
  have sum := sum_six pi cs
  simp only [one_mul] at sum
  unfold deficit at sel
  have result : 6*K-3*best K M = score (groups K i) i+3*rest K i := by omega
  refine ⟨⟨i,groups K i,rest K i,lo,hi,p,rfl,sz,result⟩,?_,?_⟩
  · rw [result]
    simpa using repeated pi p (by decide : 0 < 1) cs
  intro l g c t pl pg pc s
  have po := optimal (δ := c*loss l g+t) w ⟨l,g,c,t,pl,pg,pc,s,rfl⟩
  have ps := sum_six pl s
  omega

end Joined

/-!
Locate the unique band. Here short is the actual shortfall of the
best score, three times the quantity minimized by the three-level rule.
-/
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {L b M K a r δ : ℕ}


theorem find_band (hk : 1536 ≤ K) : ∃ M, Band K M := by
  let P := fun i => threshold i ≤ 4*K
  have small : P 3 := by norm_num [P,threshold,H]; omega
  have bound : 3 ≤ 4*K := by omega
  let t := Nat.findGreatest P (4*K)
  refine ⟨t,Nat.le_findGreatest bound small,Nat.findGreatest_spec bound small,?_⟩
  by_contra! h
  have e : t+1 ≤ 4*K := by
    apply le_trans _ h
    unfold threshold
    exact (show t+1 ≤ (t+1+5)^3 by nlinarith [Nat.zero_le (t^3)]).trans
      (Nat.le_mul_of_pos_left _ (Nat.mul_pos (by decide) (H_pos _)))
  have nope : t+1 ≤ t := Nat.le_findGreatest e (show P (t+1) from h)
  omega

theorem unique_band {j : ℕ} (u : Band K M) (v : Band K j) : M = j := by
  rcases lt_trichotomy M j with h|h|h
  · exact False.elim ((threshold_mono (show M+1 ≤ j from h)).not_gt (v.room.trans_lt u.next))
  · exact h
  exact False.elim ((threshold_mono (show j+1 ≤ M from h)).not_gt (u.room.trans_lt v.next))

def short (K M : ℕ) := 3*best K M

theorem shortfall (w : Band K M) :
    18*K < (M+9)*short K M ∧ (M+5)*short K M < 18*K := by
  unfold short
  constructor
  · obtain ⟨i,lo,hi,sel⟩ := chosen K M
    have s := (okay (w.fits hi)).2.1
    have p : K = 1*cost i (groups K i)+rest K i := by simpa using s
    have g := lower_loss (by decide : 0 < 1) p
    rw [one_mul] at g
    change _ ≤ (i+6)*deficit K i at g
    rw [sel]
    have q : 0 < i := by omega
    have a := H_pos i
    have po : 0 < 2*H i*i*(i+5) := by positivity
    nlinarith only [g,po,Nat.mul_le_mul_right (deficit K i) hi]
  have f := w.fits (by omega : M ≤ M+3)
  have pl : 0 < M := by have := w.large; omega
  have top := (Nat.mul_le_mul_left (M+6) (optimal w
    (try_level pl f))).trans_lt (upper_loss pl f)
  have room := w.room
  unfold threshold at room
  nlinarith only [Nat.mul_lt_mul_of_pos_left top (by omega : 0 < M+5),room,
    Nat.zero_le (H M),Nat.zero_le (H M*M),Nat.zero_le (H M*M^2),Nat.zero_le (H M*M^3)]

end Joined
