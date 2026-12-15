import Orders

/-!
Each swap gives a lower bound on the size of one event in the order count.
-/

open Finset
open scoped Classical
noncomputable section
namespace Two
open SmallCovers Exchanges
namespace Graph
variable {α : Type} [Fintype α] [DecidableEq α]
variable (G : Graph α) {e f : Finset α} {x y z : α} {N : ℕ}

theorem D_eq (r : ℕ) : D r = 2 * (r.choose 3 * 3) := by
  rw [D,← C_dbl,C_eq, mul_assoc, ← Nat.choose_succ_right_eq]

theorem win_orders (he : e ∈ G.edges) :
    win (G.rank e)*(Fintype.card (Order α) : ℝ) ≤ ((orders (G.S e) e).card : ℝ) := by
  have pos : 0 < (C (G.rank e) : ℝ) := by exact_mod_cast posC (G.lower he)
  have hi := order_bound (G.covers he).1
  rw [G.two _ he] at hi
  rw [win,div_mul_eq_mul_div,one_mul,div_le_iff₀ pos, mul_comm, C_eq,rank]
  exact_mod_cast hi

theorem three_size (he : {x,y} ∈ G.edges) (hz : z ∈ G.holes x y) :
    ({x,y,z} : Finset α).card = 3 := by
  have a := G.distinct he
  have b := G.hole_off he hz
  simp only [mem_insert,mem_singleton,not_or] at b
  simp [a,Ne.symm b.1,Ne.symm b.2]

theorem share_orders (he : {x,y} ∈ G.edges) (hz : z ∈ G.holes x y) :
    2*H (G.scope x y z).card*(Fintype.card (Order α) : ℝ) ≤
      ((G.event ⟨x,y,z⟩).card : ℝ) := by
  have sub := (G.scope_set he hz).1
  have hi := last_bound sub (show y ∈ ({x,y,z} : Finset α) by simp)
  have lo := card_le_card sub
  rw [G.three_size he hz] at hi lo
  have pos : 0 < (D (G.scope x y z).card : ℝ) := by exact_mod_cast posD lo
  rw [H,← mul_div_assoc,mul_one,div_mul_eq_mul_div,div_le_iff₀ pos,D_eq,mul_comm
    ((G.event _).card : ℝ)]
  push_cast
  have b : (Fintype.card (Order α) : ℝ) ≤
      (((G.scope x y z).card.choose 3) : ℝ) * (3 * ((G.event ⟨x,y,z⟩).card : ℝ)) := by
    exact_mod_cast hi
  linarith only [b]

theorem move_orders (h : G.First N) (t : Move α) (ht : t ∈ G.moves) :
    2 * G.price N t.1 t.2.1 t.2.2 * (Fintype.card (Order α) : ℝ) ≤
      G.mult t * ((G.event t).card : ℝ) := by
  rcases t with ⟨u,v,w⟩
  obtain ⟨he,hz⟩ := G.valid ht
  have lo := card_le_card (G.scope_set he hz).1
  rw [G.three_size he hz] at lo
  have base := G.share_orders he hz
  simp only [mult,price]
  by_cases m : w ∈ G.nb v
  · rw [if_pos m,if_pos m,one_mul]
    refine le_trans ?_ base
    apply mul_le_mul_of_nonneg_right _ (by positivity)
    apply mul_le_mul_of_nonneg_left _ (by norm_num)
    have s := G.scope_joint he m
    have f := G.max_rank h (G.flip (G.neighbour.mp m))
    split <;> apply H_anti lo <;> omega
  rw [if_neg m,if_neg m, mul_assoc 2]
  exact mul_le_mul_of_nonneg_left (le_trans
    (mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_left (H_anti lo (G.scope_single h he m)) (by norm_num))
      (by positivity)) base) (by norm_num)

theorem credit (h : G.First N) :
    (∑ e ∈ G.edges, win (G.rank e)) +
      (∑ x ∈ G.vertices, ∑ y ∈ G.nb x, G.charges N x y) ≤ 1 := by
  have pos : 0 < (Fintype.card (Order α) : ℝ) := by
    exact_mod_cast Fintype.card_pos_iff.mpr ⟨Fintype.equivFin α⟩
  have wins := sum_le_sum (s := G.edges) fun e he => G.win_orders he
  have marks := sum_le_sum (s := G.moves) fun t ht => G.move_orders h t ht
  have cap := G.budget
  rw [G.taken_size,Nat.cast_sum] at cap
  rw [← sum_mul] at wins
  rw [← sum_mul, ← mul_sum] at marks
  have all : (∑ t ∈ G.moves, G.price N t.1 t.2.1 t.2.2) =
      ∑ x ∈ G.vertices, ∑ y ∈ G.nb x, G.charges N x y := by
    simp only [moves,sum_sigma,charges]
  rw [all] at marks
  apply le_of_mul_le_mul_right _ pos
  linarith only [cap,marks,wins]

end Graph
end Two
