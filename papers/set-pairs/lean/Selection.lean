import Equator
import Critical
import Supply

/-!
Construct a family of minimal covers of one open hemisphere. Keep a
small set Y containing all rows that could matter at a tied witness.
-/

open Finset SmallCovers Hemisphere
open scoped Classical
noncomputable section
namespace Exchanges
namespace Chart
variable {I α : Type} [Fintype I] [DecidableEq α] {n b d : ℕ}

variable [Fintype α] {v w : α → V I} {g : V I} {Y : Finset α}

structure Tests (v w : α → V I) (b : ℕ) : Prop where
  span : ∀ y, y ≠ 0 → b+1 ≤ (positive v y).card
  hit : ∀ i, 0 < row (v i) (w i)
  few : ∀ i, (positive v (w i)).card ≤ b+1

structure Normal (v w : α → V I) (b : ℕ) (g : V I) (Y : Finset α) : Prop where
  small : Y.card ≤ 2*Fintype.card I*(b+1)
  closed : ∀ i, row g (w i) ≤ 0
  zero : ∀ i, row g (w i) = 0 → ∀ l ∉ Y, row (v l) (w i) = 0

theorem Tests.normal (h : Tests v w b) : ∃ g Y, Normal v w b g Y := by
  obtain ⟨g, T, small, closed, touch⟩ := orient w
  let Y := T.biUnion fun i => positive v (w i)
  have size : Y.card ≤ 2 * Fintype.card I * (b+1) := by
    refine card_biUnion_le.trans ?_
    calc
      _ ≤ ∑ _i ∈ T, (b+1) := sum_le_sum fun i _ => h.few i
      _ = T.card * (b+1) := by simp
      _ ≤ _ := Nat.mul_le_mul_right _ small
  let t := ∑ i ∈ univ \ Y, v i
  have nonpos (i : α) (on : row g (w i) = 0) (l : α) (hl : l ∈ univ \ Y) :
      row (w i) (v l) ≤ 0 := by
    rw [Hemisphere.flip]
    by_contra! pos
    obtain ⟨j,hj,hit⟩ := touch i on.ge (v l) pos
    exact (mem_sdiff.mp hl).2 (mem_biUnion.mpr ⟨j,hj,mem_filter.mpr ⟨mem_univ _,hit⟩⟩)
  let q := fun i => -row (w i) t / row (w i) g
  obtain ⟨m, hm⟩ := (Set.finite_range q).bddAbove
  obtain ⟨a, ha⟩ := exists_gt m
  let f := a • g + t
  have strict (i : α) (lt : row g (w i) < 0) : row f (w i) < 0 := by
    have large : -row (w i) t / row (w i) g < a :=
      lt_of_le_of_lt (hm (Set.mem_range_self i)) ha
    rw [Hemisphere.flip] at lt
    unfold f
    rw [Hemisphere.flip, map_add, map_smul, smul_eq_mul]
    linarith [(div_lt_iff_of_neg lt).mp large]
  have tied (i : α) (on : row g (w i) = 0) :
      row f (w i) = ∑ j ∈ univ \ Y, row (w i) (v j) := by
    rw [Hemisphere.flip] at on
    unfold f t
    rw [Hemisphere.flip, map_add, map_smul, on,smul_zero,zero_add,map_sum]
  refine ⟨f,Y,size,?_,?_⟩
  · intro i
    rcases (closed i).lt_or_eq with lt | eq
    · exact (strict i lt).le
    rw [tied i eq]
    exact sum_nonpos (nonpos i eq)
  intro i eq l off
  have on := (closed i).eq_or_lt.resolve_right fun lt => (strict i lt).ne eq
  rw [tied i on] at eq
  rw [Hemisphere.flip]
  exact (sum_eq_zero_iff_of_nonpos (nonpos i on)).mp eq l (mem_sdiff.mpr ⟨mem_univ _,off⟩)

