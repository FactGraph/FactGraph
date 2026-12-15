import Star
import Mathlib.Tactic.NormNum

/-!
How much each pair contributes toward the cost of the union of the short sides.
-/

open Finset
open scoped Classical

noncomputable section
namespace Exchanges
variable {α ι : Type} [DecidableEq α] [Fintype ι] {n b : ℕ}

namespace Family
variable (P : Family α ι n b) {u : α} {L : ℕ}

private theorem choose_more {k m : ℕ} (hk : 1 ≤ k) (hm : k ≤ m) :
    m + 1 - k ≤ m.choose k := by
  induction m with
  | zero => omega
  | succ m ih =>
    by_cases h : k ≤ m
    · have step : m.choose k + 1 ≤ (m+1).choose k := by
        cases k with
        | zero => omega
        | succ a =>
          rw [Nat.choose_succ_succ, add_comm (m.choose a)]
          exact Nat.add_le_add_left (Nat.choose_pos (show a ≤ m by omega)) _
      have := ih h
      omega
    · rw [show k = m+1 by omega, Nat.choose_self]
      omega

/-- A small pair can afford one unit at each of its b points. A large one
shares the cost equally with the other b-sets on the same space. -/
def basic (L r b : ℕ) : ℝ :=
  if r ≤ threshold b L then 1 else 1 / ((r-1).choose (b-1) : ℝ)

def bill (L : ℕ) (i : ι) : ℝ :=
  basic L (P.S i).card b + ((P.gaps i).card : ℝ) / L

theorem basic_nn (L r b : ℕ) : 0 ≤ basic L r b := by
  unfold basic
  split
  · exact zero_le_one
  · exact div_nonneg zero_le_one (Nat.cast_nonneg _)

theorem bill_nn (L : ℕ) (i : ι) : 0 ≤ P.bill L i :=
  add_nonneg (basic_nn ..) (div_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _))

theorem payment (hb : 2 ≤ b) (hl : 1 ≤ L) (hu : u ∈ P.U) :
    1 ≤ ∑ i ∈ P.star u, P.bill L i := by
  have hp : (0 : ℝ) < L := by exact_mod_cast (show 0 < L by omega)
  by_cases few : P.losses u ≤ L
  case neg =>
    calc
      (1 : ℝ) ≤ (P.losses u : ℝ) / L := by
        rw [le_div_iff₀ hp, one_mul]
        exact_mod_cast le_of_not_ge few
      _ = ∑ i ∈ P.star u, ((P.gaps i).card : ℝ) / L := by
        simp [losses, div_eq_mul_inv, sum_mul]
      _ ≤ _ := sum_le_sum fun _ _ => le_add_of_nonneg_left (basic_nn ..)
  by_cases big : ∀ i ∈ P.star u, threshold b L < (P.S i).card
  case neg =>
    push Not at big
    obtain ⟨i, hi, small⟩ := big
    refine le_trans ?_ (single_le_sum (f := P.bill L) (fun j _ => P.bill_nn _ j) hi)
    rw [bill, basic, if_pos small]
    exact le_add_of_nonneg_right (div_nonneg (Nat.cast_nonneg _) hp.le)
  obtain ⟨i, hi, full⟩ := P.first_full hb hu few big
  have large := big i (P.in_star.mpr hi)
  obtain ⟨w, hw, _, avoid, _⟩ := P.fresh hi few large
  let d := ((P.S i).card-1).choose (b-1)
  have ld : L ≤ d := by
    unfold threshold at large
    exact le_trans (by omega) (choose_more (k := b-1) (m := (P.S i).card-1)
      (by omega) (by omega))
  have dp : (0 : ℝ) < d := hp.trans_le (by exact_mod_cast ld)
  let J := (P.star u).filter fun j => 1 / (d : ℝ) ≤ P.bill L j
  have cover : ((P.S i).erase u).powersetCard (b-1) ⊆
      J.image (fun j => (P.B j).erase u) := by
    intro T ht
    obtain ⟨sub, size⟩ := mem_powersetCard.mp ht
    have no : u ∉ T := fun h => notMem_erase _ _ (sub h)
    have count : (insert u T).card = b := by rw [card_insert_of_notMem no, size]; omega
    have sub' : insert u T ⊆ P.S i :=
      insert_subset (P.sub_B i hi) (sub.trans (erase_subset _ _))
    obtain ⟨j, eq, same⟩ := P.contains _ count sub' (mem_insert_self _ _) hw avoid hi full hb
    have hj : u ∈ P.B j := eq.symm ▸ mem_insert_self _ _
    refine mem_image.mpr ⟨j,mem_filter.mpr ⟨P.in_star.mpr hj,?_⟩,by rw [eq,erase_insert no]⟩
    by_cases g : P.gaps j = ∅
    · rw [bill,basic,same g,if_neg (not_le_of_gt large)]
      exact le_add_of_nonneg_right (div_nonneg (Nat.cast_nonneg _) hp.le)
    · have paid : (1 : ℝ) ≤ (P.gaps j).card := by
        exact_mod_cast (show 1 ≤ (P.gaps j).card from card_pos.mpr (nonempty_iff_ne_empty.mpr g))
      apply le_trans (div_le_div_of_nonneg_left zero_le_one hp (show (L : ℝ) ≤ d by exact_mod_cast ld))
      exact (div_le_div_of_nonneg_right paid hp.le).trans (le_add_of_nonneg_left (basic_nn ..))
  have enough : d ≤ J.card := by
    have h := (card_le_card cover).trans card_image_le
    rw [card_powersetCard, card_erase_of_mem (P.sub_B i hi)] at h
    exact h
  calc
    (1 : ℝ) = (d : ℝ) * (1 / d) := (mul_one_div_cancel dp.ne').symm
    _ ≤ (J.card : ℝ) * (1 / d) := mul_le_mul_of_nonneg_right
      (by exact_mod_cast enough) (div_nonneg zero_le_one dp.le)
    _ = ∑ _ ∈ J, 1 / (d : ℝ) := by rw [sum_const, nsmul_eq_mul]
    _ ≤ ∑ j ∈ J, P.bill L j := sum_le_sum fun _ h => (mem_filter.mp h).2
    _ ≤ _ := sum_le_sum_of_subset_of_nonneg (filter_subset _ _) fun j _ _ => P.bill_nn _ j

theorem paid_union (hb : 2 ≤ b) (hl : 1 ≤ L) :
    (P.U.card : ℝ) ≤ ∑ i, (b : ℝ) * P.bill L i := by
  calc
    _ = ∑ _ ∈ P.U, (1 : ℝ) := by simp
    _ ≤ ∑ u ∈ P.U, ∑ i ∈ P.star u, P.bill L i :=
      sum_le_sum fun _ h => P.payment hb hl h
    _ = ∑ i, ∑ u ∈ P.U, if u ∈ P.B i then P.bill L i else 0 := by
      simp only [star, sum_filter]
      rw [sum_comm]
    _ = _ := by
      apply sum_congr rfl
      intro i _
      have eq : P.U.filter (fun u => u ∈ P.B i) = P.B i := by
        ext x
        exact mem_filter.trans ⟨And.right,fun h => ⟨P.inside i h,h⟩⟩
      rw [← sum_filter, eq, sum_const, P.size, nsmul_eq_mul]

end Family
end Exchanges
