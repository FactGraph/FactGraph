import Simplex

/-!
From indexed families to the original definition on finite sets of points.
-/

open Finset
open scoped Classical
noncomputable section
namespace Two
open Exchanges Tolerance Hemisphere
variable {n d m b : ℕ}

/-- The intersection of the convex hulls after at most b deletions. -/
def core (b : ℕ) (X : Finset (Space d)) : Set (Space d) :=
  {x | ∀ Y : Finset (Space d), Y ⊆ X → (X \ Y).card ≤ b → x ∈ convexHull ℝ (↑Y : Set (Space d))}

/-- A candidate bound in the definition of the Carathéodory number. -/
def sufficient (d b k : ℕ) : Prop :=
  ∀ X : Finset (Space d), ∀ x ∈ core b X, ∃ Y ⊆ X, x ∈ core b Y ∧ Y.card ≤ k

theorem pullback {e : Fin m ↪ Space d} {S : Finset (Fin m)} {Y : Finset (Space d)}
    (sub : Y ⊆ S.map e) : ∃ T ⊆ S, T.map e = Y := by
  refine ⟨_,filter_subset ((· ∈ Y) ∘ e) S,?_⟩
  rw [← filter_map,filter_mem_eq_inter,inter_eq_right.mpr sub]

theorem point_set (e : Fin m ↪ Space d) (S : Finset (Fin m)) (x : Space d) :
    x ∈ core b (S.map e) ↔ Depth.survives b e x S := by
  constructor
  · intro ok R small
    rw [← coe_map]
    apply ok _ (map_subset_map.mpr (sdiff_subset))
    rw [← map_sdiff,card_map]
    apply le_trans _ small
    apply card_le_card
    intro i hi
    by_contra no
    exact (mem_sdiff.mp hi).2 (mem_sdiff.mpr ⟨(mem_sdiff.mp hi).1,no⟩)
  · intro keep Y sub small
    obtain ⟨T,le,rfl⟩ := pullback sub
    rw [← map_sdiff,card_map] at small
    rw [coe_map]
    have eq : S \ (S \ T) = T := by
      ext i
      simp only [mem_sdiff]
      exact ⟨fun ⟨l,h⟩ => by_contra fun no => h ⟨l,no⟩, fun u => ⟨le u,fun q => q.2 u⟩⟩
    have h := keep _ small
    rwa [eq] at h

theorem from_minimal {Y : Finset (Space d)} {x : Space d} (yes : x ∈ core b Y)
    (least : ∀ Z, Z ⊂ Y → x ∉ core b Z) : distinctCore d b Y.card := by
  let f := (Fintype.equivFinOfCardEq (Fintype.card_coe Y)).symm
  let e := f.toEmbedding.trans (Function.Embedding.subtype (· ∈ Y))
  have eq : univ.map e = Y := by
    ext v
    rw [Finset.mem_map]
    constructor
    · rintro ⟨i,_,rfl⟩
      exact (f i).property
    · intro hv
      obtain ⟨i,hi⟩ := f.surjective ⟨v,hv⟩
      exact ⟨i,mem_univ _,congrArg Subtype.val hi⟩
  refine ⟨e,x,e.injective,(point_set _ _ _).mp (by rwa [eq]),?_⟩
  intro S lt kept
  have sub : S.map e ⊂ Y := (map_ssubset_map (f := e)).mpr lt |>.trans_eq eq
  exact least _ sub ((point_set _ _ _).mpr kept)

theorem least (best : IsGreatest {m | distinctCore d b m} n) :
    IsLeast {k | sufficient d b k} n := by
  constructor
  · intro X x yes
    let options := X.powerset.filter fun Y => x ∈ core b Y
    have start : X ∈ options := mem_filter.mpr ⟨mem_powerset.mpr (Subset.refl _),yes⟩
    obtain ⟨Y,hy,lower⟩ := exists_min_image options card ⟨_,start⟩
    obtain ⟨sub,keep⟩ := mem_filter.mp hy
    have le := mem_powerset.mp sub
    refine ⟨Y,le,keep,best.2 (from_minimal keep ?_)⟩
    intro Z lt ok
    exact (card_lt_card lt).not_ge (lower Z (mem_filter.mpr
      ⟨mem_powerset.mpr (lt.1.trans le),ok⟩))
  · intro k hk
    obtain ⟨v,x,inj,good,need⟩ := best.1
    let e : Fin n ↪ Space d := ⟨v,inj⟩
    obtain ⟨Y,le,kept,cap⟩ := hk _ _ ((point_set e _ _).mpr good)
    obtain ⟨T,sub,rfl⟩ := pullback le
    have eq : T = univ := by
      by_contra ne
      exact need T (Finset.ssubset_iff_subset_ne.mpr ⟨sub,ne⟩) ((point_set _ _ _).mp kept)
    simpa [eq] using cap

end Two
