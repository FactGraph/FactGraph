import Charge
import Reserve

/-!
The exact combinatorial upper bound under three explicit numerical tests.
No limit argument enters the counting.
-/

open Finset SmallCovers
open scoped Classical
noncomputable section
namespace Exchanges
variable {α ι : Type} [Fintype α] [DecidableEq α] [Fintype ι] {n b L K : ℕ}

open Family

/-- The all-pairs construction, small supports, and missing exchanges. -/
structure Ready (n b L K : ℕ) : Prop where
  base : 2 ≤ b
  positive : 1 ≤ L
  peak : ∀ r, b ≤ r → r ≤ n+b → r + (n+b-r) * r.choose b ≤ K
  small : (n+b) * (threshold b L).choose b ≤ K
  spare : price n b * b * b ≤ K * L

private theorem weigh (h : Ready n b L K) {r d : ℕ}
    (low : b ≤ r) (small : d + r ≤ n+b) :
    ((d : ℝ) + b * basic L r b) * (r.choose b : ℝ) ≤ (K : ℝ) := by
  have hb := h.base
  by_cases hr : r ≤ threshold b L
  · rw [basic, if_pos hr, mul_one, ← Nat.cast_add, ← Nat.cast_mul]
    exact_mod_cast (Nat.mul_le_mul (show d+b ≤ n+b by omega)
      (Nat.choose_le_choose b hr)).trans h.small
  have comb : r * (r-1).choose (b-1) = r.choose b * b := by
    have t := Nat.succ_mul_choose_eq (r-1) (b-1)
    simp only [Nat.succ_eq_add_one] at t
    rw [Nat.sub_add_cancel (by omega : 1 ≤ r), Nat.sub_add_cancel (by omega : 1 ≤ b)] at t
    exact t
  have dp : (0 : ℝ) < ((r-1).choose (b-1) : ℝ) := by
    exact_mod_cast Nat.choose_pos (show b-1 ≤ r-1 by omega)
  have share : (b : ℝ) * basic L r b * (r.choose b : ℝ) = r := by
    rw [basic, if_neg hr, mul_one_div, div_mul_eq_mul_div, div_eq_iff dp.ne', mul_comm]
    exact_mod_cast comb.symm
  rw [add_mul, share, add_comm, ← Nat.cast_mul, ← Nat.cast_add]
  exact_mod_cast (Nat.add_le_add_left (Nat.mul_le_mul_right _ (show d ≤ n+b-r by omega)) r).trans
    (h.peak r low (by omega))

namespace Family
variable (P : Family α ι n b)

private theorem main_cost (h : Ready n b L K) (i : ι) :
    (Fintype.card (Order α) : ℝ) * (((P.E i \ P.U).card : ℝ) + b * basic L (P.S i).card b)
      ≤ ((P.wins i).card : ℝ) * K := by
  have term := weigh h (P.size_S i).1 (d := (P.E i \ P.U).card)
    (by rw [P.outside]; exact Nat.add_le_add_right (P.small i) _)
  have cnt := order_bound (P.sub_B i)
  rw [P.size, Nat.mul_comm] at cnt
  have high : (Fintype.card (Order α) : ℝ) ≤
      ((P.wins i).card : ℝ) * ((P.S i).card.choose b : ℝ) := by exact_mod_cast cnt
  refine le_trans (mul_le_mul_of_nonneg_right high
    (add_nonneg (Nat.cast_nonneg _) (mul_nonneg (Nat.cast_nonneg _) (basic_nn ..)))) ?_
  rw [mul_assoc, mul_comm ((Nat.choose _ _ : ℕ) : ℝ)]
  exact mul_le_mul_of_nonneg_left term (Nat.cast_nonneg _)

private theorem gap_cost (h : Ready n b L K) :
    (Fintype.card (Order α) : ℝ) * (b * ((∑ i, ((P.gaps i).card : ℝ)) / L)) ≤
       ((Fintype.card (Order α) : ℝ) - (P.taken.card : ℝ)) * K := by
  let free := Fintype.card (Order α) - P.taken.card
  have le : Fintype.card (Order α) * (∑ i, (P.gaps i).card) * b ≤ free * K * L := by
    refine (Nat.mul_le_mul_right b P.reserve).trans ?_
    change price n b * (free * b) * b ≤ _
    rw [show price n b * (free * b) * b = free * (price n b * b * b) by ring, mul_assoc free]
    exact Nat.mul_le_mul_left _ h.spare
  have pos : (0 : ℝ) < L := by exact_mod_cast h.positive
  rw [← mul_div_assoc, ← mul_div_assoc, div_le_iff₀ pos, ← Nat.cast_sub (card_le_univ P.taken),
    mul_comm (b : ℝ), ← mul_assoc]
  exact_mod_cast le

theorem ground (h : Ready n b L K) :
    (P.U ∪ univ.biUnion P.E).card ≤ K := by
  let d (i : ι) := (P.E i \ P.U).card
  let due (i : ι) := (d i : ℝ) + b * basic L (P.S i).card b
  have cost : ((P.U ∪ univ.biUnion P.E).card : ℝ) ≤
      (∑ i, due i) + b * ((∑ i, ((P.gaps i).card : ℝ)) / L) := by
    have sub : P.U ∪ univ.biUnion P.E ⊆ P.U ∪ univ.biUnion (fun i => P.E i \ P.U) := by
      intro x hx
      by_cases hu : x ∈ P.U
      · exact mem_union_left _ hu
      obtain ⟨i, hi, he⟩ := mem_biUnion.mp ((mem_union.mp hx).resolve_left hu)
      exact mem_union_right _ (mem_biUnion.mpr ⟨i,hi,mem_sdiff.mpr ⟨he,hu⟩⟩)
    have nat : (P.U ∪ univ.biUnion P.E).card ≤ P.U.card + ∑ i, d i :=
      (card_le_card sub).trans ((card_union_le _ _).trans (Nat.add_le_add_left card_biUnion_le _))
    refine le_trans (Nat.cast_le.mpr nat) ?_
    rw [Nat.cast_add, Nat.cast_sum]
    apply le_trans (add_le_add_right (P.paid_union h.base h.positive) _)
    simp only [due, bill, mul_add, sum_add_distrib, div_eq_mul_inv, ← sum_mul, ← mul_sum]
    ring_nf
    exact le_rfl
  have all := sum_le_sum (s := univ) (fun i _ => P.main_cost h i)
  rw [← mul_sum, ← sum_mul, ← Nat.cast_sum, ← P.total_wins] at all
  have pos : (0 : ℝ) < Fintype.card (Order α) := by
    exact_mod_cast (Fintype.card_pos_iff.mpr ⟨Fintype.equivFin α⟩ : 0 < Fintype.card (Order α))
  have answer : ((P.U ∪ univ.biUnion P.E).card : ℝ) ≤ (K : ℝ) := by
    apply cost.trans
    apply le_of_mul_le_mul_left _ pos
    rw [mul_add]
    exact (add_le_add all (P.gap_cost h)).trans (le_of_eq (by ring))
  exact_mod_cast answer

end Family
end Exchanges
