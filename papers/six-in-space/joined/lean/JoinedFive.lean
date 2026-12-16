import JoinedRate

/-!
The first gain over five and the last intervening gap. All lower bounds concern ordinary sets of points. A negative test is about this family alone.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {L b M K a r δ : ℕ}

def exceeds (K : ℕ) : Prop :=
  ∃ L b a r : ℕ, 0 < L ∧ 2 ≤ b ∧ 0 < a ∧ K = a*cost L b+r ∧ 5*K < a*Joined.score b L+r

theorem exceeds_real (t : exceeds K) : 5*K < needed (K-1) := by
  obtain ⟨l,g,c,u,m,p,q,s,gain⟩ := t
  exact gain.trans_le (repeated m p q s)

theorem gain_test (pl : 0 < L) : 5*cost L b < Joined.score b L ↔ 12*b+4*L+20 < L*b := by
  have eq := balance pl b
  unfold cost loss at *
  have e : 5*(H L*((L+6)*b+2*L+10)) < Joined.score b L ↔
      H L*(12*b+4*L+20) < H L*(L*b) := by
    constructor <;> intro a <;> nlinarith only [eq,a]
  exact e.trans (Nat.mul_lt_mul_left (H_pos L))

theorem first_gain (p : exceeds K) : 5828608 ≤ K := by
  obtain ⟨l,g,c,u,m,hg,hc,s,gain⟩ := p
  have room : cost l g ≤ K := by
    rw [s]
    exact (Nat.le_mul_of_pos_left _ hc).trans (Nat.le_add_right _ _)
  have q : 5*cost l g < Joined.score g l := by
    by_contra! bad
    nlinarith only [gain,s,Nat.mul_le_mul_left c bad,Nat.zero_le u]
  rw [gain_test m] at q
  have ll : 13 ≤ l := by by_contra! h; nlinarith
  have gg : 5 ≤ g := by by_contra! h; nlinarith
  by_cases high : 17 ≤ l
  · exact (show 5828608 ≤ cost 17 5 by norm_num [cost,H]).trans ((cost_mono high gg).trans room)
  interval_cases l <;> norm_num [cost,H] at q room <;> omega

theorem first_five : exceeds 5828608 := by
  refine ⟨13,73,1,0,by decide,by decide,by decide,?_,?_⟩
  · norm_num [cost,H]
  have h := (gain_test (b := 73) (by decide : 0 < 13)).mpr (by decide)
  norm_num [cost,H] at h ⊢
  exact h

theorem five_by_level (f : Fits K L) (l : 0 < L) (m : deficit K L < K) : exceeds K := by
  obtain ⟨q,sz,-⟩ := okay f
  have p : K = 1*cost L (groups K L)+rest K L := by simpa using sz
  have h := sum_six l p
  refine ⟨L,groups K L,1,rest K L,l,q,by decide,p,?_⟩
  unfold deficit at m
  omega

theorem from_here (hk : 11587584 ≤ K) : exceeds K := by
  have f : Fits K 13 := by norm_num [Fits,cost,H]; omega
  by_cases top : 11665408 ≤ K
  · apply five_by_level f (by decide)
    obtain ⟨q,sz,rem⟩ := okay f
    have v : 148 ≤ groups K 13 :=
      (fit_iff (by decide : 0 < 148)).mp (by norm_num [cost,H]; exact top)
    unfold deficit
    norm_num [loss,cost,H] at sz rem ⊢
    omega
  by_cases mid : 11664384 ≤ K
  · have f' : Fits K 14 := by norm_num [Fits,cost,H]; omega
    apply five_by_level f' (by decide)
    norm_num [deficit,loss,rest,cost,groups,H]
    omega
  apply five_by_level f (by decide)
  norm_num [deficit,loss,rest,cost,groups,H]
  omega

theorem best_test (w : Band K M) : exceeds K ↔ best K M < K := by
  constructor
  · rintro ⟨l,g,c,u,m,p,q,s,gain⟩
    have h := optimal (δ := c*loss l g+5*u) w ⟨l,g,c,u,m,p,q,s,rfl⟩
    have e := sum_six m s
    omega
  intro h
  obtain ⟨i,lo,hi,sel⟩ := chosen K M
  exact five_by_level (w.fits hi) (by omega) (by omega)

theorem tie_after : 6*5829632 - best 5829632 10 = 5*5829632 ∧ ¬exceeds 5829632 := by
  have w : Band 5829632 10 := ⟨by decide,by decide,by decide⟩
  rw [best_test w]
  decide

theorem last_gap : 6*11587583-best 11587583 11 + 8188 = 5*11587583 ∧ ¬exceeds 11587583 := by
  have w : Band 11587583 11 := ⟨by decide,by decide,by decide⟩
  rw [best_test w]
  decide

theorem always_beats : (∀ t, K ≤ t → exceeds t) ↔ 11587584 ≤ K := by
  constructor
  · intro h
    by_contra! bl
    exact last_gap.2 (h _ (by omega))
  exact fun h t p => from_here (h.trans p)

theorem above_five (hk : 11587584 ≤ K) : 5*K < needed (K-1) :=
  exceeds_real (from_here hk)

def wins (K L : ℕ) : Prop :=
  216000 ≤ K ∧ K < 524288 ∧ 8 ≤ L ∧ L ≤ 11 ∧
    (L = 8 ∨ deficit K L < deficit K 8) ∧ (L = 9 ∨ deficit K L < deficit K 9) ∧
    (L = 10 ∨ deficit K L < deficit K 10) ∧ (L = 11 ∨ deficit K L < deficit K 11)

theorem all_offsets : wins 226000 8 ∧ wins 326000 9 ∧ wins 483000 10 ∧ wins 521000 11 := by
  unfold wins
  decide

end Joined
