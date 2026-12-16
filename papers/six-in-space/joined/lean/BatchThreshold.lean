import BatchWindow

/-!
Where the new scores first exceed five times the depth, and where
they stay above it. The negative answers are about these scores only.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Batch
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {K M L b a r : ℕ}

def winsFive (K : ℕ) : Prop :=
  ∃ L b a r : ℕ, 0 < L ∧ 2 ≤ b ∧ 0 < a ∧ K = a*cost L b+r ∧ 5*K < value L b a r

theorem first_gain (p : winsFive K) : 5828608 ≤ K := by
  obtain ⟨l,g,c,u,m,hg,hc,s,win⟩ := p
  have x : 5*cost l g < Joined.score g l := by
    by_contra! bad
    unfold value at win
    nlinarith only [win,s,Nat.mul_le_mul_left c bad,gain_le (enough l) u,Nat.zero_le u]
  have a : Joined.exceeds (cost l g) :=
    ⟨l,g,1,0,m,hg,by decide,by simp,by simpa using x⟩
  apply (Joined.first_gain a).trans
  rw [s]
  exact (Nat.le_mul_of_pos_left _ hc).trans (Nat.le_add_right _ _)

theorem first_five : winsFive 5828608 := by
  obtain ⟨l,g,c,u,m,hg,hc,s,win⟩ := Joined.first_five
  exact ⟨l,g,c,u,m,hg,hc,s,win.trans_le (Nat.le_add_right _ _)⟩

theorem criterion (w : Band K M) : winsFive K ↔ 5*K < top K M := by
  constructor
  · rintro ⟨l,g,c,u,m,hg,hc,s,win⟩
    exact win.trans_le (optimal w m hg hc s)
  intro h
  obtain ⟨i,l,v,u⟩ := pick K M
  obtain ⟨hb,sz,_⟩ := okay (w.fits v)
  rw [u] at h
  exact ⟨i,groups K i,1,rest K i,by omega,hb,by decide,by simpa using sz,h⟩

def trial (K L : ℕ) := 3*K+3*(groups K L)*H L*L+gain (cap L) (rest K L)

theorem calc_attempt (w : Band K M) (l : M < L) (j : L ≤ M+3) :
    attemptAt K L = trial K L := by
  obtain ⟨_,sz,_⟩ := okay (w.fits j)
  unfold attemptAt trial
  rw [equation (by omega) (show K = 1*cost L (groups K L)+rest K L by simpa using sz)]

theorem three_values (w : Band K M) :
    top K M = max (trial K (M+1)) (max (trial K (M+2)) (trial K (M+3))) := by
  unfold top
  rw [calc_attempt w (by omega : M < M+1) (by omega),
    calc_attempt w (by omega : M < M+2) (by omega),
    calc_attempt w (by omega : M < M+3) (by omega)]

theorem opening_run (lo : 5828608 ≤ K) (hi : K < 5832702) : winsFive K := by
  let r := K-5828608
  have s : K = 1*cost 13 73+r := by unfold r; norm_num [cost,H]; omega
  refine ⟨13,73,1,r,by decide,by decide,by decide,s,?_⟩
  rw [equation (by decide) s]
  norm_num [cap,H,gain,r]
  omega

theorem tie_after : top 5832702 11 = 5*5832702 ∧ ¬ winsFive 5832702 := by
  have w : Band 5832702 11 := ⟨by decide,by decide,by decide⟩
  rw [criterion w,three_values w]
  decide

theorem last_gap : top 7307263 11+19 = 5*7307263 ∧ ¬ winsFive 7307263 := by
  have w : Band 7307263 11 := ⟨by decide,by decide,by decide⟩
  rw [criterion w,three_values w]
  decide

theorem from_here (hk : 7307264 ≤ K) : winsFive K := by
  let b := (K-147456)/77824
  let r := (K-147456)%77824
  have p : 92 ≤ b := by unfold b; omega
  have room : r < 77824 := by unfold r; omega
  have sz : K = 77824*b+147456+r := by unfold b r; omega
  have small : r ≤ gain 8193 r+20 := by unfold gain; omega
  have s : K = 1*cost 13 b+r := by norm_num [cost,H]; omega
  refine ⟨13,b,1,r,by decide,by omega,by decide,s,?_⟩
  rw [equation (by decide) s]
  norm_num [cap,H]
  omega

theorem always_beats : (∀ t, K ≤ t → winsFive t) ↔ 7307264 ≤ K := by
  constructor
  · intro h
    by_contra! bad
    exact last_gap.2 (h _ (by omega))
  exact fun hk _ ht => from_here (hk.trans ht)

theorem above_five (hk : 7307264 ≤ K) : 5*K < needed (K-1) := by
  obtain ⟨l,b,c,t,m,p,q,s,h⟩ := from_here hk
  exact h.trans_le (improved m p q s)

end Joined.Batch
