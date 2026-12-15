import Threshold
import Shape

/-!
The exact maximum for minimal positive k-spanning sets at fixed k ≥ 3
in sufficiently large dimension. At equality an open hemisphere already
requires every row. Some chosen witnesses may still be on its equator.
-/

open Finset SmallCovers Hemisphere
open scoped Classical
noncomputable section
namespace Exchanges
namespace Chart
variable {I α ι : Type} [Fintype I] [Fintype α] [DecidableEq α] [Fintype ι] {b d f r : ℕ}
  {v w : α → V I} {g y : V I} {A Z Y : Finset α}
  {P : Family α ι (Fintype.card I) b}

open Directions Growth

/-- Where the selected edges are available, so are all the short sides.
Otherwise a smaller set would meet *every* edge. -/
theorem Selected.used (s : Selected v w g Y P) {D : Finset α}
    (sub : ∀ i, P.E i ⊆ D) (live : (region g).Nonempty) : P.points ⊆ D := by
  intro a ha
  rcases mem_union.mp ha with left | right
  · obtain ⟨i,_,mem⟩ := mem_biUnion.mp left
    obtain ⟨y,hy⟩ := live
    obtain ⟨x,hx,_⟩ := (s.edge i).cover y hy
    have size := card_insert_le x ((P.B i).erase a)
    rw [card_erase_of_mem mem, P.size i] at size
    have pos := card_pos.mpr (show (P.B i).Nonempty from ⟨a,mem⟩)
    rw [P.size i] at pos
    obtain ⟨j,hj⟩ := s.keep (insert x ((P.B i).erase a)) (by omega)
    have ne : j ≠ i := by
      rintro rfl
      exact disjoint_left.mp hj hx (mem_insert_self _ _)
    obtain ⟨z,hz,zB⟩ := not_disjoint_iff.mp (P.meet j i ne)
    have eq : z = a := Classical.byContradiction fun no =>
      disjoint_left.mp hj hz (mem_insert_of_mem (mem_erase.mpr ⟨no,zB⟩))
    exact eq ▸ sub j hz
  obtain ⟨i,_,mem⟩ := mem_biUnion.mp right
  exact sub i mem

/-- For any of the chosen normals and any subfamily retaining coverage
after b deletions, the chart uses every row and contains Tuza's edge list. -/
theorem Tests.tight (h : Tests v w b) (normal : Normal v w b g Y)
    (hb : 2 ≤ b) (hn : sphereCutoff b ≤ Fintype.card I)
    (lo : lower (Fintype.card I) b ≤ Fintype.card α)
    {D : Finset α} (hc : Chart.kept v g b D) :
    D = univ ∧ Fintype.card α = lower (Fintype.card I) b ∧
    ∃ G : Finset (Finset α), ∃ Q : Family α ↥G (Fintype.card I) b,
      Q.Standard ∧ Selected v w g Y Q ∧ (∀ i, Q.E i = i.val) ∧ G.biUnion id = univ := by
  have room := eventual hb hn
  have many := (Nat.le_add_right _ _).trans_lt (room.abundant.trans_le lo)
  have live := normal.some h many
  obtain ⟨G,crit,good⟩ := select_edges_in hc live
  obtain ⟨Q,same⟩ := crit.pairs
  have s : Selected v w g Y Q := by
    refine ⟨h,normal,fun i => ?_,?_⟩
    · rw [same]
      exact (good _ i.property).2
    intro S le
    obtain ⟨e,he,dis⟩ := crit.intact S le
    exact ⟨⟨e,he⟩, by rwa [same]⟩
  have every := s.retains hb room lo
  have card : Q.points.card = Fintype.card α := by rw [every,card_univ]
  have hi : Q.points.card ≤ lower (Fintype.card I) b := exact_bound Q hb room.cutoff_met
  refine ⟨?_,le_antisymm (card.ge.trans hi) lo,
    G,Q,Q.extremal hb room.cutoff_met (lo.trans card.ge),s,same,?_⟩
  · apply eq_univ_of_forall
    exact fun i => s.used (fun j => by rw [same]; exact (good _ j.property).1)
      live (by rw [every]; exact mem_univ _)
  apply eq_univ_of_forall
  intro i
  apply s.used _ live (show i ∈ Q.points by rw [every]; exact mem_univ _)
  intro j x hx
  rw [same] at hx
  exact mem_biUnion.mpr ⟨j.val,j.property,hx⟩

theorem Tests.bound (h : Tests v w b) (hb : 2 ≤ b) (hn : sphereCutoff b ≤ Fintype.card I) :
    Fintype.card α ≤ lower (Fintype.card I) b := by
  by_cases le : Fintype.card α ≤ lower (Fintype.card I) b
  · exact le
  obtain ⟨g,Y,normal⟩ := h.normal
  exact (h.tight normal hb hn (le_of_not_ge le) (h.kept g)).2.1.le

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

theorem from_set {D : Finset (V I)} (minD : minimal (b+1) D) :
    ∃ t, Tests (fun i : ↥D => i.val) t b := by
  let t := fun i => Classical.choose (necessary minD i)
  refine ⟨t,?_,fun i => (Classical.choose_spec (necessary minD i)).1,?_⟩
  · intro y ne
    rw [count]
    exact minD.1 y ne
  intro i
  rw [count]
  exact (Classical.choose_spec (necessary minD i)).2

/-- The maximum size of a minimal positive (b+1)-spanning set in dimension n. -/
theorem exact_sphere {n b : ℕ} (hb : 2 ≤ b) (hn : sphereCutoff b ≤ n) :
    (∃ D : Finset (Fin n → ℝ), minimal (b+1) D ∧ D.card = lower n b) ∧
    ∀ D : Finset (Fin n → ℝ), minimal (b+1) D → D.card ≤ lower n b := by
  have room := eventual hb hn
  refine ⟨example_lower (by omega) (initial room.cutoff_met),?_⟩
  intro D minD
  obtain ⟨t,h⟩ := from_set minD
  have cap := h.bound hb (by rwa [Fintype.card_fin])
  simpa using cap

end Chart
end Exchanges
