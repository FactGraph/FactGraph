import Minimal
import PricesLarge

/-!
Delete the centre of a star containing a leaf. One other small support suffices.
-/

open Finset
open scoped Classical
noncomputable section
namespace Two
namespace Graph
variable {α : Type} [Fintype α] [DecidableEq α]
variable (G : Graph α) {e f : Finset α} {x y z : α} {N : ℕ}

theorem orphan (old : z ∈ G.vertices) (gone : z ∉ (G.cut (G.star y)).vertices)
    (ne : z ≠ y) : {z,y} ∈ G.edges ∧ G.deg z = 1 := by
  obtain ⟨⟨f,hf⟩,sub⟩ := G.lost old gone
  have both (e) (he : e ∈ G.star z) : e = {z,y} := by
    have hy := (G.at_star.mp (sub he)).2
    obtain ⟨v,rfl⟩ := G.at_vertex (G.at_star.mp he).1 (G.at_star.mp he).2
    rw [mem_singleton.mp ((mem_insert.mp hy).resolve_left ne.symm)]
  have eq : G.star z = {{z,y}} := by
    ext e
    rw [mem_singleton]
    exact ⟨both e, fun q => (q.trans (both f hf).symm).symm ▸ hf⟩
  rw [←G.star_size,eq,card_singleton]
  exact ⟨(both f hf) ▸ (G.at_star.mp hf).1,rfl⟩

theorem at_center (h : G.First N) (he : {x,y} ∈ G.edges) (hx : G.deg x = 1)
    {l : ℕ} (loss : G.vertices.card ≤ (G.cut (G.star y)).vertices.card + l) :
    W N < W (N-1) + l + ∑ f ∈ G.star y, (N-G.rank f) := by
  let H := G.cut (G.star y)
  have yout : y ∉ H.vertices := G.absent (Subset.refl _)
  have xout : x ∉ H.vertices := by
    apply G.absent
    rw [G.leaf_star he hx]
    exact singleton_subset_iff.mpr (G.at_star.mpr ⟨he,by simp⟩)
  have drop (f) (hf : f ∈ H.edges) : H.rank f < G.rank f := by
    have ne : ({x,y} : Finset α) ≠ f := fun eq =>
      (G.kept.mp hf).2 (eq ▸ G.at_star.mpr ⟨he,by simp⟩)
    obtain ⟨z,hz,hz',_⟩ := G.block (G.kept.mp hf).1 he ne
    apply G.shrink_lt hf hz'
    simp only [mem_insert,mem_singleton] at hz
    rcases hz with rfl|rfl
    · exact xout
    exact yout
  have low : H.cost (N-1) ≤ W (N-1) := by
    apply h.prev
    intro f hf
    have := drop f hf
    have := h.fits _ (G.kept.mp hf).1
    omega
  have more := G.compare (N := N) (K := N-1) (G.star_sub_edges y) loss (fun _ => 0)
    (fun f hf => by have := drop f hf; unfold H at this; simp only [add_zero]; omega)
  simp only [sum_const_zero, add_zero] at more
  exact (lt_of_lt_of_le h.bad more).trans_le
    (Nat.add_le_add_right (Nat.add_le_add_right low l) _)

theorem leaf_step (h : G.First N) (he : {x,y} ∈ G.edges) (hx : G.deg x = 1) :
    W N ≤ W (N-1) + G.deg y * (N-G.rank {x,y}+1) := by
  let H := G.cut (G.star y)
  have loss : G.vertices.card ≤ H.vertices.card + (G.deg y+1) := by
    have sub : G.vertices ⊆ H.vertices ∪ insert y (G.nb y) := by
      intro z hz
      by_cases m : z ∈ H.vertices
      · exact mem_union_left _ m
      apply mem_union_right
      by_cases n : z = y
      · exact mem_insert.mpr (.inl n)
      exact mem_insert_of_mem (G.neighbour.mpr (G.flip (G.orphan hz m n).1))
    exact (card_le_card sub).trans ((card_union_le _ _).trans
      (Nat.add_le_add_left (card_insert_le _ _) _))
  have low := G.at_center h he hx loss
  have upper : ∑ f ∈ G.star y, (N-G.rank f) ≤ ∑ _ ∈ G.star y, (N-G.rank {x,y}) :=
    sum_le_sum fun _ hf => Nat.sub_le_sub_left (G.leaf_support he hx hf) _
  rw [sum_const, smul_eq_mul,G.star_size] at upper
  rw [mul_add,mul_one]
  omega

