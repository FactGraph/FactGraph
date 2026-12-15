import LeftRight

/-!
In the positive triangle use the three integer counts together.
Otherwise the two positive coordinates pay the entire baseline and
every debt in the remaining strip.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Bow
open Hemisphere Exchanges Tolerance Two Depth ReturnMap
variable {n b : ℕ}

theorem zero_rows (b n : ℕ) {v : ℝ} (hv : v ≤ 0) : rows b n v = 0 := by
  apply sum_eq_zero
  intro i _
  obtain ⟨a,l,h⟩ := bounds i
  have e (x) (lx : 0 ≤ x) (hx : x ≤ 4) : streak b n x v = 0 :=
    sum_eq_zero fun j _ => no (hv.trans_lt (band_bounds j n lx hx).1).not_gt
  rw [e _ (a.trans l).le (by linarith),e _ (by linarith) (by linarith),add_zero]

theorem one_rows (b n : ℕ) : rows b n 1 = b*(2*n) := by
  have e (x) (lx : 0 ≤ x) (hx : x ≤ 4) : streak b n x 1 = b := by
    unfold streak
    simp only [yes (band_bounds _ n lx hx).2,sum_const,card_univ,Fintype.card_fin,smul_eq_mul,mul_one]
  calc
    _ = ∑ _ : Fin n, (b+b) := by
      apply sum_congr rfl
      intro i _
      obtain ⟨a,l,h⟩ := bounds i
      rw [e _ (a.trans l).le (by linarith),e _ (by linarith) (by linarith)]
    _ = _ := by simp; ring

def weight (b n : ℕ) := (b+2)*(2*n) + 3*b*(n+2)
def part (b n : ℕ) (p : Pt) :=
  rows b n p.a + 2*n * tick (0 < p.a) + field b n p
def totalHits (b n : ℕ) (p : Pt) :=
  part b n p + part b n p.rot + part b n p.rot.rot

@[simp] theorem total_rot (b n : ℕ) (p : Pt) :
    totalHits b n p.rot = totalHits b n p := by
  unfold totalHits
  rw [Pt.turn]
  omega

theorem count_mid (b n : ℕ) {p : Pt}
    (unit : p.total = 1) (ha : p.a ≤ 1) (hb : p.b ≤ 1) (hc : p.c ≤ 1) :
    b*(2*n) ≤ rows b n p.a + rows b n p.b + rows b n p.c + 2*n := by
  have each (i : Fin n) :
      2*b ≤ (streak b n (hi i) p.a + streak b n (4-lo i) p.a) +
        (streak b n (hi i) p.b + streak b n (4-lo i) p.b) +
        (streak b n (hi i) p.c + streak b n (4-lo i) p.c) + 2 := by
    obtain ⟨a,l,h⟩ := bounds i
    have g := three_streaks b n unit ha hb hc (a.trans l).le (by linarith)
    have f := three_streaks b n unit ha hb hc (show 0 ≤ 4-lo i by linarith) (by linarith)
    omega
  have w := sum_le_sum (s := univ) fun i _ => each i
  rw [sum_const,card_univ,Fintype.card_fin,smul_eq_mul] at w
  rw [sum_add_distrib,sum_add_distrib,sum_add_distrib,sum_const,card_univ,
    Fintype.card_fin,smul_eq_mul] at w
  rw [show n*(2*b)=b*(2*n) by ring,mul_comm n 2] at w
  exact w

theorem off_field (b n : ℕ) {p : Pt} (h : 0 ≤ p.c) (r : 0 ≤ p.t ∧ p.t ≤ 1) :
    field b n p = b*(n+2) := by simp [field,off_side _ n r.1 r.2 h]

theorem total_eq (b n : ℕ) (p : Pt) :
    totalHits b n p =
      rows b n p.a + rows b n p.b + rows b n p.c +
      2*n*(tick (0 < p.a)+tick (0 < p.b)+tick (0 < p.c)) +
      field b n p + field b n p.rot + field b n p.rot.rot := by
  unfold totalHits part
  change rows b n p.a + _ + _ + (rows b n p.b + 2*n*tick (0<p.b) + _) +
    (rows b n p.c + 2*n*tick (0<p.c) + _) = _
  ring

def safe (b n : ℕ) (p : Pt) := p.c < 1 ∧ 0 ≤ p.t ∧ p.t ≤ 1 ∧ clearOf b n p
def inside (b n : ℕ) (p : Pt) :=
  p.total = 1 ∧ safe b n p ∧ safe b n p.rot ∧ safe b n p.rot.rot

variable {p : Pt}

theorem inside.turn (h : inside b n p) : inside b n p.rot :=
  ⟨p.total_rot.trans h.1,h.2.2.1,h.2.2.2,h.2.1⟩

theorem exterior (hn : 0 < n) (h : inside b n p) (hc : p.c ≤ 0) :
    weight b n ≤ totalHits b n p := by
  obtain ⟨unit,⟨_,_,_,cl⟩,⟨a,t,u,_⟩,⟨l,s,r,_⟩⟩ := h
  change p.a < 1 at a
  change p.b < 1 at l
  have A : 0 < p.a := by unfold Pt.total at unit; linarith
  have B : 0 < p.b := by unfold Pt.total at unit; linarith
  have eg := side_depth hn unit cl hc
  rw [total_eq,yes A,yes B,no hc.not_gt,zero_rows b n hc,
    off_field b n (p:=p.rot) A.le ⟨t,u⟩,off_field b n (p:=p.rot.rot) B.le ⟨s,r⟩]
  unfold weight
  linarith

theorem depth_away (hn : 0 < n) (h : inside b n p) :
    weight b n ≤ totalHits b n p := by
  by_cases a : p.a ≤ 0
  · simpa only [total_rot] using exterior hn h.turn a
  by_cases c : p.b ≤ 0
  · simpa only [total_rot] using exterior hn h.turn.turn c
  by_cases d : p.c ≤ 0
  · exact exterior hn h d
  simp only [not_le] at a c d
  obtain ⟨unit,⟨f,l,r,_⟩,⟨g,t,u,_⟩,⟨k,s,w,_⟩⟩ := h
  have eq := count_mid b n unit g.le k.le f.le
  rw [total_eq,yes a,yes c,yes d,off_field b n d.le ⟨l,r⟩,
    off_field b n (p:=p.rot) a.le ⟨t,u⟩,off_field b n (p:=p.rot.rot) c.le ⟨s,w⟩]
  unfold weight
  linarith

end Bow
