import Affine

/-!
Every ordinary contradiction in the block example needs all but at most
k−1 of the core constraints. The obstruction to k−1 exceptions can
therefore be large even when no two contradictions are disjoint.
-/

open Finset Directions Blocks

noncomputable section
namespace Packing

variable {I : Type} [Fintype I] [DecidableEq I] {C : Finset I} {k : ℕ}

def core (i : I) : I → ℝ := fun j => if j = i then 1 else 0

def absent (C : Finset I) (E : Finset (I → ℝ)) : Finset I := by
  classical
  exact C.filter fun i => core i ∉ E

def contradiction (C : Finset I) (k : ℕ) (E : Finset (I → ℝ)) : Prop :=
  ∀ w : I → ℝ, (∑ i, w i) = (size C k : ℝ) + 1 → ∃ v ∈ E, 0 < dot v w

/-- Theorem 5. Any k omitted core inequalities permit a common point. -/
theorem core_bound {E : Finset (I → ℝ)}
    (sub : E ⊆ family C k) (bad : contradiction C k E) :
    (absent C E).card ≤ k-1 := by
  classical
  let A := absent C E
  by_contra! many
  have pos : 0 < (A.card : ℝ) := by exact_mod_cast (show 0 < A.card by unfold A; omega)
  have sz : 0 < (size C k : ℝ) + 1 := by linarith [Nat.cast_nonneg (α := ℝ) (size C k)]
  let t := ((size C k : ℝ) + 1) / A.card
  have tpos : 0 < t := div_pos sz pos
  let w : I → ℝ := fun i => if i ∈ A then t else 0
  have total : (∑ i, w i) = (size C k : ℝ) + 1 := by
    simp only [w, sum_ite_mem, univ_inter, sum_const, nsmul_eq_mul]
    exact mul_div_cancel₀ _ pos.ne'
  obtain ⟨v, hv, hit⟩ := bad w total
  obtain ⟨label, _, rfl⟩ := mem_image.mp (sub hv)
  rcases label with i | ⟨T,j⟩
  · have no : i.val ∉ A := fun he => (mem_filter.mp he).2 hv
    rw [eval_A] at hit
    simp [w, no] at hit
  · have hT := (mem_powersetCard.mp T.property).2
    obtain ⟨u,hu,out⟩ := exists_mem_notMem_of_card_lt_card
      (show T.val.card < A.card by unfold A; omega)
    have member : u ∈ outside C T := mem_sdiff.mpr ⟨(mem_filter.mp hu).1, out⟩
    have nonneg : ∀ i, 0 ≤ w i := by
      intro i
      unfold w
      split <;> linarith
    have le : w j.val ≤ w u := by
      simp only [w, if_pos hu]
      split <;> linarith
    have minor := le.trans (single_le_sum (f := w) (fun i _ => nonneg i) member)
    rw [eval_B, total] at hit
    linarith [mul_nonpos_of_nonneg_of_nonpos sz.le (sub_nonpos.mpr minor)]

/-- Two contradictions share at least p−2(k−1) constraints. -/
theorem overlap {E F : Finset (I → ℝ)}
    (he : E ⊆ family C k) (hf : F ⊆ family C k)
    (be : contradiction C k E) (bf : contradiction C k F) :
    C.card ≤ (E ∩ F).card + 2*(k-1) := by
  classical
  let lost := absent C E ∪ absent C F
  let kept := C \ lost
  have inj : Function.Injective (core (I := I)) := by
    intro i j eq
    have at_i := congrFun eq i
    by_contra ne
    simp [core, ne] at at_i
  have good : kept.image core ⊆ E ∩ F := by
    intro v hv
    obtain ⟨i,hi,rfl⟩ := mem_image.mp hv
    obtain ⟨mem, out⟩ := mem_sdiff.mp hi
    apply mem_inter.mpr
    constructor
    · by_contra no
      exact out (mem_union_left _ (mem_filter.mpr ⟨mem,no⟩))
    · by_contra no
      exact out (mem_union_right _ (mem_filter.mpr ⟨mem,no⟩))
  have cover : C ⊆ kept ∪ lost := by
    intro i hi
    by_cases h : i ∈ lost
    · exact mem_union_right _ h
    · exact mem_union_left _ (mem_sdiff.mpr ⟨hi,h⟩)
  have g := card_le_card good
  rw [card_image_of_injective _ inj] at g
  have loss : lost.card ≤ (k-1)+(k-1) := (card_union_le _ _).trans
    (Nat.add_le_add (core_bound he be) (core_bound hf bf))
  rw [two_mul]
  exact (card_le_card cover).trans ((card_union_le _ _).trans (Nat.add_le_add g loss))

/-- If contradictions alone rule out every set of k−1 possible exceptions,
at least one different contradiction is needed for each omitted core block. -/
theorem many {F : Finset (Finset (I → ℝ))}
    (sub : ∀ E ∈ F, E ⊆ family C k) (bad : ∀ E ∈ F, contradiction C k E)
    (survive : SmallCovers.robust (k-1) F) :
    C.card.choose (k-1) ≤ F.card := by
  classical
  have all : C.powersetCard (k-1) ⊆ F.image (absent C) := by
    intro T hT
    obtain ⟨le, sizeT⟩ := mem_powersetCard.mp hT
    obtain ⟨E,he,dis⟩ := survive (T.image core) (card_image_le.trans sizeT.le)
    have included : T ⊆ absent C E := by
      intro i hi
      have no := disjoint_left.mp dis
      exact mem_filter.mpr ⟨le hi,fun mem => no mem (mem_image_of_mem _ hi)⟩
    exact mem_image.mpr ⟨E,he, (eq_of_subset_of_card_le included
      ((core_bound (sub _ he) (bad _ he)).trans sizeT.ge)).symm⟩
  rw [← card_powersetCard]
  exact (card_le_card all).trans card_image_le

end Packing
