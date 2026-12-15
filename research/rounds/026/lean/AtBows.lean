import BowedTests

/-!
At a test the matching is exact. The end hit puts that test one below
the depth we need, before adding its own isolating cut.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Bow
open Hemisphere Exchanges Tolerance Two Depth ReturnMap
variable {n b : ℕ}

variable {j : Fin b} {r : Fin (n+2)} {l u v : ℝ}

theorem at_test (j : Fin b) (n : ℕ) (lu : l < u) :
    (level j n l u (onBow (eps b n) (atBlock j v)) ≤ 0 ↔ l ≤ v ∧ v ≤ u) ∧
    (level j n l u (onBow (eps b n) (atBlock j v)) < 0 ↔ l < v ∧ v < u) := by
  rw [on_level,mul_assoc]
  have e := (eps_bounds (Fin.pos j) n).1
  have h := block_lt j lu
  rw [← not_lt,mul_pos_iff_of_pos_left e,not_lt,← not_le,mul_nonneg_iff_of_pos_left e,not_le]
  rw [mul_nonpos_iff,mul_neg_iff]
  simp only [sub_nonneg,sub_nonpos,sub_pos,sub_neg,ordered_le,ordered]
  constructor <;> constructor
  · rintro (a|a) <;> constructor <;> linarith
  · exact fun a => Or.inl a
  · rintro (a|a) <;> constructor <;> linarith
  · exact fun a => Or.inl a

theorem ends_at (j : Fin b) (r : Fin (n+2)) :
    unused j n (testOn (j,false,r)) = 0 ∧
    unused j.rev n (testOn (j,false,r)).rev = 1 ∧
    returns j.rev n (testOn (j,false,r)).rev = 0 := by
  rw [left_point]
  have E : endHit j n (onBow (eps b n) (atBlock j (stop n r.val))) :=
    (at_test _ _ (by norm_num : (0:ℝ) < 1)).1.mpr (stop_range n r.val)
  have R (p : Pt) (l u : ℝ) : level j.rev n l u p.rev = level j n (4-u) (4-l) p := by
    have e := level_rev j n (4-u) (4-l) p
    rwa [sub_sub_cancel,sub_sub_cancel] at e
  refine ⟨no (not_not.mpr E),yes ?_,sum_eq_zero fun i _ => no ?_⟩
  · unfold endHit
    rw [R,(at_test _ _ (by norm_num : (4:ℝ)-1 < 4-0)).1]
    have := (stop_range n r.val).2
    intro a
    linarith [a.1]
  · unfold payment
    rw [R,(at_test _ _ (show (4:ℝ)-3 < 4-pos i.val by linarith [(pos_range i.val).2])).2]
    intro h
    linarith [h.1,(stop_range n r.val).2]

theorem middle_at (j : Fin b) (i : Fin n) (r : Fin (n+2)) :
    middle j i (testOn (j,false,r)) ↔ i.val < r.val := by
  obtain ⟨a,d,e⟩ := bounds i
  unfold middle
  rw [left_point,(at_test _ _ (show lo i < 4 - lo i by linarith)).1,lo_stop]
  have t := (stop_range n r.val).2
  have u := (stop_range n (i.val+1)).2
  constructor
  · intro h
    by_contra! l
    exact (stop_lt (by omega : r.val < i.val+1) (by omega : i.val+1 ≤ n+1)).not_ge h.1
  intro h
  refine ⟨?_,by linarith⟩
  rcases eq_or_lt_of_le (show i.val+1 ≤ r.val by omega) with h'|h'
  · rw [h']
  exact (stop_lt h' (by omega)).le

theorem payment_at (j : Fin b) (i : Fin n) (r : Fin (n+2)) :
    payment j i (testOn (j,false,r)) ↔ i.val < r.val := by
  unfold payment
  rw [left_point,(at_test _ _ (show pos i.val < 3 by linarith [(pos_range i.val).2])).2]
  rw [show pos i.val = stop n i.val from (if_pos i.isLt.le).symm]
  constructor
  · intro h
    by_contra! l
    rcases l.eq_or_lt with e|e
    · exact h.1.ne (congrArg (stop n) e.symm)
    exact h.1.not_ge (stop_lt e (by omega)).le
  exact fun h => ⟨stop_lt h (by omega),lt_of_le_of_lt (stop_range _ _).2 (by norm_num)⟩

theorem left_at (j : Fin b) (r : Fin (n+2)) :
    block j n (testOn (j,false,r)) = n+1 := by
  obtain ⟨a,c,d⟩ := ends_at j r
  have count : returns j n (testOn (j,false,r)) + central j n (testOn (j,false,r)) = n := by
    unfold returns central
    rw [← sum_add_distrib]
    simp only [middle_at,payment_at,tick_compl,sum_const,card_univ,
      Fintype.card_fin,smul_eq_mul,mul_one]
  unfold block yieldAt
  omega

theorem at_block (v : Place b n) (j : Fin b) :
    block j n (testOn v) = if j = v.1 then n+1 else n+2 := by
  rcases v with ⟨k,s,r⟩
  change _ = if j = k then _ else _
  split
  next h =>
    subst k
    cases s
    · exact left_at j r
    rw [right_point]
    simpa only [Fin.rev_rev,block_rev] using
      (block_rev j.rev n (testOn (j.rev,false,r))).trans (left_at j.rev r)
  next h => exact idle (distinct_block n k s r (Ne.symm h))

theorem all_blocks (v : Place b n) :
    (∑ j : Fin b, block j n (testOn v)) + 1 = b*(n+2) := by
  have eq : ∑ j : Fin b, (if j = v.1 then 1 else 0 : ℕ) = 1 := by simp
  calc
    _ = ∑ j : Fin b, (block j n (testOn v) + if j = v.1 then 1 else 0) := by
      rw [sum_add_distrib,eq]
    _ = ∑ _ : Fin b, (n+2) := by
      apply sum_congr rfl
      intro j _
      rw [at_block]
      split <;> omega
    _ = _ := by simp

end Bow
