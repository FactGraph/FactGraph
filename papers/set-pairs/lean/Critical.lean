import Parameters
import Affine

/-!
Two classical reductions. These are the critical subfamilies used in
SmallCovers.compress and Tolerance.extract, now keeping the intermediate
sizes so that matching bounds imply three other exact maxima.
-/

open Finset SmallCovers Tolerance
open scoped Classical
noncomputable section
namespace Exchanges
variable {α : Type} [DecidableEq α] {n d b m : ℕ}

/-- A rank-at-most-n hypergraph with transversal number b+1,
which drops on removing any edge. The ground set is the union. -/
structure EdgeCritical (n b : ℕ) (G : Finset (Finset α)) : Prop where
  rank : ∀ e ∈ G, e.card ≤ n
  inhabited : ∀ e ∈ G, e.Nonempty
  intact : robust b G
  removal : ∀ e ∈ G, ¬robust b (G.erase e)

def edgeSize (n b m : ℕ) : Prop :=
  ∃ G : Finset (Finset (Fin m)), EdgeCritical n b G ∧ G.biUnion id = univ

/-- Tuza's reduction. A transversal of the other edges is disjoint from
its own edge and has size exactly b. -/
theorem EdgeCritical.pairs {G : Finset (Finset α)} (data : EdgeCritical n b G) :
    ∃ P : Family α ↥G n b, ∀ i, P.E i = i.val := by
  let E := fun e : ↥G => e.val
  have cert (i : ↥G) : ∃ B : Finset α, B.card = b ∧ Disjoint (E i) B ∧
      ∀ j : ↥G, j ≠ i → ¬ Disjoint (E j) B := by
    have lost := data.removal i.val i.property
    unfold robust at lost
    push Not at lost
    obtain ⟨B, le, hits⟩ := lost
    have only (S : Finset α) (hb : B ⊆ S) (hs : S.card ≤ b) : Disjoint (E i) S := by
      obtain ⟨e, he, dis⟩ := data.intact S hs
      by_cases eq : e = i.val
      · rw [eq] at dis
        exact dis
      exact (hits e (mem_erase.mpr ⟨eq, he⟩) (Disjoint.mono_right hb dis)).elim
    have size : B.card = b := by
      by_contra hn
      obtain ⟨x,hx⟩ := data.inhabited _ i.property
      have grow : (insert x B).card ≤ b := (card_insert_le _ _).trans (by omega)
      exact disjoint_left.mp (only _ (subset_insert _ _) grow) hx (mem_insert_self _ _)
    exact ⟨B, size, only B (Subset.refl _) le, fun j hn =>
      hits j.val (mem_erase.mpr ⟨fun he => hn (Subtype.ext he), j.property⟩)⟩
  let B := fun i => Classical.choose (cert i)
  have hB := fun i => Classical.choose_spec (cert i)
  exact ⟨⟨E, B, fun i => data.rank _ i.property, fun i => (hB i).1,
    fun i => (hB i).2.1, fun i j ne => (hB j).2.2 i ne⟩, fun _ => rfl⟩

theorem edge_cap (hb : 2 ≤ b) (hn : cutoff b ≤ n) (h : edgeSize n b m) :
    m ≤ Growth.lower n b := by
  obtain ⟨G,data,covers⟩ := h
  obtain ⟨P, same⟩ := data.pairs
  have sub : univ ⊆ univ.biUnion P.B ∪ univ.biUnion P.E := by
    intro v hv
    rw [← covers] at hv
    obtain ⟨e,he,mem⟩ := mem_biUnion.mp hv
    refine mem_union_right _ (mem_biUnion.mpr ⟨⟨e,he⟩,mem_univ _,?_⟩)
    rwa [same]
  simpa using (card_le_card sub).trans (exact_bound P hb hn)

