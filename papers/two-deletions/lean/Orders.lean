import Finish

/-!
Measure orders in half-units. A simultaneous finish costs one, a unique finish two.
-/

open Finset
open scoped Classical
noncomputable section
namespace Two
open SmallCovers
namespace Graph
variable {α : Type} [Fintype α] [DecidableEq α]
variable (G : Graph α) {e f : Finset α} {x y z : α} {N : ℕ}

def mult (t : Move α) : ℝ := if t.2.2 ∈ G.nb t.2.1 then 1 else 2

theorem overlap (o : Order α) : ∑ t ∈ G.marks o, G.mult t ≤ 2 := by
  by_cases emp : G.marks o = ∅
  · simp [emp]
  obtain ⟨⟨x,y,z⟩,m⟩ := nonempty_iff_ne_empty.mpr emp
  have a := G.finish m
  have sub : G.marks o ⊆ {⟨x,y,z⟩, ⟨z,y,x⟩} := by
    rintro ⟨u,v,w⟩ h
    rcases a.pair (G.finish h) with eq|⟨eq,_⟩
    · exact mem_insert.mpr (.inl eq)
    exact mem_insert.mpr (.inr (mem_singleton.mpr eq))
  by_cases near : z ∈ G.nb y
  · have all : ∀ t ∈ G.marks o, G.mult t = 1 := by
      intro t ht
      rcases mem_insert.mp (sub ht) with rfl|u
      · exact if_pos near
      rw [mem_singleton.mp u]
      exact if_pos (G.neighbour.mpr (G.flip a.edge))
    rw [sum_congr rfl all, sum_const, nsmul_eq_mul,mul_one]
    have hi := card_le_card sub
    have le : (G.marks o).card ≤ 2 := hi.trans ((card_insert_le _ _).trans (by simp))
    exact_mod_cast le
  have eq : G.marks o = {⟨x,y,z⟩} := by
    refine Subset.antisymm ?_ (singleton_subset_iff.mpr m)
    rintro ⟨u,v,w⟩ h
    exact mem_singleton.mpr ((a.pair (G.finish h)).resolve_right fun h => near h.2)
  rw [eq,sum_singleton]
  exact le_of_eq (if_neg near)

def taken := G.edges.biUnion (fun e => orders (G.S e) e)

theorem taken_size : G.taken.card = ∑ e ∈ G.edges, (orders (G.S e) e).card := by
  apply card_biUnion
  intro e he f hf ne
  obtain ⟨x,hx,h1,h2⟩ := G.block he hf ne.symm
  obtain ⟨y,hy,h3,h4⟩ := G.block hf he ne
  apply disjoint_left.mpr
  intro o ho ho'
  exact ((order_mem _ _ o).mp ho _ hy _ h1 h2).asymm
    ((order_mem _ _ o).mp ho' _ hx _ h3 h4)

theorem budget :
    2*(G.taken.card : ℝ) + (∑ t ∈ G.moves, G.mult t * ((G.event t).card : ℝ)) ≤
      2*(Fintype.card (Order α) : ℝ) := by
  have bound (o : Order α) : (if o ∈ G.taken then (2 : ℝ) else 0) +
      ∑ t ∈ G.marks o, G.mult t ≤ 2 := by
    split
    next hit =>
      obtain ⟨e,he,win⟩ := mem_biUnion.mp hit
      have empty : G.marks o = ∅ := by
        apply eq_empty_of_forall_notMem
        rintro ⟨u,v,w⟩ m
        exact (G.finish m).blocks he win
      simp [empty]
    simpa using G.overlap o
  have total := sum_le_sum (s := univ) fun o _ => bound o
  have eq : (∑ t ∈ G.moves, G.mult t * ((G.event t).card : ℝ)) =
      ∑ o : Order α, ∑ t ∈ G.marks o, G.mult t := by
    unfold marks
    simp only [sum_filter]
    rw [sum_comm (s := univ)]
    refine sum_congr rfl fun t _ => ?_
    rw [← sum_filter, filter_mem_eq_inter,univ_inter, sum_const,nsmul_eq_mul,mul_comm]
  rw [sum_add_distrib,← sum_filter,filter_mem_eq_inter,univ_inter,sum_const,nsmul_eq_mul,
    sum_const,nsmul_eq_mul,card_univ] at total
  rw [eq]
  linarith only [total]

end Graph
end Two