theorem max_rank (h : G.First N) (he : e ∈ G.edges) : G.rank e < N := by
  obtain ⟨x,y,_,rfl⟩ := G.split he
  have one {a b : α} (m : {a,b} ∈ G.edges) (l : G.deg a = 1) : G.rank {a,b} < N := by
    by_contra! no
    have lim := G.leaf_degree h m l
    have step := G.leaf_step h m l
    rw [Nat.sub_eq_zero_of_le no,Nat.zero_add,mul_one] at step
    have := incr h.slots
    omega
  by_cases hx : G.deg x = 1
  · exact one he hx
  by_cases hy : G.deg y = 1
  · rw [pair_comm]
    exact one (G.flip he) hy
  exact G.not_full h he hx hy

/-- When the previous bound is too small, another edge attains the same size. -/
theorem another (h : G.First N) (he : {x,y} ∈ G.edges) (hx : G.deg x = 1)
    (need : tie N (G.rank {x,y}) (G.deg y) = 1) :
    ∃ z ∈ G.nb y, z ≠ x ∧ G.rank {z,y} = G.rank {x,y} := by
  by_contra! no
  let H := G.cut (G.star y)
  have longer (f) (m : f ∈ G.star y) (ne : f ≠ {x,y}) : G.rank {x,y} < G.rank f := by
    apply lt_of_le_of_ne (G.leaf_support he hx m)
    obtain ⟨hf,hy⟩ := G.at_star.mp m
    obtain ⟨z,rfl⟩ := G.at_vertex hf hy
    rw [pair_comm y z] at ne ⊢
    exact Ne.symm (no z (G.neighbour.mpr hf) (by rintro rfl; exact ne rfl))
  have loss : G.vertices.card ≤ H.vertices.card + 2 := by
    have sub : G.vertices ⊆ H.vertices ∪ {x,y} := by
      intro z hz
      by_cases m : z ∈ H.vertices
      · exact mem_union_left _ m
      apply mem_union_right
      by_contra off
      obtain ⟨n,k⟩ := G.orphan hz m (by rintro rfl; exact off (by simp))
      exact not_lt_of_ge (G.leaf_support n k (G.at_star.mpr ⟨he,by simp⟩))
        (longer {z,y} (G.at_star.mpr ⟨n,by simp⟩) (by intro e; apply off; rw [←e];simp))
    exact (card_le_card sub).trans ((card_union_le _ _).trans (by rw [G.two _ he]))
  have low := G.at_center h he hx loss
  have m : {x,y} ∈ G.star y := G.at_star.mpr ⟨he,by simp⟩
  have upper : ∑ f ∈ (G.star y).erase {x,y}, (N-G.rank f) ≤
      ∑ _ ∈ (G.star y).erase {x,y}, (N-G.rank {x,y}-1) :=
    sum_le_sum fun f hf => by
      obtain ⟨ne,good⟩ := mem_erase.mp hf
      have := longer f good ne
      omega
  have count := card_erase_add_one m
  rw [G.star_size] at count
  rw [sum_const,smul_eq_mul] at upper
  rw [← add_sum_erase _ _ m] at low
  unfold tie at need
  split at need
  next bound =>
    rw [← count,add_mul,one_mul] at bound
    have := G.max_rank h he
    omega
  contradiction

end Graph
end Two
