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
  spare : price n b * b * (b+1) ≤ K * L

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
    (Fintype.card (Order α) : ℝ) * (((n+b-(P.S i).card : ℕ) : ℝ) + b * basic L (P.S i).card b)
      ≤ ((P.wins i).card : ℝ) * K := by
  have term := weigh h (P.size_S i).1 (d := n+b-(P.S i).card)
    (Nat.sub_add_cancel (P.size_S i).2).le
  have cnt := order_bound (P.sub_B i)
  rw [P.size, Nat.mul_comm] at cnt
  have high : (Fintype.card (Order α) : ℝ) ≤
      ((P.wins i).card : ℝ) * ((P.S i).card.choose b : ℝ) := by exact_mod_cast cnt
  refine le_trans (mul_le_mul_of_nonneg_right high
    (add_nonneg (Nat.cast_nonneg _) (mul_nonneg (Nat.cast_nonneg _) (basic_nn ..)))) ?_
  rw [mul_assoc, mul_comm ((Nat.choose _ _ : ℕ) : ℝ)]
  exact mul_le_mul_of_nonneg_left term (Nat.cast_nonneg _)

private theorem gap_cost (h : Ready n b L K) :
    (Fintype.card (Order α) : ℝ) * (((b+1 : ℕ) : ℝ) * ((∑ i, ((P.gaps i).card : ℝ)) / L)) ≤
       ((Fintype.card (Order α) : ℝ) - (P.taken.card : ℝ)) * K := by
  let free := Fintype.card (Order α) - P.taken.card
  have le : Fintype.card (Order α) * (∑ i, (P.gaps i).card) * (b+1) ≤ free * K * L := by
    refine (Nat.mul_le_mul_right (b+1) P.reserve).trans ?_
    change price n b * (free * b) * (b+1) ≤ _
    rw [show price n b * (free * b) * (b+1) = free * (price n b * b * (b+1)) by ring, mul_assoc free]
    exact Nat.mul_le_mul_left _ h.spare
  have pos : (0 : ℝ) < L := by exact_mod_cast h.positive
  rw [← mul_div_assoc, ← mul_div_assoc, div_le_iff₀ pos, ← Nat.cast_sub (card_le_univ P.taken),
    mul_comm ((b+1 : ℕ) : ℝ), ← mul_assoc]
  exact_mod_cast le


def capacity := P.U.card + ∑ i, (n+b-(P.S i).card)
def points := P.U ∪ univ.biUnion P.E

omit [Fintype α] in
/-- Outside the short sides there are at most n+b-r_i new points per pair. -/
theorem counted : P.points.card ≤ P.capacity := by
  have sub : P.points ⊆ P.U ∪ univ.biUnion (fun i => P.E i \ P.U) := by
    intro x hx
    by_cases hu : x ∈ P.U
    · exact mem_union_left _ hu
    obtain ⟨i, hi, he⟩ := mem_biUnion.mp ((mem_union.mp hx).resolve_left hu)
    exact mem_union_right _ (mem_biUnion.mpr ⟨i,hi,mem_sdiff.mpr ⟨he,hu⟩⟩)
  refine (card_le_card sub).trans ((card_union_le _ _).trans (Nat.add_le_add_left
    (card_biUnion_le.trans (sum_le_sum ?_)) _))
  intro i _
  have prior := P.outside i
  have := P.small i
  omega

/-- Every missing exchange costs at least 1/L in the upper bound. -/
theorem deficit (h : Ready n b L K) :
    P.capacity * L + ∑ i, (P.gaps i).card ≤ K * L := by
  let d (i : ι) := n+b-(P.S i).card
  let due (i : ι) := (d i : ℝ) + b * basic L (P.S i).card b
  let t := (∑ i, ((P.gaps i).card : ℝ)) / L
  have cost : (P.capacity : ℝ) + t ≤
      (∑ i, due i) + ((b+1 : ℕ) : ℝ) * t := by
    rw [capacity, Nat.cast_add, Nat.cast_sum]
    apply le_trans (add_le_add_right (add_le_add_right (P.paid_union h.base h.positive) _) _)
    simp only [due, bill, d, t, mul_add, sum_add_distrib, div_eq_mul_inv, ← sum_mul,
      ← mul_sum, Nat.cast_add, Nat.cast_one]
    exact le_of_eq (by ring)
  have all := sum_le_sum (s := univ) (fun i _ => P.main_cost h i)
  rw [← mul_sum, ← sum_mul, ← Nat.cast_sum, ← P.total_wins] at all
  have pos : (0 : ℝ) < Fintype.card (Order α) := by
    exact_mod_cast (Fintype.card_pos_iff.mpr ⟨Fintype.equivFin α⟩ : 0 < Fintype.card (Order α))
  have answer : (P.capacity : ℝ) + t ≤ (K : ℝ) := by
    apply cost.trans
    apply le_of_mul_le_mul_left _ pos
    rw [mul_add]
    exact (add_le_add all (P.gap_cost h)).trans (le_of_eq (by ring))
  have pl : (0 : ℝ) < L := by exact_mod_cast h.positive
  have total := mul_le_mul_of_nonneg_right answer pl.le
  rw [add_mul, show t * L = _ from div_mul_cancel₀ _ pl.ne'] at total
  exact_mod_cast total

theorem ground (h : Ready n b L K) : P.points.card ≤ K :=
  P.counted.trans (Nat.le_of_mul_le_mul_right
    ((Nat.le_add_right _ _).trans (P.deficit h)) h.positive)

theorem no_gaps (h : Ready n b L K) (eq : K ≤ P.points.card) (i : ι) :
    P.gaps i = ∅ := by
  have lo := Nat.mul_le_mul_right L (eq.trans P.counted)
  have ge := P.deficit h
  have le : (P.gaps i).card ≤ ∑ j, (P.gaps j).card := single_le_sum (s := univ) (f := fun j => (P.gaps j).card)
    (fun _ _ => Nat.zero_le _) (mem_univ i)
  exact card_eq_zero.mp (by omega)

end Family
end Exchanges
