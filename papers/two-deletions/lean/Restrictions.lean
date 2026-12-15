import Payments

/-!
The size of the set on which the three specified entries must come first.
-/

open Finset
open scoped Classical
noncomputable section
namespace Two
namespace Graph
variable {α : Type} [Fintype α] [DecidableEq α]
variable (G : Graph α) {e f : Finset α} {x y z : α} {N : ℕ}

def scope (x y z : α) : Finset α :=
  if z ∈ G.nb y then G.S {z,y} ∪ G.nb x else G.S {x,y} ∪ G.nb z

theorem scope_joint (he : {x,y} ∈ G.edges) (m : z ∈ G.nb y) :
    (G.scope x y z).card + 1 ≤ G.rank {z,y} + G.deg x := by
  have atY : y ∈ G.S {z,y} ∩ G.nb x :=
    mem_inter.mpr ⟨G.inS' (G.flip (G.neighbour.mp m)),G.neighbour.mpr he⟩
  rw [scope,if_pos m,rank,deg, ← card_union_add_card_inter]
  exact Nat.add_le_add_left (card_pos.mpr ⟨_,atY⟩) _

/-- Neighbours of an outside point are blockers and cannot be either endpoint. -/
theorem outside (he : {x,y} ∈ G.edges) (off : z ∉ G.S {x,y}) :
    G.nb z ⊆ G.S {x,y} ∧ x ∉ G.nb z ∧ y ∉ G.nb z := by
  have a : x ∉ G.nb z := fun m => off
    (G.star_sub he (mem_insert_self _ _) (G.neighbour.mpr (G.flip (G.neighbour.mp m))))
  have b : y ∉ G.nb z := fun m => off
    (G.star_sub he (by simp) (G.neighbour.mpr (G.flip (G.neighbour.mp m))))
  refine ⟨?_,a,b⟩
  intro t ht
  have ne : ({z,t} : Finset α) ≠ {x,y} := by
    intro eq
    exact off ((G.covers he).1 (by rw [← eq];simp))
  obtain ⟨v,hv,hs,_⟩ := G.block he (G.neighbour.mp ht) ne
  have eq := mem_singleton.mp ((mem_insert.mp hv).resolve_left (by rintro rfl; exact off hs))
  exact eq ▸ hs

theorem out_degree (h : G.First N) (he : {x,y} ∈ G.edges) (w : α) :
    (G.nb w \ G.S {x,y}).card ≤ M N := by
  let A := G.nb w \ G.S {x,y}
  by_cases empty : A = ∅
  · exact show A.card ≤ M N from by simp [empty]
  obtain ⟨z,hz⟩ := nonempty_iff_ne_empty.mpr empty
  obtain ⟨near,off⟩ := mem_sdiff.mp hz
  have f := G.flip (G.neighbour.mp near)
  obtain ⟨sub,nx,ny⟩ := G.outside he off
  have ne : ({x,y} : Finset α) ≠ {z,w} := by
    intro eq
    exact off ((G.covers he).1 (by rw [eq];simp))
  obtain ⟨i,hi,m,_⟩ := G.block f he ne
  have dis : Disjoint A (G.nb z) :=
    disjoint_left.mpr (fun _ hu hv => (mem_sdiff.mp hu).2 (sub hv))
  have ad : A ∪ G.nb z ⊆ G.S {z,w} := union_subset
    (sdiff_subset.trans (G.star_sub f (by simp))) (G.star_sub f (by simp))
  have miss : i ∉ A ∪ G.nb z := by
    intro inU
    rcases mem_union.mp inU with u|v
    · exact (mem_sdiff.mp u).2 ((G.covers he).1 hi)
    simp only [mem_insert,mem_singleton] at hi
    rcases hi with rfl|rfl
    · exact nx v
    exact ny v
  have lt : (A ∪ G.nb z).card < G.rank {z,w} :=
    card_lt_card ⟨ad, fun incl => miss (incl m)⟩
  rw [card_union_of_disjoint dis] at lt
  change A.card + G.deg z < G.rank {z,w} at lt
  have max := G.max_rank h f
  have pos := G.positive f
  change A.card ≤ M N
  apply M_bound
  by_cases l : G.deg z = 1
  · have a : A.card ≤ G.deg w := card_le_card sdiff_subset
    have b := G.leaf_degree h f l
    omega
  omega

theorem scope_single (h : G.First N) (he : {x,y} ∈ G.edges) (m : z ∉ G.nb y) :
    (G.scope x y z).card ≤ G.rank {x,y}+M N := by
  rw [scope, if_neg m, union_comm, ← sdiff_union_self_eq_union]
  exact (card_union_le _ _).trans ((Nat.add_le_add (G.out_degree h he z)
    (le_refl (G.rank {x,y}))).trans (le_of_eq (Nat.add_comm _ _)))

/-- The specified set, minus the two earlier vertices, covers every edge. -/
private theorem stays (he : {x,y} ∈ G.edges) (ne : z ≠ y) (gap : {x,z} ∉ G.edges)
    (hf : f ∈ G.edges) : ∃ i ∈ f, i ∈ G.S {x,y} ∪ G.nb z ∧ i ≠ x ∧ i ≠ z := by
  by_cases m : z ∈ f
  · obtain ⟨a,rfl⟩ := G.at_vertex hf m
    exact ⟨a,by simp,mem_union_right _ (G.neighbour.mpr hf),
      by rintro rfl; exact gap (G.flip hf), (G.distinct hf).symm⟩
  by_cases eq : f = {x,y}
  · subst f
    exact ⟨y,by simp,mem_union_left _ (G.inS' he),(G.distinct he).symm,ne.symm⟩
  obtain ⟨i,hi,inS,off⟩ := G.block he hf eq
  exact ⟨i,hi,mem_union_left _ inS,by rintro rfl; exact off (by simp),
    by rintro rfl; exact m hi⟩

theorem still_covers (he : {x,y} ∈ G.edges) (hz : z ∈ G.holes x y) (hf : f ∈ G.edges) :
    ∃ i ∈ f, i ∈ G.scope x y z ∧ i ≠ x ∧ i ≠ z := by
  have gap := (G.hole.mp hz).2.2
  unfold scope
  split
  next m =>
    have ne : {z,x} ∉ G.edges := fun fl => gap (G.flip fl)
    obtain ⟨i,hi,a,b,c⟩ := G.stays (G.flip (G.neighbour.mp m)) (G.distinct he) ne hf
    exact ⟨i,hi,a,c,b⟩
  exact G.stays he (fun eq => G.hole_off he hz (by simp [eq])) gap hf

theorem scope_set (he : {x,y} ∈ G.edges) (hz : z ∈ G.holes x y) :
    ({x,y,z} : Finset α) ⊆ G.scope x y z ∧ G.nb y ⊆ G.scope x y z := by
  have near := G.neighbour.mpr (G.flip he)
  unfold scope
  split
  next m =>
    have f := G.flip (G.neighbour.mp m)
    have sub := G.star_sub f (show y ∈ ({z,y} : Finset α) by simp)
    exact ⟨insert_subset (mem_union_left _ (sub near))
      (insert_subset (mem_union_left _ (G.inS' f)) (singleton_subset_iff.mpr
      (mem_union_left _ (G.inS f)))), sub.trans subset_union_left⟩
  exact ⟨insert_subset (mem_union_left _ (G.inS he))
    (insert_subset (mem_union_left _ (G.inS' he))
    (singleton_subset_iff.mpr (mem_union_left _ (G.hole.mp hz).1))),
    (G.star_sub he (show y ∈ ({x,y} : Finset α) by simp)).trans subset_union_left⟩

end Graph
end Two
