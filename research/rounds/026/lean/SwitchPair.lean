import BlockChart

/-!
Which open caps pay for the closed ones depends on one end cap.
When the matching moves one place, each shortfall gives a double hit
in a different gap.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Bow
open Hemisphere Exchanges Tolerance Two Depth ReturnMap
variable {n b : ℕ}

variable {j : Fin b} {p : Pt}
def endHit (j : Fin b) (n : ℕ) (p : Pt) := level j n 0 1 p ≤ 0
def middle (j : Fin b) (i : Fin n) (p : Pt) := level j n (lo i) (4-lo i) p ≤ 0
def payment (j : Fin b) (i : Fin n) (p : Pt) := level j n (pos i.val) 3 p < 0

/-- Without the end hit, use the previous opening. -/
theorem earlier (j : Fin b) (i : Fin n) (left : localX j p ≤ 2)
    (h : middle j i p) : payment j i p := by
  have z := closed_iff.mp h
  apply open_iff.mpr
  apply lt_of_lt_of_le _ z
  unfold lo pos
  rw [δ_step]
  have hp := δ_pos i.val
  have m := mul_le_mul_of_nonneg_left left hp.le
  nlinarith only [hp,m,mul_le_mul_of_nonneg_left (δ_one i.val) hp.le]

/-- The end itself gets the first opening. -/
theorem first_pay (h : clearOf b (n+1) p) (e : endHit j (n+1) p) :
    payment j (0 : Fin (n+1)) p := by
  have u := (between h (by norm_num : (0:ℝ) ≤ 1) e).1
  have z := closed_iff.mp e
  apply open_iff.mpr
  rw [Fin.val_zero,pos_zero]
  linarith

theorem room (i : Fin n) (e : endHit j n p)
    (miss : ¬level j n (lo i) 3 p < 0) (h : clearOf b n p) :
    localX j p + δ n / 4 < hi i := by
  have a := closed_iff.mp e
  have u := (between h (by norm_num : (0:ℝ) ≤ 1) e).2
  have z := not_lt.mp (fun hh => miss (open_iff.mpr hh))
  have hl : lo i < 1 := (pos_range _).2
  have step : 3 * (localX j p - lo i) ≤ 1 - lo i := by
    nlinarith only [a,z,mul_nonneg (sub_nonneg.mpr hl.le) (sub_nonneg.mpr u.le)]
  have d := δ_le (show i.val+1 ≤ n by omega)
  unfold hi stop
  split
  · unfold lo pos at step
    unfold pos
    rw [δ_step]
    linarith [δ_pos (i.val+1)]
  · unfold lo pos at step
    linarith [δ_pos (i.val+1)]

theorem spend (i : Fin n) (h : clearOf b n p) (unit : p.total = 1)
    (hc : p.c ≤ 0) (e : endHit j n p) (hit : middle j i p)
    (miss : ¬ level j n (lo i) 3 p < 0) : bonus j i p := by
  refine ⟨?_,withB unit h i hit⟩
  have he := (eps_bounds (Fin.pos j) n).1
  have hi' := (bounds i).2.2
  have lo' : 0 < hi i := (bounds i).1.trans (bounds i).2.1
  obtain ⟨q,w⟩ := block_bounds j lo'.le (hi'.trans (by norm_num))
  have u := (sag_bounds he q w).2
  have t : p.t + σ b * δ n / 4 < atBlock j (hi i) := by
    have v := mul_lt_mul_of_pos_left (room i e miss h) (σ_pos (Fin.pos j))
    calc
      _ = atBlock j (localX j p) + σ b * δ n / 4 := by rw [locate]
      _ < _ := by unfold atBlock; linarith
  unfold edgeA
  rw [Pt.coordA unit]
  have v := mul_pos (σ_pos (Fin.pos j)) (δ_pos n)
  unfold eps at *
  linarith only [t,u,v,hc]

/-- The final gap needs no further opening. -/
theorem last_spend (h : clearOf b (n+1) p) (unit : p.total = 1)
    (e : endHit j (n+1) p) (hit : middle j (Fin.last n) p) :
    bonus j (Fin.last n) p := by
  refine ⟨?_,withB unit h _ hit⟩
  have hi' : hi (Fin.last n) = 1 := stop_end (n+1)
  rw [hi']
  exact withA unit h e

theorem move (i : Fin n) (h : clearOf b (n+1) p) (unit : p.total = 1)
    (hc : p.c ≤ 0) (e : endHit j (n+1) p) :
    tick (middle j i.castSucc p) ≤ tick (payment j i.succ p) + tick (bonus j i.castSucc p) := by
  by_cases hit : middle j i.castSucc p
  · rw [yes hit]
    by_cases pay : payment j i.succ p
    · rw [yes pay]
      omega
    rw [yes (spend _ h unit hc e hit pay)]
    omega
  rw [no hit]
  omega

theorem switch (n : ℕ) (hn : 0 < n) (unit : p.total = 1) (h : clearOf b n p)
    (hc : p.c ≤ 0) (left : localX j p ≤ 2) :
    tick (endHit j n p) + ∑ i : Fin n, tick (middle j i p) ≤
      (∑ i : Fin n, tick (payment j i p)) + ∑ i : Fin n, tick (bonus j i p) := by
  by_cases e : endHit j n p
  · cases n with
    | zero => omega
    | succ n =>
      have work := sum_le_sum (s := univ) (fun i _ => move (j:=j) (n:=n) i h unit hc e)
      rw [sum_add_distrib] at work
      have last := tick_le (last_spend h unit e)
      rw [yes e,Fin.sum_univ_castSucc (fun i => tick (middle j i p)),
        Fin.sum_univ_succ (fun i => tick (payment j i p)),
        Fin.sum_univ_castSucc (fun i => tick (bonus j i p)),yes (first_pay h e)]
      omega
  rw [no e,zero_add]
  exact (sum_le_sum (fun i _ => tick_le (earlier j i left))).trans (Nat.le_add_right _ _)

end Bow
