import BatchCompare

/-!
At a fixed level at least four, adding a whole group wins more
than any bonus it can displace. The original three levels suffice.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Batch
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {K L b r a M : ℕ}

def attemptAt (K L : ℕ) := value L (groups K L) 1 (rest K L)
def top (K M : ℕ) := max (attemptAt K (M+1)) (max (attemptAt K (M+2)) (attemptAt K (M+3)))

theorem wider (big : 4 ≤ L) (p : 2 ≤ b) (sz : K = cost L b+r) :
    value L b 1 r ≤ attemptAt K L := by
  have fits : Fits K L := (cost_mono le_rfl p).trans (by omega)
  obtain ⟨_,v,_⟩ := okay fits
  have g := (fit_iff (by omega : 0 < b)).mp (show cost L b ≤ K by omega)
  have m : rest K L ≤ r := by
    have le := cost_mono (le_refl L) g
    omega
  have u := (gain_mono (enough L) m).2
  have pos : 0 < L := by omega
  unfold attemptAt
  rw [equation pos (show K = 1*cost L b+r by simpa using sz),
    equation pos (show K = 1*cost L (groups K L)+rest K L by simpa using v)]
  have h := Nat.mul_le_mul_right (H L) (Nat.mul_le_mul_left (groups K L-b)
    (show L+6 ≤ 3*L by omega))
  unfold cost at v sz
  obtain ⟨i,eq⟩ := Nat.exists_eq_add_of_le g
  rw [eq,Nat.add_sub_cancel_left] at h
  rw [eq] at v ⊢
  nlinarith only [h,u,sz,v]

theorem many (big : 4 ≤ L) (p : 2 ≤ b) (ha : 0 < a) (sz : K = a*cost L b+r) :
    value L b a r ≤ attemptAt K L := by
  obtain ⟨c,rfl⟩ := Nat.exists_eq_succ_of_ne_zero ha.ne'
  let rem := r+c*H L*(2*L+10)
  have eq : K = cost L ((c+1)*b)+rem := by
    rw [sz,Nat.succ_eq_add_one]; unfold cost rem; ring
  have n : 2 ≤ (c+1)*b := by nlinarith
  apply le_trans _ (wider big n eq)
  have m := (gain_mono (enough L) (show r ≤ rem from Nat.le_add_right _ _)).1
  have l : 0 < L := by omega
  rw [equation l sz,equation l (show K = 1*cost L ((c+1)*b)+rem by simpa using eq)]
  simp only [Nat.succ_eq_add_one, mul_one]
  nlinarith only [m]

theorem pick (K M : ℕ) :
    ∃ L, M < L ∧ L ≤ M+3 ∧ top K M = attemptAt K L := by
  unfold top
  rcases le_total (attemptAt K (M+1)) (max (attemptAt K (M+2)) (attemptAt K (M+3))) with h|h
  · rcases le_total (attemptAt K (M+2)) (attemptAt K (M+3)) with j|j
    · exact ⟨M+3,by omega,by omega,by omega⟩
    exact ⟨M+2,by omega,by omega,by omega⟩
  exact ⟨M+1,by omega,by omega,by omega⟩

theorem within (a : M < L) (u : L ≤ M+3) : attemptAt K L ≤ top K M := by
  have e : L = M+1 ∨ L = M+2 ∨ L = M+3 := by omega
  unfold top
  rcases e with rfl|rfl|rfl <;> omega

theorem keeps (w : Band K M) : 6*K ≤ top K M + 3*best K M := by
  obtain ⟨i,l,h,k⟩ := chosen K M
  obtain ⟨_,sz,_⟩ := okay (w.fits h)
  have id := sum_six (by omega : 0 < i)
    (show K = 1*cost i (groups K i)+rest K i by simpa using sz)
  have v := within (K:=K) l h
  unfold attemptAt value at v
  rw [k,deficit]
  omega

theorem optimal (w : Band K M) (l : 0 < L) (p : 2 ≤ b) (ha : 0 < a)
    (sz : K = a*cost L b+r) : value L b a r ≤ top K M := by
  by_cases f : M < L ∧ L ≤ M+3
  · exact (many (by have := w.large; omega) p ha sz).trans (within f.1 f.2)
  have u := outside_window w l p ha sz (by omega)
  have v := keeps w
  omega

theorem three (w : Band K M) :
    top K M ≤ needed (K-1) ∧
    ∀ L b a r, 0 < L → 2 ≤ b → 0 < a → K = a*cost L b+r → value L b a r ≤ top K M := by
  constructor
  · obtain ⟨i,l,h,k⟩ := pick K M
    obtain ⟨p,z,_⟩ := okay (w.fits h)
    rw [k]
    exact improved (by omega) p (by decide : 0 < 1) (by simpa using z :
      K = 1*cost i (groups K i) + rest K i)
  exact fun _ _ _ _ => optimal w

end Joined.Batch
