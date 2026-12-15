import Cut

/-!
Properties of a counterexample minimal in the slot count and then the number of edges.
-/

open Finset
open scoped Classical
noncomputable section
namespace Two
namespace Graph
variable {α : Type} [Fintype α] [DecidableEq α]
variable (G : Graph α) {e f : Finset α} {x y z : α} {N : ℕ}

structure First (N : ℕ) : Prop where
  slots : 3 ≤ N
  fits : G.Fits N
  bad : W N < G.cost N
  prev : ∀ H : Graph α, H.Fits (N-1) → H.cost (N-1) ≤ W (N-1)
  fewer : ∀ H : Graph α, H.edges.card < G.edges.card → H.Fits N → H.cost N ≤ W N

theorem others (h : G.First N) (he : e ∈ G.edges) : ∃ f ∈ G.edges, f ≠ e := by
  by_contra! no
  have eq : G.edges = {e} := by
    ext f
    rw [mem_singleton]
    exact ⟨no f,fun q => q.symm ▸ he⟩
  have cv : G.vertices.card = 2 := by simpa [vertices,eq] using G.two _ he
  have cost : G.cost N = 2+(N-G.rank e) := by rw [cost,cv,eq,sum_singleton]
  have := h.bad
  have := size_le (show 2 ≤ N from (show 2 ≤ 3 by decide).trans h.slots)
  have := G.lower he
  have := h.slots
  omega

theorem min_rank (h : G.First N) (he : e ∈ G.edges) : 3 ≤ G.rank e := by
  obtain ⟨_,hf,hne⟩ := G.others h he
  exact G.three he hf hne

theorem after_one (h : G.First N) (he : e ∈ G.edges) :
    (G.cut {e}).cost N ≤ W N := by
  apply h.fewer _ (G.fewer (singleton_subset_iff.mpr he) (singleton_nonempty _))
  intro f hf
  exact (G.shrink_le hf).trans (h.fits _ (G.kept.mp hf).1)

theorem not_full (h : G.First N) (he : {x,y} ∈ G.edges)
    (hx : G.deg x ≠ 1) (hy : G.deg y ≠ 1) : G.rank {x,y} < N := by
  have sub : G.vertices ⊆ (G.cut {{x,y}}).vertices := by
    intro z hz
    by_contra gone
    obtain ⟨m,d⟩ := G.one_gone _ hz gone
    simp only [mem_insert,mem_singleton] at m
    rcases m with rfl|rfl
    · exact hx d
    exact hy d
  have more := G.compare (N := N) (K := N) (h := 0) (singleton_subset_iff.mpr he)
    (card_le_card sub) (fun _ => 0) (fun _ hf => Nat.sub_le_sub_left (G.shrink_le hf) _)
  simp only [sum_const_zero, add_zero, sum_singleton] at more
  have := G.after_one h he
  have := h.bad
  omega

theorem leaf_degree (h : G.First N) (he : {x,y} ∈ G.edges)
    (hx : G.deg x = 1) : G.deg y ≤ N-G.rank {x,y}+1 := by
  by_cases hy : G.deg y = 1
  · omega
  let H := G.cut {{x,y}}
  have loss : G.vertices.card ≤ H.vertices.card + 1 := by
    have sub : G.vertices ⊆ insert x H.vertices := by
      intro z hz
      by_cases m : z ∈ H.vertices
      · exact mem_insert_of_mem m
      obtain ⟨mem,d⟩ := G.one_gone {x,y} hz m
      exact mem_insert.mpr (Or.inl ((mem_insert.mp mem).resolve_right fun t =>
        hy ((mem_singleton.mp t) ▸ d)))
    exact (card_le_card sub).trans (card_insert_le _ _)
  have off : x ∉ H.vertices := G.absent (G.leaf_star he hx).le
  have save (f : Finset α) (hf : f ∈ H.edges) :
      N - G.rank f + (if y ∈ f then 1 else 0) ≤ N - H.rank f := by
    have lt := h.fits _ (G.kept.mp hf).1
    split
    next hy =>
      have atx := G.star_sub (G.kept.mp hf).1 hy (G.neighbour.mpr (G.flip he))
      have drop : H.rank f < G.rank f := G.shrink_lt hf atx off
      omega
    next => exact Nat.sub_le_sub_left (G.shrink_le hf) _
  have more := G.compare (singleton_subset_iff.mpr he) loss _ save
  have eq : H.edges.filter (y ∈ ·) = (G.star y).erase {x,y} := by
    ext f
    simp [H,and_assoc,and_comm]
  have card := card_erase_add_one (G.at_star.mpr (show {x,y} ∈ G.edges ∧ y ∈ ({x,y} : Finset α)
    from ⟨he,by simp⟩))
  rw [G.star_size] at card
  change G.cost N + (∑ f ∈ H.edges, if y ∈ f then 1 else 0) ≤ H.cost N + 1 + _ at more
  rw [← sum_filter,eq,sum_singleton,sum_const, smul_eq_mul,mul_one] at more
  have l : H.cost N ≤ W N := G.after_one h he
  have := h.bad
  omega

theorem leaf_support (he : {x,y} ∈ G.edges) (hx : G.deg x = 1)
    (hf : f ∈ G.star y) : G.rank {x,y} ≤ G.rank f := by
  obtain ⟨mem,atY⟩ := G.at_star.mp hf
  have outside (g : Finset α) (hg : g ∈ G.edges) (ne : g ≠ {x,y}) : x ∉ g := by
    intro inG
    have : g ∈ G.star x := G.at_star.mpr ⟨hg,inG⟩
    rw [G.leaf_star he hx] at this
    exact ne (mem_singleton.mp this)
  apply G.smallest he (s := G.S f)
  refine ⟨insert_subset (G.star_sub mem atY (G.neighbour.mpr (G.flip he)))
    (singleton_subset_iff.mpr ((G.covers mem).1 atY)),?_⟩
  intro g hg ne
  by_cases eq : g = f
  · obtain ⟨v,hv,off⟩ := G.cross he hg ne
    exact ⟨v,hv,(G.covers mem).1 (eq ▸ hv),off⟩
  obtain ⟨v,hv,inside,off⟩ := G.block mem hg eq
  refine ⟨v,hv,inside,?_⟩
  simp only [mem_insert,mem_singleton]
  rintro (rfl|rfl)
  · exact outside g hg ne hv
  exact off atY

end Graph
end Two
