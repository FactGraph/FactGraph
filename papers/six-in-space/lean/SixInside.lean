import SixParallel

/-!
Inside the triangle, count entire blocks of parallel cuts. Losing
less than two blocks to rounding can cost at most one whole block.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Nested
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow


variable {b h : ℕ} {p : Pt} {v : ℝ}

theorem rank (h : ℕ) (j : Fin b) {l r : ℝ}
    (f : (cluster h j).slot (start j) (stop j) l r) :
    (b:ℝ) * edgeA (curve b h) r ≤ j.rev.val + (3:ℝ)/5 := by
  have hb := Fin.pos j
  have pb : (0:ℝ) < b := by positivity
  have q := slot_bounds f
  obtain ⟨d,m⟩ := curve_bound hb h
  have g := (sag_bounds d.pos q.2.2.1 q.2.2.2.1).2.trans m
  have lbound := (built h j).slot f
  have left : start j < r := by linarith [d.pos]
  unfold start at left
  have rev : (j.rev.val:ℝ)+1+j.val = b := by
    exact_mod_cast (show j.rev.val+1+j.val=b by rw [Fin.val_rev]; omega)
  unfold edgeA
  linarith [scaled hb,mid_scaled j,mul_lt_mul_of_pos_left left pb,
    mul_le_mul_of_nonneg_left g pb.le]

def whole (b : ℕ) (v : ℝ) :=
  ∑ j : Fin b, tick ((j.rev.val:ℝ)+3/5 < (b:ℝ)*v)

theorem enough (b h : ℕ) (v : ℝ) :
    whole b v * weight (h+1) ≤ shared b (h+1) v := by
  rw [whole,shared,Finset.sum_mul]
  apply sum_le_sum
  intro j _
  by_cases hit : (j.rev.val:ℝ)+3/5 < (b:ℝ)*v
  · rw [yes hit,one_mul]
    apply le_of_eq
    symm
    apply atA_full
    intro l r g
    have hb := Fin.pos j
    exact (mul_lt_mul_iff_of_pos_left (by positivity : (0:ℝ) < b)).mp
      ((rank _ _ g).trans_lt hit)
  rw [no hit,zero_mul]
  exact Nat.zero_le _

theorem round_up (b : ℕ) (lv : v ≤ 1) :
    (b:ℝ)*v ≤ whole b v + (3:ℝ)/5 := by
  let S := univ.filter fun j : Fin b => (j.rev.val:ℝ)+3/5 < (b:ℝ)*v
  have card : S.card = whole b v := by unfold S; rw [card_filter]; rfl
  rw [← card]
  by_cases h : S.card = b
  · rw [h]
    linarith [mul_le_of_le_one_right (by positivity : 0 ≤ (b:ℝ)) lv]
  by_contra! bad
  have lt : S.card < b := lt_of_le_of_ne (by simpa using card_le_univ S) h
  let f : Fin (S.card+1) ↪ Fin b :=
    ⟨fun i => (Fin.castLE lt i).rev, fun i k hk => by
      have c := congrArg Fin.rev hk
      simp only [Fin.rev_rev] at c
      exact Fin.ext (congrArg (@Fin.val b) c)⟩
  have sub : univ.map f ⊆ S := by
    intro j hj
    obtain ⟨i,_,rfl⟩ := mem_map.mp hj
    apply mem_filter.mpr
    refine ⟨mem_univ _,?_⟩
    change ((Fin.castLE lt i).rev.rev.val:ℝ) + 3/5 < _
    rw [Fin.rev_rev]
    have eq : ((Fin.castLE lt i).val:ℝ) ≤ S.card := by
      exact_mod_cast Nat.le_of_lt_succ i.isLt
    linarith
  have count := card_le_card sub
  simp at count

theorem central (b h : ℕ) (unit : p.total = 1)
    (a : p.a ≤ 1) (c : p.b ≤ 1) (d : p.c ≤ 1) :
    b * weight (h+1) ≤ shared b (h+1) p.a + shared b (h+1) p.b +
      shared b (h+1) p.c + weight (h+1) := by
  have q : b ≤ whole b p.a + whole b p.b + whole b p.c + 1 := by
    unfold Pt.total at unit
    have bound : (b:ℝ) < (whole b p.a:ℝ) + whole b p.b + whole b p.c + 2 := by
      linarith [round_up b a,round_up b c,round_up b d,congrArg (fun x => (b:ℝ)*x) unit]
    have ii : b < whole b p.a + whole b p.b + whole b p.c + 2 := by exact_mod_cast bound
    omega
  apply le_trans (Nat.mul_le_mul_right (weight (h+1)) q)
  simp only [add_mul,one_mul]
  exact Nat.add_le_add (Nat.add_le_add (Nat.add_le_add (enough _ _ _) (enough _ _ _))
    (enough _ _ _)) le_rfl

end Nested
