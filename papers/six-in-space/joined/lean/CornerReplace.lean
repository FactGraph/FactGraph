import CornerTail

/-!
A pair at level i ≥ L can be traded for more original groups at L.
The exchange compares scores allowing four cuts per spare unit.
It makes sense for i up to L+4 and does not assert that every
numerical score is a construction.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Corner
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

namespace Gap

def h (L : ℕ) := 2^(L-1)

theorem small (t : List ℕ) (cost : bill t ≤ 4800511) : ∀ i ∈ t, i ≤ 17 := by
  induction t with
  | nil => simp
  | cons i t ih =>
    have total : bill t ≤ bill (i::t) := by
      cases i with
      | zero => exact le_rfl
      | succ i => rw [bill]; omega
    rw [List.forall_mem_cons]
    refine ⟨?_,ih (total.trans cost)⟩
    cases i with
    | zero => decide
    | succ i =>
      by_contra! big
      have q : 32*2^18 ≤ (i+1+14)*2^(i+1) :=
        Nat.mul_le_mul (by omega) (Nat.pow_le_pow_right (by decide) big)
      rw [bill] at cost
      norm_num at q
      omega

theorem replace (L : ℕ) (lo : 13 ≤ L) (t : List ℕ) (hi : ∀ i ∈ t, i ≤ 17)
    (d e : ℕ) (cap : e ≤ (L+1)*h L) (sm : e ≤ d) :
    ∃ (a s : ℕ) (u : List ℕ), (∀ i ∈ u, i < L) ∧
      (L+6)*h L*a + bill u + s = bill t ∧
      3*reward t ≤ 3*(L*h L*a + reward u)+s ∧ debt e u ≤ debt d t := by
  induction t generalizing d e with
  | nil => exact ⟨0,0,[],by simp [bill,reward,debt,sm]⟩
  | cons i t ih =>
    rw [List.forall_mem_cons] at hi
    cases i with
    | zero => exact ih hi.2 d e cap sm
    | succ i =>
      let w := (i+3)*2^i
      let f := max (d-w) w
      by_cases b : i+1 < L
      · have ok : w ≤ (L+1)*h L :=
          Nat.mul_le_mul (by omega) (Nat.pow_le_pow_right (by decide) (by omega))
        obtain ⟨a,s,u,hu,ec,er,ed⟩ := ih hi.2 f (max (e-w) w) (by omega)
          (by unfold f; omega)
        refine ⟨a,s,(i+1)::u, List.forall_mem_cons.mpr ⟨b,hu⟩,?_,?_,ed⟩
        · rw [bill,bill]; omega
        · rw [reward,reward]; omega
      have g : (L+1)*h L ≤ w :=
        Nat.mul_le_mul (by omega) (Nat.pow_le_pow_right (by decide) (by omega))
      obtain ⟨a,s,u,hu,ec,er,ed⟩ := ih hi.2 f e cap (by unfold f; omega)
      let z := 2^(i+1-(L-1))
      have power : h L*z = 2^(i+1) := by
        unfold h z
        rw [← pow_add,show L-1+(i+1-(L-1)) = i+1 by omega]
      let pay := (i+1-L+8)*2^(i+1)
      have hc : (L+6)*h L*z + pay = (i+1+14)*2^(i+1) := by
        rw [Nat.mul_assoc,power]
        unfold pay
        rw [← Nat.add_mul,show L+6+(i+1-L+8)=i+1+14 by omega]
      have hr : 3*((i+1)*2^(i+1)) ≤ 3*(L*h L*z)+pay := by
        rw [Nat.mul_assoc L,power]
        unfold pay
        rw [← Nat.mul_assoc,← Nat.mul_assoc,← Nat.add_mul]
        exact Nat.mul_le_mul_right _ (by omega)
      refine ⟨a+z,s+pay,u,hu,?_,?_,ed⟩
      · rw [bill,Nat.mul_add _ a]; omega
      · rw [reward,Nat.mul_add _ a]; omega

end Gap

end Joined.Corner
