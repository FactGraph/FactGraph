import Directions
import SmallCovers
import Mathlib.Analysis.Convex.Radon
import Mathlib.LinearAlgebra.FiniteDimensional.Basic
import Mathlib.LinearAlgebra.Dimension.Finrank

open Finset Directions SmallCovers

noncomputable section
namespace Hemisphere

variable {I J : Type} [Fintype I]

abbrev V (I : Type) := I → ℝ

def row (v : V I) : V I →ₗ[ℝ] ℝ where
  toFun := dot v
  map_add' u w := by simp [dot, mul_add, sum_add_distrib]
  map_smul' c w := by simp [dot, mul_sum, mul_left_comm]

theorem flip (v w : V I) : row v w = row w v := by
  change dot v w = dot w v
  simp [dot, mul_comm]

def covers (v : J → V I) (S : Finset J) (G : Set (V I)) : Prop :=
  ∀ w ∈ G, ∃ i ∈ S, 0 < row (v i) w

/-- Add the test region itself to the closed half-spaces. Since every closed
half-space contains zero, Helly's small obstruction must include the test region. -/
theorem reduce_cover {v : J → V I} {S : Finset J} {G : Set (V I)}
    (convex : Convex ℝ G) (all : covers v S G) :
    ∃ T ⊆ S, T.card ≤ Fintype.card I ∧ covers v T G := by
  classical
  let F : Option J → Set (V I)
    | none => G
    | some i => {w | row (v i) w ≤ 0}
  have cv : ∀ i ∈ insertNone S, Convex ℝ (F i) := by
    rintro (_ | i) _
    · exact convex
    · exact convex_halfSpace_le (row (v i)).isLinear 0
  have h : ¬(⋂ i ∈ insertNone S, F i).Nonempty := by
    rintro ⟨w,hw⟩
    have hw' := Set.mem_iInter₂.mp hw
    obtain ⟨i, hi, pos⟩ := all w (hw' none (by simp))
    exact (not_lt_of_ge (hw' (some i) (by simpa))) pos
  have small := mt (Convex.helly_theorem' cv) h
  push Not at small
  obtain ⟨T, sub, size, eq⟩ := small
  have fail : ¬(⋂ i ∈ T, F i).Nonempty := by rw [eq]; simp
  have has : none ∈ T := by
    by_contra hn
    apply fail
    refine ⟨0, Set.mem_iInter₂.mpr ?_⟩
    rintro (_ | i) hi
    · exact (hn hi).elim
    · change row (v i) 0 ≤ 0
      simp
  refine ⟨eraseNone T, ?_, ?_, ?_⟩
  · intro j hj
    simpa using sub (mem_eraseNone.mp hj)
  · rw [card_eraseNone_of_mem has]
    rw [show Module.finrank ℝ (V I) = Fintype.card I from Module.finrank_pi ℝ] at size
    omega
  · intro w hw
    by_contra! bad
    apply fail
    refine ⟨w, Set.mem_iInter₂.mpr ?_⟩
    rintro (_ | i) hi
    · exact hw
    · exact bad i (mem_eraseNone.mpr hi)

variable [Fintype J]

/-- If each row has a chosen witness wᵢ, almost all can be put in the same
open hemisphere. Every remaining row already hits one of at most 2n witnesses. -/
theorem orient (w : J → V I) :
    ∃ (g : V I) (T : Finset J), T.card ≤ 2 * Fintype.card I ∧
    ∀ i, 0 ≤ row g (w i) → ∀ v : V I, 0 < row v (w i) → ∃ j ∈ T, 0 < row v (w j) := by
  classical
  let bad : Set J := {i | ∀ h : V I, (∀ j, row (w j) h ≤ 0) → row (w i) h = 0}
  have pick (i : J) : ∃ h : V I, (∀ j, row (w j) h ≤ 0) ∧ (i ∉ bad → row (w i) h < 0) := by
    by_cases hi : i ∈ bad
    · exact ⟨0, by simp, fun no => (no hi).elim⟩
    unfold bad at hi
    simp only [Set.mem_setOf_eq] at hi
    push Not at hi
    obtain ⟨h, good, ne⟩ := hi
    exact ⟨h, good, fun _ => lt_of_le_of_ne (good i) ne⟩
  let u := fun i => Classical.choose (pick i)
  let g := ∑ i, u i
  have hu (i : J) := Classical.choose_spec (pick i)
  have inside (i : J) (h : 0 ≤ row g (w i)) : i ∈ bad := by
    by_contra hn
    have neg : row (w i) (u i) < 0 := (hu i).2 hn
    have le : ∀ j, row (w i) (u j) ≤ 0 := fun j => (hu j).1 i
    rw [flip] at h
    unfold g at h
    rw [map_sum, ← sum_erase_add _ _ (mem_univ i)] at h
    have small : (∑ j ∈ univ.erase i, row (w i) (u j)) ≤ 0 :=
      sum_nonpos fun j _ => le j
    linarith
  obtain ⟨B, sub, _, span, lin⟩ :=
    exists_linearIndepOn_extension (linearIndepOn_empty ℝ w) (Set.empty_subset bad)
  have size : B.toFinset.card ≤ Fintype.card I := by
    rw [Set.toFinset_card]
    exact (LinearIndependent.fintype_card_le_finrank lin).trans (Module.finrank_pi ℝ).le
  let t := ∑ i ∈ B.toFinset, w i
  let G := {x : V I | row t x < 0}
  have cv : Convex ℝ G := convex_halfSpace_lt (row t).isLinear 0
  have all : covers w univ G := by
    intro y hy
    change row t y < 0 at hy
    rw [flip] at hy
    unfold t at hy
    rw [map_sum] at hy
    by_contra! no
    have zero : ∑ i ∈ B.toFinset, row y (w i) = 0 := by
      apply sum_eq_zero
      intro i hi
      rw [flip]
      exact sub (Set.mem_toFinset.mp hi) y (fun j => no j (mem_univ _))
    exact (not_lt_of_ge zero.ge) hy
  obtain ⟨R, _, card, cover⟩ := reduce_cover cv all
  refine ⟨g, B.toFinset ∪ R, (card_union_le _ _).trans (by omega), ?_⟩
  intro i hi v pos
  by_contra! no
  have ge : 0 ≤ row v t := by
    by_contra! neg
    obtain ⟨j, hj, hit⟩ := cover v (by change row t v < 0; rw [flip]; exact neg)
    rw [flip] at hit
    exact (not_lt_of_ge (no j (mem_union_right _ hj))) hit
  have nonpos : ∀ j ∈ B.toFinset, row v (w j) ≤ 0 :=
    fun j hj => no j (mem_union_left _ hj)
  unfold t at ge
  rw [map_sum] at ge
  have eq := (sum_eq_zero_iff_of_nonpos nonpos).mp (le_antisymm (sum_nonpos nonpos) ge)
  have annihilates : Submodule.span ℝ (w '' B) ≤ LinearMap.ker (row v) := by
    apply Submodule.span_le.mpr
    rintro _ ⟨j,hj,rfl⟩
    exact LinearMap.mem_ker.mpr (eq j (Set.mem_toFinset.mpr hj))
  have mem := span (Set.mem_image_of_mem w (inside i hi))
  exact (not_lt_of_ge (LinearMap.mem_ker.mp (annihilates mem)).le) pos

def positive (v : J → V I) (w : V I) : Finset J :=
  univ.filter (fun j => 0 < row (v j) w)

variable {b : ℕ}

/-- Every row hitting a tight witness in one open hemisphere belongs to a
single small family. The rows are indexed, even if some are equal. -/
theorem section_bound (v : J → V I) (g : V I)
    (full : ∀ w, row g w < 0 → b+1 ≤ (positive v w).card) :
    ∃ U : Finset J, U.card ≤ bound (Fintype.card I + 2*b) b ∧
    ∀ w, row g w < 0 → (positive v w).card ≤ b+1 → positive v w ⊆ U := by
  classical
  let G := {w | row g w < 0}
  by_cases inhabited : G.Nonempty
  case neg =>
    exact ⟨∅, Nat.zero_le _, fun w hw => (inhabited ⟨w,hw⟩).elim⟩
  let n := Fintype.card I
  let F := (univ : Finset (Finset J)).filter (fun e => e.card ≤ n ∧ covers v e G)
  have small : ∀ e ∈ F, e.card ≤ n := fun _ he => (mem_filter.mp he).2.1
  have nonempty : ∀ e ∈ F, e.Nonempty := by
    obtain ⟨w, hw⟩ := inhabited
    intro e he
    obtain ⟨i,hi,_⟩ := (mem_filter.mp he).2.2 w hw
    exact ⟨i,hi⟩
  have keep : robust b F := by
    intro S le
    have all : covers v (univ \ S) G := by
      intro w hw
      obtain ⟨i,hi,absent⟩ := exists_mem_notMem_of_card_lt_card
        ((Nat.lt_succ_of_le le).trans_le (full w hw))
      exact ⟨i, mem_sdiff.mpr ⟨mem_univ _, absent⟩, (mem_filter.mp hi).2⟩
    obtain ⟨e, sub, he, good⟩ := reduce_cover (convex_halfSpace_lt (row g).isLinear 0) all
    exact ⟨e, mem_filter.mpr ⟨mem_univ _, he, good⟩,
      disjoint_left.mpr (fun _ hi => (mem_sdiff.mp (sub hi)).2)⟩
  obtain ⟨U, hu, strong⟩ := compress F small nonempty keep
  refine ⟨U, hu, ?_⟩
  intro w hw le i hi
  have budget : ((positive v w).erase i).card ≤ b := by
    rw [card_erase_of_mem hi]
    omega
  obtain ⟨e, he, sub, dis⟩ := strong _ budget
  obtain ⟨j, hj, hpos⟩ := (mem_filter.mp he).2.2 w hw
  have ji : j = i := by
    by_contra hn
    exact disjoint_left.mp dis hj
      (mem_erase.mpr ⟨hn, mem_filter.mpr ⟨mem_univ _, hpos⟩⟩)
  exact ji ▸ sub hj

theorem indexed_bound (v w : J → V I)
    (full : ∀ y, y ≠ 0 → b+1 ≤ (positive v y).card)
    (needed : ∀ i, 0 < row (v i) (w i) ∧ (positive v (w i)).card ≤ b+1) :
    Fintype.card J ≤ bound (Fintype.card I + 2*b) b + 2 * Fintype.card I * (b+1) := by
  classical
  obtain ⟨g, T, small, touch⟩ := orient w
  obtain ⟨U, cost, tight⟩ := section_bound v g (b := b) (fun y hy =>
    full y (by rintro rfl; simp at hy))
  let P := fun i => positive v (w i)
  have exceptions : (T.biUnion P).card ≤ 2 * Fintype.card I * (b+1) := by
    refine card_biUnion_le.trans ?_
    calc
      _ ≤ ∑ _i ∈ T, (b+1) := sum_le_sum fun i _ => (needed i).2
      _ = T.card * (b+1) := by simp
      _ ≤ _ := Nat.mul_le_mul_right _ small
  have all : (univ : Finset J) ⊆ U ∪ T.biUnion P := by
    intro i _
    obtain ⟨hi, size⟩ := needed i
    rcases lt_or_ge (row g (w i)) 0 with lt | ge
    · exact mem_union_left _ (tight _ lt size (mem_filter.mpr ⟨mem_univ _, hi⟩))
    · obtain ⟨j,hj,hij⟩ := touch i ge (v i) hi
      exact mem_union_right _ (mem_biUnion.mpr
        ⟨j,hj,mem_filter.mpr ⟨mem_univ _,hij⟩⟩)
  rw [← card_univ]
  exact (card_le_card all).trans ((card_union_le _ _).trans (Nat.add_le_add cost exceptions))

private theorem count (D : Finset (V I)) (w : V I) :
    (positive (fun i : ↥D => i.val) w).card = (hits D w).card := by
  classical
  change (univ.filter (fun a : ↥D => 0 < dot a.val w)).card =
    (D.filter fun v => 0 < dot v w).card
  rw [← attach_eq_univ, filter_attach (fun v => 0 < dot v w), card_map, card_attach]

private theorem necessary {D : Finset (V I)} (minD : minimal (b+1) D) (v : ↥D) :
    ∃ w, 0 < dot v.val w ∧ (hits D w).card ≤ b+1 := by
  classical
  have loss := minD.2 _ (erase_ssubset v.property)
  unfold spans at loss
  push Not at loss
  obtain ⟨w, ne, few⟩ := loss
  have enough := minD.1 w ne
  have eq : hits (D.erase v.val) w = (hits D w).erase v.val := filter_erase _ _ _
  rw [eq] at few
  have mem : v.val ∈ hits D w := by
    by_contra hn
    rw [erase_eq_of_notMem hn] at few
    exact (not_le_of_gt few) enough
  rw [card_erase_of_mem mem] at few
  exact ⟨w, (mem_filter.mp mem).2, by omega⟩

/-- Finite upper bound for a minimal positive (b+1)-spanning set. -/
theorem upper {D : Finset (V I)} (minD : minimal (b+1) D) :
    D.card ≤ bound (Fintype.card I + 2*b) b + 2 * Fintype.card I * (b+1) := by
  classical
  let w := fun i => Classical.choose (necessary minD i)
  rw [← Fintype.card_coe D]
  apply indexed_bound (fun i : ↥D => i.val) w
  · intro y ne
    rw [count]
    exact minD.1 y ne
  · intro i
    rw [count]
    exact Classical.choose_spec (necessary minD i)

theorem nine {D : Finset (Fin 9 → ℝ)} (h : minimal 3 D) : D.card ≤ 198 := by
  have bound' := upper (b := 2) h
  rw [Fintype.card_fin] at bound'
  exact bound'.trans (by decide)

end Hemisphere
