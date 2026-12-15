import Neighbours

/-!
Deleting a vertex loses precisely its private rows. All the other
vertices and all the remaining crossing constraints keep their counts.
-/

open Finset
open scoped Classical
noncomputable section
namespace ThreeD
open Exchanges Tolerance Hemisphere
variable {m n k b : ℕ}


def drop (A : Fin (m+1) → Row n) (i : Fin (m+1)) (j : Fin m) := A (i.succAbove j)

theorem Good.drop {A : Fin (m+1) → Row n} (h : Good k A) (i : Fin (m+1)) :
    Good k (ThreeD.drop A i) := by
  have mon := (Fin.succAboveOrderEmb i).strictMono
  exact ⟨fun _ => h.tight _,fun _ _ _ _ ij jl lr =>
    h.cross _ _ _ _ (mon ij) (mon jl) (mon lr)⟩

theorem lost (A : Fin (m+1) → Row n) (i : Fin (m+1)) :
    (active A).card = (active (drop A i)).card + (only A i).card := by
  have sub : only A i ⊆ active A := by
    intro e he
    exact mem_active.mpr ⟨i,only_subset A i he⟩
  have eq : active A \ only A i = active (drop A i) := by
    ext e
    rw [mem_sdiff,mem_active,mem_only,mem_active]
    constructor
    · rintro ⟨⟨j,hj⟩,no⟩
      by_cases ne : j ≠ i
      · obtain ⟨l,rfl⟩ := Fin.exists_succAbove_eq ne
        exact ⟨l,hj⟩
      have missing : ∃ l, l ≠ i ∧ e ∈ A l := by
        by_contra! none
        exact no ⟨by simpa [not_ne_iff.mp ne] using hj,none⟩
      obtain ⟨l,nl,hl⟩ := missing
      obtain ⟨r,rfl⟩ := Fin.exists_succAbove_eq nl
      exact ⟨r,hl⟩
    rintro ⟨j,hj⟩
    exact ⟨⟨_,hj⟩,fun s => s.2 _ (Fin.succAbove_ne _ _) hj⟩
  exact (by rw [← eq]; exact (card_sdiff_add_card_eq_card sub).symm)

def loss (k m : ℕ) := ∑ t ∈ Ico 12 m, (2*k)/t

def Base (k : ℕ) : Prop :=
  ∀ {m n : ℕ} {A : Fin m → Row n}, m ≤ 12 → Good k A → (active A).card ≤ 4*k

theorem peel (base : Base k) {A : Fin m → Row n} (h : Good k A) :
    (active A).card ≤ 4*k + loss k m := by
  induction m with
  | zero => exact (base (by decide) h).trans (Nat.le_add_right _ _)
  | succ m ih =>
    by_cases small : m+1 ≤ 12
    · exact (base small h).trans (Nat.le_add_right _ _)
    obtain ⟨i,hi⟩ := cheap (by omega) h
    rw [Nat.add_sub_cancel] at hi
    have pay := (Nat.le_div_iff_mul_le (by omega : 0 < m)).mpr (by rwa [mul_comm] :
      (only A i).card * m ≤ 2*k)
    have step : loss k (m+1) = loss k m + 2*k/m := by
      unfold loss
      rw [sum_Ico_succ_top (by omega)]
    rw [lost A i,step,← add_assoc]
    exact Nat.add_le_add (ih (h.drop i)) pay

theorem grow (k : ℕ) {m p : ℕ} (le : m ≤ p) :
    loss k m ≤ loss k p := by
  exact sum_le_sum_of_subset (Ico_subset_Ico_right le)

end ThreeD
