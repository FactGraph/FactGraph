import OrderCount

/-!
Split each vertex among its incident edges. Count the charges in the same way.
-/

open Finset
open scoped Classical
noncomputable section
namespace Two
namespace Graph
variable {α : Type} [Fintype α] [DecidableEq α]
variable (G : Graph α) {e f : Finset α} {x y z : α} {N : ℕ}

theorem sum_incident (x : α) (F : α → α → ℝ) :
    (∑ e ∈ G.star x, ∑ y ∈ e.erase x, F x y) = ∑ y ∈ G.nb x, F x y := by
  symm
  refine sum_bij (fun y _ => {x,y}) ?_ ?_ ?_ ?_
  · exact fun _ hy => G.at_star.mpr ⟨G.neighbour.mp hy,by simp⟩
  · intro a ha b _ eq
    change ({x,a} : Finset α) = {x,b} at eq
    have : a ∈ ({x,b} : Finset α) := by rw [←eq]; simp
    exact mem_singleton.mp ((mem_insert.mp this).resolve_left (G.distinct (G.neighbour.mp ha)).symm)
  · intro f hf
    obtain ⟨he,hx⟩ := G.at_star.mp hf
    obtain ⟨y,rfl⟩ := G.at_vertex he hx
    exact ⟨y,G.neighbour.mpr he,rfl⟩
  · intro a ha
    have ne := G.distinct (G.neighbour.mp ha)
    simp [ne]

def ends (F : α → α → ℝ) (e : Finset α) : ℝ :=
  ∑ x ∈ e, ∑ y ∈ e.erase x, F x y

omit [Fintype α] in
theorem two_ends (he : {x,y} ∈ G.edges) (F : α → α → ℝ) :
    ends F {x,y} = F x y + F y x := by
  have ne := G.distinct he
  simp [ends,ne,ne.symm]

theorem sum_ends (F : α → α → ℝ) :
    ∑ e ∈ G.edges, ends F e = ∑ x ∈ G.vertices, ∑ y ∈ G.nb x, F x y := by
  have step (e) (he : e ∈ G.edges) : ends F e =
      ∑ x ∈ G.vertices, if x ∈ e then ∑ y ∈ e.erase x, F x y else 0 := by
    rw [← sum_filter,filter_mem_eq_inter,inter_eq_right.mpr (G.inside he)]
    rfl
  rw [sum_congr rfl step, sum_comm]
  refine sum_congr rfl fun x _ => ?_
  rw [← sum_filter]
  exact G.sum_incident x F

def account (N : ℕ) (x y : α) : ℝ :=
  (T N : ℝ)*G.charges N x y - share (G.deg x)

theorem sum_account (N : ℕ) :
    ∑ e ∈ G.edges, ends (G.account N) e =
      (T N : ℝ)*(∑ x ∈ G.vertices, ∑ y ∈ G.nb x, G.charges N x y) - G.vertices.card := by
  rw [G.sum_ends]
  simp only [account,sum_sub_distrib,← mul_sum]
  have eq : ∀ x ∈ G.vertices, (∑ _y ∈ G.nb x, share (G.deg x)) = 1 := by
    intro x hx
    obtain ⟨_,he,hm⟩ := G.vertex.mp hx
    obtain ⟨y,rfl⟩ := G.at_vertex he hm
    have pos : 0 < (G.deg x : ℝ) := by exact_mod_cast G.positive he
    rw [sum_const,nsmul_eq_mul,share,← deg,← mul_div_assoc,mul_one,div_self pos.ne']
  rw [sum_congr rfl eq,sum_const,nsmul_eq_mul,mul_one]

theorem leaf_edge (h : G.First N) (hu : N < 64) (he : {x,y} ∈ G.edges)
    (hx : G.deg x = 1) :
    ((N-G.rank {x,y} : ℕ) : ℝ) <
      (T N : ℝ)*win (G.rank {x,y}) + ends (G.account N) {x,y} := by
  have hr := G.min_rank h he
  have lt := G.max_rank h he
  have a := small_leaf (by omega : 4 ≤ N) hu hr lt (G.positive (G.flip he))
    (G.deg_lt he (by simp)) (G.leaf_degree h he hx) (G.leaf_step h he hx)
  have b := mul_le_mul_of_nonneg_left (G.leaf_cap h he hx)
    (show (0 : ℝ) ≤ T N by positivity)
  unfold Leaf at a
  rw [G.two_ends he,account,account,hx, show share 1 = 1 by simp [share]]
  linarith only [a,b]

theorem edge_price (h : G.First N) (he : e ∈ G.edges) :
    ((N-G.rank e : ℕ) : ℝ) < (T N : ℝ)*win (G.rank e) + ends (G.account N) e := by
  obtain ⟨u,v,_,rfl⟩ := G.split he
  have hr := G.min_rank h he
  have lt := G.max_rank h he
  have pay (s : Side N (G.rank {u,v}) (G.deg u)) (t : Side N (G.rank {u,v}) (G.deg v)) :
      ((N-G.rank {u,v} : ℕ) : ℝ) <
        (T N : ℝ)*win (G.rank {u,v}) + ends (G.account N) {u,v} := by
    have a := G.enough h he s
    rw [pair_comm] at t
    have b := G.enough h (G.flip he) t
    rw [pair_comm] at b
    rw [G.two_ends he,account,account]
    linarith only [a,b]
  have a := G.positive he
  have b := G.positive (G.flip he)
  have d := G.deg_lt he (mem_insert_self _ _)
  have f := G.deg_lt he (by simp : v ∈ ({u,v} : Finset α))
  by_cases big : 64 ≤ N
  · exact pay (large_side big hr lt a d) (large_side big hr lt b f)
  have small : N < 64 := by omega
  by_cases hu : G.deg u = 1
  · exact G.leaf_edge h small he hu
  by_cases hv : G.deg v = 1
  · rw [pair_comm]
    exact G.leaf_edge h small (G.flip he) hv
  exact pay (small_side (by omega) small hr lt (by omega) d)
    (small_side (by omega) small hr lt (by omega) f)

theorem impossible (h : G.First N) : False := by
  have bad := h.bad
  have ne : G.edges.Nonempty := by
    by_contra! emp
    simp [cost,vertices,not_nonempty_iff_eq_empty.mp emp] at bad
  have strict := sum_lt_sum_of_nonempty ne fun e he => G.edge_price h he
  rw [sum_add_distrib,G.sum_account,← mul_sum] at strict
  have bound := mul_le_mul_of_nonneg_left (G.credit h)
    (show (0 : ℝ) ≤ T N by positivity)
  have cap : (T N : ℝ) ≤ G.cost N := by exact_mod_cast Nat.succ_le_of_lt bad
  rw [cost,Nat.cast_add,Nat.cast_sum] at cap
  linarith only [cap,strict,bound]

end Graph
end Two
