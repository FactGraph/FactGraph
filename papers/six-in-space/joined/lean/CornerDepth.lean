import CornerCount

/-!
Spend the reserve from large levels to small ones. At each level
we may repeat the same count on successively smaller intervals.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {b j K u m k Z r : ℕ}

theorem descend (small : m ≤ j) (scale : 2^j ≤ u) (start : Possible k Z (phase u j))
    (pos : 0 < K) (size : K + bump m = k+2*phase u j + bump j + r)
    (exactLow : m = 0 ∨ r = 0) :
    3*K+3*(Z+credit j+bonus j r) ≤ needed (K-1) + 3*credit m := by
  induction j generalizing k Z r with
  | zero =>
    have e : m = 0 := by omega
    subst m
    have p := start.finish (r:=r) pos (by omega)
    rw [bonus]
    omega
  | succ j ih =>
    rcases eq_or_lt_of_le small with eq|lt
    · subst m
      have eqr : r = 0 := by omega
      rw [eqr,bonus_empty]
      have p := start.finish (r:=0) pos (by omega)
      omega
    let t := r / pairK (j+1)
    let s := r % pairK (j+1)
    have div : t * pairK (j+1) + s = r := Nat.div_add_mod' r _
    have cap : 2^j ≤ u := by rw [pow_succ] at scale; omega
    have ok : m = 0 ∨ s = 0 := exactLow.imp_right (by rintro rfl; simp [s])
    have sz : K+bump m = k+pairK (j+1)+t*pairK (j+1)+2*phase u j + bump j+s := by
      rw [gap,bump_next] at size
      have pk : pairK (j+1) = 12*2^(j+1)+2*Nested.weight (j+1) := rfl
      omega
    have p := ih (Nat.le_of_lt_succ lt) cap (group_step start scale t) sz ok
    rw [bonus,credit_next]
    change 3*K+3*(Z+(credit j+pairZ (j+1))+(t*pairZ (j+1)+bonus j s)) ≤ _
    omega

theorem start_phase (j : ℕ) : reserve (j+1) = phase (2^j) j := by
  have h := twice_mass (j+1)
  rw [pow_succ] at h
  rw [reserve,phase,show j+1-1=j by omega]
  nlinarith

def startCost (j b : ℕ) := cost (j+1) b + bump j

theorem general (hb : 2 ≤ b) (small : m ≤ j) (pos : 0 < K)
    (size : K+bump m = startCost j b+r) (exactLow : m = 0 ∨ r = 0) :
    3*K+3*(b*mass (j+1)+credit j+bonus j r) ≤ needed (K-1) + 3*credit m := by
  have a := main_groups hb j
  rw [start_phase] at a
  unfold startCost at size
  rw [← cost_eq (by omega),depth,start_phase] at size
  exact descend small le_rfl a pos size exactLow

theorem priced (hb : 2 ≤ b) (pos : 0 < K) (size : K = startCost j b+r) :
    3*K+3*(b*mass (j+1)+credit j+bonus j r) ≤ needed (K-1) := by
  simpa [credit] using general hb (Nat.zero_le j) pos (r:=r) (by simpa [bump] using size)
    (.inl rfl)

end Joined.Corner
