import Midpoints

/-!
A cut at A and the paired cut at B have thresholds summing to less than
one. At a test only one hits. Every double hit away from tests is counted
exactly once, including those on the reflected list.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Bow
open Hemisphere Exchanges Tolerance Two Depth ReturnMap
variable {n b : ℕ}

variable {p : Pt}

def prior (j : Fin b) (i : Fin n) (p : Pt) := band j n (hi i) < p.a
def later (j : Fin b) (i : Fin n) (p : Pt) := band j.rev n (4-lo i) < p.b

theorem pair_mark (j : Fin b) (i : Fin n) (unit : p.total = 1) (hc : p.c ≤ 0) :
    prior j i p ∨ later j i p := by
  obtain ⟨q,r,l⟩ := bounds i
  obtain ⟨a,c⟩ := block_bounds j q.le (by linarith)
  obtain ⟨d,f⟩ := block_bounds j (q.trans r).le (l.trans (by norm_num))
  have e := (eps_bounds (Fin.pos j) n).1
  have h := (sag_bounds e a c).2
  have k := (sag_bounds e d f).2
  have sep : σ b * δ n ≤ atBlock j (hi i) - atBlock j (lo i) := by
    unfold atBlock
    linarith [mul_le_mul_of_nonneg_left (gap i) (σ_pos (Fin.pos j)).le]
  unfold prior later
  rw [band_rev]
  unfold band edgeA edgeB
  have u : eps b n < σ b * δ n := by
    unfold eps
    linarith [mul_pos (σ_pos (Fin.pos j)) (δ_pos n)]
  unfold Pt.total at unit
  by_contra! bad
  linarith

theorem pair_price (j : Fin b) (i : Fin n) (unit : p.total = 1) (hc : p.c ≤ 0) :
    tick (prior j i p) + tick (later j i p) = 1 + tick (bonus j i p) := by
  rw [← tick_pair (pair_mark j i unit hc)]
  unfold later
  rw [band_rev]
  rfl

theorem prior_test (j : Fin b) (i : Fin n) (v : Place b n) :
    prior j i (testOn v) ↔ param v < atBlock j (hi i) := by
  obtain ⟨e,f⟩ := eps_bounds (Fin.pos j) n
  obtain ⟨a,c⟩ := param_bound v
  obtain ⟨d,g,l⟩ := bounds i
  obtain ⟨s,t⟩ := block_bounds j (d.trans g).le (l.trans (by norm_num))
  exact decA e f a c s t

theorem later_test (j : Fin b) (i : Fin n) (v : Place b n) :
    later j i (testOn v) ↔ atBlock j (lo i) < param v := by
  obtain ⟨e,f⟩ := eps_bounds (Fin.pos j) n
  obtain ⟨a,c⟩ := param_bound v
  obtain ⟨d,g,l⟩ := bounds i
  obtain ⟨s,t⟩ := block_bounds j d.le (by linarith)
  have eq := decA e f (show 0 < 1-param v by linarith) (by linarith)
    (show 0 < 1-atBlock j (lo i) by linarith) (by linarith)
  rw [edge_rev,edge_rev,sub_lt_sub_iff_left] at eq
  unfold later
  rw [band_rev]
  exact eq

theorem test_pair (j : Fin b) (i : Fin n) (v : Place b n) :
    tick (prior j i (testOn v)) + tick (later j i (testOn v)) = 1 := by
  have g := block_lt j (bounds i).2.1
  rw [prior_test,later_test]
  rcases par_gap j i v with a|a
  · rw [yes (a.trans_lt g),no a.not_gt]
  rw [no a.not_gt,yes (g.trans_le a)]

def rows (b n : ℕ) (u : ℝ) :=
  ∑ i : Fin n, (streak b n (hi i) u + streak b n (4-lo i) u)
def field (b n : ℕ) (p : Pt) := ∑ j : Fin b, block j n p

theorem streak_reverse (x v : ℝ) (b n : ℕ) :
    (∑ j : Fin b, tick (band j.rev n x < v)) = streak b n x v := by
  let e : Fin b ≃ Fin b := ⟨Fin.rev, Fin.rev, Fin.rev_rev,Fin.rev_rev⟩
  exact Fintype.sum_equiv e _ (fun j => tick (band j n x < v)) (fun _ => rfl)

theorem pairing (b n : ℕ) (p : Pt) :
    rows b n p.a + rows b n p.b =
      (∑ j : Fin b, ∑ i : Fin n, (tick (prior j i p) + tick (later j i p))) +
      ∑ j : Fin b, ∑ i : Fin n, (tick (prior j i p.rev) + tick (later j i p.rev)) := by
  rw [sum_comm (s := univ) (t := univ) (f:=fun j i =>
        tick (prior j i p) + tick (later j i p)),
      sum_comm (s := univ) (t := univ) (f:=fun j i =>
        tick (prior j i p.rev) + tick (later j i p.rev))]
  unfold prior later
  simp only [sum_add_distrib,streak_reverse,Pt.rev,rows]
  unfold streak
  ac_rfl

theorem both_sum (b n : ℕ) (p : Pt) :
    (∑ j : Fin b, both j n p) =
      (∑ j : Fin b, extra j n p) + ∑ j : Fin b, extra j n p.rev := by
  let e : Fin b ≃ Fin b := ⟨Fin.rev, Fin.rev, Fin.rev_rev,Fin.rev_rev⟩
  unfold both
  rw [sum_add_distrib]
  exact congrArg (_ + ·) (Fintype.sum_equiv e _ (fun j => extra j n p.rev) (fun _ => rfl))

theorem pairs_out (b n : ℕ) (unit : p.total = 1) (hc : p.c ≤ 0) :
    rows b n p.a + rows b n p.b = b*(2*n) + ∑ j : Fin b, both j n p := by
  rw [pairing,both_sum]
  simp only [pair_price _ _ unit hc,
    pair_price _ _ (p.total_rev.trans unit) (show p.rev.c ≤ 0 from hc),
    extra,sum_add_distrib,sum_const,card_univ,Fintype.card_fin,smul_eq_mul,mul_one]
  ring

theorem pairs_at (v : Place b n) :
    rows b n (testOn v).a + rows b n (testOn v).b = b*(2*n) := by
  rw [pairing,← test_other]
  simp only [test_pair,sum_const,card_univ,Fintype.card_fin,smul_eq_mul,mul_one]
  ring

theorem side_depth (hn : 0 < n) (unit : p.total = 1) (h : clearOf b n p)
    (hc : p.c ≤ 0) :
    b*(2*n) + b*(n+2) ≤ rows b n p.a + rows b n p.b + field b n p := by
  have yes := sum_le_sum (s := univ) (fun j _ => full_block j hn unit h hc)
  rw [sum_const,smul_eq_mul,card_univ,Fintype.card_fin,sum_add_distrib] at yes
  rw [pairs_out b n unit hc,field]
  omega

end Bow
