import Restrictions

/-!
Classify an unused order by the vertex at which the first edge finishes.
-/

open Finset
open scoped Classical
noncomputable section
namespace Two
open SmallCovers Exchanges
namespace Graph
variable {α : Type} [Fintype α] [DecidableEq α]
variable (G : Graph α) {e f : Finset α} {x y z : α} {N : ℕ}

abbrev Move (α : Type) := Σ _ : α, Σ _ : α, α

def moves : Finset (Move α) :=
  G.vertices.sigma (fun a => (G.nb a).sigma (G.holes a))

def event (t : Move α) : Finset (Order α) :=
  lastOrders (G.scope t.1 t.2.1 t.2.2) {t.1,t.2.1,t.2.2} t.2.1

def marks (o : Order α) := G.moves.filter fun t => o ∈ G.event t

theorem valid (m : (⟨x,y,z⟩ : Move α) ∈ G.moves) :
    {x,y} ∈ G.edges ∧ z ∈ G.holes x y := by
  obtain ⟨h,i⟩ := mem_sigma.mp (mem_sigma.mp m).2
  exact ⟨G.neighbour.mp h,i⟩

variable {o : Order α} {x' y' z' : α}

structure Finish (o : Order α) (x y z : α) : Prop where
  edge : {x,y} ∈ G.edges
  missed : z ∈ G.holes x y
  low : o x < o y
  earlier : o z < o y
  earliest : ∀ f ∈ G.edges, ∃ v ∈ f, o y ≤ o v
  only : ∀ v ∈ G.scope x y z, o v < o y → v = x ∨ v = z

theorem finish (m : (⟨x,y,z⟩ : Move α) ∈ G.marks o) : G.Finish o x y z := by
  obtain ⟨valid,inside⟩ := mem_filter.mp m
  obtain ⟨he,hz⟩ := G.valid valid
  change o ∈ lastOrders (G.scope x y z) {x,y,z} y at inside
  obtain ⟨front,last⟩ := mem_filter.mp inside
  have early := (order_mem _ _ _).mp front
  have off := G.hole_off he hz
  have zy : z ≠ y := by rintro rfl; exact off (by simp)
  have only (i) (hi : i ∈ G.scope x y z) (lt : o i < o y) : i = x ∨ i = z := by
    have u : i ∈ ({x,y,z} : Finset α) := by
      by_contra no
      exact (early y (by simp) i hi no).not_ge lt.le
    simp only [mem_insert,mem_singleton] at u
    rcases u with eq|eq|eq
    · exact .inl eq
    · exact (lt.ne (congrArg o eq)).elim
    exact .inr eq
  refine ⟨he,hz,lt_of_le_of_ne (last x (by simp)) (fun eq => G.distinct he (o.injective eq)),
    lt_of_le_of_ne (last z (by simp)) (fun eq => zy (o.injective eq)),?_,only⟩
  intro f hf
  obtain ⟨i,hi,mem,ne,ne'⟩ := G.still_covers he hz hf
  exact ⟨i,hi,le_of_not_gt (fun lt => (only i mem lt).elim ne ne')⟩

variable {G}

theorem Finish.before (a : G.Finish o x y z) (b : G.Finish o x' y' z') :
    o y ≤ o y' := by
  obtain ⟨i,hi,ge⟩ := a.earliest _ b.edge
  rcases mem_insert.mp hi with rfl|m
  · exact ge.trans b.low.le
  rwa [mem_singleton.mp m] at ge

theorem Finish.one (a : G.Finish o x y z) (i : α) (hi : i ∈ G.nb y)
    (lt : o i < o y) : i = x ∨ i = z :=
  a.only i ((G.scope_set a.edge a.missed).2 hi) lt

theorem Finish.which (a : G.Finish o x y z) (b : G.Finish o x y z') : z = z' := by
  have ne := (G.hole.mp a.missed).2.1
  have ne' := (G.hole.mp b.missed).2.1
  by_cases m : z ∈ G.nb y
  · exact (b.one z m a.earlier).resolve_left ne
  have seen : z' ∈ G.scope x y z := by
    rw [scope,if_neg m]
    exact mem_union_left _ (G.hole.mp b.missed).1
  exact ((a.only _ seen b.earlier).resolve_left ne').symm

theorem Finish.pair (a : G.Finish o x y z) (b : G.Finish o x' y' z') :
    (⟨x',y',z'⟩ : Move α) = ⟨x,y,z⟩ ∨
    ((⟨x',y',z'⟩ : Move α) = ⟨z,y,x⟩ ∧ z ∈ G.nb y) := by
  have eq := o.injective (le_antisymm (b.before a) (a.before b))
  subst y'
  by_cases ne : x' = x
  · subst x'
    rw [a.which b]
    exact .inl rfl
  have m := G.neighbour.mpr (G.flip b.edge)
  have u := (a.one x' m b.low).resolve_left ne
  have v := (b.one x (G.neighbour.mpr (G.flip a.edge)) a.low).resolve_left (Ne.symm ne)
  subst x'
  subst z'
  exact .inr ⟨rfl,m⟩

theorem Finish.blocks (a : G.Finish o x y z) (hf : f ∈ G.edges) :
    o ∉ orders (G.S f) f := by
  intro win
  have first := (order_mem _ _ _).mp win
  by_cases eq : f = {x,y}
  · subst f
    exact (first y (by simp) z (G.hole.mp a.missed).1 (G.hole_off a.edge a.missed)).not_ge
      a.earlier.le
  obtain ⟨i,hi,mem,ne⟩ := G.block hf a.edge (Ne.symm eq)
  obtain ⟨j,hj,ge⟩ := a.earliest f hf
  have bad := ge.trans_lt (first j hj i mem ne)
  rcases mem_insert.mp hi with rfl|h
  · exact bad.not_ge a.low.le
  exact bad.ne (congrArg o (mem_singleton.mp h).symm)

end Graph
end Two