omit [DecidableEq α] in
theorem Normal.some (a : Normal v w b g Y) (h : Tests v w b)
    (many : 2*Fintype.card I*(b+1) < Fintype.card α) : (region g).Nonempty := by
  obtain ⟨i,_,no⟩ := exists_mem_notMem_of_card_lt_card
    (a.small.trans_lt (many.trans_eq (card_univ (α := α)).symm))
  exact ⟨w i,lt_of_le_of_ne (a.closed i) fun eq => (h.hit i).ne' (a.zero i eq i no)⟩

def kept (v : α → V I) (g : V I) (b : ℕ) (D : Finset α) :=
  ∀ S : Finset α, S.card ≤ b → covers v (D \ S) (region g)

theorem Tests.kept (h : Tests v w b) (g : V I) : Chart.kept v g b univ := by
  intro S le y hy
  have ne : y ≠ 0 := by
    change row g y < 0 at hy
    rintro rfl
    simp at hy
  obtain ⟨i,hi,absent⟩ := exists_mem_notMem_of_card_lt_card
    ((Nat.lt_succ_of_le le).trans_le (h.span y ne))
  exact ⟨i, mem_sdiff.mpr ⟨mem_univ _, absent⟩, (mem_filter.mp hi).2⟩

omit [Fintype α] in
/-- Take minimal covers first, then a minimal robust collection of them. -/
theorem select_edges_in {D : Finset α} (h : kept v g b D) (ok : (region g).Nonempty) :
    ∃ G : Finset (Finset α), EdgeCritical (Fintype.card I) b G ∧ ∀ e ∈ G, e ⊆ D ∧ Edge v g e := by
  let edges := D.powerset.filter (Edge v g)
  have size : ∀ e ∈ edges, e.card ≤ Fintype.card I := by
    intro e he
    have hh := (mem_filter.mp he).2
    obtain ⟨t,sub,le,cov⟩ := reduce_cover (convex_halfSpace_lt (row g).isLinear 0) hh.cover
    exact (card_le_card (hh.least t sub cov)).trans le
  have live : ∀ e ∈ edges, e.Nonempty := by
    intro e he
    obtain ⟨z,hz⟩ := ok
    obtain ⟨j,hj,_⟩ := (mem_filter.mp he).2.cover z hz
    exact ⟨j,hj⟩
  have keep : robust b edges := by
    intro S le
    have all := h S le
    let C := (D \ S).powerset.filter fun T => covers v T (region g)
    have start : D \ S ∈ C := mem_filter.mpr ⟨mem_powerset.mpr (Subset.refl _),all⟩
    obtain ⟨e,good,least⟩ := exists_min_image C card ⟨_,start⟩
    have sub := mem_powerset.mp (mem_filter.mp good).1
    refine ⟨e,mem_filter.mpr ⟨mem_powerset.mpr (sub.trans sdiff_subset), (mem_filter.mp good).2,?_⟩,
      disjoint_left.mpr fun _ he => (mem_sdiff.mp (sub he)).2⟩
    intro T te cov
    exact (eq_of_subset_of_card_le te (least T
      (mem_filter.mpr ⟨mem_powerset.mpr (te.trans sub),cov⟩))).ge
  let choices := edges.powerset.filter (robust b)
  have start : edges ∈ choices := mem_filter.mpr ⟨mem_powerset.mpr (Subset.refl _), keep⟩
  obtain ⟨G, good, least⟩ := exists_min_image choices card ⟨edges, start⟩
  have sub := mem_powerset.mp (mem_filter.mp good).1
  have saved : robust b G := (mem_filter.mp good).2
  refine ⟨G,⟨fun e he => size _ (sub he),fun e he => live _ (sub he),saved,?_⟩,
    fun _ he => ⟨mem_powerset.mp (mem_filter.mp (sub he)).1,(mem_filter.mp (sub he)).2⟩⟩
  intro e he left
  have ok : G.erase e ∈ choices :=
    mem_filter.mpr ⟨mem_powerset.mpr ((erase_subset _ _).trans sub), left⟩
  exact (not_le_of_gt (card_erase_lt_of_mem he)) (least _ ok)

end Chart
end Exchanges
