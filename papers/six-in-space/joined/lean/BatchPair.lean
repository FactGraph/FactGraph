import JoinedFive

/-!
One open cut above a chord and one below its left extension.
At a mark on the bow their two hits, including the two singleton
corrections, telescope. Between marks either extension suffices.
-/
open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Joined.Batch
open Hemisphere Exchanges Tolerance Two Depth ReturnMap Bow Nested

variable {a d e l p q r t y : ℝ}

/-- A missed upper chord forces both adjacent lower cuts to hit strictly. -/
theorem force (ap : a < p) (pq : p < q) (qd : q < d) (hy : 0 < y)
    (m : y ≤ (t-p)*(q-t)) :
    y < (t-a)*(q-t) ∧ y < (t-p)*(d-t) := by
  have gt : p < t := by
    by_contra! h
    nlinarith [mul_nonpos_of_nonpos_of_nonneg (sub_nonpos.mpr h)
      (sub_nonneg.mpr (h.trans pq.le))]
  have lt : t < q := by
    by_contra! h
    nlinarith [mul_nonpos_of_nonneg_of_nonpos (sub_nonneg.mpr gt.le) (sub_nonpos.mpr h)]
  exact ⟨m.trans_lt (mul_lt_mul_of_pos_right (by linarith) (sub_pos.mpr lt)),
    m.trans_lt (mul_lt_mul_of_pos_left (by linarith) (sub_pos.mpr gt))⟩

def pair (a p q t y : ℝ) :=
  under a q t y + over p q t y + atSite p t y + atSite q t y

theorem compare (ap : a < p) (pq : p < q) (qd : q < d) (hy : 0 < y) :
    1 ≤ pair a p q t y ∧
    under a q t y + 1 ≤ pair a p q t y + under p d t y := by
  unfold pair under over
  by_cases m : (t-p)*(q-t) < y
  · rw [yes m]
    omega
  obtain ⟨left,right⟩ := force ap pq qd hy (le_of_not_gt m)
  rw [yes left,yes right]
  omega

theorem zero_low (ap : a < p) (t : ℝ) :
    under a p t 0 + tick (p ≤ t) = tick (a < t) := by
  unfold under
  by_cases left : a < t
  · rw [yes left]
    by_cases hi : p ≤ t
    · rw [yes hi,no (mul_nonpos_of_nonneg_of_nonpos
        (sub_nonneg.mpr left.le) (sub_nonpos.mpr hi)).not_gt]
    · rw [no hi,yes (mul_pos (sub_pos.mpr left) (sub_pos.mpr (lt_of_not_ge hi)))]
  · have low := le_of_not_gt left
    rw [no left,no (low.trans_lt ap).not_ge,no (mul_nonpos_of_nonpos_of_nonneg
      (sub_nonpos.mpr low) (sub_nonneg.mpr (low.trans ap.le))).not_gt]

theorem zero_up (pq : p < q) (t : ℝ) :
    under p q t 0 + over p q t 0 + atSite p t 0 + atSite q t 0 = 1 := by
  unfold under over atSite
  by_cases pt : t = p
  · subst t
    simp [tick,pq.ne]
  by_cases qt : t = q
  · subst t
    simp [tick,pq.ne']
  rw [no (fun h : t = p ∧ (0:ℝ) = 0 => pt h.1),no (fun h : t = q ∧ (0:ℝ) = 0 => qt h.1)]
  have nz := mul_ne_zero (sub_ne_zero.mpr pt) (sub_ne_zero.mpr (Ne.symm qt))
  rcases lt_or_gt_of_ne nz with neg|pos
  · rw [yes neg,no neg.not_gt]
  rw [yes pos,no pos.not_gt]

theorem zero_pair (ap : a < p) (pq : p < q) (t : ℝ) :
    pair a p q t 0 + tick (p < t) = 1 + tick (a < t) := by
  unfold pair
  have x := zero_low (ap.trans pq) t
  have z := zero_low pq t
  have h := zero_up pq t
  omega


/-- Continue the strict bridge estimate past both ends. -/
theorem outside (left : Room e a q l p) (right : Room e p d q r)
    (x : t ≤ p) : (t-l)*(r-t) < (t-a)*(q-t) := by
  have aq : 0 < q-t := by linarith [left.order]
  have pos : 0 < l-a := sub_pos.mpr left.order.1
  have u := mul_le_mul_of_nonneg_right
    (show t-l ≤ l-a by linarith [left.thin,left.order]) (sub_nonneg.mpr right.le)
  have v := mul_lt_mul_of_pos_left
    (show r-q < q-t by linarith [right.thin]) pos
  linarith only [u,v]

theorem join_all (left : Room e a q l p) (right : Room e p d q r)
    (x : (t-a)*(q-t) ≤ y) (z : (t-p)*(d-t) ≤ y) :
    (t-l)*(r-t) < y := by
  rcases le_or_gt t p with u|u
  · exact (outside left right u).trans_le x
  rcases lt_or_ge t q with v|v
  · exact left.join right u v x z
  have aq : 0 < t-p := by linarith [left.order]
  have pos : 0 < d-r := by linarith [right.order]
  have m := mul_le_mul_of_nonneg_left
    (show r-t ≤ d-r by linarith [right.thin,right.order]) (sub_nonneg.mpr left.le)
  have w := mul_lt_mul_of_pos_right
    (show p-l < t-p by linarith [left.thin]) pos
  linarith only [m,w,z]

end Joined.Batch
