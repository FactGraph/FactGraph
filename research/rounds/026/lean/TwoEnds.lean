import SwitchPair

/-!
The same matching works at either end. Off the bowed strip every
middle and end complement counts and none of the openings counts.
-/

open Finset Filter Topology
open scoped Classical
noncomputable section
namespace Bow
open Hemisphere Exchanges Tolerance Two Depth ReturnMap
variable {n b : ℕ}

variable {p : Pt}

def unused (j : Fin b) (n : ℕ) (p : Pt) := tick (¬endHit j n p)
def returns (j : Fin b) (n : ℕ) (p : Pt) := ∑ i : Fin n, tick (payment j i p)
def central (j : Fin b) (n : ℕ) (p : Pt) := ∑ i : Fin n, tick (¬middle j i p)
def extra (j : Fin b) (n : ℕ) (p : Pt) := ∑ i : Fin n, tick (bonus j i p)
def yieldAt (j : Fin b) (n : ℕ) (p : Pt) :=
  unused j n p + returns j n p + central j n p
def block (j : Fin b) (n : ℕ) (p : Pt) :=
  yieldAt j n p + (unused j.rev n p.rev + returns j.rev n p.rev)
def both (j : Fin b) (n : ℕ) (p : Pt) :=
  extra j n p + extra j.rev n p.rev

theorem middle_rev (j : Fin b) (i : Fin n) (p : Pt) :
    middle j.rev i p.rev ↔ middle j i p := by
  unfold middle
  have e := level_rev j n (lo i) (4-lo i) p
  rw [sub_sub_cancel] at e
  rw [e]

@[simp] theorem block_rev (j : Fin b) (n : ℕ) (p : Pt) :
    block j.rev n p.rev = block j n p := by
  simp only [block,yieldAt,central,middle_rev,Fin.rev_rev,Pt.twice]
  omega

@[simp] theorem extra_rev (j : Fin b) (n : ℕ) (p : Pt) :
    both j.rev n p.rev = both j n p := by
  simp only [both,Fin.rev_rev,Pt.twice,add_comm]

theorem pay_left (j : Fin b) (hn : 0 < n) (unit : p.total = 1) (h : clearOf b n p)
    (hc : p.c ≤ 0) (left : localX j p ≤ 2) :
    n+1 ≤ yieldAt j n p + extra j n p := by
  have sw := switch n hn unit h hc left
  have comp : (∑ i : Fin n, tick (middle j i p)) + central j n p = n := by
    unfold central
    rw [← sum_add_distrib]
    simp only [tick_compl,sum_const,card_univ,Fintype.card_fin,smul_eq_mul,mul_one]
  have ec := tick_compl (endHit j n p)
  unfold yieldAt unused returns extra
  omega

theorem shelter (j : Fin b) (n : ℕ) (h : clearOf b n p) (far : 1 ≤ localX j p) :
    unused j n p = 1 := by
  apply yes
  intro e
  exact far.not_gt (between h (by norm_num : (0:ℝ) ≤ 1) e).2

theorem full_left (j : Fin b) (hn : 0 < n) (unit : p.total = 1) (h : clearOf b n p)
    (hc : p.c ≤ 0) (left : localX j p ≤ 2) :
    n+2 ≤ block j n p + both j n p := by
  have l := pay_left j hn unit h hc left
  have r := shelter j.rev n ((clear_rev b n p).mpr h) (by rw [x_rev]; linarith)
  unfold block both
  omega

theorem full_block (j : Fin b) (hn : 0 < n) (unit : p.total = 1) (h : clearOf b n p)
    (hc : p.c ≤ 0) : n+2 ≤ block j n p + both j n p := by
  rcases le_total (localX j p) 2 with le|le
  · exact full_left j hn unit h hc le
  have rev := full_left j.rev hn (p.total_rev.trans unit) ((clear_rev b n p).mpr h)
    (show p.rev.c ≤ 0 from hc) (by rw [x_rev]; linarith)
  simpa only [block_rev,extra_rev] using rev

def aboveAll (j : Fin b) (n : ℕ) (p : Pt) :=
  ∀ l r : ℝ, 0 ≤ l → l < r → r ≤ 4 → 0 < level j n l r p

theorem above_rev {j : Fin b} (h : aboveAll j n p) : aboveAll j.rev n p.rev := by
  intro l r hl lr hr
  have v := level_rev j n (4-r) (4-l) p
  rw [sub_sub_cancel,sub_sub_cancel] at v
  rw [v]
  exact h _ _ (by linarith) (by linarith) (by linarith)

theorem quiet {j : Fin b} (h : aboveAll j n p) :
    unused j n p = 1 ∧ returns j n p = 0 ∧ central j n p = n := by
  have an (i : Fin n) : ¬ payment j i p := by
    obtain ⟨a,c⟩ := pos_range i.val
    exact (h _ 3 a (by linarith) (by norm_num)).not_gt
  have cp (i : Fin n) : ¬ middle j i p := by
    obtain ⟨a,c⟩ := pos_range (i.val+1)
    exact (h (lo i) (4-lo i) a (by unfold lo; linarith) (by unfold lo; linarith)).not_ge
  refine ⟨yes (h 0 1 (by norm_num) (by norm_num) (by norm_num)).not_ge,?_,?_⟩
  · exact sum_eq_zero fun i _ => no (an i)
  · simp [central,cp,tick]

theorem idle {j : Fin b} (h : aboveAll j n p) : block j n p = n+2 := by
  obtain ⟨a,c,d⟩ := quiet h
  obtain ⟨e,f,_⟩ := quiet (above_rev h)
  unfold block yieldAt
  omega

theorem off_side (j : Fin b) (n : ℕ) (ht : 0 ≤ p.t) (lt : p.t ≤ 1) (hc : 0 ≤ p.c) :
    block j n p = n+2 :=
  idle fun _ _ hl lr hr => outside_level j n ht lt hc hl (lr.le.trans hr) (hl.trans lr.le) hr

end Bow
