import SmallCovers
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
Missing exchanges in a system of intersecting pairs.
The two sides of pair i are E i and B i. The former need only have size at most n.
-/

open Finset
open scoped Classical

noncomputable section
namespace Exchanges

variable {α ι : Type} [DecidableEq α] [Fintype ι] {n b : ℕ}

structure Family (α ι : Type) [DecidableEq α] (n b : ℕ) where
  E : ι → Finset α
  B : ι → Finset α
  small : ∀ i, (E i).card ≤ n
  size : ∀ i, (B i).card = b
  apart : ∀ i, Disjoint (E i) (B i)
  meet : ∀ i j, i ≠ j → ¬ Disjoint (E i) (B j)

namespace Family

variable (P : Family α ι n b) {i j : ι}

/-- Union of the short sides. -/
def U := univ.biUnion P.B

/-- The ground set of pair i after restriction to U. -/
def S (i : ι) := (P.E i ∩ P.U) ∪ P.B i

theorem sub_B (i : ι) : P.B i ⊆ P.S i := subset_union_right

theorem inside (i : ι) : P.B i ⊆ P.U :=
  fun _ h => mem_biUnion.mpr ⟨i, mem_univ _, h⟩

theorem outside (i : ι) :
    (P.E i \ P.U).card + (P.S i).card = (P.E i).card + b := by
  have h : Disjoint (P.E i ∩ P.U) (P.B i) := (P.apart i).mono_left inter_subset_left
  rw [S, card_union_of_disjoint h, P.size, ← add_assoc, card_sdiff_add_card_inter]

theorem size_S (i : ι) : b ≤ (P.S i).card ∧ (P.S i).card ≤ n + b := by
  have := P.outside i
  have := P.small i
  have h := card_le_card (P.sub_B i)
  rw [P.size] at h
  omega

theorem cross (h : i ≠ j) : ∃ x ∈ P.B j, x ∈ P.S i ∧ x ∉ P.B i := by
  obtain ⟨x, hx, hy⟩ := not_disjoint_iff.mp (P.meet i j h)
  exact ⟨x, hy, mem_union_left _ (mem_inter.mpr ⟨hx, P.inside j hy⟩),
    disjoint_left.mp (P.apart i) hx⟩

theorem unique : Function.Injective P.B := by
  intro i j he
  by_contra hn
  obtain ⟨x, hx, _, h⟩ := P.cross hn
  exact h (he.symm ▸ hx)

def replaceOne (B : Finset α) (v w : α) := insert w (B.erase v)

def gaps (i : ι) : Finset (α × α) :=
  ((P.B i) ×ˢ (P.S i \ P.B i)).filter fun vw =>
    ¬ ∃ j, P.B j = replaceOne (P.B i) vw.1 vw.2

theorem mem_gaps {v w : α} :
    (v,w) ∈ P.gaps i ↔ v ∈ P.B i ∧ w ∈ P.S i ∧ w ∉ P.B i ∧
      ¬ ∃ j, P.B j = replaceOne (P.B i) v w := by
  simp only [gaps, mem_filter, mem_product, mem_sdiff, and_assoc]

theorem exchange {v w : α} (ht : (v,w) ∉ P.gaps i)
    (hv : v ∈ P.B i) (hw : w ∈ P.S i) (hn : w ∉ P.B i) :
    ∃ j, P.B j = replaceOne (P.B i) v w := by
  by_contra he
  exact ht (P.mem_gaps.mpr ⟨hv, hw, hn, he⟩)

/-- If D contains no short side, a small set outside D meets all short sides.
Use one representative of each intersection with D. -/
theorem blockers (D : Finset α) (hm : ∀ i, ¬ P.B i ⊆ D) :
    ∃ F : Finset α, Disjoint F D ∧ F.card ≤ 2^D.card * (n+b) ∧
      ∀ i, ¬ Disjoint F (P.B i) := by
  have cases (R : Finset α) : ∃ H : Finset α, Disjoint H D ∧ H.card ≤ n+b ∧
      ∀ i, P.B i ∩ D = R → ¬ Disjoint H (P.B i) := by
    by_cases used : ∃ i, P.B i ∩ D = R
    · obtain ⟨i, hi⟩ := used
      refine ⟨P.S i \ D, sdiff_disjoint, (card_le_card sdiff_subset).trans (P.size_S i).2, ?_⟩
      intro j hj
      apply not_disjoint_iff.mpr
      by_cases eq : i = j
      · subst j
        obtain ⟨x, hx, no⟩ := not_subset.mp (hm i)
        exact ⟨x, mem_sdiff.mpr ⟨P.sub_B i hx, no⟩, hx⟩
      obtain ⟨x, hx, h, no⟩ := P.cross eq
      refine ⟨x, mem_sdiff.mpr ⟨h, ?_⟩, hx⟩
      intro hd
      exact no (mem_inter.mp (show x ∈ P.B i ∩ D by
        rw [hi, ← hj]
        exact mem_inter.mpr ⟨hx, hd⟩)).1
    · exact ⟨∅, by simp, by simp, fun i h => absurd ⟨i,h⟩ used⟩
  choose H hH using cases
  refine ⟨D.powerset.biUnion H, ?_, ?_, ?_⟩
  · apply disjoint_left.mpr
    intro x hx hd
    obtain ⟨R, _, h⟩ := mem_biUnion.mp hx
    exact disjoint_left.mp (hH R).1 h hd
  · refine card_biUnion_le.trans ?_
    calc ∑ R ∈ D.powerset, (H R).card
      _ ≤ ∑ _ ∈ D.powerset, (n+b) := sum_le_sum fun R _ => (hH R).2.1
      _ = _ := by simp [card_powerset]
  · intro i h
    exact (hH (P.B i ∩ D)).2.2 i rfl (h.mono_left
      (subset_biUnion_of_mem H (mem_powerset.mpr inter_subset_right)))

end Family
end Exchanges