/-- Take a minimal choice of Helly contradictions and keep their union. -/
theorem select_edges {F : Fin m → Set (Space d)} (cv : ∀ i, Convex ℝ (F i))
    (crit : critical b F univ) :
    ∃ G : Finset (Finset (Fin m)), (∀ C ∈ G, ¬(⋂ i ∈ C, F i).Nonempty) ∧
      EdgeCritical (d+1) b G ∧ G.biUnion id = univ := by
  let S := (univ : Finset (Fin m))
  have full := crit.1
  have convex : ∀ i ∈ S, Convex ℝ (F i) := fun i _ => cv i
  let edges := S.powerset.filter (fun e =>
    e.card ≤ d+1 ∧ ¬(⋂ i ∈ e, F i).Nonempty)
  have small : ∀ e ∈ edges, e.card ≤ d+1 := fun _ h => (mem_filter.mp h).2.1
  have nonempty : ∀ e ∈ edges, e.Nonempty := by
    intro e h
    by_contra empty
    apply (mem_filter.mp h).2.2
    exact ⟨0, Set.mem_iInter₂.mpr (fun i hi => (empty ⟨i,hi⟩).elim)⟩
  have keep : robust b edges := by
    intro X budget
    have cv : ∀ i ∈ S \ X, Convex ℝ (F i) :=
      fun i hi => convex i (mem_sdiff.mp hi).1
    have fail : ¬(⋂ i ∈ S \ X, F i).Nonempty := by
      rintro ⟨x,hx⟩
      obtain ⟨j,hj,notX⟩ := exists_mem_notMem_of_card_lt_card
        ((Nat.lt_succ_of_le budget).trans_le (full x))
      exact (miss.mp hj).2 (Set.mem_iInter₂.mp hx j (mem_sdiff.mpr ⟨(miss.mp hj).1,notX⟩))
    have chosen := mt (Convex.helly_theorem' cv) fail
    push Not at chosen
    obtain ⟨e, sub, size, eq⟩ := chosen
    rw [show Module.finrank ℝ (Space d) = d by simp [Space]] at size
    refine ⟨e, mem_filter.mpr ⟨mem_powerset.mpr (sub.trans sdiff_subset), size, ?_⟩, ?_⟩
    · rw [eq]
      simp
    · exact disjoint_left.mpr (fun _ hi => (mem_sdiff.mp (sub hi)).2)
  let choices := edges.powerset.filter (robust b)
  have start : edges ∈ choices := mem_filter.mpr ⟨mem_powerset.mpr (Subset.refl _), keep⟩
  obtain ⟨G, good, least⟩ := exists_min_image choices card ⟨edges, start⟩
  have sub := mem_powerset.mp (mem_filter.mp good).1
  have saved : robust b G := (mem_filter.mp good).2
  refine ⟨G, fun _ h => (mem_filter.mp (sub h)).2.2, ⟨fun e he => small _ (sub he), fun e he => nonempty _ (sub he), saved, ?_⟩, ?_⟩
  · intro e he left
    have ok : G.erase e ∈ choices :=
      mem_filter.mpr ⟨mem_powerset.mpr ((erase_subset _ _).trans sub), left⟩
    exact (not_le_of_gt (card_erase_lt_of_mem he)) (least _ ok)
  · by_contra no
    apply crit.2 _ (Finset.ssubset_iff_subset_ne.mpr ⟨subset_univ _, no⟩)
    intro x
    by_contra! few
    obtain ⟨e, he, dis⟩ := saved _ (Nat.le_of_lt_succ few)
    apply (mem_filter.mp (sub he)).2.2
    refine ⟨x, Set.mem_iInter₂.mpr ?_⟩
    intro i hi
    by_contra absent
    exact disjoint_left.mp dis hi (miss.mpr ⟨mem_biUnion.mpr ⟨e,he,hi⟩, absent⟩)

theorem convex_to_edge (h : convexSize d b m) : edgeSize (d+1) b m := by
  obtain ⟨_,cv,crit⟩ := h
  obtain ⟨G,_,data⟩ := select_edges cv crit
  exact ⟨G,data⟩

/-- The exact Helly number with b exceptions. Proper affine half-spaces
already attain the maximum. The critical hypergraph bound is also attained. -/
theorem exact_helly (hb : 2 ≤ b) (hd : cutoff b ≤ d+1) :
    IsGreatest {r | halfSize d b r} (Growth.lower (d+1) b) ∧
    IsGreatest {r | convexSize d b r} (Growth.lower (d+1) b) ∧
    IsGreatest {r | edgeSize (d+1) b r} (Growth.lower (d+1) b) := by
  have attain := optimized (show 1 ≤ b by omega) (initial hd)
  have more := include_half attain
  have top := convex_to_edge more
  exact ⟨⟨attain, fun _ h => edge_cap hb hd (convex_to_edge (include_half h))⟩,
    ⟨more, fun _ h => edge_cap hb hd (convex_to_edge h)⟩,
    ⟨top, fun _ h => edge_cap hb hd h⟩⟩

end Exchanges
