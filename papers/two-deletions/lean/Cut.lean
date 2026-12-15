import PairsGraph

/-!
Remove a set of edges and discard the vertices that become isolated.
-/

open Finset
open scoped Classical
noncomputable section
namespace Two
namespace Graph
variable {α : Type} [Fintype α] [DecidableEq α]
variable (G : Graph α) {e f : Finset α} {x y z : α} {N : ℕ}

def star (x : α) := G.edges.filter (x ∈ ·)

omit [Fintype α] in
@[simp] theorem at_star : e ∈ G.star x ↔ e ∈ G.edges ∧ x ∈ e := mem_filter

omit [Fintype α] in
theorem star_sub_edges (x : α) : G.star x ⊆ G.edges := filter_subset _ _

theorem star_size (x : α) : (G.star x).card = G.deg x := by
  symm
  refine card_bij (s := G.nb x) (fun y _ => {x,y}) ?_ ?_ ?_
  · exact fun _ hy => G.at_star.mpr ⟨G.neighbour.mp hy,by simp⟩
  · intro a ha b _ eq
    change ({x,a} : Finset α) = {x,b} at eq
    have : a ∈ ({x,b} : Finset α) := by rw [←eq]; simp
    exact mem_singleton.mp ((mem_insert.mp this).resolve_left (G.distinct (G.neighbour.mp ha)).symm)
  · intro f hf
    obtain ⟨he,hx⟩ := G.at_star.mp hf
    obtain ⟨y,rfl⟩ := G.at_vertex he hx
    exact ⟨y,G.neighbour.mpr he,rfl⟩

def cut (A : Finset (Finset α)) : Graph α :=
  ⟨G.edges \ A,fun _ h => G.two _ (mem_sdiff.mp h).1⟩

variable {A : Finset (Finset α)}

omit [Fintype α] in
@[simp] theorem kept : e ∈ (G.cut A).edges ↔ e ∈ G.edges ∧ e ∉ A := mem_sdiff

theorem shrink (hf : f ∈ (G.cut A).edges) :
    (G.cut A).rank f ≤ (G.S f ∩ (G.cut A).vertices).card := by
  apply (G.cut A).smallest hf
  have h := (G.kept.mp hf).1
  refine ⟨subset_inter (G.covers h).1 ((G.cut A).inside hf),?_⟩
  intro e he ne
  obtain ⟨a,ha,inS,out⟩ := G.block h (G.kept.mp he).1 ne
  exact ⟨a,ha,mem_inter.mpr ⟨inS,(G.cut A).inside he ha⟩,out⟩

theorem shrink_le (hf : f ∈ (G.cut A).edges) : (G.cut A).rank f ≤ G.rank f :=
  (G.shrink hf).trans (card_le_card inter_subset_left)

theorem shrink_lt (hf : f ∈ (G.cut A).edges) (hx : x ∈ G.S f)
    (gone : x ∉ (G.cut A).vertices) : (G.cut A).rank f < G.rank f :=
  lt_of_le_of_lt (G.shrink hf)
    (card_lt_card ⟨inter_subset_left, fun sub => gone (mem_inter.mp (sub hx)).2⟩)

omit [Fintype α] in
theorem fewer (sub : A ⊆ G.edges) (ne : A.Nonempty) :
    (G.cut A).edges.card < G.edges.card := by
  obtain ⟨e,he⟩ := ne
  exact card_lt_card ⟨fun _ h => (G.kept.mp h).1, fun h => (G.kept.mp (h (sub he))).2 he⟩

omit [Fintype α] in
theorem lost {A : Finset (Finset α)} (old : x ∈ G.vertices)
    (gone : x ∉ (G.cut A).vertices) : (G.star x).Nonempty ∧ G.star x ⊆ A := by
  obtain ⟨e,h,hx⟩ := G.vertex.mp old
  refine ⟨⟨e,G.at_star.mpr ⟨h,hx⟩⟩,?_⟩
  intro f hf
  obtain ⟨hy,hz⟩ := G.at_star.mp hf
  by_contra ha
  exact gone ((G.cut A).vertex.mpr ⟨f,G.kept.mpr ⟨hy,ha⟩,hz⟩)

omit [Fintype α] in
theorem absent (h : G.star x ⊆ A) : x ∉ (G.cut A).vertices := by
  intro hx
  obtain ⟨f,hf,hx⟩ := (G.cut A).vertex.mp hx
  exact (G.kept.mp hf).2 (h (G.at_star.mpr ⟨(G.kept.mp hf).1,hx⟩))

theorem leaf_star (he : {x,y} ∈ G.edges) (hx : G.deg x = 1) :
    G.star x = {{x,y}} := by
  symm
  refine eq_of_subset_of_card_le (singleton_subset_iff.mpr (G.at_star.mpr ⟨he,by simp⟩)) ?_
  rw [G.star_size, hx, card_singleton]

theorem one_gone (e : Finset α) (old : z ∈ G.vertices)
    (gone : z ∉ (G.cut {e}).vertices) : z ∈ e ∧ G.deg z = 1 := by
  obtain ⟨⟨f,hf⟩,sub⟩ := G.lost old gone
  have eq := mem_singleton.mp (sub hf)
  have h := (G.at_star.mp hf).2
  rw [← G.star_size, ← eq]
  exact ⟨h,le_antisymm ((card_le_card sub).trans (by simp)) (card_pos.mpr ⟨_,hf⟩)⟩

/-- Sum an arbitrary saving on the edges that remain. -/
theorem compare {K h : ℕ} (sub : A ⊆ G.edges)
    (loss : G.vertices.card ≤ (G.cut A).vertices.card + h)
    (save : Finset α → ℕ)
    (more : ∀ f ∈ (G.cut A).edges, N-G.rank f + save f ≤ K-(G.cut A).rank f) :
    G.cost N + ∑ f ∈ (G.cut A).edges, save f ≤
      (G.cut A).cost K + h + ∑ f ∈ A, (N-G.rank f) := by
  have total := sum_le_sum more
  rw [sum_add_distrib] at total
  have eq : ∑ f ∈ (G.cut A).edges, (N-G.rank f) + ∑ f ∈ A, (N-G.rank f) =
      ∑ f ∈ G.edges, (N-G.rank f) := sum_sdiff sub
  unfold cost
  omega

end Graph
end Two
