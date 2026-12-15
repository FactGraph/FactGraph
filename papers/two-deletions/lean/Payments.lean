import Leaf

/-!
Price a directed exchange. Retain x, remove y, try putting z in its place.
-/

open Finset
open scoped Classical
noncomputable section
namespace Two
namespace Graph
variable {α : Type} [Fintype α] [DecidableEq α]
variable (G : Graph α) {e f : Finset α} {x y z : α} {N : ℕ}

def holes (x y : α) := G.S {x,y} \ insert x (G.nb x)

theorem hole : z ∈ G.holes x y ↔ z ∈ G.S {x,y} ∧ z ≠ x ∧ {x,z} ∉ G.edges := by
  simp [holes]

theorem hole_off (he : {x,y} ∈ G.edges) (hz : z ∈ G.holes x y) :
    z ∉ ({x,y} : Finset α) := by
  have h := G.hole.mp hz
  simp only [mem_insert,mem_singleton]
  rintro (rfl|rfl)
  · exact h.2.1 rfl
  exact h.2.2 he

theorem hole_size (he : {x,y} ∈ G.edges) :
    (G.holes x y).card = G.rank {x,y} - 1 - G.deg x := by
  have sub := G.star_sub he (mem_insert_self x _)
  unfold holes
  rw [card_sdiff_of_subset (insert_subset (G.inS he) sub), card_insert_of_notMem (G.not_self x)]
  unfold rank deg
  omega

/-- Neighbours of y other than x are all holes when x is a leaf. -/
theorem common (he : {x,y} ∈ G.edges) (hx : G.deg x = 1) :
    (G.nb y).erase x ⊆ G.holes x y := by
  intro z hz
  obtain ⟨ne,h⟩ := mem_erase.mp hz
  exact G.hole.mpr ⟨G.star_sub he (by simp) h,ne,fun hf =>
    G.not_self y ((G.leaf he hx hf) ▸ h)⟩

def price (N : ℕ) (x y z : α) : ℝ :=
  if z ∈ G.nb y then
    if G.deg x = 1 then H (G.rank {z,y})
    else H (N+G.deg x-2)
  else 2*H (G.rank {x,y}+M N)

def charges (N : ℕ) (x y : α) : ℝ := ∑ z ∈ G.holes x y, G.price N x y z

theorem price_nn (N : ℕ) (x y z : α) : 0 ≤ G.price N x y z := by
  unfold price H
  split_ifs <;> positivity

theorem min_price (h : G.First N) (x y z : α) :
    pay N (G.rank {x,y}) (G.deg x) ≤ G.price N x y z := by
  unfold price pay
  split
  next hz =>
    apply le_trans (min_le_left _ _)
    split
    next hx =>
      have mem := G.flip (G.neighbour.mp hz)
      apply H_anti (G.min_rank h mem)
      have := G.max_rank h mem
      omega
    exact le_rfl
  exact min_le_right _ _

theorem charge_cap (h : G.First N) (he : {x,y} ∈ G.edges) :
    ((G.rank {x,y}-1-G.deg x : ℕ) : ℝ)*pay N (G.rank {x,y}) (G.deg x) ≤ G.charges N x y := by
  have low := sum_le_sum (s := G.holes x y) fun z _ => G.min_price h x y z
  rwa [sum_const,nsmul_eq_mul,G.hole_size he] at low

theorem enough (h : G.First N) (he : {x,y} ∈ G.edges)
    (ok : Side N (G.rank {x,y}) (G.deg x)) :
    ((N-G.rank {x,y} : ℕ) : ℝ) + 2 * share (G.deg x) <
      (T N : ℝ)*(win (G.rank {x,y}) + 2*G.charges N x y) := by
  unfold Side at ok
  rw [mul_assoc 2] at ok
  exact ok.trans_le (mul_le_mul_of_nonneg_left
    (add_le_add (le_refl _) (mul_le_mul_of_nonneg_left (G.charge_cap h he) (by norm_num)))
    (Nat.cast_nonneg _))

