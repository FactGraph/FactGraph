import Account

/-!
All finite graphs, then all intersecting set-pair systems with two points on the short side.
-/

open Finset
open scoped Classical
noncomputable section
namespace Two
namespace Graph
variable {α : Type} [Fintype α] [DecidableEq α]
variable (G : Graph α) {e f : Finset α} {x y z : α} {N : ℕ}

theorem at_two (h : G.Fits 2) : G.cost 2 ≤ W 2 := by
  by_cases emp : G.edges = ∅
  · simp [cost,vertices,emp]
  obtain ⟨e,he⟩ := nonempty_iff_ne_empty.mpr emp
  have eq : G.edges = {e} := by
    ext f
    rw [mem_singleton]
    refine ⟨fun hf => ?_,fun hh => hh.symm ▸ he⟩
    by_contra ne
    exact (show ¬3 ≤ 2 by decide) ((G.three he hf ne).trans (h e he))
  have cv : G.vertices.card = 2 := by simpa [vertices,eq] using G.two _ he
  rw [cost,cv,eq,sum_singleton, Nat.sub_eq_zero_of_le (G.lower he)]
  decide

theorem score (hn : 2 ≤ N) (h : G.Fits N) : G.cost N ≤ W N := by
  induction N using Nat.strong_induction_on generalizing G with
  | h N small =>
    by_cases h2 : N = 2
    · subst N; exact G.at_two h
    have hi : ∀ k, ∀ Q : Graph α, Q.edges.card = k → Q.Fits N → Q.cost N ≤ W N := by
      intro k
      induction k using Nat.strong_induction_on with
      | h k few =>
        intro Q eq ok
        by_contra! bad
        apply Q.impossible (N := N)
        refine ⟨by omega,ok,bad,?_,?_⟩
        · exact fun H f => small (N-1) (by omega) H (by omega) f
        · exact fun H lt f => few H.edges.card (by omega) H rfl f
    exact hi _ G rfl h

end Graph

open Exchanges
variable {α ι : Type} [Fintype α] [DecidableEq α] [Fintype ι] {n : ℕ}
variable (P : Family α ι n 2)

def graph : Graph α where
  edges := univ.image P.B
  two := by
    intro e h
    obtain ⟨i,_,rfl⟩ := mem_image.mp h
    exact P.size i

theorem supported (i : ι) : (graph P).rank (P.B i) ≤ (P.S i).card := by
  apply (graph P).smallest (show P.B i ∈ univ.image P.B from mem_image_of_mem P.B (mem_univ i))
  refine ⟨P.sub_B i,?_⟩
  intro f hf ne
  obtain ⟨j,_,rfl⟩ := mem_image.mp hf
  exact P.cross (show i ≠ j from fun h => ne (congrArg P.B h.symm))

theorem pairs : P.points.card ≤ W (n+2) := by
  have fits : (graph P).Fits (n+2) := by
    intro e he
    obtain ⟨i,_,rfl⟩ := mem_image.mp he
    exact (supported P i).trans (P.size_S i).2
  refine P.counted.trans (le_trans ?_ ((graph P).score (by omega) fits))
  have eq : (graph P).vertices = P.U := by
    ext x
    simp [Graph.vertices,graph,Family.U]
  rw [Family.capacity,Graph.cost,eq]
  apply Nat.add_le_add_left
  change _ ≤ ∑ e ∈ univ.image P.B, (n+2-(graph P).rank e)
  rw [sum_image P.unique.injOn]
  exact sum_le_sum fun i _ => Nat.sub_le_sub_left (supported P i) _

end Two
