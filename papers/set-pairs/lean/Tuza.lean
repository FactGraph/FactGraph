import Parameters
import Mathlib.Data.Fintype.Sum

/-!
Tuza's example. The long sides alone contain the whole ground set.
-/

open Finset Growth
open scoped Classical
noncomputable section
namespace Exchanges
variable {n b p s : ℕ}

/-- An ordinary uniform system with all m points on the long sides. -/
def attained (n b m : ℕ) : Prop :=
  ∃ (X I : Type) (_ : Fintype X) (_ : Fintype I) (_ : DecidableEq X)
    (P : Family X I n b),
    Fintype.card X = m ∧ (∀ i, (P.E i).card = n) ∧ univ.biUnion P.E = univ

/-- Each b-subset of a p-point core gets a private block of s points. -/
theorem tuza (room : b < p) (size : p-b+s = n) :
    attained n b (p + s * p.choose b) := by
  let C := (univ : Finset (Fin p))
  let I := ↥(C.powersetCard b)
  let X := Fin p ⊕ (I × Fin s)
  let B : I → Finset X := fun i => i.val.disjSum ∅
  let E : I → Finset X := fun i => (C \ i.val).disjSum ({i} ×ˢ univ)
  have each (i : I) := mem_powersetCard.mp i.property
  have e (i : I) : (E i).card = n := by
    dsimp only [E, X]
    rw [card_disjSum,card_sdiff_of_subset (each i).1,(each i).2,card_product,card_singleton,
      one_mul,show C.card = p by simp [C],card_univ,Fintype.card_fin,size]
  have a (i : I) : Disjoint (E i) (B i) := by
    apply disjoint_left.mpr
    rintro (x|x) hx hx'
    · exact (mem_sdiff.mp (inl_mem_disjSum.mp hx)).2 (inl_mem_disjSum.mp hx')
    · exact notMem_empty _ (inr_mem_disjSum.mp hx')
  have c (i j : I) (ne : i ≠ j) (dis : Disjoint (E i) (B j)) : False := by
    apply ne
    apply Subtype.ext
    apply Eq.symm
    apply eq_of_subset_of_card_le _ (le_of_eq ((each i).2.trans (each j).2.symm))
    intro x hx
    by_contra absent
    exact disjoint_left.mp dis (inl_mem_disjSum.mpr
      (mem_sdiff.mpr ⟨(each j).1 hx,absent⟩)) (inl_mem_disjSum.mpr hx)
  refine ⟨X,I,inferInstance,inferInstance,inferInstance,
    ⟨E,B,fun i => (e i).le,fun i => by simp [B,(each i).2],a,c⟩,?_,e,?_⟩
  · have cnt : Fintype.card I = p.choose b := by simp [I, C]
    simp only [X, Fintype.card_sum, Fintype.card_prod, Fintype.card_fin, cnt, mul_comm s]
  · apply eq_univ_of_forall
    rintro (x|⟨i,u⟩)
    · have enough : b ≤ (C.erase x).card := by
        rw [card_erase_of_mem (show x ∈ C from mem_univ _)]
        simp only [C, card_univ, Fintype.card_fin]
        omega
      obtain ⟨A,_,sub,hA⟩ := exists_subsuperset_card_eq (empty_subset _) (Nat.zero_le _) enough
      let i : I := ⟨A,mem_powersetCard.mpr ⟨sub.trans (erase_subset _ _),hA⟩⟩
      exact mem_biUnion.mpr ⟨i,mem_univ _,inl_mem_disjSum.mpr
        (mem_sdiff.mpr ⟨mem_univ _,fun hx => notMem_erase _ _ (sub hx)⟩)⟩
    · exact mem_biUnion.mpr ⟨i,mem_univ _,inr_mem_disjSum.mpr
        (mem_product.mpr ⟨mem_singleton_self _,mem_univ u⟩)⟩

theorem optimized_pairs (hb : 1 ≤ b) (hn : (b+1)^2 ≤ n) :
    attained n b (lower n b) := by
  obtain ⟨room, le, eq, _⟩ := parameters hb hn
  rw [eq]
  exact tuza (by omega) (by omega)

/-- The same maximum holds for all points and for long-side points. -/
theorem exact_pairs (hb : 2 ≤ b) (hn : cutoff b ≤ n) :
    attained n b (lower n b) ∧
    ∀ {X I : Type} [Fintype X] [Fintype I] [DecidableEq X] (P : Family X I n b),
      (univ.biUnion P.B ∪ univ.biUnion P.E).card ≤ lower n b :=
  ⟨optimized_pairs (by omega) (initial hn), fun P => exact_bound P hb hn⟩

end Exchanges