private theorem tied_price (h : G.First N) (he : {x,y} ∈ G.edges) (hx : G.deg x = 1) :
    (tie N (G.rank {x,y}) (G.deg y) : ℝ)*H (G.rank {x,y}) +
    ((G.deg y - 1 - tie N (G.rank {x,y}) (G.deg y) : ℕ) : ℝ)*H (N-1) ≤
    ∑ z ∈ (G.nb y).erase x, G.price N x y z := by
  let A := (G.nb y).erase x
  have count : A.card = G.deg y - 1 := by
    exact card_erase_of_mem (G.neighbour.mpr (G.flip he))
  have minimum (z) (hz : z ∈ A) : H (N-1) ≤ G.price N x y z := by
    have m := (mem_erase.mp hz).2
    have f := G.flip (G.neighbour.mp m)
    rw [price, if_pos m, if_pos hx]
    exact H_anti (G.min_rank h f) (Nat.le_sub_one_of_lt (G.max_rank h f))
  by_cases need : tie N (G.rank {x,y}) (G.deg y) = 1
  · obtain ⟨z,hz,ne,eq⟩ := G.another h he hx need
    have m : z ∈ A := mem_erase.mpr ⟨ne,hz⟩
    have bound := sum_le_sum (s := A.erase z) fun w hw => minimum w (mem_of_mem_erase hw)
    rw [sum_const,nsmul_eq_mul, card_erase_of_mem m,count] at bound
    rw [need,Nat.cast_one,one_mul, ← add_sum_erase A _ m,price,if_pos hz,if_pos hx,eq]
    exact add_le_add (le_refl _) bound
  have no : tie N (G.rank {x,y}) (G.deg y) = 0 := by unfold tie at *; split at need <;> simp_all
  have bound := sum_le_sum minimum
  rw [sum_const,nsmul_eq_mul,count] at bound
  simpa only [no,Nat.cast_zero,zero_mul,zero_add,Nat.sub_zero] using bound

theorem leaf_cap (h : G.First N) (he : {x,y} ∈ G.edges) (hx : G.deg x = 1) :
    leafCredit N (G.rank {x,y}) (G.deg y) ≤ G.charges N x y + G.charges N y x := by
  let A := (G.nb y).erase x
  have count : A.card = G.deg y - 1 := card_erase_of_mem (G.neighbour.mpr (G.flip he))
  have rest : ∑ z ∈ G.holes x y \ A, G.price N x y z =
      ((G.rank {x,y}-G.deg y-1 : ℕ) : ℝ)*(2*H (G.rank {x,y}+M N)) := by
    have eq (z) (hz : z ∈ G.holes x y \ A) :
        G.price N x y z = 2 * H (G.rank {x,y}+M N) := by
      obtain ⟨m,notA⟩ := mem_sdiff.mp hz
      exact if_neg (fun hy => notA (mem_erase.mpr ⟨(G.hole.mp m).2.1,hy⟩))
    rw [sum_congr rfl eq,sum_const,nsmul_eq_mul,card_sdiff_of_subset (G.common he hx),
      G.hole_size he,hx,count]
    have := G.positive (G.flip he)
    rw [show G.rank {x,y}-1-1-(G.deg y-1) = G.rank {x,y}-G.deg y-1 by omega]
  have other : G.charges N y x =
      ((G.rank {x,y}-G.deg y-1 : ℕ) : ℝ)*(2*H (G.rank {x,y}+M N)) := by
    have eq (z) (hz : z ∈ G.holes y x) :
        G.price N y x z = 2 * H (G.rank {y,x}+M N) := by
      apply if_neg
      intro m
      exact (G.hole.mp hz).2.1 (G.leaf he hx (G.neighbour.mp m))
    rw [charges,sum_congr rfl eq,sum_const,nsmul_eq_mul,G.hole_size (G.flip he),pair_comm y x]
    rw [show G.rank {x,y}-1-G.deg y = G.rank {x,y}-G.deg y-1 by omega]
  have eq := sum_sdiff (f := G.price N x y) (show A ⊆ G.holes x y from G.common he hx)
  rw [rest] at eq
  rw [other,charges, ← eq,leafCredit]
  linarith only [G.tied_price h he hx]

end Graph
end Two
